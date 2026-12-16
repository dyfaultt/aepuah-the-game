"""Swept dark crest and inlaid speed marks on the reserve sprinter's visor."""
from math import cos, sin, pi

def headwear(a,c):
    # Saddle follows the profile from the visor to the nape. Its broad foot
    # joins all eight locks, including the low ends against the helmet.
    rings=[]
    arc=[(.165,1.816,.018),(.164,1.829,.026),(.152,1.85,.033),(.141,1.875,.039),
         (.13,1.9,.041),(.106,1.92,.041),(.071,1.944,.039),(.0,1.953,.038),
         (-.071,1.944,.039),(-.106,1.92,.041),(-.13,1.9,.041),(-.141,1.875,.039),
         (-.152,1.85,.035),(-.164,1.829,.028),(-.165,1.797,.014)]
    for i,(y,z,r) in enumerate(arc):
        y0,z0,_=arc[max(i-1,0)]
        y1,z1,_=arc[min(i+1,len(arc)-1)]
        length=((y1-y0)**2+(z1-z0)**2)**.5
        row=[]
        for j in range(8):
            h=.012*sin(j*pi/4)
            row.append(a.V((r*cos(j*pi/4),y+h*(z1-z0)/length,z-h*(y1-y0)/length),
                           "44405b" if j in (0,4) else a.ink))
        rings.append(row)
    a.stitch(rings)
    # The feathered ridge follows the crown before bending towards the back.
    # Separate planes and a pale ridge on each lock retain definition at distance.
    forms=[
        (.143,1.817,.109,.028,.058),
        (.109,1.858,.117,.032,.069),
        (.065,1.895,.123,.036,.077),
        (.021,1.919,.121,.037,.085),
        (-.025,1.922,.107,.034,.088),
        (-.065,1.902,.101,.031,.092),
        (-.101,1.877,.083,.026,.086),
        (-.134,1.834,.072,.021,.080)]
    for j,(root,h,height,width,sweep) in enumerate(forms):
        rings=[]
        for t,bend,volume,shade in [(0.,0.,.65,.45),(.33,.04,1.,.68),
                                    (.61,.23,1.06,1.10),(.84,.55,.77,1.21),
                                    (.96,.83,.40,1.02),(1.,1.,.045,.74)]:
            row=[]
            drift=.010*sin(j*2.12+.25)*t**1.5
            for i in range(10):
                a0=2*pi*i/10
                x=drift+width*volume*cos(a0)
                y=root-sweep*bend+.034*volume*sin(a0)
                z=h+height*t+.028*bend*volume*sin(a0)
                colour="4c4868" if i in [1,4] else "25213d" if i in [0,5] else "181628"
                row.append(a.V((x,y,z),a.tint(colour,shade)))
            rings.append(row)
        a.stitch(rings)
    # Recessed double chevrons on cast-metal earpieces, matching both sides.
    for s in [-1,1]:
        rings=[]
        for depth,r,shade in [(.19,.053,a.ink),(.20,.052,c),(.208,.046,a.ink),(.214,.044,a.chrome),
                              (.214,.038,"aaa6bc"),(.211,.037,"343148"),(.211,.033,a.ink)]:
            rings.append([a.V((s*depth,r*cos(s*pi*i/8),1.724+r*sin(s*pi*i/8)),shade)
                          for i in range(16)])
        a.stitch(rings)
        for y,colour in [(-.013,c),(.006,a.white)]:
            a.tube(colour,[(s*.213,y-.009,1.741),(s*.214,y+.007,1.724),
                           (s*.213,y-.009,1.707)],[.003,.006,.003],5)
    # A webbing strap wraps the lower rear shell from pad to pad. Sample
    # the same superellipse as the shell to keep the ends tucked beneath it.
    for s in [-1,1]:
        points=[]
        for i in range(13):
            angle=1.35*i/12
            z=1.655+.046*sin(angle)**2
            w=.149+.025*(z-1.612)/.097
            d=.147+.023*(z-1.612)/.097
            points.append((s*(w+.002)*sin(angle)**.78,-(d+.002)*cos(angle)**.78,z))
        a.tube(a.ink,points,.011,6)
        a.tube("67617c",[(x,y,z+.008) for x,y,z in points],.002,4)
    a.cube(a.ink,(0,-.162,1.655),(.037,.008,.021))
    a.cube(a.chrome,(0,-.17,1.655),(.03,.003,.014))
    a.cube("373049",(0,-.174,1.655),(.023,.002,.008))
    a.cube(c,(0,-.177,1.655),(.012,.0015,.004))

def detail(a,part,c):
    if part not in ("FootL","FootR"):return
    x=a.origin3.x
    side=1. if x>0 else -1.
    # Twin marks matching the earpiece. Wrap the contrast rubber around
    # the heel above the existing sole, leaving the contact edge intact.
    a.loft(a.ink,[(.006,.081,.168,x,.058),(.017,.085,.174,x,.056),
                 (.021,.082,.171,x,.056)],16,.62)
    a.tube(c,[(x,-.113,.020),(x,-.116,.047),(x,-.105,.074),
              (x,-.097,.098),(x,-.087,.114)],[.014,.018,.016,.016,.009],5)
    # The bent panels ride up the quarter and across the piping.
    for y,col in [(.017,c),(.066,a.ink)]:
        for sign in (-1.,1.):
            s=side*sign
            a.tube(col,[(x+s*.07,y-.02,.10),(x+s*.084,y+.016,.062),
                        (x+s*.083,y-.013,.026)],[.006,.011,.006],5)
    a.tube(c,[(x-.05,.138,.090),(x,.143,.102),(x+.05,.138,.090)],.005,5)
