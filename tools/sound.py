"""Create original, short synth stings and a seamless campus loop."""
import random, math, wave, array
from pathlib import Path
dest=Path(__file__).resolve().parents[1]/'game'/'sound'
dest.mkdir(exist_ok=True)
random.seed(41)
sr=24000
def start(seconds):
    global track
    track=[0.0]*round(seconds*sr)
def write(name):
    with wave.open(str(dest/(name+'.wav')),'wb') as f:
        f.setparams((1,2,sr,0,'NONE',''))
        f.writeframes(array.array('h',(int(30000*math.tanh(x)) for x in track)).tobytes())
def note(delay,dur,hz,a,glide=0,kind=0):
    start=round(delay*sr)
    ns=round(dur*sr)
    noise=0.
    for i in range(ns):
        x=i/sr
        u=i/ns
        phase=math.tau*(hz*x+glide*x*u*.5)
        v=math.sin(phase)
        if kind==1:v+=.25*math.sin(phase*2.003)+.13*math.sin(phase*3.002)
        if kind==2:v=random.uniform(-1,1)
        if kind==3:
            noise=.93*noise+.07*random.uniform(-1,1)
            v=noise*3
        env=min(1,x*200)*((1-u)**(2 if kind!=3 else 1))
        track[(i+start)%len(track)]+=a*v*env
for name,w in {
'step':[(0,.094,84,.45,-38,3),(.013,.08,140,.32,-42)],
'hit':[(0,.14,190,.73,-174),(0,.18,190,.86,0,3),(.015,.05,1200,.2,0,2)],
'guard':[(0,.18,507,.43,20,1),(0,.32,754,.36,-20,1)],
'jump':[(0,.24,208,.31,252,1),(0,.14,10,.31,0,3)],
'miss':[(0,.24,0,.58,0,3),(.025,.145,306,.13,-239)],
'cut':[(0,.086,0,.52,0,2),(0,.14,790,.39,50)],
'power':[(0,.55,148,.36,530,1),(.06,.52,370,.24,660),(.1,.5,80,.38,0,3)],
'fine':[(0,.19,77,.56,-12,1),(.08,.21,155,.36,-41,1),(.19,.3,110,.4,-35,1)],
'roar':[(0,.87,64,.58,-15,1),(.12,.8,71,.68,-37,1),(.1,.63,100,.62,0,3)]}.items():
    start(max(v[0]+v[1] for v in w))
    for v in w:note(*v)
    write(name)
def hz(midi):return 440*2**((midi-69)/12)
for name,notes in dict(select=[71,76],go=[60,67,72,79],win=[64,67,71,74,79,83,86],defeat=[65,64,60,52],loot=[76,81,88],event=[74,74,81,78]).items():
    d=.065 if name=='select' else .21 if name in ('defeat','win') else .105
    start(len(notes)*d+.51)
    for i,k in enumerate(notes):note(i*d,.44,hz(k),.31,0,1)
    write(name)
b=.5
start(32*b)
for i,root in enumerate([45,41,48,43,45,41,50,43]):
    chord=[0,3 if i in [0,4,6] else 4,7,10 if i in [0,4,6] else 11]
    for at,idx in [(0,0),(1.5,0),(2.5,2),(3.5,0)]:
        note(b*(i*4+at),.39,hz(root+chord[idx]-12),.31,0,1)
    for at in [.5,2.5,3.25]:
        for n in chord:note(b*(4*i+at),.38,hz(root+n+12),.064,0,1)
    for j,k in enumerate([2,3,2,1,2,0,1,0]):
        if (i+j)%3!=0:note(b*(4*i+j*.5),.32,hz(root+chord[k]+24),.1)
    for j in range(4):
        t=b*(4*i+j)
        note(t,.22,100,.43,-86)
        note(t+b*.5,.095,0,.054,0,2)
        if j%2:note(t,.15,0,.16,0,3);note(t,.088,0,.084,0,2)
write('track')
