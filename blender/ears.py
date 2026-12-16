"""Recessed listening panels on the two peaked ear shells."""
from math import cos, sin, pi


def headwear(a,c):
    # Cross-section doubles back inside the padded lip. Its dark lining
    # remains visible at a distance even when the team palette changes.
    rim="ebe2ce"
    recess="30314e"
    lining="555472"
    section=[
        (1.,0.,c),(.97,.44,c),(.80,.83,c),(.60,.97,rim),
        (.48,.98,rim),(.39,.74,lining),(.21,.62,recess),
        (-.14,.53,a.ink),(-.46,.70,recess),(-.55,.83,lining),
        (-.63,.92,rim),(-.77,.87,rim),(-.91,.66,c),(-1.,.22,c),
        (-.94,-.28,c),(-.62,-.65,c),(.08,-.87,c),(.72,-.65,c)]
    # Tip leans out and back, tapering to a short folded cap without
    # pulling the base off the helmet during the listening head tilt.
    shell=[(.140,-.003,1.778,.049,.036),
           (.140,-.009,1.811,.056,.051),
           (.138,-.014,1.837,.063,.054),
           (.142,-.018,1.864,.060,.048),
           (.155,-.026,1.902,.048,.040),
           (.169,-.035,1.943,.032,.028),
           (.181,-.041,1.979,.014,.015),
           (.185,-.043,1.993,.006,.007),
           (.185,-.043,1.996,.002,.003)]
    for s in (-1,1):
        rings=[]
        for j,(x,y,z,w,d) in enumerate(shell):
            row=[]
            for u,v,pigment in section:
                if j<3 or j>6:pigment=c
                # The saddle laps the upper arc of the ear pad. Roll
                # the bottom corners down around its curved perimeter.
                drop=(.019 if j==0 else .008 if j==1 else 0.)*v*v
                row.append(a.V((s*(x+u*w),y+v*d,z-drop),pigment))
            rings.append(row if s>0 else row[::-1])
        a.stitch(rings)
        # Slightly raised vents cross the inset at alternating lengths.
        for j in (3,4,5):
            x,y,z,w,d=shell[j]
            a.tube("9ca0b9",[(s*(x+w*u),y+d*v,z+.006*u)
                              for u,v in [(-.42,.70),(-.13,.59),(.19,.665),(.36,.77)]],
                   [.0015,.003,.0028,.0015],5)
        # Recessed side pad, metal locking ring and three short vents.
        # The little radial marks repeat the shape inside the peaks.
        a.tube(a.ink,[(s*.200,0.,1.724),(s*.209,0.,1.724)],
               [.048,.043],12)
        ring=[(s*.209,.043*cos(t*pi/7),1.724+.043*sin(t*pi/7)) for t in range(15)]
        a.tube(rim,ring,.0031,4)
        for j in (-1,0,1):
            radius=.020-.007*abs(j)
            a.tube(lining,[(s*.210,.014*j-.18*h,1.724+h)
                           for h in (-radius,radius)],.0038,5)


def detail(a,part,c):
    side=1 if part.endswith("R") else -1
    if part.startswith("Fore"):
        # A knit edge wraps the glove seam. Two views of the signal bars
        # stay readable as the wrist rolls inside the arm swing.
        x=.287*side
        def cuff(angle,z):
            return (x+.063*side*cos(angle),.030+.068*sin(angle),z)
        for j in range(20):
            low,high=j*pi/10,(j+1)*pi/10
            edge=[a.V(cuff(angle,z),c) for angle,z in [
                (low,.827),(high,.827),(high,.836),(low,.836)]]
            a.faces.append(tuple(edge[::side]))
        for angle in (-.30,1.33):
            for j in (-1,0,1):
                phase=angle+.246*j
                h=.017-.008*abs(j)
                a.tube(a.white if j==0 else c,
                       [cuff(phase+.024*d,.859+d*h) for d in (-1,1)],.005,5)
    if part.startswith("Foot"):
        x=.103*side
        # The same three notes swept back into the outside shoe panel.
        # Follow the trainer's narrowing profile above the welt.
        for j in (-1,0,1):
            y=.029+.029*j
            h=.089-.016*abs(j)
            a.tube(c,[(x+side*.084,y,.048),(x+side*.082,y+.008,.069),
                      (x+side*(.076+.004*abs(j)),y+.017,h)],.008,5)
        # Follow the sixteen stations of the shoe loft. The two ends
        # finish under the heel and toe so the edge reads as one stripe.
        def shape(value):return abs(value)**.72*(1 if value>=0. else -1)
        previous=None
        for j in range(-4,5):
            angle=j*pi/8
            row=[]
            for z in (.021,.029):
                t=(z-.014)/.032
                w=.083+.002*t
                d=.172-.001*t
                row.append(a.V((x+side*w*shape(cos(angle)),
                                .056+d*shape(sin(angle)),z),a.ink))
            if previous:
                face=(previous[0],row[0],row[1],previous[1])
                a.faces.append(face[::side])
            previous=row
