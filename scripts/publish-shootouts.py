#!/usr/bin/env python3
"""Validate recorded shootouts and publish path-free static evidence."""
import argparse
import csv
import hashlib
import io
import json
import math
import re
import statistics
from pathlib import Path


def sha(data):
    return hashlib.sha256(data).hexdigest()


def publish(run, catalog, out, provenance):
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
        assert int(row['exit']) == summary['matching_result']['exit']
        assert row['stdout_sha256'] == summary['matching_result']['stdout_sha256']
        assert row['stderr_sha256'] == sha(participants[pid].get('expected_stderr', '').encode())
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
        'inputs': manifest.get('inputs', {}),
        'tools': {key: {k: value[k] for k in ('bytes', 'sha256')} for key, value in manifest['bindings'].items()},
        'original_manifest_sha256': sha(original),
        'samples_sha256': sha(samples_bytes),
    }
    if 'exit_wait' in manifest['host']:
        public_manifest['exit_wait'] = manifest['host']['exit_wait']
    extra = provenance.get(case_id)
    if extra:
        assert extra['fixture_sha256'] == public_manifest['fixture']['sha256']
        assert all(len(digest) == 64 and all(ch in '0123456789abcdef' for ch in digest)
                   for digest in extra['payloads'].values())
        public_manifest['payloads'] = extra['payloads']
        if 'source_revision' in extra:
            assert re.fullmatch(r'[0-9a-f]{40}', extra['source_revision'])
            public_manifest['source_revision'] = extra['source_revision']
    dest = out / case_id
    dest.mkdir(parents=True, exist_ok=True)
    (dest / 'samples.csv').write_bytes(samples_bytes)
    (dest / 'summary.json').write_bytes((run / 'summary.json').read_bytes())
    (dest / 'manifest.json').write_text(json.dumps(public_manifest, indent=2) + '\n')
    return {'id': case_id, 'date': public_manifest['recorded_utc'][:10],
            'asset': '/' + str(dest).removeprefix('public/').strip('/') + '/',
            'nelua_id': nelua, 'outside_id': outside,
            'min_ms': {pid: min(values) for pid, values in by_participant.items()},
            'max_ms': {pid: max(values) for pid, values in by_participant.items()},
            'summary': summary}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--run', type=Path, action='append', required=True)
    parser.add_argument('--out', type=Path, default=Path('public/nelua/assets/shootouts/20261210/full'))
    parser.add_argument('--provenance', type=Path, help='optional case payload hashes, bound to fixture SHA-256')
    parser.add_argument('--merge-existing', action='store_true', help='replace only the supplied case results')
    args = parser.parse_args()
    catalog = {case['id']: case for case in json.loads(Path('shootouts/catalog.json').read_text())['cases']}
    provenance = json.loads(args.provenance.read_text()) if args.provenance else {}
    fresh = [publish(run, catalog, args.out, provenance) for run in args.run]
    assert len({result['id'] for result in fresh}) == len(fresh)
    if args.merge_existing:
        prior = json.loads(Path('src/content/shootout-results.json').read_text())
        combined = {result['id']: result for result in prior}
        combined.update({result['id']: result for result in fresh})
        results = [combined[case_id] for case_id in catalog if case_id in combined]
    else:
        results = fresh
    assert len({result['id'] for result in results}) == len(results)
    Path('src/content/shootout-results.json').write_text(json.dumps(results, indent=2) + '\n')
    print(f'Published {len(results)} verified shootouts to {args.out}')


if __name__ == '__main__':
    main()
