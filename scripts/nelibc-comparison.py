#!/usr/bin/env python3
"""Render both Nelua pages from a recorded, same-origin Nelibc comparison.

Usage: python3 scripts/nelibc-comparison.py public/nelua/assets/comparison-YYYYMMDD
The input directory must contain manifest/checks/coverage/summary.json,
conformance.json and deltas.json. Run the Nelibc comparison harness first;
this generator never substitutes old results for a missing measurement.
"""
import csv, html, json, re, sys
from pathlib import Path
from nelibc_results import phase_headline, render_results, verify_timings
from nelibc_charts import availability_bar, coverage_card, test_summary, timing_chart, outcome_chart
ROOT=Path(__file__).resolve().parents[1]
data=Path(sys.argv[1]).resolve()
def load(name):return json.loads((data/name).read_text())
def load_csv(name):
 with (data/name).open(newline='') as stream:
  return list(csv.DictReader(stream))
meta=load('manifest.json');rows=load('summary.json');coverage=load('coverage.json');checks=load('checks.json');conf=load('conformance.json');deltas=load('deltas.json')
verify_timings(data, rows)
url='/'+str(data.relative_to(ROOT/'public')).replace('\\','/')
followup=load('optimization.json') if (data/'optimization.json').exists() else {}
source_commit=meta.get('source_commit')
if source_commit:
 assert re.fullmatch('[0-9a-f]{40}',source_commit) and source_commit==meta['source_base']
 if any('previous_ns' in row for row in rows):
  assert re.fullmatch('[0-9a-f]{40}',meta['previous_commit'])
gate_path=ROOT/'public/nelua/assets/integration-20261117/gate.json'
gate=json.loads(gate_path.read_text()) if gate_path.exists() else None
if gate and gate['comparison_directory']!=data.name:gate=None
gate_url='/nelua/assets/integration-20261117'
date=meta['date_utc'][:10]+' UTC';labels={'glibc':'glibc','musl':'musl / Zig','cosmopolitan':'Cosmopolitan'}
def esc(s):return html.escape(str(s))
cpu=meta['cpu_model'].replace('(R)','').replace('(TM)','').split(' CPU @')[0]
machine=esc(' · '.join(filter(None,[meta.get('host_label'),cpu])))
def table(caption,headers,body):
 title=esc(caption)
 head=''.join(f'<th scope="col">{esc(h)}</th>' for h in headers)
 rows_html=''.join('<tr>'+''.join(f'<td>{c}</td>' for c in row)+'</tr>' for row in body)
 return (f'<div class="table-wrap" role="region" tabindex="0" aria-label="{title}">'
         f'<table><caption>{title}</caption><thead><tr>{head}</tr></thead><tbody>{rows_html}</tbody></table></div>')
def speed(x):return f'{x:.2f}' if x>=0.1 else f'{x:.3g}'
def ratio(row):
 label='delegated' if row['ownership']=='delegated' else ('mixed workload' if row['ownership']=='mixed workload' else '')
 status='st-implemented' if row['ratio_min']>1 else ('st-not-declared' if row['ratio_max']<1 else '')
 return f'<span class="{status}">{speed(row["speedup"])}×</span>'+ (f' <small class="muted">{label}</small>' if label else '')
def find(profile,case,size=0):return next(r for r in rows if r['profile']==profile and r['case']==case and r['bytes']==size)
gate_note=''
current_gate = load('gate-summary.json') if (data/'gate-summary.json').is_file() else None
if current_gate:
 assert current_gate['source_commit']==source_commit
 results=current_gate['results']
 assert len(results)==len({row['target'] for row in results}) and results
 assert all(isinstance(row['exit'],int) and row['seconds']>=0 for row in results)
 pass_count=sum(row['exit']==0 for row in results)
 gate_note=f'<p><strong>{pass_count} of {len(results)} integration targets passed.</strong> <a href="/nelua/nelibc/#integration-gate">See individual targets and expected failures</a>.</p>'
if gate:
 assert gate['passed'] and len(gate['results'])==14 and all(r['exit']==0 for r in gate['results'])
 commit=gate['source_commit'];assert re.fullmatch('[0-9a-f]{40}',commit)
 gate_note='<p><strong>Builds verified.</strong> The glibc, musl and Cosmopolitan builds pass integration checks. Standalone builds and Bend’s worker pool pass too. <a href="/nelua/nelibc/#integration-gate">Test results and known gaps</a>.</p>'
census_labels={'standalone':'Standalone',**labels} if 'standalone' in coverage else labels
totals={c['inventory_total'] for c in coverage.values()}
if len(totals)!=1 or set(coverage)!=set(census_labels):
 raise ValueError('Coverage profiles must use one header inventory')
