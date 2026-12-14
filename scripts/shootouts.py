#!/usr/bin/env python3
"""Run matched, alternating Nelua ecosystem shootouts from shootouts/catalog.json."""

import argparse
import csv
import hashlib
import json
import os
from pathlib import Path
import platform
import re
import selectors
import shutil
import signal
import statistics
import subprocess
import sys
import time
from datetime import datetime, timezone


ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "shootouts" / "catalog.json"
TOKEN = re.compile(r"\{([A-Z][A-Z0-9_]*)\}")
BUILTINS = {"WORK", "OUTPUT", "FIXTURE", "PYTHON", "CASE_DIR", "ROUND", "ID"}
MAX_OUTPUT = 1024 * 1024


def supports_pidfd():
    try:
        fd = os.pidfd_open(os.getpid())
    except (AttributeError, OSError):
        return False
    os.close(fd)
    return True


USE_PIDFD = supports_pidfd()


def digest(path):
    value = hashlib.sha256()
    with open(path, "rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            value.update(block)
    return value.hexdigest()


def expand(value, context):
    if isinstance(value, str):
        return TOKEN.sub(lambda match: str(context[match.group(1)]), value)
    return [expand(item, context) for item in value]


def tokens(value):
    if isinstance(value, str):
        return set(TOKEN.findall(value))
    if isinstance(value, list):
        return set().union(*(tokens(item) for item in value)) if value else set()
    if isinstance(value, dict):
        return set().union(*(tokens(item) for item in value.values())) if value else set()
    return set()


def catalog():
    data = json.loads(CATALOG.read_text())
    if data.get("schema") != 1:
        raise ValueError("unsupported shootout catalog schema")
    cases = data.get("cases")
    if not isinstance(cases, list) or len(cases) < 8:
        raise ValueError("the catalog must describe all eight Core projects")
    ids = set()
    core_projects = set()
    for case in cases:
        case_id = case.get("id", "")
        if not re.fullmatch(r"[a-z][a-z0-9-]*", case_id) or case_id in ids:
            raise ValueError(f"invalid or duplicate case id: {case_id}")
        ids.add(case_id)
        if case.get("scope", "core") == "core":
            core_projects.add(case.get("project"))
        participants = case.get("participants", [])
        if not participants or {part.get("kind") for part in participants} != {"nelua", "outside"}:
            raise ValueError(f"{case_id}: needs Nelua and outside participants")
        if len({part.get("id") for part in participants}) != len(participants):
            raise ValueError(f"{case_id}: duplicate participant id")
        for part in participants:
            if not isinstance(part.get("command"), list) or not part["command"]:
                raise ValueError(f"{case_id}: each participant needs an argv command")
            if part.get("normalize_stdout") not in (None, "lstrip_ascii_space"):
                raise ValueError(f"{case_id}: unsupported stdout normalization")
            if not isinstance(part.get("expected_stderr", ""), str):
                raise ValueError(f"{case_id}: expected stderr must be a string")
        declared = set(case.get("bindings", []))
        unknown = tokens(case) - declared - BUILTINS
        if unknown:
            raise ValueError(f"{case_id}: undeclared bindings: {sorted(unknown)}")
        if case.get("timeout_s", 0) <= 0:
            raise ValueError(f"{case_id}: set a positive timeout")
    expected = {"compiler", "nelibc", "nebox", "nsh", "necc", "nelinker", "nebuild", "neboot"}
    if core_projects != expected:
        raise ValueError(f"Core coverage differs: {sorted(core_projects ^ expected)}")
    return cases


def identity(value):
    path = Path(value)
    if not path.is_absolute():
        located = shutil.which(value)
        path = Path(located) if located else path
    record = {"value": value}
    if path.is_file():
        record.update(path=str(path.resolve()), sha256=digest(path), bytes=path.stat().st_size)
    else:
        record["resolved"] = False
    return record


def invoke(command, context, timeout, cwd=None, expected_exit=0):
    argv = expand(command, context)
    directory = expand(cwd, context) if cwd else None
    environment = {**os.environ, "LC_ALL": "C", "LANG": "C", "TZ": "UTC", "CCACHE_DISABLE": "1"}
    started = time.perf_counter_ns()
    process = subprocess.Popen(argv, cwd=directory, env=environment, stdout=subprocess.PIPE,
                               stderr=subprocess.PIPE, start_new_session=True)
    streams = {"stdout": bytearray(), "stderr": bytearray()}
    selector = selectors.DefaultSelector()
    selector.register(process.stdout, selectors.EVENT_READ, "stdout")
    selector.register(process.stderr, selectors.EVENT_READ, "stderr")
    exit_fd = None
    try:
        if USE_PIDFD:
            exit_fd = os.pidfd_open(process.pid)
            selector.register(exit_fd, selectors.EVENT_READ, "exit")
        while selector.get_map():
            remaining = timeout - (time.perf_counter_ns() - started) / 1_000_000_000
            if remaining <= 0:
                raise TimeoutError(f"{argv[0]} exceeded {timeout}s")
            for key, _ in selector.select(remaining):
                if key.data == "exit":
                    selector.unregister(key.fileobj)
                    continue
                block = os.read(key.fileobj.fileno(), 65536)
                if not block:
                    selector.unregister(key.fileobj)
                    continue
                streams[key.data].extend(block)
                if sum(map(len, streams.values())) > MAX_OUTPUT:
                    raise RuntimeError(f"{argv[0]} produced more than {MAX_OUTPUT} bytes of output")
        if exit_fd is not None:
            # The pidfd is readable only after exit. A timed wait here would poll.
            code = process.wait()
        else:
            code = process.wait(timeout=max(0, timeout - (time.perf_counter_ns() - started) / 1_000_000_000))
    except BaseException:
        try:
            os.killpg(process.pid, signal.SIGKILL)
        except ProcessLookupError:
            pass
        process.wait()
        raise
    finally:
        selector.close()
        if exit_fd is not None:
            os.close(exit_fd)
        process.stdout.close()
        process.stderr.close()
    result = subprocess.CompletedProcess(argv, code, bytes(streams["stdout"]), bytes(streams["stderr"]))
    elapsed = (time.perf_counter_ns() - started) / 1_000_000
    if result.returncode != expected_exit:
        detail = result.stderr.decode("utf-8", "replace")[-1000:]
        raise RuntimeError(f"{argv[0]} exited {result.returncode}, expected {expected_exit}: {detail}")
    return result, elapsed


def fingerprint(result):
    return {"exit": result.returncode, "stdout_sha256": hashlib.sha256(result.stdout).hexdigest(),
            "stdout_bytes": len(result.stdout)}


def host_record():
    cpu = "unknown"
    info = Path("/proc/cpuinfo")
    if info.exists():
        for line in info.read_text(errors="replace").splitlines():
            if line.startswith("model name"):
                cpu = line.partition(":")[2].strip()
                break
    revision = subprocess.run(["git", "rev-parse", "HEAD"], cwd=ROOT, capture_output=True, text=True)
    return {"utc": datetime.now(timezone.utc).isoformat(), "platform": platform.platform(),
            "machine": platform.machine(), "cpu": cpu, "python": platform.python_version(),
            "site_revision": revision.stdout.strip() if revision.returncode == 0 else None,
            "exit_wait": "pidfd" if USE_PIDFD else "timed-wait",
            "affinity": sorted(os.sched_getaffinity(0)) if hasattr(os, "sched_getaffinity") else None}


def verify(part, context, timeout, timed_result):
    checks = part.get("verify", [])
    result = timed_result
    for step in checks:
        result, _ = invoke(step["command"], context, timeout, step.get("cwd"), step.get("exit", 0))
    return result


def run_case(case, bindings, out, rounds, warmups, seed):
    out.mkdir(parents=True, exist_ok=False)
    work = out / "work"
    work.mkdir()
    required = case.get("bindings", [])
    missing = sorted(set(required) - set(bindings))
    if missing:
        raise ValueError(f"{case['id']}: missing --bind values: {', '.join(missing)}")
    context = {**bindings, "WORK": str(work), "CASE_DIR": str(ROOT / "shootouts"),
               "PYTHON": sys.executable, "ROUND": "setup", "ID": "setup", "OUTPUT": str(work / "setup")}
    context["FIXTURE"] = expand(case["fixture"], context)
    manifest = {"case": case, "host": host_record(), "bindings": {key: identity(bindings[key]) for key in required},
                "rounds": rounds, "warmups": warmups, "seed": seed,
                "controlled_environment": {"LC_ALL": "C", "LANG": "C", "TZ": "UTC", "CCACHE_DISABLE": "1"}}
    (out / "manifest.json").write_text(json.dumps(manifest, indent=2, sort_keys=True) + "\n")
    timeout = case["timeout_s"]
    try:
        for step in case.get("prepare", []):
            invoke(step["command"], context, timeout, step.get("cwd"), step.get("exit", 0))
        fixture = Path(context["FIXTURE"])
        if not fixture.is_file():
            raise FileNotFoundError(f"{case['id']}: fixture is missing: {fixture}")
        manifest["fixture"] = {"path": str(fixture), "sha256": digest(fixture), "bytes": fixture.stat().st_size}
        manifest["inputs"] = {item: digest(expand(item, context)) for item in case.get("record", [])}
        (out / "manifest.json").write_text(json.dumps(manifest, indent=2, sort_keys=True) + "\n")
        reference = None
        samples = []
        participants = case["participants"]
        for index in range(-warmups, rounds):
            order = list(range(len(participants)))
            shift = (index + warmups + seed) % len(order)
            order = order[shift:] + order[:shift]
            for position, participant_index in enumerate(order):
                part = participants[participant_index]
                round_name = f"warmup{-index}" if index < 0 else str(index)
                output = work / "output" / part["id"] / round_name
                output.parent.mkdir(parents=True, exist_ok=True)
                local = {**context, "ROUND": round_name, "ID": part["id"], "OUTPUT": str(output)}
                result, elapsed = invoke(part["command"], local, timeout, part.get("cwd"), part.get("exit", 0))
                checked = verify(part, local, timeout, result)
                if result.stderr.decode("utf-8", "replace") != part.get("expected_stderr", ""):
                    raise RuntimeError(f"{case['id']}: {part['id']} emitted unexpected stderr")
                if part.get("normalize_stdout") == "lstrip_ascii_space":
                    # Rustbox pads wc counts; normalize presentation after timing.
                    checked = subprocess.CompletedProcess(checked.args, checked.returncode,
                                                         checked.stdout.lstrip(b" "), checked.stderr)
                observed = fingerprint(checked)
                if reference is None:
                    reference = observed
                elif observed != reference:
                    raise RuntimeError(f"{case['id']}: {part['id']} produced a different result: {observed} != {reference}")
                if case.get("expected_stdout") is not None:
                    if checked.stdout.decode("utf-8", "replace") != expand(case["expected_stdout"], local):
                        raise RuntimeError(f"{case['id']}: {part['id']} missed the expected output marker")
                if index >= 0:
                    samples.append({"round": index, "order": position, "participant": part["id"],
                                    "kind": part["kind"], "wall_ms": f"{elapsed:.6f}",
                                    "stdout_sha256": observed["stdout_sha256"],
                                    "stderr_sha256": hashlib.sha256(result.stderr).hexdigest(),
                                    "exit": observed["exit"]})
        with (out / "samples.csv").open("w", newline="") as stream:
            writer = csv.DictWriter(stream, fieldnames=list(samples[0]))
            writer.writeheader()
            writer.writerows(samples)
        medians = {part["id"]: statistics.median(float(row["wall_ms"]) for row in samples
                                                    if row["participant"] == part["id"]) for part in participants}
        nelua_ms = min(medians[part["id"]] for part in participants if part["kind"] == "nelua")
        outside_ms = min(medians[part["id"]] for part in participants if part["kind"] == "outside")
        summary = {"case": case["id"], "project": case["project"], "medians_ms": medians,
                   "nelua_ms": nelua_ms, "fastest_outside_ms": outside_ms,
                   "outside_over_nelua": outside_ms / nelua_ms, "matching_result": reference,
                   "rounds": rounds, "status": "verified"}
        (out / "summary.json").write_text(json.dumps(summary, indent=2, sort_keys=True) + "\n")
        return summary
    except Exception as error:
        (out / "failure.json").write_text(json.dumps({"case": case["id"], "error": str(error)}, indent=2) + "\n")
        raise


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--list", action="store_true", help="validate and list all Core cases")
    parser.add_argument("--case", help="case id to run")
    parser.add_argument("--all", action="store_true", help="run all catalog cases")
    parser.add_argument("--bind", action="append", default=[], metavar="NAME=VALUE")
    parser.add_argument("--bindings-file", type=Path, help="JSON object of local tool and fixture paths")
    parser.add_argument("--out", type=Path, help="new directory for raw results")
    parser.add_argument("--rounds", type=int, default=11)
    parser.add_argument("--warmups", type=int, default=1)
    parser.add_argument("--seed", type=int, default=0)
    args = parser.parse_args()
    cases = catalog()
    if args.list:
        for case in cases:
            print(f"{case['id']:20} {case['project']:10} vs {', '.join(p['label'] for p in case['participants'] if p['kind'] == 'outside')}")
        return 0
    if bool(args.case) == bool(args.all) or args.out is None or args.rounds < 1 or args.warmups < 1:
        parser.error("select --case or --all, --out, and positive rounds and warmups")
    bindings = json.loads(args.bindings_file.read_text()) if args.bindings_file else {}
    if not isinstance(bindings, dict) or any(not isinstance(key, str) or not isinstance(value, str)
                                                 for key, value in bindings.items()):
        parser.error("bindings file must be a JSON object of string paths")
    for item in args.bind:
        name, separator, value = item.partition("=")
        if not separator or not re.fullmatch(r"[A-Z][A-Z0-9_]*", name) or not value:
            parser.error(f"invalid binding: {item}")
        bindings[name] = value
    selected = cases if args.all else [case for case in cases if case["id"] == args.case]
    if not selected:
        parser.error(f"unknown case: {args.case}")
    if args.out.exists():
        parser.error(f"output directory already exists: {args.out}")
    args.out.mkdir(parents=True)
    results = []
    failures = []
    for case in selected:
        try:
            result = run_case(case, bindings, args.out / case["id"], args.rounds, args.warmups, args.seed)
            results.append(result)
            print(f"{case['id']}: verified, outside/Nelua {result['outside_over_nelua']:.3f}x")
        except Exception as error:
            failures.append({"case": case["id"], "error": str(error)})
            print(f"{case['id']}: {error}", file=sys.stderr)
    (args.out / "index.json").write_text(json.dumps({"verified": results, "failures": failures}, indent=2) + "\n")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
