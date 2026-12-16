"""Rasterize the flat clothing patterns in garment space before fitting the mesh."""
import numpy as np
import math, importlib, sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from textiles import png, OUT, im as fly
SIZE=2
W,H=512*SIZE,1024*SIZE
# UV islands span -28 to +28 cm laterally, 82 to 156 cm in height.
PALETTES=[("362e42","272732","182441"),("1947d1","47658b","244f9f"),
          ("2e2a3b","353437","232337"),("24253e","243b33","22222b")]
def rgb(value):
    return np.array(list(bytes.fromhex(value)),dtype=np.float32)/255.
class Cloth:
    def __init__(self,dye):
        self.pixels=np.empty((H,W,3),np.float32)
        self.pixels[:]=rgb(dye)
    def area(self,points,r=0):
        xs,zs=zip(*points)
        def u(x):return int((.5+x/.56)*W)
        def v(z):return int((1.56-z)/.74*H)
        i=np.arange(max(0,u(min(xs)-r)-1),min(W,u(max(xs)+r)+2))
        j=np.arange(max(0,v(max(zs)+r)-1),min(H,v(min(zs)-r)+2))
        if not len(i) or not len(j):return None
        x=((i+.5)/W-.5)*.56
        z=1.56-(j+.5)*.74/H
        return self.pixels[j[0]:j[-1]+1,i[0]:i[-1]+1],x[None,:],z[:,None]
    def paint(self,p,mask,c,opacity):
        p[mask]+=(rgb(c)-p[mask])*opacity
    def poly(self,points,c,opacity=1):
        pts=list(points)
        window=self.area(pts)
        if window is None:return
        p,x,z=window
        inside=np.zeros(p.shape[:2],bool)
        for (a,b),(d,e) in zip(pts,pts[1:]+pts[:1]):
            if b!=e:inside^=((z>b)!=(z>e)) & (x<a+(d-a)*(z-b)/(e-b))
        self.paint(p,inside,c,opacity)
    def ellipse(self,a,b,rx,rz,c,opacity=1):
        window=self.area([(a,b)],max(rx,rz))
        if window is None:return
        p,x,z=window
        self.paint(p,((x-a)/rx)**2+((z-b)/rz)**2<1,c,opacity)
    def line(self,points,width,c,opacity=1):
        pts=list(points)
        r=width*.5
        for (a,b),(d,e) in zip(pts,pts[1:]):
            window=self.area([(a,b),(d,e)],r)
            if window is None:continue
            p,x,z=window
            u,v=d-a,e-b
            t=np.clip(((x-a)*u+(z-b)*v)/max(1e-9,u*u+v*v),0,1)
            self.paint(p,(x-a-u*t)**2+(z-b-v*t)**2<=r*r,c,opacity)
    def stitch(self,points,width,c,opacity=1):
        pts=list(points)
        for a,b in zip(pts,pts[1:]):
            n=max(1,round(math.dist(a,b)/max(.0044,width*3.2)))
            def pt(t):return tuple(x+(y-x)*t/n for x,y in zip(a,b))
            for i in range(n):self.line([pt(i+.12),pt(i+.61)],width,c,opacity)
    def fly(self,a,b,w,opacity=1):
        window=self.area([(a,b)],w*.5)
        if window is None:return
        p,x,z=window
        def idx(v):return np.clip(((v/w+.5)*len(fly)).astype(int),0,len(fly)-1)
        ink=fly[idx(b-z),idx(x-a)]
        p+=(ink[:,:,:3]-p)*ink[:,:,3:]*opacity
    def weave(self,slot,route,back):
        p=self.pixels.reshape(H//SIZE,SIZE,W//SIZE,SIZE,3).mean((1,3))
        z,x=np.indices(p.shape[:2])
        rng=np.random.default_rng(9604+slot)
        # Warp and weft, long dyed bands, fine faded edges and garment-specific nap.
        band=np.interp(z,np.arange(0,1050,30),rng.normal(0,.016,35))
        tuft=np.cos((x*1.79 if slot==3 else z*1.95+2.33*np.cos(x*1.2)))
        edge=np.cos((x-256)*.0108)*.052
        grain=.050*tuft+band+edge+rng.normal(0,.046,p.shape[:2])
        p*=1.+grain[:,:,None]
        p[:6]=1.
        p[-6:]=1.
        return p
for slot,name in enumerate(('j','i','b','m')):
    art=importlib.import_module('print_'+name)
    for route,dye in zip("ABC",PALETTES[slot]):
        pieces=[]
        for back in [False,True]:
            c=Cloth(dye)
            art.draw(c,route,back)
            pieces.append(c.weave(slot,route,back))
        png(route+str(slot),np.concatenate(pieces,axis=1))
