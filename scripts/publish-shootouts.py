#!/usr/bin/env python3
"""Validate recorded shootouts and publish path-free static evidence."""
import argparse
import csv
import hashlib
import io
import json
import math
import statistics
from pathlib import Path


def sha(data):
    return hashlib.sha256(data).hexdigest()


def publish(run, catalog, out):
    original = (run / 'manifest.json').read_bytes()
    manifest = json.loads(original)
    summary = json.loads((run / 'summary.json').read_bytes())
    samples_bytes = (run / 'samples.csv').read_bytes()
    rows = list(csv.DictReader(io.StringIO(samples_bytes.decode('utf8'))))
    case_id = summary['case']
    case = catalog[case_id]
    assert run.name == case_id and manifest['case']['id'] == case_id
    assert summary['status'] == 'verified' and manifest['rounds'] == summary['rounds']
    assert manifest['case'] == case
    participants = {p['id']: p for p in case['participants']}
    assert len(rows) == len(participants) * summary['rounds']
    by_participant = {p: [] for p in participants}
    seen = set()
    for row in rows:
        pid = row['participant']
        assert pid in participants and row['kind'] == participants[pid]['kind']
        key = (int(row['round']), int(row['order']))
        assert key not in seen and 0 <= key[0] < summary['rounds'] and 0 <= key[1] < len(participants)
        seen.add(key)
        assert int(row['exit']) == 0 and row['stdout_sha256'] == summary['matching_result']['stdout_sha256']
        assert row['stderr_sha256'] == sha(b'')
        value = float(row['wall_ms'])
        assert math.isfinite(value) and value > 0
        by_participant[pid].append(value)
    for pid, values in by_participant.items():
        assert len(values) == summary['rounds']
        assert math.isclose(statistics.median(values), summary['medians_ms'][pid], abs_tol=1e-6)
    nelua = next(p['id'] for p in case['participants'] if p['kind'] == 'nelua')
    outside = min((p['id'] for p in case['participants'] if p['kind'] == 'outside'), key=lambda p: summary['medians_ms'][p])
    assert math.isclose(summary['outside_over_nelua'], summary['medians_ms'][outside] / summary['medians_ms'][nelua], rel_tol=1e-10)
    assert math.isclose(summary['fastest_outside_ms'], summary['medians_ms'][outside], abs_tol=1e-6)
    public_manifest = {
        'case': case_id, 'recorded_utc': manifest['host']['utc'],
        'host': {k: manifest['host'][k] for k in ('cpu', 'machine', 'platform', 'affinity')},
        'environment': manifest['controlled_environment'],
        'rounds': manifest['rounds'], 'warmups': manifest['warmups'], 'seed': manifest['seed'],
        'fixture': {k: manifest['fixture'][k] for k in ('bytes', 'sha256')},
        'tools': {key: {k: value[k] for k in ('bytes', 'sha256')} for key, value in manifest['bindings'].items()},
        'original_manifest_sha256': sha(original),
        'samples_sha256': sha(samples_bytes),
    }
    dest = out / case_id
    dest.mkdir(parents=True, exist_ok=True)
    (dest / 'samples.csv').write_bytes(samples_bytes)
    (dest / 'summary.json').write_bytes((run / 'summary.json').read_bytes())
    (dest / 'manifest.json').write_text(json.dumps(public_manifest, indent=2) + '\n')
    return {'id': case_id, 'date': public_manifest['recorded_utc'][:10],
            'nelua_id': nelua, 'outside_id': outside,
            'min_ms': {pid: min(values) for pid, values in by_participant.items()},
            'max_ms': {pid: max(values) for pid, values in by_participant.items()},
            'summary': summary}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--run', type=Path, action='append', required=True)
    parser.add_argument('--out', type=Path, default=Path('public/nelua/assets/shootouts/20261210'))
    args = parser.parse_args()
    catalog = {case['id']: case for case in json.loads(Path('shootouts/catalog.json').read_text())['cases']}
    results = [publish(run, catalog, args.out) for run in args.run]
    assert len({result['id'] for result in results}) == len(results)
    Path('src/content/shootout-results.json').write_text(json.dumps(results, indent=2) + '\n')
    print(f'Published {len(results)} verified shootouts to {args.out}')


if __name__ == '__main__':
    main()