inventory=totals.pop()
completion=[]
breakdown=[]
supplied={}
for profile,label in census_labels.items():
 c=coverage[profile]
 direct=set(c['exports'])
 wrapped=set(c.get('wrappers',[]))
 if len(direct)!=c['nelibc_exports'] or direct&wrapped:
  raise ValueError(f'Inconsistent exports and wrappers in {profile}')
 supplied[profile]=len(direct|wrapped)
 base=c['baseline_runtime_exports']
 combined=c['combined_runtime_exports']
 if not max(base,supplied[profile])<=combined<=min(base+supplied[profile],inventory):
  raise ValueError(f'Inconsistent combined census in {profile}')
 own=supplied[profile]
 completion.append([label+availability_bar(own,combined,inventory),
                    f'<strong>{own:,}</strong> <span>({100*own/inventory:.1f}%)</span>',
                    f'{combined-own:,}',f'{combined:,}',f'{inventory-combined:,}'])
 breakdown.append([label,f'{len(direct):,}',f'{len(wrapped):,}',f'{base:,}' if profile!='standalone' else 'None',f'{combined-own:,}'])
available='<div class="availability">'+table(f'{inventory:,} names from musl 1.2.5 · Linux x86-64 · {date}',
 ['Build','Nelibc','Runtime only','Combined','Missing'],completion)+'</div>'
available+='<details><summary>Direct exports, wrappers and runtime totals</summary>'
available+=table('Where the names come from',
 ['Build','Direct exports','Wrappers','Runtime alone','Runtime only'],breakdown)
if 'standalone' in coverage:
 available+=f'''<p>Standalone GCC, Zig and TinyCC define the same {supplied['standalone']:,} names from this list. For Zig/musl, the linker also sends {len(coverage['musl']['wrappers'])} calls to Nelibc wrappers. For example, <code>--wrap=fread</code> sends a call to <code>__wrap_fread</code>.</p>'''
available+='''<p><b>Runtime alone</b> counts all the names supplied by glibc with libm, musl with Zig’s libzigc and compiler_rt, or Cosmopolitan’s libcosmo. <b>Runtime only</b> counts the ones that Nelibc leaves to that library. Combined counts each name once, even when both libraries define it.</p></details>'''
planned={test['planned'] for test in conf['profiles'].values()}
if len(planned)!=1:
 raise ValueError('Test counts vary across runtime pairs')
test_total=planned.pop()
block=f'''<section class="chapter" id="conformance">
<p class="chapter-label">Correctness</p>
<h2>Do the functions work?</h2>
<p class="lead">Each pair ran the same {test_total} tests twice. The first run used the underlying library alone. The second linked in Nelibc. Both builds used the original library’s headers.</p>
<p class="chart-label">Passing tests out of {test_total} · {date}</p>
'''
conform_detail=''
conform_rows=[]
for profile in labels:
 passes=[]
 for implementation in ['baseline','nelibc']:
  key=profile+'-'+implementation
  c=conf['profiles'][key]
  tests=conf['tests'][key]
  n=c['counts']
  if (len(tests)!=c['planned'] or sum(n.values())!=c['planned'] or
      any(sum(t['status']==status for t in tests.values())!=count for status,count in n.items())):
   raise ValueError(f'Per-test results disagree with totals for {key}')
  passes.append({case for case,test in tests.items() if test['status']=='pass'})
  conform_rows.append([labels[profile]+(' + Nelibc' if implementation=='nelibc' else ' alone'),str(c['planned']),f'<strong>{n["pass"]}</strong>',str(n['build_failure']),str(n['link_failure']),str(n['runtime_failure']),str(n['timeout']),str(n['not_run'])])
 if (conf['tests'][profile+'-baseline'].keys()!=conf['tests'][profile+'-nelibc'].keys() or
     set(deltas[profile]['regressions'])!=passes[0]-passes[1] or
     set(deltas[profile]['improvements'])!=passes[1]-passes[0]):
  raise ValueError(f'Conformance pairs disagree with deltas for {profile}')
block+=test_summary(labels,conf,deltas)
conform_detail+=table('Independent libc-test outcomes by build', ['Build','Planned','Pass','Build fail','Link fail','Runtime fail','Timeout','Not run'],conform_rows)
for p in labels:
 for case in deltas[p]['regressions']:
  status=conf['tests'][p+'-nelibc'][case]['status'].replace('_',' ')
  block+=f'<p class="note"><code>{esc(case)}</code> passed on {labels[p]} alone and recorded a {esc(status)} with Nelibc. <a href="{url}/conformance.json">See the recorded outcome</a>.</p>'
