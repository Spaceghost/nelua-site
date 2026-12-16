"""Render all benchmark tables from the checked-in measurement snapshot."""

import json
from datetime import date
from html import escape
from pathlib import Path
from shutil import copy2, copytree


ROOT = Path(__file__).resolve().parent
SNAPSHOT = ROOT / "assets/measurements-2026-12-15.json"
ENGINES = {
    "neruby": "Neruby",
    "cruby": "CRuby",
    "cruby_yjit": "CRuby + YJIT",
    "mruby": "mruby",
    "truffleruby": "TruffleRuby",
    "zruby": "ZRuby",
}


def chart_table(rows, unit):
    timed = [value for _, value, _ in rows if value is not None]
    maximum = max(timed)
    places = 1 if unit == "ns" else 2
    parts = [
        '<table><thead><tr><th scope="col">Implementation</th>',
        '<th scope="col" class="track"><span class="sr-only">Relative time</span></th>',
        f'<th scope="col" class="timing">Median ({unit})</th></tr></thead><tbody>',
    ]
    for label, value, highlight in rows:
        css = ' class="featured"' if highlight else ""
        parts.append(f'<tr{css}><th scope="row">{escape(label)}</th>')
        if value is None:
            parts.append('<td class="track"></td><td class="timing rejected">No result</td></tr>')
        else:
            parts.extend([
                f'<td class="track"><progress aria-hidden="true" max="{maximum}" value="{value}"></progress></td>',
                f'<td class="timing">{value:,.{places}f}</td></tr>',
            ])
    return "".join(parts) + "</tbody></table>"


def hosted_panel(case, yjit):
    results = case["participants"]
    suffix = "_yjit" if yjit else ""
    platform = "CRuby + YJIT" if yjit else "CRuby"
    rows = [
        (label, results[key + suffix]["median_ns_per_call"], key == "full")
        for key, label in [
            ("full", "Neruby · full gem"),
            ("component", case["component"]),
            ("stock", f"Stock {platform}"),
        ]
    ]
    reduction = (1 - rows[0][1] / rows[-1][1]) * 100
    takeaway = f"The full gem took {abs(reduction):.1f}% {'less' if reduction >= 0 else 'more'} time per call than stock {platform}."
    cohort = "yjit" if yjit else "plain"
    return (
        f'<div class="cohort" data-cohort="{cohort}"><p class="platform">{platform} · ActiveSupport 8.1.4.1</p>'
        + chart_table(rows, "ns")
        + f'<p class="takeaway">{takeaway}</p>'
        + f'<p class="sample-note">21 timed samples per participant · {case["iterations"]:,} calls per sample</p></div>'
    )


def standalone_panel(case):
    rows = sorted(
        [(label, case["participants"][key].get("median_ms"), key == "neruby") for key, label in ENGINES.items()],
        key=lambda row: row[1] if row[1] is not None else float("inf"),
    )
    winner = rows[0][0]
    cohort = "Reflection" if case["suite"] == "reflection" else "Common workloads"
    note = f"{winner} recorded the lowest median."
    if rows[-1][1] is None:
        note += " mruby lacks public_method_defined? and failed the output check."
    return (
        f'<div class="cohort"><p class="platform">Standalone engines · {cohort}</p>'
        + chart_table(rows, "ms")
        + f'<p class="takeaway">{note}</p>'
        + f'<p class="sample-note">{case["rounds"]} timed processes per engine with valid output · includes startup</p></div>'
    )


def render(snapshot):
    options = []
    charts = []
    for suite in ("hosted", "standalone"):
        for key, case in snapshot[suite].items():
            name = escape(case["name"])
            first = key == "dasherize_path"
            options.append(f'<option value="{key}" data-suite="{suite}">{name}</option>')
            if suite == "hosted":
                panel = hosted_panel(case, False) + hosted_panel(case, True)
            else:
                panel = standalone_panel(case)
            charts.append(
                f'<details class="workload" data-workload="{key}" data-suite="{suite}"{" open" if first else ""}>'
                f'<summary>{name}</summary><div class="chart-body"><h3>{name}</h3>{panel}</div></details>'
            )
    compat = snapshot["compatibility"]
    annotated = compat["source_and_annotated_bytecode"]
    path = snapshot["hosted"]["dasherize_path"]["participants"]
    ratio = path["stock"]["median_ns_per_call"] / path["full"]["median_ns_per_call"]
    day = date.fromisoformat(snapshot["date"])
    values = {
        "OPTIONS": "".join(options),
        "CHARTS": "\n".join(charts),
        "DATE_ISO": day.isoformat(),
        "DATE": day.strftime("%B %d, %Y"),
        "RATIO": f"{ratio:.2f}",
        "HOSTED_EXAMPLES": f'{compat["hosted"]["examples"]:,}',
        "POSITIVE": f'{annotated["positive"]:,}',
        "TOTAL": f'{annotated["total"]:,}',
        "ZERO": f'{annotated["reference_confirmed_zero"]:,}',
        "INCOMPLETE": f'{annotated["incomplete"]:,}',
        "PLAIN": f'{compat["source_and_plain_bytecode"]["positive"]:,}',
        "SPEC_REV": compat["rubyspec_revision"],
    }
    html = (ROOT / "index.html").read_text()
    for name, value in values.items():
        html = html.replace(f"@@{name}@@", value)
    if "@@" in html:
        raise ValueError("Unresolved template marker")
    return html


def build():
    snapshot = json.loads(SNAPSHOT.read_text())
    output = ROOT / "build/site"
    project = output / "neruby"
    project.mkdir(parents=True, exist_ok=True)
    copytree(ROOT / "assets", project, dirs_exist_ok=True)
    copy2(ROOT / "_headers", output / "_headers")
    (project / "index.html").write_text(render(snapshot))


if __name__ == "__main__":
    build()
