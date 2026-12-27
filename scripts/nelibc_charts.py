"""Static, accessible charts for the measured Nelibc profiles.

Charts get their data from the same records as the tables. The controls are
ordinary radio buttons so the figures can be explored without JavaScript.
"""
from datetime import date
from html import escape
from math import ceil
from nelibc_results import outcome

PROFILE_NAMES = {
    "standalone": "Standalone",
    "glibc": "glibc",
    "musl": "musl / Zig",
    "cosmopolitan": "Cosmopolitan",
}


def switcher(name, title, choices):
    """Keep the controls together in tab order, before any links in the panels."""
    controls, panels = [], []
    for i, (label, content) in enumerate(choices):
        key = f"{name}-{i}"
        checked = " checked" if i == 0 else ""
        controls.append(
            f'<input type="radio" name="{name}" class="switch-input" id="{key}" '
            f'aria-controls="{key}-view"{checked}>'
            f'<label for="{key}">{escape(label)}</label>'
        )
        panels.append(f'<div class="switch-view" id="{key}-view">{content}</div>')
    return (f'<fieldset class="switcher {name}"><legend class="visually-hidden">{escape(title)}</legend>'
            + "".join(controls + panels) + '</fieldset>')


def tiles(counts, profile, columns):
    """One square per name, filled in reading order, with no extra cells at the end."""
    # Pattern fills keep the 1,502-name inventory out of the DOM.
    step = 8
    width, height = columns * step, ceil(sum(counts.values()) / columns) * step
    parts = [f'<svg class="census-grid grid-{columns}" viewBox="0 0 {width} {height}" aria-hidden="true">']
    offset = 0
    for category, count in counts.items():
        if not count:
            continue
        pattern = f"tiles-{profile}-{category}-{columns}"
        parts.append(f'<defs><pattern id="{pattern}" width="8" height="8" patternUnits="userSpaceOnUse">'
                     f'<rect x=".6" y=".6" width="6.8" height="6.8" rx="1.3" class="fill-{category}"/>'
                     '</pattern></defs>')
        end = offset + count
        while offset < end:
            row, col = divmod(offset, columns)
            if col == 0 and end - offset >= columns:
                rows = (end - offset) // columns
                cells = columns
            else:
                rows = 1
                cells = min(columns - col, end - offset)
            parts.append(f'<rect x="{col*step}" y="{row*step}" width="{cells*step}" '
                         f'height="{rows*step}" fill="url(#{pattern})"/>')
            offset += cells * rows
    return "".join(parts) + "</svg>"


def coverage_card(coverage, measured):
    panels = []
    for profile, label in PROFILE_NAMES.items():
        if profile not in coverage:
            continue
        item = coverage[profile]
        total = item["inventory_total"]
        wrappers = len(item.get("wrappers", []))
        owned = item["nelibc_exports"] + wrappers
        combined = item["combined_runtime_exports"]
        counts = {"owned": owned, "runtime": combined - owned, "missing": total - combined}
        if min(counts.values()) < 0:
            raise ValueError(f"Inconsistent census for {profile}")
        legend = "".join(
            f'<li><span class="swatch fill-{key}"></span>{name} <b>{counts[key]:,}</b></li>'
            for key, name in (("owned", "Nelibc"), ("runtime", "Runtime only"), ("missing", "Missing"))
            if key != "runtime" or profile != "standalone"
        )
        explanation = ("This build runs without another libc." if profile == "standalone"
                       else f'{label} supplies {combined-owned:,} more names.')
        if wrappers:
            explanation = f'Includes {wrappers} linker wrappers. ' + explanation
        panels.append((label, f'''
<div class="census-body">
  <div class="census-score">
    <strong>{100*owned/total:.1f}<span>%</span></strong>
    <p><b>{owned:,}</b> of {total:,} names supplied by Nelibc</p>
    <p>{explanation}</p>
  </div>
  <div class="census-graphic">
    {tiles(counts, profile, 94)}{tiles(counts, profile, 47)}
    <ul class="key">{legend}</ul>
  </div>
</div>
<div class="census-foot">
  <span>One square per function name in the musl 1.2.5 headers.</span>
  <a href="#coverage">Compare builds</a>
  <a href="#coverage-data" data-inspect="{profile}">Browse functions <span aria-hidden="true">→</span></a>
</div>'''))
    stamp = date.fromisoformat(measured[:10]).strftime("%d %b %Y")
    return f'''<section class="census panel" id="completion" aria-labelledby="census-title">
  <div class="census-heading"><h2 id="census-title">API coverage</h2>
    <span class="micro">Linux x86-64 · {stamp}</span>
  </div>
  {switcher("census-mode", "Choose a build for the coverage chart", panels)}
</section>'''


def scorebar(n, total, color="owned"):
    if not 0 <= n <= total or total <= 0:
        raise ValueError("Chart count outside the measured population")
    return (f'<svg class="meter" aria-hidden="true" viewBox="0 0 {total} 10" preserveAspectRatio="none">'
            f'<rect class="fill-track" width="{total}" height="10"/>'
            f'<rect class="fill-{color}" width="{n}" height="10"/></svg>')


def availability_bar(nelibc, combined, total):
    """Read left to right, as on the square plot. The table also prints all counts."""
    return (f'<svg class="meter" aria-hidden="true" viewBox="0 0 {total} 10" preserveAspectRatio="none">'
            f'<rect class="fill-owned" width="{nelibc}" height="10"/>'
            f'<rect class="fill-runtime" x="{nelibc}" width="{combined-nelibc}" height="10"/>'
            f'<rect class="fill-missing" x="{combined}" width="{total-combined}" height="10"/></svg>')