if (data/'initial-conformance.json').is_file():
 initial=load('initial-conformance.json')
 first_counts=[initial['profiles']['cosmopolitan-'+v]['counts']['pass'] for v in ('baseline','nelibc')]
 original=[initial['profiles']['cosmopolitan-'+name]['counts']['timeout'] for name in ('baseline','nelibc')]
 block+=f'<p>In the first conformance run on this revision, Cosmopolitan alone passed {first_counts[0]} tests and Cosmopolitan with Nelibc passed {first_counts[1]}. Their timeout counts were {original[0]} and {original[1]}, respectively. Both sets of compiled tests were then repeated in the same guest. Each executable was read into the page cache before the original supervisor started its five-second timer. The table uses the repeated pair. <a href="{url}/initial-conformance.json">Initial per-test results</a> · <a href="{url}/replay-conditions.json">Repeat conditions</a> · <a href="{url}/corpus-build.json">Corpus build identities</a>.</p>'
 changes=[]
 for variant in ('baseline','nelibc'):
  profile='cosmopolitan-'+variant
  for test,outcome in conf['tests'][profile].items():
   first=initial['tests'][profile][test]['status']
   later=outcome['status']
   if first!=later:
    label='Cosmopolitan alone' if variant=='baseline' else 'Cosmopolitan with Nelibc'
    first=first.replace('_',' ')
    later=later.replace('_',' ')
    changes.append(f'{label} changed from {esc(first)} to {esc(later)} on <code>{esc(test)}</code>')
 if changes:
  block+='<p>'+'. '.join(changes)+'.</p>'
if (data/'validation.json').is_file():
 replay=load('validation.json').get('cosmopolitan_popen_followup',{}).get('rotating_native_previous_current')
 if replay:
  observed=replay['results']
  trials=observed['native']['attempted']
  assert all(o['attempted']==trials for o in observed.values())
  counts=[len(observed[variant]['sigpipe_trials']) for variant in ('native','previous','current')]
  block+=(f'<p>The Cosmopolitan <code>functional/popen</code> test also ran {trials:,} times each on '
          f'native Cosmopolitan, previous Nelibc and current Nelibc. The child exited on SIGPIPE in '
          f'{counts[0]}, {counts[1]} and {counts[2]} trials respectively. The table retains the full-corpus outcomes. '
          f'<a href="{url}/validation.json">Test executable identities and individual failed trials</a>.</p>')
check_counts=sorted(set(v['result']['checks'] for v in checks.values()))
assert all(v['exit']==0 and v['result']['failures']==0 for v in checks.values())
block+=f'''<details><summary>Failures, timeouts and individual tests</summary>
<p>The functional, regression and math tests come from musl libc-test <code>{esc(conf['libc_test_commit'][:12])}</code>. Each test had a 100 KiB stack and a five-second timeout. Both Cosmopolitan builds used the APE loader. Every failure counts here, including known issues and tests of musl-specific behavior.</p>
{conform_detail}'''
for profile in labels:
 block+='<h3>'+labels[profile]+'</h3>'
 for field,title in [('regressions','New failures'),('improvements','New passes')]:
  block+='<p><strong>'+title+'</strong> · '+(', '.join('<code>'+esc(x)+'</code>' for x in deltas[profile][field]) or 'none')+'</p>'
block+='</details>'
if gate:
 block+='<h3 id="integration-gate">Build status</h3><p>The glibc, musl and Cosmopolitan builds pass integration checks. Standalone builds and Bend’s worker pool pass too. Remaining conformance failures are shown in the results above.</p>'
 block+=f'<details><summary>Test details and known gaps</summary><p>Verified {esc(gate["date_utc"][:10])} on Linux x86-64: all 14 build and integration checks passed. The libc-test checks use recorded expected-failure lists; individual failures remain in the test results.</p><p><a href="https://github.com/Spaceghost/nelibc/commit/{commit}">Tested source ({commit[:7]})</a> · <a href="{gate_url}/report.md">Results and reproduction</a> · <a href="{gate_url}/gate.json">Run manifest</a> · <a href="{gate_url}/logs.tar.gz">Logs</a></p>'+table('Build and integration checks',['Check','Exit','Seconds'],[[esc(r['target']),str(r['exit']),str(r['seconds'])] for r in gate['results']])+'</details>'
if current_gate:
 block+='<h3 id="integration-gate">Build and integration checks</h3>'
 block+=f'<p>On {esc(current_gate["date_utc"][:10])} the measured revision passed {pass_count} of {len(results)} Makefile targets as an unprivileged user in the x86-64 Linux build guest. Four libc-test targets compare failures with the project’s existing expected-failure lists. The independent corpus above counts each test result directly. <a href="{url}/gate-summary.json">Download the per-target results</a>.</p>'
 block+=table('Build and integration checks',['Target','Exit','Seconds'],[[esc(r['target']),str(r['exit']),str(r['seconds'])] for r in results])
 if (data/'host-ci.json').is_file():
  ci=load('host-ci.json')
  assert ci['measured_revision']==source_commit and re.fullmatch('[0-9a-f]{40}',ci['tested_revision'])
  assert ci['conclusion']=='success' and ci['checks'] and all(step['conclusion']=='success' for step in ci['checks'])
  block+=(f'<p>On {esc(ci["completed_utc"][:10])}, CI on {esc(ci["platform"])} passed the host, Bend, standalone, '
          f'freestanding and generated-C checks at <code>{esc(ci["tested_revision"][:8])}</code>. '
          f'The library source matches the benchmark revision. <a href="{url}/host-ci.json">Fedora check results</a>.</p>')
