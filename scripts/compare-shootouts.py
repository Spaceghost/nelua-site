#!/usr/bin/env python3
"""Compare two verified shootout run sets without mixing hosts or fixtures."""

import argparse
import json
from pathlib import Path


def runs(root):
    found = {}
    for summary_path in root.glob("*/summary.json"):
        summary = json.loads(summary_path.read_text())
        if summary.get("status") != "verified":
            continue
        manifest = json.loads((summary_path.parent / "manifest.json").read_text())
        found[summary["case"]] = (summary, manifest)
    return found


def compare(before, after):
    old, new = runs(before), runs(after)
    entries = []
    for case_id in sorted(set(old) | set(new)):
        if case_id not in old or case_id not in new:
            entries.append({"case": case_id, "status": "missing verified run"})
            continue
        old_summary, old_manifest = old[case_id]
        new_summary, new_manifest = new[case_id]
        reasons = []
        if old_manifest["case"] != new_manifest["case"]:
            reasons.append("case definition changed")
        if old_manifest.get("fixture", {}).get("sha256") != new_manifest.get("fixture", {}).get("sha256"):
            reasons.append("fixture changed")
        if old_manifest.get("inputs") != new_manifest.get("inputs"):
            reasons.append("recorded inputs changed")
        if old_manifest["host"]["cpu"] != new_manifest["host"]["cpu"]:
            reasons.append("CPU model changed")
        if old_manifest["host"].get("exit_wait", "timed-wait") != new_manifest["host"].get("exit_wait", "timed-wait"):
            reasons.append("process exit timing method changed")
        if old_manifest["host"]["platform"] != new_manifest["host"]["platform"]:
            reasons.append("platform changed")
        if old_manifest["host"].get("affinity") != new_manifest["host"].get("affinity"):
            reasons.append("CPU affinity changed")
        if old_manifest.get("controlled_environment") != new_manifest.get("controlled_environment"):
            reasons.append("controlled environment changed")
        changed_tools = sorted(name for name in set(old_manifest["bindings"]) | set(new_manifest["bindings"])
                               if old_manifest["bindings"].get(name, {}).get("sha256") !=
                                  new_manifest["bindings"].get(name, {}).get("sha256"))
        if reasons:
            entries.append({"case": case_id, "status": "not comparable", "reasons": reasons,
                            "changed_tools": changed_tools})
            continue
        old_ratio = old_summary["outside_over_nelua"]
        new_ratio = new_summary["outside_over_nelua"]
        entries.append({"case": case_id, "status": "comparable", "old_outside_over_nelua": old_ratio,
                        "new_outside_over_nelua": new_ratio, "ratio_change_percent":
                        (new_ratio / old_ratio - 1) * 100, "changed_tools": changed_tools})
    return entries


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("before", type=Path)
    parser.add_argument("after", type=Path)
    parser.add_argument("--json", type=Path, help="write the machine-readable comparison here")
    args = parser.parse_args()
    entries = compare(args.before, args.after)
    if args.json:
        args.json.write_text(json.dumps(entries, indent=2) + "\n")
    print("| Case | Previous outside/Nelua | New outside/Nelua | Change | Tool hashes changed |")
    print("| --- | ---: | ---: | ---: | --- |")
    for entry in entries:
        if entry["status"] == "comparable":
            print(f"| {entry['case']} | {entry['old_outside_over_nelua']:.3f}× | "
                  f"{entry['new_outside_over_nelua']:.3f}× | {entry['ratio_change_percent']:+.1f}% | "
                  f"{', '.join(entry['changed_tools']) or 'none'} |")
        else:
            reason = ", ".join(entry.get("reasons", [entry["status"]]))
            print(f"| {entry['case']} | — | — | {reason} | {', '.join(entry.get('changed_tools', [])) or '—'} |")
    return 0 if entries and all(entry["status"] == "comparable" for entry in entries) else 1


if __name__ == "__main__":
    raise SystemExit(main())