def test_summary(labels, corpus, deltas):
    groups = []
    for key, title in labels.items():
        baseline = corpus["profiles"][key + "-baseline"]
        hybrid = corpus["profiles"][key + "-nelibc"]
        n, before, after = hybrid["planned"], baseline["counts"]["pass"], hybrid["counts"]["pass"]
        changes = deltas[key]
        groups.append(f'''<div class="test-pair">
  <h3>{escape(title)}</h3>
  <div class="test-count"><span>Alone</span>{scorebar(before,n,"baseline")}<b>{before}</b></div>
  <div class="test-count"><span>+ Nelibc</span>{scorebar(after,n)}<b>{after}</b></div>
  <p>{len(changes["improvements"])} newly passing · {len(changes["regressions"])} newly failing</p>
</div>''')
    return f'<div class="test-rows panel">{"".join(groups)}</div>'



TIMINGS = (
    ("Record parser", "parse-record", 0,
     "Split a short text record, read two numbers and search for a value. This combines several calls."),
    ("Copy 128 B", "memcpy", 128,
     "Copy 128 bytes between separate buffers with memcpy. This is a small, aligned copy."),
    ("Read an integer", "strtol-decimal", 0,
     "Convert the text 123456789 to a signed integer with strtol."),
    ("Read a decimal", "strtod-decimal", 0,
     "Convert the text 3.141592653589793 to a floating-point number with strtod."),
)


def describe_rounds(labels, samples):
    """Describe only consistent differences, using the unrounded paired ratios."""
    groups = {"faster": [], "slower": [], "overlap": []}
    for row in samples:
        groups[outcome(row)].append(labels[row["profile"]])
    if len(groups["overlap"]) == len(samples):
        return "No library had a consistent speed difference across rounds."
    observations = []
    for direction in ("faster", "slower"):
        names = groups[direction]
        if names:
            which = "all three libraries" if len(names) == 3 else " and ".join(names)
            observations.append(f"With {which}, Nelibc was {direction} in every round.")
    if groups["overlap"]:
        observations.append("Results varied or tied with " + " and ".join(groups["overlap"]) + ".")
    return " ".join(observations)


def timing_chart(labels, rows):
    indexed = {(r["profile"], r["case"], r["bytes"]): r for r in rows}
    choices = []
    for label, case, size, explanation in TIMINGS:
        samples = [indexed[key, case, size] for key in labels]
        maximum = max(r[field] for r in samples for field in ("baseline_ns", "nelibc_ns"))
        groups = []
        for sample in samples:
            timing = []
            for field, color, caption in (("baseline_ns", "baseline", "Runtime alone"),
                                          ("nelibc_ns", "owned", "With Nelibc")):
                ns = sample[field]
                timing.append(f'<div class="bar"><span class="visually-hidden">{caption}</span>'
                              f'{scorebar(ns,maximum,color)}<b>{ns:,.2f} ns</b></div>')
            speed = sample["speedup"]
            note = "delegated" if sample["ownership"] == "delegated" else f"{speed:.2f}×"
            groups.append(f'''<div class="timing-group">
  <h3>{escape(labels[sample["profile"]])}</h3>
  <div class="bar-pair">{"".join(timing)}</div>
  <div class="ratio {outcome(sample)}">{note}<span class="visually-hidden"> paired speedup</span>
    <small>{sample["ratio_min"]:.2f}–{sample["ratio_max"]:.2f}×</small>
  </div>
</div>''')
        choices.append((label, f'''<p class="chart-description">{escape(explanation)}</p>
<div class="timing-key">
  <ul class="key"><li><span class="swatch fill-baseline"></span>Runtime alone</li>
    <li><span class="swatch fill-owned"></span>With Nelibc</li></ul>
  <span>Speedup &amp; range</span>
</div>
{"".join(groups)}
<p class="reading">{escape(describe_rounds(labels, samples))}</p>'''))
    return f'''<div class="timing-plot panel">
{switcher("timing-mode","Choose a benchmark",choices)}
<p class="chart-note">Shorter bars are faster. Times are medians in nanoseconds. Above 1×, Nelibc is faster. The range shows the lowest and highest paired ratios. <a href="#evidence">Get the data</a>.</p>
</div>'''


def outcome_chart(rows):
    owned = [r for r in rows if r["ownership"] == "Nelibc export"]
    segments, legend, x = [], [], 0
    for group, label in (("faster", "Faster every round"), ("overlap", "Mixed or tied"), ("slower", "Slower every round")):
        count = sum(outcome(r) == group for r in owned)
        segments.append(f'<rect x="{x}" width="{count}" height="10" class="fill-{group}"/>')
        legend.append(f'<li><span class="swatch fill-{group}"></span><b>{count}</b> {label}</li>')
        x += count
    return f'''<div class="outcomes">
  <h3>Across {len(owned)} cases calling Nelibc functions</h3>
  <svg class="meter" aria-hidden="true" viewBox="0 0 {len(owned)} 10" preserveAspectRatio="none">{"".join(segments)}</svg>
  <ul class="key">{"".join(legend)}</ul>
  <p>Each case counts once. Mixed workloads and calls handled by the underlying library are excluded.</p>
</div>'''