repeat_name=followup.get('frequency_repeat')
if repeat_name:
 assert re.fullmatch(r'strstr-repeat-[0-9]{8}(?:-[a-z0-9-]+)?', repeat_name)
 repeat_url=url.rsplit('/',1)[0]+'/'+repeat_name
 repeat_dir=data.parent/repeat_name
 manifest=json.loads((repeat_dir/'strstr-repeat-manifest.json').read_text())
 assert manifest['source_commit']=={'previous':meta['previous_commit'],'candidate':source_commit}
 repeat_summary=json.loads((repeat_dir/'strstr-repeat-summary.json').read_text())
block+=f'''</section><section class="chapter" id="performance">
<p class="chapter-label">Benchmarks</p>
<h2>Where does Nelibc save time?</h2>
<p class="lead">Start with a small record parser or pick an individual operation. Each pair ran the same C program with the same compiler on one CPU.</p>
<p class="chart-label">{machine} · {meta['pairs']} paired rounds · {date}</p>
<div class="performance-summary">'''
if followup.get('headline_case')=='first-sparse-then-dense':
 measured=repeat_summary['first-sparse-then-dense']
 times=measured['median_ns']
 gain=measured['previous_over_candidate']['median']
 block+=(f'<p class="lead">On the 64 KiB substring search that previously favored glibc, Nelibc fell from '
         f'<strong>{times["previous"]/1000:.2f} to {times["candidate"]/1000:.2f} µs</strong> per call. '
         f'Native glibc took {times["baseline"]/1000:.2f} µs. The median paired speedup over the previous Nelibc was {gain:.1f}×.</p>'
         '<p>The input starts with 16 <code>b</code> bytes followed by <code>a</code> bytes and contains no <code>abaa</code>. '
         '<a href="#substring-repeat">Compare all three 64 KiB inputs.</a></p>')
elif followup.get('headline_case')=='memchr-absent-8':
 measured=find('cosmopolitan','memchr-absent',8)
 block+=(f'<p class="lead">For an 8-byte buffer with no matching byte, the Cosmopolitan consumer measured '
         f'<strong>{measured["previous_ns"]:.2f} ns with previous Nelibc, {measured["nelibc_ns"]:.2f} ns with current Nelibc, '
         f'and {measured["baseline_ns"]:.2f} ns with Cosmopolitan alone</strong>. Paired median ratios were '
         f'{measured["speedup_vs_previous"]:.2f}× previous/current '
         f'({measured["previous_ratio_min"]:.2f}–{measured["previous_ratio_max"]:.2f}× observed) and '
         f'{measured["speedup"]:.2f}× native/current '
         f'({measured["ratio_min"]:.2f}–{measured["ratio_max"]:.2f}× observed).</p>'
         '<p>The table tracks the three operations that prompted this work. Its last column gives the median '
         'of seven paired native-to-current ratios. The separate controls below vary the inputs and alignments.</p>')
 controls=[]
 for profile,case,size in [('glibc','strlen',128), ('cosmopolitan','memchr-absent',8), ('glibc','strtod-decimal',0)]:
  item=find(profile,case,size)
  controls.append([labels[profile],esc(case)+(f' · {size} B' if size else ''),
                   *[f'{item[key]:.2f}' for key in ('baseline_ns','previous_ns','nelibc_ns')],
                   f'{item["speedup"]:.2f}×'])
 block+=table('Original priority cases · median nanoseconds per call',
              ['Runtime','Operation','Native','Previous Nelibc','Current Nelibc','Native ÷ current'],controls)
 block+=f'<p><a href="{url}/memchr-controls.csv">Length, alignment and match-position controls for strlen and memchr</a>'
 if (data/'strtod-controls.csv').is_file():
  block+=f' · <a href="{url}/strtod-controls.csv">Decimal length, alignment and rounding controls for strtod</a>'
 block+='.</p>'
 if (data/'memchr-controls.csv').is_file():
  first=next(r for r in load_csv('memchr-controls.csv') if r['profile']=='cosmopolitan' and
             r['case']=='memchr-first' and r['bytes']=='8' and r['left_offset']=='0')
  block+=(f'<p>Match position matters. In the aligned eight-byte control, finding the first byte took '
          f'{float(first["previous_ns"]):.2f} ns with previous Nelibc, {float(first["candidate_ns"]):.2f} ns '
          f'with current Nelibc and {float(first["baseline_ns"]):.2f} ns with native Cosmopolitan.</p>')
 if (data/'musl-placement.csv').is_file():
  moves={r['layout']:r for r in load_csv('musl-placement.csv') if r['case']=='memcpy' and r['bytes']=='128'}
  before,near=moves['previous'],moves['nelibc']
  block+=(f'<p>The musl executables placed their buffers at different offsets within a page. At identical '
          f'offsets, 128-byte copies took {float(before["previous_ns"]):.2f} and {float(before["nelibc_ns"]):.2f} ns '
          f'with previous and current Nelibc. Near the page end, the same pair took '
          f'{float(near["previous_ns"]):.2f} and {float(near["nelibc_ns"]):.2f} ns. '
          f'<a href="{url}/musl-placement.csv">Compare both placements for copy, move, search and length.</a></p>')
