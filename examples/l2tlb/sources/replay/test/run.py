"""Replay the archived L2TLB port-level response-preemption vector."""
from pathlib import Path
import csv, json, os, sys, subprocess, tempfile
test = Path(__file__).resolve().parent
root = test.parent
ports = json.loads((test/'ports.json').read_text())
def length(k):
    return ((max(a+b for a,b in ports[k].values())+31)//32)*4

for version in ('original','candidate'):
    out = Path(sys.argv[1]).resolve()/'l2tlb'/version
    out.mkdir(parents=True,exist_ok=True)
    files = []
    for name in (root/'src/lists/l2tlb.f').read_text().split():
        alt=root/'src/candidate'/name
        files.append(alt if version=='candidate' and alt.exists() else root/'src/base'/name)
    (out/'inputs.txt').write_text(''.join(str(p.relative_to(root))+'\n' for p in files))
    with tempfile.TemporaryDirectory() as tmp:
        args=[os.environ.get('VERILATOR','verilator'),'--cc','--exe','--build','-j','5','-DSYNTHESIS','-Wno-fatal','--top-module','monitor',*files,test/'monitor.sv',test/'driver.cpp']
        with (out/'build.log').open('w') as log:
            subprocess.run(args,cwd=tmp,stdout=log,stderr=subprocess.STDOUT,check=True)
        with open(root/'archive/reports/l2tlb/system/run03/preempt.txt','rt') as f:
            frames=[json.loads(l) for l in f]
        data=bytearray()
        for t,d,r in frames:
            value=0
            for k,v in d.items():
                offset,width=ports['input'][k]
                assert 0<=v<1<<width
                value|=v<<offset
            data.extend(value.to_bytes(length('input'),'little'))
        result=subprocess.check_output([Path(tmp)/'obj_dir/Vmonitor'],input=data,cwd=tmp)
        size=length('output')
        assert len(result)==size*len(frames)
        with (out/'trace.csv').open('w') as f:
            w=csv.writer(f)
            w.writerow(['cycle','ready','valid','tag','flush','perf10','cache_req_ready','differences_vs_archive'])
            for t,d,r in frames:
                value=int.from_bytes(result[t*size:(t+1)*size],'little')
                z={k:(value>>o)&((1<<b)-1) for k,(o,b) in ports['output'].items()}
                diff=[k for k,v in z.items() if v!=r.get(k,0)]
                if version=='original':
                    assert not diff,(t,diff)
                row=[t,d.get('io_tlb_0_resp_ready',0),z['io_tlb_0_resp_valid'],hex(z['io_tlb_0_resp_bits_s1_entry_tag']),z['flush'],z['io_perf_10_value'],z['_cache_io_req_ready'],' '.join(diff)]
                w.writerow(row)
                if 115<=t<=119:
                    print(version,row,flush=True)
        print(version,len(frames),'frames')

