"""Rebuild the release ledgers from successful two-way controller routes."""
from pathlib import Path
from collections import Counter
import csv, json, re
base = Path(__file__).resolve().parents[2] / 'previews/world'
logs = base / 'logs'
data = (base/'index-data.js').read_text()
guide = json.loads(data.split('=',1)[1].rstrip(';\n'))['stops']
atlas = json.loads((base/'blocks.json').read_text())
sites, doors, layouts, vehicles = [], [], [], []
for seed, file in [(345123,logs/'sh-release.log')] + [(int(p.stem.split('-')[-1]),p) for p in sorted(logs.glob('w13-release-*.log'))]:
    log = file.read_text()
    def numbers(pattern):
        return list(map(int,re.search('^'+pattern+'$', log, re.M).groups()))
    world, count, size, bodies = numbers(r'MAP (\d+) buildings=(\d+) doors=(\d+) bodies=(\d+)')
    hit, planned, up, down, flights, cars, two = numbers(r'COVERAGE doors=(\d+)/(\d+) upstairs=(\d+) downstairs=(\d+) total=(\d+) cars=(\d+) bidirectional=(\d+)')
    done, checks, steps, failed = numbers(r'FINISH buildings=(\d+) reached=(\d+) steps=(\d+) failures=(\d+)')
    assert up==down==flights and done==count and failed==0 and hit==size==planned==two
    layouts.append([seed,world,count-2,count,checks,two,up,down,steps,cars,failed,file.name])
    records=re.findall(r'^DOOR (\w+) (\d+) local=\(([^)]+)\) width=([\d.]+) exterior=(\w+) passed=(\d+)$',log,re.M)
    assert len(records)==len(set((r[0],r[1]) for r in records))==two
    ext=Counter()
    for key,n,xyz,w,outer,bits in records:
        assert int(bits)==3
        ext[key]+=int(outer=='true')
        doors.append([seed,world,key,n,*xyz.split(', '),w,outer,'pass','pass'])
    registered=re.findall(r'^SITE (\w+) \(([^)]+)\) rooms=(\d+)/(\d+) doors=(\d+) stairs=(\d+) props=(\d+) parts=(\d+) complete=true missed=\[\]$',log,re.M)
    assert len(registered)==count and sum(int(r[2]) for r in registered)==checks
    parking=(logs/'parking'/f'{seed}.log').read_text()
    fleet=re.findall(r'^CAR (\d+) (\w+) origin=\(([^)]+)\) roof=\(([^)]+)\) two_way=true$',parking,re.M)
    assert len(fleet)==cars and 'miss=0' in parking
    for index,kind,origin,top in fleet:
        vehicles.append([seed,world,index,kind,*origin.split(', '),*top.split(', '),'pass'])
    if seed!=345123: continue
    for key,xyz,reached,expected,num,runs,props,parts in registered:
        site=guide[key]
        assert reached==expected and int(num)==site['doors'] and int(runs)==site['stairs']
        yard=atlas[key]['views'][0] if key.startswith('home') else ''
        sites.append([world,key,site['code'],site['name'],yard,site['x'],site['z'],*xyz.split(', '),reached,ext[key],int(num)-ext[key],num,runs,runs,len(site['views'])+1,'index.html#'+key])
    assert len(sites)==len(guide)
    print('Sample exterior tags',sum(ext.values()),'of',two)
roster=[]
for file in sorted((logs/'roster').glob('*.log')):
    label,hero=file.stem.split('-')
    log=file.read_text()
    seed,world,blds,count,checks,two,up,down,*_=next(l for l in layouts if l[0]==int(label))
    assert f'CHARACTER {hero} ' in log and f'MAP {world} ' in log and f'bidirectional={two}' in log
    assert f'upstairs={up} downstairs={down}' in log
    distance=re.search(fr'FINISH buildings={count} reached={checks} steps=(\d+) failures=0',log)
    roster.append([seed,world,int(hero),['Dylan J','Iggy','Braeden','Dylan M'][int(hero)],blds,checks,two,up,down,int(distance[1]),'pass',file.name])
assert len(roster)==9
trace=json.loads((base/'circuit.json').read_text())
loop=[]
for n,leg in enumerate(trace,1):
    key,dest=leg['from'],leg['to']
    loop.append([n,key,guide[key]['code'],guide[key]['name'],*leg['path'][0],dest,guide[dest]['code'],guide[dest]['name'],leg['meters'],'index.html#'+key+'/Arrival/walk'])
assert len(loop)==54
for name,fields,rows in [
    ('sites','layout site code title yard pin_x pin_z origin_x origin_y origin_z checkpoints exterior_doors other_doors bidirectional_doors ascents descents photos gallery',sites),
    ('fleet','seed layout index profile origin_x origin_y origin_z roof_x roof_y roof_z both_ways',vehicles),
    ('roster','seed layout hero fighter buildings checkpoints bidirectional_doors ascents descents steps result log',roster),
    ('circuit','order site code title x z next_site next_code next_title meters gallery',loop),
    ('doors','seed layout site door local_x local_y local_z width_m exterior positive_crossing negative_crossing',doors),
    ('layouts','seed layout buildings sites checkpoints bidirectional_doors ascents descents controller_steps vehicles failures log',layouts)]:
    assert all(len(r)==len(fields.split()) for r in rows)
    with (base/(name+'.csv')).open('w',newline='') as f:
        writer=csv.writer(f)
        writer.writerow(fields.split())
        writer.writerows(rows)
    print(name,len(rows))
print('Totals',list(map(sum,list(zip(*layouts))[2:-1])))