elif not any('previous_ns' in row for row in rows):
 block+=timing_chart(labels,rows)
else:
 block+=phase_headline(data, rows)
block+='</div>'
block+=outcome_chart(rows)
# FTLC is a separate matched run. Keep its build flags, source revision,
# test corpus and ownership counts out of the earlier three-profile charts.
if data.name == 'comparison-20261227':
 ftlc_dir = data.with_name('ftlc-20261227')
 ftlc_rows = json.loads((ftlc_dir / 'summary.json').read_text())
 verify_timings(ftlc_dir, ftlc_rows)
 if (any(r['profile'] != 'ftlc' for r in ftlc_rows) or
     {(r['case'], r['bytes']) for r in ftlc_rows} != {(r['case'], r['bytes']) for r in rows}):
  raise ValueError('FTLC and reference workloads differ')
 block+=render_results(rows + ftlc_rows, {**labels, 'ftlc': 'FTLC'}, url)
else:
 block+=render_results(rows, labels, url)
if repeat_name:
 distro_inputs={'first-dense-then-sparse':'16 a bytes, then b bytes', 'first-sparse-then-dense':'16 b bytes, then a bytes','equal-frequency':'Alternating a and b bytes'}
 repeat_rows=[]
 for case,description in distro_inputs.items():
  measured=repeat_summary[case]
  times=measured['median_ns']
  ratio_change=measured['previous_over_candidate']
  repeat_rows.append([description,*[f'{times[k]/1000:.2f}' for k in ('baseline','previous','candidate')],
                      f'{ratio_change["median"]:.2f}×',f'{ratio_change["min"]:.2f}–{ratio_change["max"]:.2f}×'])
 block+='<h3 id="substring-repeat">When the substring is missing</h3>'
 block+=(f'<p>In a separate {manifest["rounds"]}-round repeat, GCC/glibc consumers searched 64 KiB for <code>{esc(manifest["needle"])}</code>. '
         'Each process checked its answers before timing. Each executable ran first, second and third equally often.</p>')
 block+=table('Median microseconds per search · GCC and glibc', ['Input','glibc','Previous Nelibc','Current Nelibc','Previous ÷ current','Observed range'], repeat_rows)
 block+=(f'<p><a href="{repeat_url}/strstr-repeat-64k.csv">Raw 64 KiB samples</a> · '
         f'<a href="{repeat_url}/strstr-repeat-all.csv">All tested sizes</a> · '
         f'<a href="{repeat_url}/reproduce.md">Repeat the measurement</a> · '
         f'<a href="{repeat_url}/strstr-repeat-manifest.json">Run manifest</a></p>')
selected=[('memcpy',4096),('memmove-overlap',128),('memset',4096),('memcmp-equal',128),('memchr-absent',128),('strlen',128),('strcmp-equal',128),('strstr-tail',128),('strtol-decimal',0),('strtod-decimal',0),('sin',0),('sqrt',0),('malloc-free',64),('snprintf-mixed',0),('qsort-128-integers',0),('parse-record',0)]
performance=[]
for case,size in selected:
 performance.append([esc(case)+(f' · {size:,} B' if size else ''),*[ratio(find(p,case,size)) for p in labels]])
