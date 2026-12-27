#!/usr/bin/env python3
"""Add a symbol-only fallback/runtime census to a recorded Nelibc comparison.

Run on the same build host, after run.py, before rendering the site. This reads
archives; it does not compile or execute code. Zig's musl target also links
libzigc and compiler_rt: excluding those would falsely count math as missing.
"""
import argparse,csv,hashlib,json,re,subprocess
from pathlib import Path
p=argparse.ArgumentParser(description=__doc__)
p.add_argument('--root',required=True,type=Path);p.add_argument('--results',required=True,type=Path)
p.add_argument('--zig-cache',required=True,type=Path);p.add_argument('--cosmo-library',required=True,type=Path)
p.add_argument('--standalone',action='store_true',help='Verify GCC, Zig and TinyCC standalone archives against the same inventory')
a=p.parse_args();meta=json.loads((a.results/'manifest.json').read_text());cov=json.loads((a.results/'coverage.json').read_text())
with (a.root/'docs/musl-1.2.5-api-coverage.csv').open(newline='') as stream:
 rows=list(csv.DictReader(stream))
inv={r['api'] for r in rows}
assert len(inv)==len(rows), 'Duplicate inventory names'
meta['runtime_census_libraries']={}
def defined(path):
 r=subprocess.run(['nm','-g','--defined-only',str(path)],capture_output=True,text=True,check=True)
 return {line.split()[-1].split('@')[0] for line in r.stdout.splitlines() if len(line.split())>=3}
def expected(profile,field='nelibc_exports'):
 return {r['api'] for r in rows if profile in r[field].split(';')}
def names(path):
 path=Path(path).resolve()
 with path.open('rb') as f:magic=f.read(8)
 if magic!=b'!<arch>\n':
  paths=re.findall(r'(/[^\s()]+\.a)',path.read_text());assert paths,f'Unknown linker-script format: {path}'
  return set().union(*(names(x) for x in paths))
 meta['runtime_census_libraries'][str(path)]={'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'command':['nm','-g','--defined-only',str(path)]}
 return defined(path)&inv
libs={'glibc':[subprocess.check_output(['gcc','-print-file-name='+x],text=True).strip() for x in ['libc.a','libm.a']], 'cosmopolitan':[a.cosmo_library]}
musl=[]
for lib in ['libc.a','libzigc.a','libcompiler_rt.a']:
 paths=list(a.zig_cache.glob('o/*/'+lib));assert paths,f'Missing {lib}'
 variants=[names(x) for x in paths]
 assert all(x==variants[0] for x in variants),f'{lib} variants have different tracked exports; select the actual link inputs'
 musl+=paths
libs['musl']=musl
for profile,paths in libs.items():
 base=set().union(*(names(x) for x in paths));nel=set(cov[profile]['exports'])
 config=meta['profiles'][profile]
 archive=a.root/config['archive']
 assert hashlib.sha256(archive.read_bytes()).hexdigest()==meta['archive_sha256'][profile]
 symbols=defined(archive)
 assert symbols&inv==nel
 # A __wrap_ definition only intercepts calls when the consumer links with --wrap.
 wrapped={arg.split('=',1)[1] for arg in config['link'] if arg.startswith('-Wl,--wrap=')}&inv
 assert not nel&wrapped and all('__wrap_'+n in symbols for n in wrapped)
 if 'nelibc_wrappers' in rows[0]:
  column={'glibc':'gcc_glibc','musl':'zig_musl','cosmopolitan':'cosmo'}[profile]
  assert nel==expected(column) and wrapped==expected(column,'nelibc_wrappers'),profile
 cov[profile].update({'wrappers':sorted(wrapped),'runtime_archives':list(map(str,paths)),'baseline_runtime_exports':len(base),'combined_runtime_exports':len(base|nel|wrapped),'added_runtime_exports':sorted((nel|wrapped)-base),'runtime_census_scope':'Defined global names in the runtime and companion archives, direct Nelibc exports and wrappers enabled at link time. Symbol presence alone does not establish conformance.'})
 print(profile,len(base),'->',len(base|nel|wrapped),'direct:',len(nel),'wrapped:',len(wrapped))
if a.standalone:
 meta['standalone_archives']={}
 variants={}
 for cc in ['gcc','zig','tcc']:
  name=f'build/libnelibc-standalone-{cc}.a'
  archive=a.root/name
  variants[cc]=defined(archive)&inv
  assert variants[cc]==expected(cc+'_standalone'),cc
  meta['standalone_archives'][cc]={'archive':name,'sha256':hashlib.sha256(archive.read_bytes()).hexdigest()}
 exported=variants['gcc']
 assert all(group==exported for group in variants.values()),'Standalone inventories differ across compilers'
 cov['standalone']={'inventory_total':len(inv),'nelibc_exports':len(exported),'exports':sorted(exported),'wrappers':[],
                    'runtime_archives':[],'baseline_runtime_exports':0,'combined_runtime_exports':len(exported),
                    'added_runtime_exports':sorted(exported),'runtime_census_scope':'Matching inventory names in the GCC, Zig and TinyCC standalone archives. No fallback runtime.'}
 print('standalone (GCC, Zig, TinyCC)',len(exported))
meta['runtime_census_script_sha256']=hashlib.sha256(Path(__file__).read_bytes()).hexdigest()
(a.results/'coverage.json').write_text(json.dumps(cov,indent=2)+'\n');(a.results/'manifest.json').write_text(json.dumps(meta,indent=2)+'\n')
