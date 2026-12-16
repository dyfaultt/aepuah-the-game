"""Four original formant-synthesized arcade lines. Standard Python only."""
import array, math, random, wave
from pathlib import Path
RATE=24000
TAU=math.tau
V={
'i':(310,2350,3080),'I':(435,2050,2770),'u':(347,808,2390),'w':(260,678,2260),
'a':(835,1290,2780),'e':(508,1970,2730),'E':(608,1795,2600),'A':(725,1720,2640),
'o':(538,1010,2520),'U':(706,1386,2550),'r':(447,1284,1620),'R':(367,1104,1460),
'm':(256,996,2260),'n':(293,1540,2580),'d':(256,1830,2760),'g':(280,1520,2090),
'J':(344,2090,3050),'D':(419,1635,2740),'h':(415,2200,2890),
}
# Each knot gives time in ms, tract target, fundamental, voicing strength.
# Transients are independent bandpass turbulence bursts in the same clock.
LINES={
'here':('''
0 h 151 0
42 h 165 .38
74 i 182 .85
115 I 185 .91
158 r 173 .76
203 R 164 .52
235 w 152 .48
254 w 158 .64
302 i 191 .88
337 i 201 .86
364 g 189 .16
390 g 180 .09
407 g 181 .13
433 o 195 .91
478 o 214 1
524 o 213 .94
624 u 149 .75
678 w 136 .28
701 w 119 0''',[(400,14,1670,.31)]),
'mj':('''
0 E 154 0
29 E 177 .87
89 E 185 .75
130 m 169 .55
169 m 171 .43
181 d 161 .05
202 J 156 .16
250 J 175 .27
286 e 194 .95
321 e 209 .9
388 i 186 .72
421 i 167 .1
452 i 162 0
488 R 165 .25
535 R 171 .72
591 e 194 .98
614 e 207 .93
670 i 198 .71
700 d 189 0
720 d 174 0
744 D 167 .31
794 D 163 .47
839 A 177 .92
885 A 172 .92
926 E 135 .72
964 d 126 0
975 d 118 0''',[(194,73,2640,.34),(720,32,5300,.31),(738,74,4100,.235),(973,69,4730,.44)]),
'tough':('''
0 d 135 0
68 d 146 .0
93 U 157 .91
153 U 182 .94
191 U 156 .72
225 U 145 .06
229 m 148 0
278 m 154 0
348 I 151 .53
366 I 154 .53
402 n 143 .71
487 n 142 .64
517 U 154 .85
558 U 168 .98
663 U 176 .9
727 U 218 .62
752 U 228 0''',[(17,43,4870,.64),(36,52,2640,.16),(183,159,5250,.32),(193,135,1770,.105),(686,194,4950,.39),(696,166,1660,.111)]),
'gwen':('''
0 g 146 0
20 g 146 .19
44 w 158 .62
66 w 165 .68
104 E 188 .95
129 E 191 .85
172 n 171 .49
203 n 161 .19
220 d 160 0
285 d 154 0
314 d 171 .13
350 e 201 .95
405 e 213 .85
438 i 198 .64
457 i 171 0
500 i 155 0
527 i 157 .7
577 i 167 .73
607 d 151 0
657 d 161 0
689 a 179 .88
742 a 205 .99
806 I 186 .87
850 m 161 .46
892 m 143 .46
930 i 159 .77
966 i 154 .69
1021 i 125 0''',[(8,28,1450,.37),(201,83,5890,.34),(301,39,4760,.32),(447,76,6120,.31),(643,53,4620,.44)]),
}

def smooth(t):
    return t*t*(3-2*t)

def resonator(hz,width):
    r=math.exp(-math.pi*width/RATE)
    b=2*r*math.cos(TAU*hz/RATE)
    return 1-b+r*r,b,-r*r

def line(name):
    rng=random.Random(7605)
    phrase,bursts=LINES[name]
    knots=[]
    for row in phrase.strip().splitlines():
        t,p,hz,gain=row.split()
        knots.append((int(t)*24,float(hz),float(gain),1. if p=='h' else 0.,*V[p]))
    size=max(knots[-1][0],max((t+d)*24 for t,d,_,_ in bursts))+1200
    air=[0.]*size
    for start,length,freq,level in bursts:
        _,b,c=resonator(freq,2250 if freq>3200 else 1030)
        older=last=0.
        for j in range(length*24):
            x=rng.uniform(-1.,1.)
            noise=x+b*last+c*older
            older,last=last,noise
            u=j/(length*24)
            env=min(1,j/72)*(1-u)**1.65 if length<60 else math.sin(math.pi*u)**.6
            air[start*24+j]+=noise*env*level
    raw=[]
    dyn=[]
    idx=0
    phase=0.
    previous=0.
    jitter=amp=1.
    state=[(0.,0.)]*5
    for i in range(size):
        if i>knots[idx+1][0] and idx+2<len(knots):
            idx+=1
        a,b=knots[idx:idx+2]
        w=smooth(min(1.,(i-a[0])/(b[0]-a[0])))
        _,pitch,level,aspirate,f1,f2,f3=[x+(y-x)*w for x,y in zip(a,b)]
        if phase>=1:
            phase%=1
            jitter=rng.uniform(.99,1.01)
            amp=rng.uniform(.94,1.06)
        phase+=pitch*jitter/RATE
        if phase<.43:
            pulse=.5-.5*math.cos(math.pi*phase/.43)
        elif phase<.59:
            pulse=math.cos(.25*TAU*(phase-.43)/.16)
        else:
            pulse=0.
        x=(pulse-previous)*amp*(1-aspirate)+rng.uniform(-1,1)*(.004*(.25+pulse)+.072*aspirate)
        previous=pulse
        for k,(freq,width) in enumerate(zip((f1,f2,f3,3600,4450),(95,119,157,229,308))):
            l,m,n=resonator(freq,width)
            s,t=state[k]
            x=x*l+s*m+t*n
            state[k]=(x,s)
        raw.append(x)
        dyn.append(level)
    acc=[0.]
    for x in raw:acc.append(acc[-1]+x*x)
    dry=[]
    for i,x in enumerate(raw):
        rms=math.sqrt((acc[min(i+227,size)]-acc[max(0,i-227)])/454)
        dry.append(x*dyn[i]/(rms+.003)+air[i])
    samples=array.array('h')
    for i,x in enumerate(dry):
        for delay,level in ((643,.097),(1041,.055)):
            if i>=delay:x+=dry[i-delay]*level
        samples.append(round(30000*math.tanh(.675*x)*min(1,i/48,(size-1-i)/280)))
    with wave.open(str(Path(__file__).resolve().parents[1] / 'game/sound' / ('quip_'+name+'.wav')),'wb') as out:
        out.setparams((1,2,RATE,0,'NONE',''))
        out.writeframes(samples.tobytes())

if __name__=='__main__':
    for name in LINES:line(name)