if any('previous_ns' in r for r in rows):
 focus_profile=followup.get('focus_profile','glibc')
 assert focus_profile in labels
 block+=f'<h3 id="gap-reduction">Optimization follow-up: the previous revision and the measured revision</h3><p>The previous production archives were saved before changing the implementations. Each profile now rotates three builds of the same consumer: libc alone, the previous Nelibc candidate, and the new candidate. This table uses {labels[focus_profile]} only. The three builds run in rotating order on the same CPU.</p>'
 improvements=[]
 for case,size in followup.get('cases',[('memcpy',128),('memcpy',1024),('memset',1024),('memcmp-equal',8),('memchr-absent',1024),('strlen',1024),('strcmp-equal',32)]):
  r=find(focus_profile,case,size)
  improvements.append([esc(case)+(f' · {size} B' if size else ''),f'{r["previous_ns"]:.2f}',f'{r["nelibc_ns"]:.2f}',f'{r["baseline_ns"]:.2f}',f'{r["speedup_vs_previous"]:.2f}×'])
 block+=table(f'{labels[focus_profile]}, rotating process triplets; nanoseconds per operation',['Case','Previous Nelibc','New Nelibc',labels[focus_profile]+' alone','Gain vs previous'],improvements)
 default_changes=('The short-memchr follow-up measures the fixed tiny miss alongside controls that vary length, alignment and hit position; '
                  'the run manifest identifies the exact source and archives measured.' if followup.get('headline_case')=='memchr-absent-8' else
                  'Changes: bounded head/tail copies and fills, runtime AVX2 paths for mid-size buffers and long strings, word-sized tiny comparisons, and fewer page checks on short strings. Read-only queries carry C purity metadata; operations that write memory or errno retain their effects.')
 block+='<p>'+esc(followup.get('changes',default_changes))+' The timed wrappers keep calls observable, so these gains measure the implementations. Slower cases and all raw samples remain below.</p>'
 for case,size in followup.get('tradeoffs', [('memset',8),('memchr-absent',8)]):
  r=find(focus_profile,case,size)
  block+=f'<p class="small muted">Tradeoff: {esc(case)}({size}) measured {r["previous_ns"]:.2f} → {r["nelibc_ns"]:.2f} ns; {labels[focus_profile]} alone {r["baseline_ns"]:.2f} ns.</p>'
 if (data/'strcmp-distribution.json').exists():
  r=next(r for r in load('strcmp-distribution.json') if r['bytes']==65536 and r['left_offset']==r['right_offset']==0 and r['case']=='equal')
  ns=r['median_ns']
  block+=f'<p class="small muted">The separate alignment consumer measured equal 64 KiB strcmp at offsets (0,0): previous {ns["previous"]:.2f}, new {ns["candidate"]:.2f}, glibc {ns["baseline"]:.2f} ns. Long-string results differ between consumers; the headline gains do not mean every case improved.</p>'
 evidence_links=[('validation.json','Independent numerical and guard-page checks'),('optimization-notes.md','Optimization notes and verification'),('strcmp-distribution.json','String alignment/mismatch results'),('memory-distribution.json','Memory alignment results'),('scan-distribution.json','Length/search alignment and match positions'),('previous-source.tar.gz','Previous candidate source'),('strstr-distribution.csv','Substring input distributions'),('strstr-phase-controls.csv','Changing-byte-frequency controls'),('before-summary.csv','Pre-change run on the build host'),('before-raw.csv','Pre-change raw pairs'),('before-manifest.json','Pre-change build manifest'),('reproduce.md','Reproduce this comparison'),('preliminary-conformance.json','Earlier candidate under I/O load')]
 if (data/'memchr-controls.csv').is_file(): evidence_links.append(('memchr-controls.csv','Memchr length, alignment and hit-position controls'))
 if (data/'memchr-controls-raw.csv.gz').is_file(): evidence_links.append(('memchr-controls-raw.csv.gz','Raw memchr control samples'))
 if (data/'memchr-controls-manifest.json').is_file(): evidence_links.append(('memchr-controls-manifest.json','Memchr control run manifests'))
 if (data/'strtod-controls.csv').is_file():
  evidence_links.extend([('strtod-controls.csv','Decimal controls by input and byte offset'),
                         ('strtod-controls-raw.csv.gz','Raw decimal control samples'),
                         ('strtod-controls-manifest.json','Decimal control run manifest'),
                         ('strtod-controls.c','Decimal control inputs and checks'),
                         ('strtod-controls-run.sh','Decimal control driver')])
 if (data/'musl-placement.csv').is_file():
  evidence_links.extend([('musl-placement.csv','Musl page-placement controls'),
                         ('musl-placement-raw.csv','Raw placement samples'),
                         ('musl-placement-manifest.json','Observed page offsets and archive hashes'),
                         ('musl-placement.py','Musl placement driver')])
 block+='<p>'+' · '.join(f'<a href="{url}/{file}">{label}</a>' for file,label in evidence_links if (data/file).exists())+'</p>'
 if source_commit:
  block+=f'<p>Measured revisions: <code>{esc(meta["previous_commit"][:12])}</code> before the change and <code>{esc(source_commit[:12])}</code> after it. The manifest identifies each linked archive by SHA-256.</p>'
 else:
  block+='<p><a href="/nelua/assets/comparison-20261117/manifest.json">Original comparison manifest</a>. '+('The dated comparison snapshots remain the exact sources measured; the integrated tree also includes the build, test and benchmark fixes recorded in the full gate above.' if gate else 'The new source is still an unmerged candidate; the repository’s full integration gate remains separate from these focused checks and the independent corpus.')+'</p>'
 if followup.get('headline_case')=='memchr-absent-8':
  assert source_commit and (data/'memchr-controls.csv').is_file()
  controls_url=f'{url}/memchr-controls.csv'
  raw_controls=f' · <a href="{url}/memchr-controls-raw.csv.gz">Paired raw control samples</a>' if (data/'memchr-controls-raw.csv.gz').is_file() else ''
  block+=(f'<p>Source revisions: previous <code>{esc(meta["previous_commit"])}</code>, measured <code>{esc(source_commit)}</code>. '
          f'<a href="{url}/manifest.json">Run manifest and archive identities</a> · '
          f'<a href="{url}/raw.csv">Matched benchmark samples</a> · '
          f'<a href="{controls_url}">Memchr length, alignment and hit-position controls</a>{raw_controls} · '
          f'<a href="{url}/reproduce.md">Reproduce this comparison</a> · '
          '<a href="/nelua/assets/comparison-20261121-gap-fixes/reproduce.md">Reproduce the previous immutable comparison</a>.</p>')
