"""Summarize 0.14.2 walking and stress results without excluding failed attempts."""
from pathlib import Path
import csv
import re
base=Path(__file__).resolve().parents[2]/'previews/world/logs/sprint'
out=[]
for log in sorted((base/'grounded').glob('*.log')):
    s=log.read_text()
    run,hero=log.stem.rsplit('-',1)
    mode,_,seed=run.rpartition('-')
    if not mode:mode='sprint'
    data=re.search(r'FINISH buildings=(\d+) reached=(\d+) steps=(\d+) failures=(\d+)',s)
    coverage=re.search(r'COVERAGE doors=(\d+)/(\d+) upstairs=(\d+) downstairs=(\d+) total=(\d+) cars=(\d+) bidirectional=(\d+)',s)
    if not data or not coverage:raise SystemExit('Awaiting '+log.name)
    sites,points,steps,errors=map(int,data.groups())
    hit,doors,up,down,stairs,cars,both=map(int,coverage.groups())
    stuck=', '.join(re.findall(r'^STUCK (\w+) ',s,re.M))
    assert errors or (not stuck and hit==doors==both and up==down==stairs)
    out.append([mode,seed,['Dylan J','Iggy','Braeden','Dylan M'][int(hero)],sites-2,points,steps,both,doors,up,down,stairs,errors,stuck,'grounded/'+log.name])
assert len(out)==14
with (base/'patch.csv').open('w', newline='') as f:
    writer=csv.writer(f)
    writer.writerow('mode seed fighter buildings checkpoints steps two_way doors up down stairs failures stalled_at log'.split())
    writer.writerows(out)
for mode in ('walk','sprint','brake'):
    rows=[r for r in out if r[0]==mode]
    print(mode,len(rows),'runs',sum(r[11]==0 for r in rows),'passed',list(map(sum,list(zip(*rows))[3:12])))
