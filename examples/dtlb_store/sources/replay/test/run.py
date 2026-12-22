"""Run the component benches. Some negative tests deliberately report failures."""
from pathlib import Path
import os, sys, subprocess, shutil, tempfile, csv, resource
from concurrent.futures import ThreadPoolExecutor

resource.setrlimit(resource.RLIMIT_CORE,(0,0))
test = Path(__file__).resolve().parent
root = test.parent
out = Path(sys.argv[1]).resolve()
verilator = os.environ.get('VERILATOR','verilator')
jobs = []
def add(label, module, top, tb, *, both=False, extra=(), flags=(), cases=None):
    for version in (['original','candidate'] if both else ['original']):
        jobs.append((label,module,top,tb,version,extra,flags,cases))

add('store','dtlb_store','store_case','archive/review/store_case.sv',cases={str(n):['+kill='+str(n)] for n in [99,6,7]})
add('perf','dtlb_store','top_replay','test/perf.sv',extra=['archive/reports/dtlb_store/checks/top_repro.sv'],flags=['--no-assert','--trace','--trace-depth','2'])

def run(job):
    label,module,top,tb,version,extra,flags,cases=job
    dest=out/label/version
    dest.mkdir(parents=True,exist_ok=True)
    files=[]
    for f in (root/'src/lists'/(module+'.f')).read_text().split():
        alt=root/'src/candidate'/f
        files.append(alt if version=='candidate' and alt.exists() else root/'src/base'/f)
    files += [root/p for p in extra]+[root/tb]
    args=['--binary','--timing']
    if label not in ['llptw','bitmapcache']:
        args.append('-DSYNTHESIS')
    if '--no-assert' not in flags:
        args.append('--assert')
    args += ['-j','4','-Wno-fatal','--top-module',top,*flags]
    with tempfile.TemporaryDirectory() as tmp:
        d=Path(tmp)
        (d/'replay').mkdir()
        (dest/'inputs.txt').write_text(' '.join(args)+'\n'+'\n'.join(str(f.relative_to(root)) for f in files)+'\n')
        if label=='repeater':
            # A four-state tool is required for the short-reset X assertion.
            with (dest/'build.log').open('w') as log:
                subprocess.run(['iverilog','-g2012','-s','test','-o','original.vvp',*files],cwd=d,stdout=log,stderr=subprocess.STDOUT,check=True)
            with (dest/'trace.log').open('w') as log:
                subprocess.run(['vvp','original.vvp'],cwd=d,stdout=log,stderr=subprocess.STDOUT,check=True)
            shutil.copyfile(d/'original.vcd',dest/'original.vcd')
            (dest/'inputs.txt').write_text('iverilog -g2012 -s test\n'+'\n'.join(str(f.relative_to(root)) for f in files)+'\n')
            (dest/'exit.csv').write_text('case,args,exit\ntrace,,0\n')
            return True
        with (dest/'build.log').open('w') as log:
            proc=subprocess.run([verilator,*args,'-I'+str(test),*files],cwd=d,stdout=log,stderr=subprocess.STDOUT)
        if proc.returncode:
            print('BUILD ERROR',label,version,flush=True)
            return False
        if not cases:
            cases={'trace':[]}
        status=[]
        for name,params in cases.items():
            with (dest/(name+'.log')).open('w') as log:
                proc=subprocess.run([d/'obj_dir'/('V'+top),*params],cwd=d,stdout=log,stderr=subprocess.STDOUT,timeout=75)
            status.append([name,' '.join(params),proc.returncode])
        with (dest/'exit.csv').open('w') as f:
            w=csv.writer(f)
            w.writerow(['case','args','exit'])
            w.writerows(status)
        for f in d.rglob('*.vcd'):
            shutil.copyfile(f,dest/f.name)
        print(label,version,'total',len(status),'nonzero',[(s[0],s[2]) for s in status if s[2]],flush=True)
        return True

selected = [j for j in jobs if len(sys.argv)==2 or j[0] in sys.argv[2:]]
if not selected:
    raise SystemExit('No matching bench')
with ThreadPoolExecutor(max_workers=2) as pool:
    ok=list(pool.map(run,selected))
assert all(ok)

