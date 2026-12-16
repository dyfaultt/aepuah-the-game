"""Author repeatable swatches and the two-sided screen print using Blender's numpy.
Run via Blender's bundled Python. All colour swatches are linear data, except the sRGB print.
"""
from pathlib import Path
import numpy as np, random, math, zlib, struct
from math import pi, cos, sin
OUT=Path(__file__).resolve().parents[1]/'runtime'/'fibres'
OUT.mkdir(parents=True, exist_ok=True)
def png(name,arr):
    def chunk(tag,payload):
        return struct.pack('>I',len(payload))+tag+payload+struct.pack('>I',zlib.crc32(tag+payload))
    h,w,c=arr.shape
    rows=np.clip(arr*255+.5,0,255).astype(np.uint8)
    pixels=b''.join(b'\0'+row.tobytes() for row in rows)
    data=b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',w,h,8,6 if c==4 else 2,0,0,0))
    (OUT/(name+'.png')).write_bytes(data+chunk(b'IDAT',zlib.compress(pixels,9))+chunk(b'IEND',b''))
N=512
rng=np.random.default_rng(27)
y,x=np.indices((N,N))/N
def cloud(scale):
    grid=rng.normal(0,1,(scale,scale))
    i,j=np.indices((N,N))*scale/N
    t,u=i%1,j%1
    t=t*t*(3-2*t)
    u=u*u*(3-2*u)
    def g(a,b):return grid[(i.astype(int)+a)%scale,(j.astype(int)+b)%scale]
    return (1-t)*((1-u)*g(0,0)+u*g(0,1))+t*((1-u)*g(1,0)+u*g(1,1))
# One texture fetch returns four separate material height fields. Mips
# integrate the threads as they fall below pixel size at game distance.
fleck=cloud(512)
v=cloud(12)
s=cloud(72)
u=(x+.00092*s+.00071*v)*28
r=y*36+.025*s
arm=abs(u%1-.5)*2
course=np.cos(2*pi*(r+.49*arm))
nap=.58*course+.28*np.cos(4*pi*u)+.28*np.sin(2*pi*(u+r*2))+.18*fleck
twill=.52*np.cos(2*pi*(62*x+47*y+.044*s))+.26*np.sin(2*pi*(x*124+.033*v))+.23*fleck+.16*s
pore=np.clip(cloud(204)+.44*fleck,-2,2)
skin=.42*pore+.19*s+.23*v+.14*cloud(23)-.6*np.maximum(0,pore-1.13)
rib=.69*np.cos(2*pi*u)+.28*np.sin(4*pi*u)+.21*course+.24*fleck
bump=np.stack([nap,twill,skin,rib],-1)
png('height',.5+bump*.31)
# Dyed thread, washed denim, skin pigment, fleece. Different colour
# distribution from relief, so highlights never darken every high spot.
wash=.13*cloud(5)+.11*v+.1*cloud(31)
albedo=np.stack([.76*nap+wash+.17*s, .69*twill+wash+.21*cloud(32),
                 .17*pore+.34*cloud(9)+.31*cloud(45)+.16*fleck,
                 .53*rib+.14*s+.28*cloud(256)+wash],-1)
png('pigment',.5+.31*albedo)
# Convert the original hand-authored marks into one flat, antialiased
# chest graphic. Coordinate space is 40 x 40 cm in shirt rest position.
N=1536
im=np.zeros((N,N,4),np.float32)
def mark(c,x,z,w,h,tilt=0,stroke=False):
    radius=max(w,h)+.002
    i=int((x+.2)*N/.4)
    j=int((1.45-z)*N/.4)
    b=int(radius*N/.4)+1
    rows=slice(max(0,j-b),min(N,j+b))
    cols=slice(max(0,i-b),min(N,i+b))
    xx=np.arange(N)[cols][None,:]*.4/N-.2-x
    zz=1.45-np.arange(N)[rows][:,None]*.4/N-z
    a=xx*cos(tilt)-zz*sin(tilt)
    v=xx*sin(tilt)+zz*cos(tilt)
    if stroke:mask=(abs(a)<w)&(abs(v)<h)
    else:mask=(a/w)**2+(v/h)**2<1.
    im[rows,cols][mask]=[int(c[i:i+2],16)/255 for i in (0,2,4)]+[1]
def dab(c,x,z,w,h,tilt,d,n=12):mark(c,x,z,w,h,tilt)
def stroke(c,pts,w,d=.01):
    for p,q in zip(pts,pts[1:]):
        x,z=(p[0]+q[0])/2,(p[1]+q[1])/2
        mark(c,x,z,w,math.dist(p,q)*.5+w*.4,math.atan2(q[0]-p[0],q[1]-p[1]),True)
        mark(c,*p,w,w)
        mark(c,*q,w,w)
rng=random.Random(771)
for s in (-1,1):
    for j in range(42):
        x=rng.uniform(.027,.153)
        z=rng.uniform(1.142,1.389)
        w=.001+.0055*rng.random()**2
        dab("ba352b",s*x,z,w,w*1.5,s*.6,.003,6)
    for j in range(7):
        x=.027+.014*j
        z=1.299+.027*cos(7.2*j)
        dab("ad3028",s*x,z,.005+.003*sin(j),.088+.028*sin(j*4),s*.62,.0038)
    for j in range(3):
        x=.133+j*.015
        z=1.306-.025*j
        stroke("d94931",[(s*.032,z),(s*(x-.039),z+.039-.029*j),
                   (s*x,z+.067-.059*j),(s*(x+.01),z+.082-.079*j)],.0034,.005)
    # Swept wing cases with branching, warm ivory veins.
    dab("e48a5a",s*.091,1.198,.041,.119,-s*.59,.006,24)
    dab("622f32",s*.091,1.198,.037,.115,-s*.59,.009,24)
    for j in range(4):
        stroke("e4aa72",[(s*.037,1.281),(s*(.054+.016*j),1.215+j*.009),
            (s*(.088+.015*j),1.142+.009*j),(s*.147,1.109)],.00165,.012)
    for j in range(3):
        stroke("ce8d64",[(s*(.051+.017*j),1.191-.024*j),
            (s*(.085+.017*j),1.19-.027*j),(s*(.108+.015*j),1.234-.025*j)],.0013,.012)
dab("ff6637",0,1.225,.049,.103,0,.009,24)
dab("361825",0,1.226,.042,.098,0,.012,24)
for j in range(5):
    w=.021+.004*j
    z=1.155+j*.018
    stroke("d73d28",[(-w,z),(0,z-.012),(w,z)],.0024,.015)
dab("bb3628",0,1.28,.047,.051,0,.013,20)
dab("42212b",0,1.28,.038,.042,0,.016,20)
for s in (-1,1):
    dab("ef5634",s*.023,1.332,.024,.02,-.45*s,.013)
    dab("ffd08c",s*.029,1.336,.007,.005,0.,.016)
    stroke("eb9661",[(s*.032,1.286),(s*.022,1.305),(0,1.313)],.002,.018)

im=im.reshape(512,3,512,3,4).mean(axis=(1,3))
im[:,:,:3]/=np.maximum(im[:,:,3:],.001)
png('fly',im)
