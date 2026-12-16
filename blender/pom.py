"""Ribbed stadium beanie with an asymmetric bundle of wool."""
from math import pi, sin, cos, sqrt, copysign
from mathutils import Vector

def headwear(a,c):
    # The turn-up follows the helmet's superelliptic silhouette. Tuck both
    # edges inside the knitted shell so the visor never sees a floating rim.
    def curve(q):
        return copysign(abs(q)**.79,q)
    rows=[(1.816,.173,.174,.62),(1.822,.183,.183,.91),
          (1.835,.185,.182,1.),(1.864,.178,.173,1.),
          (1.874,.169,.16,.98),(1.872,.149,.145,.73)]
    cuff=[]
    for i,(z,rx,ry,shade) in enumerate(rows):
        ring=[]
        for j in range(84):
            t=2*pi*j/84+.018*i
            # Tilted ribs with a soft shadow where the purl loop turns.
            rib=[.0027,.0023,-.0017][j%3]
            dye=shade*(.65 if j%3==2 else .99)
            drop=.0064*cos(t)-.003*sin(t)
            ring.append(a.V(((rx+rib)*curve(cos(t)),(ry+rib)*curve(sin(t)),z+drop),a.tint(a.white,dye)))
        if cuff:
            for j in range(84):
                a.faces.append((cuff[j-1],cuff[j],ring[j],ring[j-1]))
        cuff=ring

    # Raised wale lines climb the six crown panels. Each line coincides
    # with a helmet meridian. Its bottom edge disappears into the cuff.
    for meridian in (0,3,7,10,13,17):
        t=pi*meridian/10
        w,d=curve(cos(t)),curve(sin(t))
        path=[(rx*w,ry*d,z) for z,rx,ry in [
            (1.851,.163,.155),(1.875,.153,.146),(1.902,.139,.135),
            (1.927,.099,.105),(1.949,.062,.075),(1.955,.030,.037)]]
        a.tube(a.tint(c,.62),path,[.002,.003,.0032,.0031,.0024,.0012],4)

    # Alternating curved tufts over a darker felted core. No transparency
    # or extra draw call, even where the white fringe catches the rim light.
    center=Vector((-.008,-.012,1.993))
    a.ball("ded8e2",center,(.059,.061,.061),n=10,m=5)
    for i in range(52):
        z=1.-2.*(i+.5)/52
        t=i*2.399963
        radial=sqrt(1.-z*z)
        outward=Vector((radial*cos(t),radial*sin(t),z))
        tangent=Vector((-sin(t),cos(t),0.))
        side=outward.cross(tangent)
        twist=.008*sin(3.7*i)+.002
        tip=center+outward*(.067+.003*sin(4.2*i))+tangent*twist
        root=[]
        pad=[]
        for j in range(4):
            angle=pi*.5*j+.27*i
            spoke=tangent*cos(angle)+side*sin(angle)
            root.append(a.V(center+outward*.049+spoke*.024,a.tint(a.white,.55+.09*z)))
            pad.append(a.V(tip-outward*.004+spoke*.013,a.tint(a.white,.83+.07*z)))
        crown=a.V(tip,a.tint(a.white,.96+.04*cos(t)))
        for j in range(4):
            a.faces.append((root[j-1],root[j],pad[j],pad[j-1]))
            a.faces.append((pad[j-1],pad[j],crown))

def detail(a,part,c):
    # Two-tone knitted gaiters and wrist warmers. Follow the shin rather
    # than the rotating shoe so the turned edge stays on the trouser hem.
    if part not in ("ShinL","ShinR","ForeL","ForeR"):
        return
    wrist=part.startswith("Fore")
    x=a.origin3.x
    # Each row specifies height, half extents, depth offset and chevron.
    if wrist:
        rows=[(.823,.054,.06,.031,0.),(.832,.066,.071,.03,0.),
              (.851,.069,.073,.03,.008),(.874,.067,.073,.03,0.),
              (.881,.061,.067,.03,0.)]
    else:
        rows=[(.175,.094,.107,.002,0.),(.187,.107,.118,0.,0.),
              (.212,.106,.113,-.004,.011),(.231,.101,.109,-.01,0.),
              (.24,.09,.097,-.013,0.)]
    shades=[a.ink,"ede6de",c,"f7f3eb",a.ink]
    last=None
    for i,(z,w,d,y,zig) in enumerate(rows):
        ring=[]
        for j in range(16):
            t=j*pi/8
            up=1. if j%2 else -1.
            shade=shades[i]
            # Small dark recesses on the downstrokes of the color stripe.
            if zig and up<0:shade=a.tint(c,.65)
            ring.append(a.V((x+w*cos(t),y+d*sin(t),z+zig*up),shade))
        if last:
            for j in range(16):
                a.faces.append((last[j-1],last[j],ring[j],ring[j-1]))
        last=ring