block+='<details><summary>Compare common calls across all three runtimes</summary>'
block+=table(f'Representative cases · median of {meta["pairs"]} paired ratios', ['Case','glibc → +Nelibc','musl/Zig → +Nelibc','Cosmopolitan → +Nelibc'],performance)
block+=f'''</details><details><summary>How the timings were collected</summary>
<p>All {len(checks)} benchmark programs passed {", ".join(f"{n:,}" for n in check_counts)} checks apiece before timing. Calls marked <em>delegated</em> still run in the underlying library.</p>
<p>On CPU {meta['cpu']}, the driver ran {meta['pairs']} rounds of {'rotating triplets with a previous revision' if 'previous_archive_sha256' in meta else 'alternating pairs'} and rotated profile order. Each loop calibrated to at least 5 ms. The machine was shared. The range covers observed ratios.</p>
<p>The harness uses <code>-O2 -fno-builtin</code> and volatile pointers to direct-call wrappers. This keeps calls in the loop and avoids taking the address of Cosmopolitan’s <code>strstr</code> IFUNC. The timings include the loop, wrapper and checksum costs. Buffers are hot and aligned. The sort includes input setup, and the allocation case writes the first and last byte.</p></details>
'''
# Rank implemented losses on the broadly used operations before choosing new
# optimization work. Keep all results above, including gains and regressions.
priorities=[]
for case in ['memcpy','memmove-overlap','memset','memcmp-equal','memchr-absent','strlen','strcmp-equal','strstr-tail','strtod-decimal','snprintf-mixed','qsort-128-integers']:
 candidates=[r for r in rows if r['case']==case and r['ownership']=='Nelibc export' and r['ratio_max']<1]
 if candidates:
  worst=min(candidates,key=lambda r:r['speedup']);priorities.append(worst)
priorities.sort(key=lambda r:r['speedup'])
block+='<details id="priorities"><summary>Which cases were slower every time?</summary><p>These examples took longer with Nelibc in every round. Each operation appears at its lowest median speedup.</p><ol>'
for r in priorities[:3]:
 size=f' at {r["bytes"]:,} bytes' if r['bytes'] else ''
 block+=f'<li><strong>{esc(r["case"])}</strong>{size} on {labels[r["profile"]]} took {r["nelibc_ns"]:.2f} ns with Nelibc and {r["baseline_ns"]:.2f} ns without it.</li>'
block+='</ol>'
if (data/'strtod-controls.csv').is_file() and source_commit:
 decimals={r['case']:r for r in load_csv('strtod-controls.csv') if r['offset']=='0'}
 overflow,underflow=decimals['overflow_errno'],decimals['underflow_errno']
 current_ns='final_'+source_commit+'_median_ns'
 block+=(f'<p><strong>Decimal range handling.</strong> In the separate aligned controls, current Nelibc '
         f'parsed <code>1e9999</code> in {float(overflow[current_ns])/1000:.2f} µs and <code>1e-9999</code> '
         f'in {float(underflow[current_ns])/1000:.2f} µs. Native glibc took {float(overflow["glibc_median_ns"]):.2f} '
         f'and {float(underflow["glibc_median_ns"]):.2f} ns respectively. Both produced the expected binary64 '
         f'result, end pointer and <code>ERANGE</code>. <a href="{url}/strtod-controls.csv">Compare decimal inputs at all five offsets.</a></p>')
comparison=block+'</details></section>'
block='<p class="chapter-label">Evidence</p><h2>Download the data</h2>'
block+=f'<p>Run recorded {date} with {esc(meta["profiles"]["glibc"]["version"])}, Zig’s bundled musl and Cosmopolitan {esc(meta["profiles"]["cosmopolitan"]["version"])}.</p>'
block+='<ul>'+''.join(f'<li>{labels[p]} · <code>{esc(meta["compiler_versions"][p])}</code></li>' for p in labels)+'</ul>'
if source_commit:
 block+=f'<p><a href="https://github.com/Spaceghost/nelibc/tree/{source_commit}/benchmarks/comparison">Nelibc {source_commit[:8]} and comparison source</a>'
 if meta.get('nelua_commit'):
  compiler=meta['nelua_commit']
  assert re.fullmatch('[0-9a-f]{40}',compiler)
  block+=f' · <a href="https://github.com/Spaceghost/nelua/commit/{compiler}">Nelua fork {compiler[:8]}</a>'
 block+=f' · {esc(meta["cpu_model"])} · CPU {meta["cpu"]}. The manifest records the compiler commands and archive hashes.</p>'
else:
 block+=f'<p>Nelibc base <code>{esc(meta["source_base"][:12])}</code> plus the captured Cosmopolitan, optimization and comparison changes. The source archive and manifest preserve the exact inputs, compiler commands and archive hashes; these results do not claim to be from unchanged upstream main.</p>'
