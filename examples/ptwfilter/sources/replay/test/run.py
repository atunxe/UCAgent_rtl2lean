"""Rebuild the ptwfilter RTL replay with Verilator. Use an empty destination."""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import subprocess as sp,tempfile,sys,shlex
root=Path(__file__).resolve().parents[1]
def one(job):
 m,variant=job
 here=out/m/variant;here.mkdir(parents=True)
 files=[]
 for name in (root/f'src/lists/{m}.f').read_text().split():
  f=root/'src'/('rtl' if m=='tlb' else variant)/name
  files.append(f if f.exists() else root/'src/rtl'/name)
 for n in [m+'_dut',m]:
  f=root/('test/'+n+'.sv')
  if f.exists():files.append(f)
 (here/'inputs.txt').write_text(''.join(str(f.relative_to(root))+'\n' for f in files))
 with tempfile.TemporaryDirectory() as tmp:
  cmd=['verilator','--binary','--timing','-j','3','-DSYNTHESIS','--no-assert','-Wno-fatal','-Wno-PINMISSING','--top-module','Replay','--Mdir',tmp,*[str(f.relative_to(root)) for f in files]]
  with open(here/'build.log','w') as log:
   print(shlex.join(cmd),file=log,flush=True)
   sp.run(cmd,cwd=root,stdout=log,stderr=sp.STDOUT,check=True)
  for i,key in enumerate((root/f'test/{m}.txt').read_text().splitlines()):
   s=sp.check_output([tmp+'/VReplay',f'+CASE={i}'],text=True,cwd=tmp)
   (here/(key+'.log')).write_text('\n'.join(l for l in s.splitlines() if l.startswith(('case ',key+' ')))+'\n')
  print(m,variant,'ok',flush=True)
if __name__=='__main__':
 out=Path(sys.argv[1]).resolve()
 out.mkdir(parents=True,exist_ok=True)
 (out/'version.txt').write_text(sp.check_output(['verilator','--version'],text=True))
 jobs=[(m,v) for v in ['rtl','candidate'] for m in ['ptwfilter'] if (v=='rtl' or m not in ['tlb','pmp']) and (len(sys.argv)==2 or m in sys.argv[2:])]
 with ThreadPoolExecutor(max_workers=3) as pool:list(pool.map(one,jobs))
