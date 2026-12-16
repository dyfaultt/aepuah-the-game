"""Paint face albedo in a neutral projection, before expression and pose.
The face and garment maps are embedded in the GLBs at export.
"""
import numpy as np, math
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from textiles import png
N=512
j,i=np.indices((N,N))
x=(i+.5)*1.84/N-.92
a=abs(x)
y=8.025-(j+.5)*2.04/N
def bell(u,r):
    return np.exp(-(u/r)**2)
def fade(x):
    t=np.clip(x,0.,1.)
    return t*t*(3.-2.*t)
def wash(mask,r,g,b):
    paint[:]*=1.+mask[:,:,None]*np.array([r,g,b])
def dab(cx,cy,w,h,lean,strength):
    reach=int(max(w,h)*N*1.5)+1
    r=int((8.025-cy)*N/2.04)
    c=int((cx+.92)*N/1.84)
    window=np.s_[r-reach:r+reach+1,c-reach:c+reach+1]
    dx=x[window]-cx
    dy=y[window]-cy
    dot=bell(dx-lean*dy,w)*bell(dy,h)
    paint[window]*=1.-dot[:,:,None]*strength*np.array([.86,1.,1.04])
def cloud(scale):
    field=rng.normal(0.,1.,(scale+1,scale+1))
    u,v=i*scale/N,j*scale/N
    sx,sy=fade(u%1),fade(v%1)
    c,r=u.astype(int),v.astype(int)
    return (1.-sy)*((1.-sx)*field[r,c]+sx*field[r,c+1])+sy*((1.-sx)*field[r+1,c]+sx*field[r+1,c+1])
for k in range(4):
    rng=np.random.default_rng(42+k)
    paint=np.ones((N,N,3))
    # Tonal planes and sun colour on the nose, zygoma and underside of the jaw.
    wash(bell(a-.413,.213)*bell(y-7.015,.174),.047,-.054,-.036)
    wash(bell(a-.424,.136)*bell(y-7.101,.058),.084,.081,.066)
    wash(bell(a-.485,.14)*bell(y-6.752,.165),-.067,-.092,-.057)
    wash(bell(x,.129)*bell(y-6.916,.086),.033,-.071,-.079)
    wash(bell(x,.041)*bell(y-7.078,.168),.083,.093,.105)
    wash(bell(a-.143,.06)*bell(y-7.155,.155),-.081,-.116,-.087)
    wash(bell(a-.095,.043)*bell(y-6.849,.022),-.49,-.58,-.57)
    wash(bell(x,.109)*bell(y-6.779,.032),-.087,-.121,-.099)
    wash(bell(x,.027)*bell(y-6.746,.048),-.093,-.137,-.104)
    wash(bell(x,.145)*bell(y-6.434,.047),-.119,-.125,-.116)
    wash(bell(x,.166)*bell(y-6.34,.052),.094,.084,.085)
    # Follow the upper lid and tear trough. The small dark stroke sits at
    # the natural fold above the lid, separate from the lash vertices.
    u=(a-.315)/.153
    fall=bell(u**2,.81)
    upper=7.378-.071*u**2+.019*u
    lower=7.197+.067*u**2+.008*u
    wash(fall*bell(y-upper,.009),-.262,-.33,-.31)
    wash(fall*bell(y-upper+.021,.014),.094,.093,.082)
    wash(fall*bell(y-lower,.021),-.069,-.097,-.062)
    wash(bell(a-.303,.213)*bell(y-7.388,.065),-.111,-.178,-.147)
    wash(bell(a-.256,.119)*bell(y-7.165,.081),-.089,-.12,-.06)
    wash(bell(a-.213,.045)*bell(y-7.267,.037),.033,-.103,-.047)
    wash(bell(a-.462,.065)*bell(y-7.298,.078),-.087,-.158,-.123)
    wash(bell(a-.239,.032)*bell(y-6.602,.029),-.37,-.43,-.423)
    wash(bell(a-.019,.128)*bell(y-6.546,.027),.111,.059,.038)
    # Sparse, individual pigment marks, with restrained facial hair around the jaw.
    wash(cloud(13)+cloud(37)*.7,.012,.021,.021)
    wash(cloud(133)+rng.normal(0.,.78,(N,N)),.016,.019,.017)
    for t in range((39,65,56,82)[k]):
        cx=rng.uniform(.065,.563)*rng.choice([-1.,1.])
        cy=rng.normal(7.042,.059)
        w=rng.uniform(.004,.009)
        dab(cx,cy,w,w*rng.uniform(.78,1.25),rng.uniform(-.32,.32),rng.uniform(.064,.276))
    for cx,cy,w in [[(-.46,6.91,.009)],[(.328,6.794,.006)],[(.504,7.059,.007)],[(-.346,6.83,.01)]][k]:
        dab(cx,cy,w,.84*w,-.17,.48)
    area=fade((6.672+.31*a-y)/.26)*fade((y-6.16)/.14)*fade((.62-a)/.17)
    wash(area*(.20,.26,.70,.82)[k],-.116,-.08,-.048)
    for t in range((159,163,541,912)[k]):
        cx=rng.uniform(-.546,.546)
        cy=rng.uniform(6.25,6.52+.38*abs(cx))
        if abs(cx)<.23 and cy>6.455:continue
        dab(cx,cy,.0028,.006,-.87*cx,rng.uniform(.031,.19))
    strength=fade((.724-a)/.196)*fade((y-6.107)/.083)*fade((7.938-y)/.18)
    paint=1.+strength[:,:,None]*(paint-1.)
    # Leave a small amount of highlight headroom. Colour is converted to
    # sRGB only once, with neutral outside the face for the hair and eyes.
    lin=paint/1.22
    dst=1.055*np.maximum(.0001,lin)**(1/2.4)-.055
    dst[:2]=dst[-2:]=1.
    png('face'+str(k),dst)