block+='<p>The conformance data record every planned public corpus test for both halves of each pair. Cosmopolitan executables use the APE loader. <a href="https://repo.or.cz/libc-test.git/tree/'+esc(conf['libc_test_commit'])+'">Pinned upstream test source</a>.</p>'
block+='<div class="actions">'+''.join(f'<a class="button button-ghost" href="{url}/{file}">{label}</a>' for file,label in [('summary.csv','Performance CSV'),('raw.csv','Raw paired runs'),('checks.json','Consumer correctness checks'),('conformance.json','Conformance results'),('conformance-logs.tar.gz','Test diagnostics'),('deltas.json','Conformance deltas'),('coverage.json','Export census'),('manifest.json','Run manifest'),('source.tar.gz','Exact source + harness'),('reproduce.md','Reproduction instructions')] if (data/file).is_file())+'</div>'
size_rows=[]
for profile in labels:
 size_rows.append([labels[profile],f'{meta["binary_bytes"][profile]["baseline"]:,}',f'{meta["binary_bytes"][profile]["nelibc"]:,}','Dynamic system libc' if profile=='glibc' else 'Static'])
block+='<details><summary>Built consumer file sizes</summary>'+table('Unnormalized executable file bytes, as built',['Profile','Alone bytes','+Nelibc bytes','Link mode'],size_rows)+'<p>The dynamic glibc executable excludes its shared libraries. Symbols, debug information, archive granularity and static runtimes affect these file sizes.</p></details>\n'
content = ROOT / 'src/content'
for name,fragment in [('comparison',comparison),('evidence',block),('availability',available),
                      ('stats',coverage_card(coverage,meta['date_utc']))]:
 (content/f'nelibc-{name}.html').write_text(fragment.rstrip()+'\n')
counts=''.join(f'<li>{label} · <strong>{supplied[p]:,}</strong></li>' for p,label in census_labels.items())
passes=''.join(f'<li>{labels[p]} · <strong>{conf["profiles"][p+"-baseline"]["counts"]["pass"]} → {conf["profiles"][p+"-nelibc"]["counts"]["pass"]}</strong></li>' for p in labels)
parser=''.join(f'<li>{labels[p]} · <strong>{find(p,"parse-record")["speedup"]:.2f}×</strong></li>' for p in labels)
overview=f'''<h2 class="section" id="libc-comparison">Nelibc benchmarks</h2>
<p class="lead">Each pair runs the same program with and without the Nelibc archive. Standalone builds have their own runtime and a separate set of measurements.</p>
<div class="grid grid-3">
<article class="card card-core"><h3>API coverage</h3><p>Names supplied out of {inventory:,} in the musl 1.2.5 headers.</p><ul>{counts}</ul><a href="/nelua/nelibc/#completion">Direct exports and wrappers</a></article>
<article class="card card-core"><h3>Passing tests</h3><p>Native → with Nelibc, out of {test_total} tests per build.</p><ul>{passes}</ul><a href="/nelua/nelibc/#conformance">Failures and timeouts</a></article>
<article class="card card-core"><h3>Record parser</h3><p>Median native time divided by time with Nelibc. Above 1× is faster.</p><ul>{parser}</ul><a href="/nelua/nelibc/#performance">Timings and ranges</a></article>
</div>
<p class="small muted">{date} · {machine} · {meta['pairs']} paired rounds per case</p>
<div class="actions"><a class="button" href="/nelua/nelibc/#all-results">Browse {len(rows)} results</a><a class="button button-ghost" href="/nelua/nelibc/#standalone-results">Standalone timings</a></div>
'''
if followup.get('headline_case')=='memchr-absent-8':
 measured=find('cosmopolitan','memchr-absent',8)
 overview=overview.replace('<div class="actions">',
   f'<p>On an eight-byte search with no match, Cosmopolitan with Nelibc took {measured["nelibc_ns"]:.2f} ns, '
   f'compared with {measured["previous_ns"]:.2f} ns for previous Nelibc and {measured["baseline_ns"]:.2f} ns '
   'for the native runtime. <a href="/nelua/nelibc/#performance">See the timing and correctness controls</a>.</p><div class="actions">',1)
elif any('previous_ns' in r for r in rows):
 gains='; '.join(case+(('('+str(size)+')') if size else '')+' '+f'{find("glibc",case,size)["speedup_vs_previous"]:.2f}×' for case,size in followup.get('overview_cases',[('memcpy',1024),('memset',1024),('strlen',1024)]))
 overview=overview.replace('<div class="actions">','<p><strong>Optimization follow-up:</strong> '+gains+' compared with the previous Nelibc build in the paired GCC/glibc run. The complete results and input distributions are on the <a href="/nelua/nelibc/#gap-reduction">detailed page</a>.</p><div class="actions">',1)
if followup.get('overview_scope'):
 overview=overview.replace('The complete results and input distributions', esc(followup['overview_scope'])+' The complete results and input distributions')
if gate or current_gate:overview=overview.replace('<div class="actions">',gate_note+'<div class="actions">',1)
(content / 'nelibc-overview.html').write_text(overview.rstrip() + '\n')
print('Refreshed Nelibc comparison fragments from', data)
