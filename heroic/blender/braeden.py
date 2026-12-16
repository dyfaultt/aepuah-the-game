"""Braeden's portrait, built inside the cast generator's modelling context."""

SKIN="e7a280"
HAIR="221a20"
DIRECTION="A"


def shape(x,y,z):
    # Open outer wave above both ears, with a low, shaggy nape. The fuller
    # temple on one side counterbalances the overhanging curls on the other.
    flank=bell(z,1.766,.078)
    front=bell(y,.151,.074)
    side=math.tanh(x/.041)
    s=.987 if DIRECTION=='B' else 1.05
    z+=.019*bell(x,-.115,.042)*bell(z,1.735,.034)*front
    y-=.008*front*bell(z,1.749,.048)
    return x*(s+.065*flank+.036*side),y,z+.012*flank*side-.016*front-.010*bell(z,1.949,.038)*bell(x,.056,.066)

def haircut():
    """Lifted curls at the crown roll over the temples to a loose nape."""
    rng=random.Random(2805)
    up=Vector((0.,0.,1.))
    portrait=DIRECTION=="B"
    graphic=DIRECTION=="C"
    # A broken, softly lobed underlayer gives the roots density between
    # curls. Shape the line under the fringe to follow the temples.
    rings=[]
    for row in range(18):
        t=max(0.,(row-1)/16)
        ring=[]
        for j in range(64):
            a=2*pi*j/64
            front=max(0.,sin(a))
            side=abs(cos(a))
            edge=1.611+.083*side**2+.181*front**1.85
            edge+=.013*sin(7*a+.45)+.004*cos(13*a)
            if portrait:edge+=.019*side**4+.013*front**3
            if graphic:edge+=.016*side**2+.014*sin(2*a)
            z=edge+(1.93-edge)*t
            radius=.169-.024*front
            radius-=.035*max(0.,1.752-z)**2/.141**2
            radius*=sqrt(max(.00015,1.-(max(0.,z-1.8)/.13)**2))
            fold=sin(14*a+3*cos(t*7))+.66*sin(23*a-16*t)+.4*cos(8*a+21*t)
            radius+=.006*fold*(1.-t)
            if row==0:
                radius-=.047
                z+=.011
            if row==1:radius-=.011
            tone=.66+.11*fold+.12*sin(a*45-t*12)
            ring.append(V((radius*cos(a),radius*sin(a)-.011+.017*front,z),tint(hair,tone),.75))
        rings.append(ring)
    stitch(rings)

    def curl(path,widths,normal,seed,flutes=2):
        # A wide grooved ribbon with a convex leading edge. Break away
        # from the silhouette with one much finer, offset wisp.
        normal=Vector(normal).normalized()
        path=list(map(Vector,path))
        for pt in path:
            fall=bell(pt.z,1.659,.051)*bell(abs(pt.x),.163,.047)
            pt.x*=1.-.064*fall
            pt.z+=.013*fall-.007*bell(pt.z,1.976,.031)
        scale=.91 if portrait else 1.04
        depth=.72 if portrait else .65 if graphic else .59
        lock(path,[w*scale for w in widths],tint(hair,rng.uniform(.95,1.73)),seed,normal,depth,2,flutes)
        if graphic and seed%3!=0:return
        if seed%3==1:
            if seed%2 and flutes<3:return
            # Short curls lifted off the main sweep break the fringe.
            tuft=[p+normal*(.002+.010*sin(i*pi/(len(path)-1)))
                  +Vector((.006*cos(i*.96),.003*sin(i*.85),.006*sin(i*.81))) for i,p in enumerate(path)]
            lock(tuft,[w*(.19 if portrait else .35) for w in widths],tint(hair,1.65),seed,normal,.67,2,1)
            return
        lift=rng.uniform(.004,.009)
        phase=rng.uniform(0,2*pi)
        # Prune exposed crown filaments after advancing the deterministic
        # sequence, keeping the placement of the underlying locks stable.
        if normal.z>.74 or (flutes<3 and seed%3==2):return
        free=[]
        for i,p in enumerate(path):
            t=i/(len(path)-1)
            tangent=path[min(i+1,len(path)-1)]-path[max(i-1,0)]
            across=normal.cross(tangent).normalized()
            off=normal*(lift*sin(pi*t)+.002*cos(6*t+phase))
            off+=across*(.006*sin(4*t+phase)+.003*t)
            free.append(p+off)
        lock(free,[w*(.129 if portrait else .204) for w in widths],tint(hair,1.95),seed,normal,.61,2,1)

    # Layer the tufts in bands from the crown to the nape. Alternate
    # hooks, loose S curves and open ringlets with lifted tips.
    forms=[
        [(-40,-55,-30),(-27,-34,-13),(-11,-17,5),(13,-12,17),(23,3,22),
         (16,19,27),(-3,25,26),(-11,39,21),(-4,57,14),(16,57,6)],
        [(24,-62,-33),(12,-43,-15),(-9,-27,4),(-21,-10,15),(-14,8,17),
         (5,14,21),(17,30,22),(10,48,14),(-6,55,12),(-17,51,15)],
        [(-17,-62,-28),(-29,-38,-14),(-20,-21,6),(3,-18,17),(23,-9,21),
         (27,11,20),(15,30,19),(-7,31,15),(-17,15,17),(-11,1,24)],
        [(33,-62,-27),(18,-36,-10),(-5,-21,10),(-22,-2,9),(-25,25,16),
         (-17,46,27),(1,53,30),(18,45,27),(22,29,25),(12,21,24)]]
    layers=[(8,.044,1.917,1.27),(14,.108,1.891,.72),(19,.148,1.840,.35),
            (21,.164,1.784,.05),(20,.165,1.714,-.07),(18,.148,1.669,-.19)]
    if graphic:
        # Larger interlocking sweeps leave clean silhouettes between tiers.
        layers=[(6,.048,1.925,1.24),(11,.104,1.897,.72),(15,.147,1.844,.33),
                (16,.159,1.79,.06),(16,.158,1.730,-.09),(14,.139,1.685,-.23)]
    if portrait:
        layers=[(9,.047,1.916,1.26),(17,.112,1.887,.7),(21,.15,1.842,.32),
                (23,.162,1.785,.04),(20,.157,1.728,-.07),(16,.142,1.679,-.19)]
    n=0
    for row,(count,r,h,pitch) in enumerate(layers):
        for j in range(count):
            a=2*pi*(j+.45*row+rng.uniform(-.19,.19))/count
            front=max(0.,sin(a))
            if (row==3 and front>.76) or (row==4 and front>.30) or (row==5 and sin(a)>-.26):continue
            radial=Vector((cos(a),sin(a),0))
            side=up.cross(radial)
            outward=radial*cos(pitch)+up*sin(pitch)
            down=radial*sin(pitch)-up*cos(pitch)
            z=h+rng.uniform(-.017,.017)+.008*sin(a*2+.4)
            if row==3:z+=.027*front
            if row==4:z+=.015*front
            base=radial*(r+rng.uniform(-.007,.009))+Vector((0,-.01+.008*front,z))
            angle=rng.uniform(-.71,.71)
            if graphic:angle=.38*angle+.69*sin(a+.14)
            if portrait:angle+=.33*sin(3*a+row*.89)
            fall=down*cos(angle)+side*sin(angle)
            across=(side*cos(angle)-down*sin(angle))*rng.choice([-1,1])
            size=rng.uniform(.81,1.14)
            width=rng.uniform(.84,1.13)
            path=[]
            form=rng.choice(forms)
            if portrait:
                size*=.85 if row>=3 else .94
                if row>=4:form=forms[(j+row)%2]
            for i,(u,v,d) in enumerate(form):
                t=i/(len(form)-1)
                p=base+.001*size*(across*u+fall*v+outward*d)
                if portrait:
                    # Vary the radius and pitch of the outer turn without
                    # trimming all the tips to the same height at the ear.
                    p+=sin(pi*t)*(across*.008*sin(8*t+n)+outward*.007*cos(7*t+2*a))
                    if row==4:p+=t*t*(up*.018-radial*.013)
                    if row==2:p+=up*(.013*front**3)
                elif graphic:
                    p+=side*(.025*sin(pi*t)*front)+up*(.012*front)
                    if row==2:
                        p+=front**4*(up*(.026*t)-radial*.011)
                    if row==4:p-=radial*(.014*t*t)
                elif p.y>.062 and p.z<1.758:p.z=1.758+.002*sin(a*5)
                path.append(p)
            widths=[v*size*width for v in (.008,.021,.029,.028,.023,.016,.012,.008,.004,.0002)]
            curl(path,widths,outward,n)
            n+=1

    # Hand-place the fringe so that several locks fall in front of the
    # hairline but leave the expression and brow shape visible.
    fronts=[
        [(-76,88,870),(-89,114,844),(-108,130,813),(-122,124,787),(-120,116,763),(-108,107,751),(-95,112,754),(-96,121,768)],
        [(-16,91,878),(-43,130,850),(-76,150,833),(-86,155,809),(-79,148,792),(-60,145,779),(-53,154,759),(-63,159,750)],
        [(15,101,897),(-5,141,871),(-38,159,837),(-48,161,811),(-37,162,791),(-20,166,780),(-11,171,761),(-18,166,749)],
        [(60,89,903),(44,132,872),(14,159,845),(2,164,821),(10,168,805),(26,171,800),(37,171,783),(29,160,775)],
        [(81,88,879),(73,136,846),(45,149,830),(37,154,799),(48,160,778),(73,153,771),(80,139,788),(68,141,798)],
        [(102,74,845),(113,102,821),(106,126,795),(92,141,771),(102,139,754),(124,122,748),(129,117,761),(122,119,768)]]
    if portrait:
        # Short broken ringlet on one brow and a loose S across the part.
        fronts=[
            [(-96,75,862),(-109,105,840),(-131,108,813),(-130,110,781),(-110,122,766),(-104,122,751),(-115,110,739),(-122,98,721)],
            [(-33,99,884),(-53,130,858),(-78,149,839),(-84,149,807),(-73,157,792),(-55,159,781),(-50,153,764),(-64,146,754)],
            [(-23,114,880),(-3,145,853),(16,161,835),(23,166,808),(10,166,789),(-14,157,777),(-20,146,761),(-14,140,743)],
            [(62,88,883),(58,128,851),(38,144,821),(41,153,788),(63,152,771),(84,141,776),(90,145,801),(73,146,808)],
            [(105,74,845),(108,107,821),(98,123,805),(92,137,782),(102,137,763),(119,121,758),(128,102,741),(125,90,724)]]
    if graphic:
        # Four short overlapping hooks between the temples. Stagger
        # their crests and ends to leave daylight over the raised brow.
        fronts=[
            [(-82,83,882),(-93,114,849),(-116,118,820),(-122,119,796),(-113,132,779),(-95,135,760),(-96,128,742),(-111,120,731)],
            [(-18,98,877),(-30,136,856),(-62,151,845),(-86,146,823),(-82,148,800),(-62,155,789),(-49,151,798),(-53,144,808)],
            [(21,109,908),(15,135,871),(-10,156,853),(-41,169,844),(-50,174,822),(-40,173,801),(-38,161,783),(-55,151,773)],
            [(64,100,887),(51,128,858),(29,147,845),(5,172,821),(9,177,797),(27,169,781),(28,155,759),(14,146,750)],
            [(74,77,872),(86,120,852),(74,146,830),(49,164,817),(45,167,797),(63,158,779),(79,144,787),(76,140,800)],
            [(98,75,883),(87,111,853),(66,152,826),(61,166,801),(74,157,781),(103,139,774),(120,116,758),(120,102,732)]]
    for i,points in enumerate(fronts):
        path=[(.001*x,.001*y,1.+.001*z) for x,y,z in points]
        widths=[.012,.027,.028,.023,.016,.009,.004,.00025]
        if graphic:
            widths=[w*(.98,1.,1.12,1.06,.83,.91)[i] for w in (.011,.022,.024,.020,.014,.009,.004,.00025)]
        curl(path,widths,(path[0][0]*5,1,.25),n+i,3)

    # Brush away the hard edge of the temple and carry a few fine strands
    # into the air past the main contour, especially over the ears.
    # Loops escaping above the crown and across the forehead follow arcs
    # independent of the fitted cap. Each has its own half-turn and taper.
    for j,(cx,cy,cz,r,roll) in enumerate([
        (-121,61,867,31,.52),(-68,73,899,29,1.94),(83,74,909,32,.86),
        (24,82,927,28,-.51),(144,23,813,33,-.21),(-21,155,811,27,-.6),
        (71,129,806,30,.31),(-111,105,774,26,.64),(-171,6,747,25,-.98)]):
        pts=[]
        for i in range(13):
            t=i/12
            phi=roll+2*pi*t*.89
            pts.append(((cx+r*cos(phi))*.001,(cy+36*sin(t*pi)+6*cos(phi))*.001,
                        1+(cz+r*sin(phi)-31*t*t)*.001))
        lock(pts,[.0002+.010*(1.-(i/12)**1.81) for i in range(13)],
             tint(hair,1.49),j,(.006*cx,1,.21),.68,2,1)
    fine=random.Random(232)
    for s in (-1,1):
        for j in range(9 if graphic else 12):
            a=-.11+.097*j
            x,y=s*cos(a),sin(a)
            radial=Vector((x,y,0))
            across=Vector((-s*y,x*s,0))
            root=radial*(.154+.016*(1-y))+up*(1.79+.024*y)
            wave=.011+.011*fine.random()
            w=.005+.007*fine.random()
            length=.76+.39*fine.random()
            path=[]
            for i in range(9):
                t=i/8
                drift=sin(t*6.3+j*.61)*wave
                path.append(root+across*drift+radial*(.013*sin(pi*t)-.012*t)
                            -up*t*(.114-.061*y)*length)
            lock(path,[w*r for r in (.18,.67,1,.93,.91,.75,.44,.21,.014)],
                 tint(hair,fine.uniform(1.1,2.2)),j,radial,.56,2,1)
