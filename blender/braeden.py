"""Braeden's portrait, built inside the cast generator's modelling context."""

SKIN="dda68b"
HAIR="382f2f"
SMILE=.0046
OUTER=.0512
GAP=.00084


def shape(x,y,z):
    """Sculpt in bind space, taking the lids and fine details with the skin."""
    a=abs(x)
    face=max(0.,min(1.,(y-.016)/.079))
    face=face*face*(3.-2.*face)
    # The jaw tucks in behind a broad chin. The fullest part of the cheeks
    # sits a little lower than the outer corner of the eyes.
    jaw=bell(z,1.596,.024)
    chin=bell(z,1.573,.022)
    cheek=bell(z,1.674,.038)*bell(a,.079,.046)
    cushion=bell(z,1.640,.035)*bell(a,.092,.036)
    muzzle=bell(z,1.633,.022)*bell(a,0.,.065)
    nose=bell(z,1.670,.022)*bell(a,0.,.038)
    bridge=bell(z,1.696,.028)*bell(a,0.,.024)
    wing=bell(z,1.666,.008)*bell(a,.019,.009)
    eye=bell(a,.056,.043)*bell(z,1.716,.017)
    lower_lid=bell(a,.061,.037)*bell(z,1.707,.012)
    brow=bell(z,1.746,.014)*bell(a,.05,.051)
    # Soft jaw angle and rounded lower cheek. The dimple follows the
    # oblique fold from the outer nostril down to the corner of the smile.
    fold=bell(z,1.65,.019)*bell(a,.046-.86*(z-1.65),.008)
    dimple=bell(z,1.636,.010)*bell(a,.057,.012)
    dx=x*(.042*jaw+.139*chin+.055*cushion+.023*cheek)
    dx+=x*.056*bell(z,1.563,.014)
    dx+=x*face*(.247*muzzle+.629*nose+.149*bridge+.018*eye)
    dx-=face*.0013*nose
    # Carry the cheekbone back toward the ear, then turn inward below
    # the bone. Keep the fuller smiling pad close to the nose.
    malar=bell(z,1.668+.26*(a-.07),.032)*bell(a,.065,.039)
    buccal=bell(z,1.652+.32*(a-.09),.022)*bell(a,.098,.026)
    socket=bell(z,1.721,.021)*bell(a,.056,.040)
    temple=bell(z,1.732,.032)*bell(a,.111,.021)
    dy=face*(.004*cheek+.008*cushion+.0062*malar-.0006*buccal)
    dy+=face*(.003*lower_lid-.003*socket-.003*temple+.0017*brow)
    # Smooth the line from the inner eye into the broader bridge.
    dy+=face*.0018*bell(z,1.688,.024)*bell(a,.020,.010)
    dy-=face*.0029*bell(z,1.684+.18*(a-.074),.017)*bell(a,.085,.041)
    # The lower jaw has a distinct corner behind the smile. Round the
    # chin across both sides of the shallow central depression.
    masseter=bell(z,1.62,.036)*bell(y,.019,.041)*bell(a,.107,.024)
    dx+=x*.028*masseter
    dy+=face*(.0056*chin*bell(a,.021,.033)-.0015*bell(a,0.,.009)*chin)
    # Pull the upper lip toward the dimples, relaxing its projection at
    # the centre. Keep the lower lip softly rounded above the chin.
    dy+=face*(.0032*muzzle-.0017*bell(z,1.608,.008)*bell(a,0.,.038))
    dy+=face*.0011*bell(z,1.624,.009)*bell(a,.008,.029)
    # A small cushion under the smile rolls into the chin. Retain a
    # shallower crease at the corner itself, especially on his left.
    dy+=face*.0037*bell(z,1.619,.018)*bell(a,.057,.024)
    dy-=face*(.0023*fold+(.0042 if x<0. else .0031)*dimple)
    dy-=face*.003*jaw*bell(a,.075,.021)
    dy+=face*(.0019*nose+.0017*bridge+.0035*wing)
    dy-=.002*face*bell(z,1.673,.013)*bell(a,0.,.012)
    # Lift the mouth corners slightly as the cheek compresses under each
    # eye. One brow lifts a little more than the other.
    dz=face*(.081*min(0.,z-1.714)-.0037*nose+.0014*wing)
    dz+=.001*jaw*bell(a,.097,.025)-.002*chin-.004*masseter
    dz+=.0045*bell(z,1.557,.019)*bell(a,0.,.064)
    dz+=face*((.0039-.00056*sin(34*x))*bell(z,1.633,.021)*bell(a,.052,.022)
              +.0068*cheek+.0046*brow*bell(a,.026,.025))
    # A soft central roll breaks the straight edge of the top lip.
    dz+=face*.0009*bell(z,1.631,.007)*bell(a,.013,.009)
    # Lower the relaxed brow and let more upper lid cover the iris. Keep
    # the lower lid riding on the cheek as the smile widens.
    dz+=face*(eye*(-.373*(z-1.714)-.143*(a-.054))+.0024*lower_lid)
    dz+=face*.0015*bell(a,.08,.015)*bell(z,1.704,.012)
    dz-=face*brow*((.006 if x<0. else .0075)+.004*bell(a,.094,.019))
    dz-=face*.0037*bell(a,.052,.048)*bell(z,1.748,.013)
    # Compact the crown, taking the underlying scalp along with the curls.
    dz-=.147*max(0.,z-1.788)
    dx-=.16*x*max(0.,min(1.,(a-.133)/.18))
    return x+dx,y+dy,z+dz


def accent(at):
    # Glaze the cheek pads and the crescent below the orbital rim directly
    # on the existing skin. Follow the beard around the chin with a cooler
    # shadow, keeping the lower lip and the moving eyelids untouched.
    for i,(x,y,h) in enumerate(verts):
        if y<.036:continue
        a,z=abs(x),h+1.566
        j=i*4
        if families[i]==.75 and 1.72<z<1.77:
            # Softer brown at the brow ends where the hair grows sparsely.
            weight=.84+.34*bell(a,.095,.02)+.18*bell(a,.022,.009)
            cols[j:j+3]=tint('694c3e',weight*(.64+6.*cols[j]))[:3]
        if families[i]!=1. or z>1.705:continue
        pad=bell(a,.092,.027)*bell(z,1.65,.028)
        crescent=bell(a,.054,.035)*bell(z,1.698+.12*(a-.05),.0046)
        smile=bell(z,1.637,.010)*bell(a,.057,.009)
        stubble=bell(z,1.58+.18*a,.019)*min(1.,.43+9.*a)
        hollow=bell(a,.095,.026)*bell(z,1.65+.32*(a-.09),.024)
        blush=bell(a,.076,.033)*bell(z,1.674,.022)
        value=1.+.1*pad-.082*crescent-.12*smile-.063*stubble-.016*hollow-.047*blush
        r,g,b=cols[j:j+3]
        cols[j:j+3]=(r*(value-.058*stubble+.039*blush),g*(value-.024*blush),b*(value+.041*stubble))

    rng=random.Random(3132)
    def growth(u,s):
        # Leave a little skin showing in the central groove. The outer
        # tail rises with the corner of the smile.
        return 1.6499-.003*u**3+.0014*sin(6.9*u)+.00072*sin(14*u+s)-.00025*s
    def hem(u,s):
        # The short hairs at the dimples sweep out with the smile.
        # Vary their lower boundary in small groups, taper at each end.
        return (1.6344+.002*bell(u,0.,.132)+.0055*u**3+
                .00085*sin(19*u+s)+.00053*cos(37*u-s))
    for s in (-1,1):
        # Layer soft brown roots and short, individually tapered ends.
        # The shadow on the skin breaks at the philtrum and outer corners.
        for i in range(55):
            u=i/54
            x=.00035+.060*u
            top=growth(u,s)+rng.uniform(-.00065,.00065)
            fade=.35+.65*sin(u*pi)**.41
            # The central hairs grow down, then fan toward the cheek.
            # Keep the base flush with the skin so the loose tips can
            # cast the irregular shadow on the vermilion border.
            length=top-hem(u,s)+rng.uniform(-.00097,.00097)
            tone=rng.uniform(.91,1.16)+.11*cos(36*u+s)
            row=[]
            # Blend each feathered edge toward the skin to avoid a
            # hard outline or a dark stripe under the nose.
            for v,d,c in [(0.,.00019,'ca9070'),(.25,.00092,'a17358'),
                          (.54,.00151,'795540'),(.77,.00109,'97694f'),(1.,.00009,'cb9072')]:
                # A continuous swept base avoids creasing the strip where
                # the tips turn up at the ends of the smile.
                sweep=(.003*u+.004*sin(pi*u))*v+.00065*sin(pi*v)*sin(8*u+s)
                p=at(s*(x+sweep),top-v*length,d)
                color=tint(c,tone)
                mix=.75*(1.-fade)**2
                wash=lin('c88c6e')
                row.append(V(p,tuple((1.-mix)*a+mix*b for a,b in zip(color,wash)),.75))
            if i:
                for j in range(len(row)-1):
                    quad=(prev[j],prev[j+1],row[j+1],row[j])
                    # Rows run from root down to the lip. Point normals
                    # outwards to avoid a constant grazing highlight.
                    faces.append(quad[::-1] if s>0 else quad)
            prev=row
        # Individual lighter ends interrupt the silhouette at the lip,
        # especially where the moustache flares up over the smile.
        for j in range(62):
            u=(j+rng.uniform(-.42,1.25))/62
            x=.0006+.060*u
            top=growth(u,s)+rng.uniform(-.0031,.0012)
            length=max(.001,top-hem(u,s))*rng.uniform(.67,1.075)
            pigment=tint("795037",rng.uniform(.62,1.54))
            lean=rng.uniform(-.15,.18)+.47*sin(pi*u)+.14*sin(17*u+s)+.54*u**3
            bend=rng.uniform(-.0008,.002)+.0009*sin(21*u)
            breadth=rng.uniform(.59,1.43)
            for v,d,width in [(0.,.00046,.00009),(.45,.00223,.00054),(.82,.00203,.00039),(1.,.00074,.00004)]:
                center=s*(x+lean*v*length+bend*sin(pi*v))
                width*=breadth
                pair=[V(at(center+offset,top-length*v,d),pigment,.75) for offset in (-width,width)]
                if v:faces.append((tip[0],tip[1],pair[1],pair[0]))
                tip=pair
        # Small sleeper hoop behind the earlobe.
        pts=[]
        for i in range(19):
            a=2*pi*i/18
            pts.append((s*(.142+.006*sin(a)),.004+.011*sin(a),1.658+.012*cos(a)))
        tube("bfc6c7",pts,.0019,6)
        ball(chrome,(s*.14,.022,1.666),(.0037,.0032,.0037),n=8,m=5)
        # Dark septum horseshoe, with a pair of silver bead ends.
        hook=[]
        y=at(s*.0064,1.663,.0003)[1]
        for i in range(9):
            a=-.29+.224*i
            hook.append((s*.0072*cos(a),y-.0046*sin(a),1.662-.0097*sin(a)))
        tube("554943",hook,.00132,7)
        ball("95877c",hook[-1],(.00172,.0021,.002),n=8,m=5)


def haircut():
    """Lifted curls at the crown roll over the temples to a loose nape."""
    rng=random.Random(2805)
    up=Vector((0.,0.,1.))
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
            edge=1.611+.083*side**2+.188*front**1.85
            edge+=.013*sin(7*a+.45)+.004*cos(13*a)
            z=edge+(1.93-edge)*t
            radius=.169-.024*front
            radius-=.035*max(0.,1.752-z)**2/.141**2
            radius*=sqrt(max(.00015,1.-(max(0.,z-1.8)/.13)**2))
            fold=sin(14*a+3*cos(t*7))+.66*sin(23*a-16*t)+.4*cos(8*a+21*t)
            radius+=.006*fold*(1.-t)+.006*sin(pi*t)
            # Fill the space directly beneath the crown without moving
            # the side silhouette or covering the opening in the fringe.
            z+=.015*max(0.,(z-1.814)/.116)**2
            if row==0:
                radius-=.047
                z+=.011
            if row==1:radius-=.011
            tone=.74+.077*fold+.085*sin(a*45-t*12)
            ring.append(V((radius*cos(a),radius*sin(a)-.011+.017*front,z),tint(hair,tone),.75))
        rings.append(ring)
    stitch(rings)

    def curl(path,widths,normal,seed):
        # The dense core has a soft, broken highlight. Use the plain
        # hair tag on the core and reserve directional gloss for the
        # much thinner strands that emerge along the outside of the bend.
        normal=Vector(normal).normalized()
        path=list(map(Vector,path))
        axis=spline_samples(path,2)
        radius=spline_samples(widths,2)
        pigment=tint(hair,rng.uniform(.89,1.13))
        rings=[]
        for i,p in enumerate(axis):
            t=i/(len(axis)-1)
            tangent=(axis[min(i+1,len(axis)-1)]-axis[max(0,i-1)]).normalized()
            if not i:
                across=normal.cross(tangent).normalized()
            out=tangent.cross(across).normalized()
            across=out.cross(tangent).normalized()
            ring=[]
            # Broaden a lock as it rolls outward, then let it twist
            # edge-on and split off into fine, irregular trailing hairs.
            width=max(.00019,radius[i])*(.708+.098*sin(seed+7.*t))
            spin=.61*sin(5.4*t+.81*seed)+.41*t*cos(seed)
            for j in range(15):
                a=j*(2*pi/15)
                twist=a+spin
                groove=cos(4*a+1.4*t+seed)+.61*sin(6*a-2*t+.7*seed)
                r=width*(1.+.071*groove)
                thickness=.70+.072*sin(8*t+seed)
                point=p+r*(across*cos(twist)+out*thickness*sin(twist))
                tone=(.91+.19*sin(t*pi)+.069*sin(twist))*(1.+.103*groove)
                ring.append(V(point,tint(pigment,tone),.75))
            rings.append(ring)
        stitch(rings)
        # A wispy bundle separates at the high point of each bend and
        # returns to the lock. Stagger the loose ends around the crown.
        if seed%2 or normal.y>.47:
            tuft=[]
            for i,p in enumerate(path):
                t=i/(len(path)-1)
                d=path[min(i+1,len(path)-1)]-path[max(0,i-1)]
                lateral=normal.cross(d).normalized()
                lift=sin(pi*t)*(.011+.004*cos(9*t+seed))
                tuft.append(p+normal*lift+lateral*(.011*cos(6*t+seed)*sin(pi*t)))
            lock(tuft,[w*.116 for w in widths],tint(hair,1.08),seed,normal,.71,2,1)
        if seed%3==1:
            # Short curls lifted off the main sweep break the fringe.
            tuft=[p+normal*(.001+.008*sin(i*pi/(len(path)-1)))
                  +Vector((.006*cos(i*.96),.003*sin(i*.85),.006*sin(i*.81))) for i,p in enumerate(path)]
            lock(tuft,[w*.23 for w in widths],tint(hair,1.14),seed,normal,.74,2,1)
            return
        lift=rng.uniform(.005,.010)
        phase=rng.uniform(0,2*pi)
        free=[]
        for i,p in enumerate(path):
            t=i/(len(path)-1)
            tangent=path[min(i+1,len(path)-1)]-path[max(i-1,0)]
            across=normal.cross(tangent).normalized()
            off=normal*(lift*(.36+.83*sin(pi*t))+.003*cos(6*t+phase))
            off+=across*(.014*sin(4*t+phase)+.004*t)
            free.append(p+off)
        lock(free,[w*.178 for w in widths],tint(hair,1.19),seed,normal,.73,2,1)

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
            if row==2:z+=.018*front**4
            if row==3:z+=.034*front
            if row==4:z+=.015*front
            # Lift the crown over a slightly off-centre part. Let the volume
            # grow around the ears and break into looser curls at the nape.
            z+=.014*bell(h,1.89,.073)*cos(a-.36)-.013*bell(h,1.669,.032)
            base=radial*(r+rng.uniform(-.007,.009)+.011*cos(a)**2)+Vector((0,-.01+.008*front,z))
            angle=.68*rng.uniform(-.71,.71)+.39*sin(3*a+row*.76)
            fall=down*cos(angle)+side*sin(angle)
            across=(side*cos(angle)-down*sin(angle))*rng.choice([-1,1])
            size=rng.uniform(.81,1.14)
            width=rng.uniform(.78,1.1)
            path=[]
            form=rng.choice(forms)
            if row==5 and abs(cos(a))>.48:
                # The side of the nape is broken into short bends and
                # tapered hooks, leaving the sleeper hoops clear below.
                form=forms[j%2]
                base+=up*(.012+.009*sin(8.*a))-.008*radial
                width*=.83
            for i,(u,v,d) in enumerate(form):
                p=base+.001*size*(across*u+fall*v+outward*d)
                t=i/(len(form)-1)
                # Uneven pitch and torsion avoid concentric bands,
                # especially where the fringe rolls into the temples.
                p+=sin(pi*t)*(outward*(.008*sin(5*t+3*a+row))+
                              across*(.009*sin(8*t+n))+.006*fall*cos(7*t+.7*n))
                if row<2:
                    # Start each curl inside the dome, roll up over its
                    # crest and bend back down the side of the head.
                    r2=p.x*p.x+(p.y+.009)**2
                    dome=1.924-2.48*r2+.037*sin(min(1.,t*1.64)*pi*.73)
                    p.z=min(p.z,dome)
                if row>=4 and abs(cos(a))>.48:
                    p+=t*(side*.009*sin(i*1.19+n)+up*.006*cos(i*1.02+.61*j))
                    p-=radial*.012*t*t
                    # Ease the tail up and behind the ear along the
                    # strand itself. A spatial cut here kinks the tip.
                    if row==4:
                        p+=(up*.031-radial*.010-side*(.013*cos(a)))*t*t
                if row==5:
                    tuck=max(0.,min(1.,(1.681-p.z)/.092))
                    p+=(up*.019-radial*.025)*tuck*tuck
                path.append(p)
            widths=[v*size*width for v in (.008,.021,.029,.028,.023,.016,.012,.008,.004,.0002)]
            if row==4 and cos(a)>.85 and front>.12:
                # Let the temple lock loop forward, with the tip folding
                # behind the ear. A second fine arc grazes the outside.
                path=[Vector((x*.001,y*.001,1.+z*.001)) for x,y,z in (
                    (136,61,796),(154,67,777),(175,62,768),(189,53,752),
                    (188,42,733),(176,40,720),(168,49,725),(172,58,735),
                    (184,60,726),(187,51,705),(176,41,692),(168,43,694))]
                widths=[.008,.014,.017,.018,.015,.012,.009,.008,.006,.004,.002,.0002]
                arc=[p+Vector((.010*sin(i*.45),.007*sin(i*.32),.005*cos(i*.74))) for i,p in enumerate(path)]
                lock(arc,[.24*w for w in widths],tint(hair,1.14),n,outward,.72,3,2)
            elif row in (1,2,3) and n%4==1:
                # Wind some trailing halves into tight, tapered spirals
                # with a gradual change of depth through each turn.
                start=path[4]
                tangent=(path[4]-path[3]).normalized()
                lateral=outward.cross(tangent).normalized()
                for i in range(5,10):
                    t=(i-4)/5
                    q=t*(5.4+.6*sin(n))
                    radius=.016-.006*t
                    path[i]=start+tangent*(radius*sin(q))+lateral*(.016-radius*cos(q))+outward*(.012*t)
            curl(path,widths,outward,n)
            n+=1

    # The fringe parts just to one side. A long pointed S falls between
    # the brows beside a short loop that turns back into the hairline.
    fronts=[
        [(-76,88,870),(-88,119,839),(-119,120,817),(-132,105,789),(-125,111,763),(-113,106,751),(-115,101,734),(-128,94,723)],
        [(-16,91,878),(-43,130,850),(-79,147,831),(-91,150,806),(-81,151,787),(-57,149,778),(-58,142,765),(-77,133,760)],
        [(15,101,897),(-5,141,871),(-38,159,837),(-45,161,806),(-28,160,787),(-9,159,773),(-8,150,754),(-21,144,741)],
        [(60,89,903),(44,132,872),(20,155,852),(15,168,831),(30,168,813),(47,159,805),(49,151,787),(37,149,781)],
        [(81,88,879),(75,132,848),(58,150,824),(45,155,798),(60,158,774),(85,142,770),(95,123,793),(77,115,798)],
        [(102,74,845),(113,102,821),(106,126,795),(92,141,771),(102,135,753),(122,113,749),(134,92,735),(125,80,712)]]
    for i,points in enumerate(fronts):
        path=[(.001*x,.001*y,1.+.001*z) for x,y,z in points]
        widths=[.012,.025,.026,.020,.014,.009,.004,.00025]
        normal=Vector((path[0][0]*5,1,.25))
        curl(path,widths,normal,n+i)
        # A few fine split ends with a different bend from the parent lock.
        for side in (-1,1):
            tip=[]
            for j,p in enumerate(path):
                amount=sin(j*.39)
                tip.append(Vector(p)+Vector((side*(.009+.009*amount)+.004*sin(2*j+i),
                                           .008*amount+.005*cos(i+j),.007*sin(j+i)-.002*j)))
            lock(tip,[w*.101 for w in widths],tint(hair,1.27),n+i,normal,.75,2,1)

    # Brush away the hard edge of the temple and carry a few fine strands
    # into the air past the main contour, especially over the ears.
    fine=random.Random(232)
    for s in (-1,1):
        # Two uneven waves connect the swept fringe to the nape, bending
        # back over the ear rather than making a closed ring.
        for j in range(2):
            wave=[]
            for i in range(11):
                t=i/10
                q=(4.74+.37*s)*t+.5*j+.7*s+.17*sin(8*t-.61*j)
                wave.append((s*(.151+.026*sin(pi*t)+.008*cos(q)-.009*t),
                             .012-.051*j+.019*sin(q)-.011*t*t,
                             1.752-(.078+.008*s)*t+.009*cos(q)-.017*j+.014*t*t))
            lock(wave,[.007,.015,.018,.014,.011,.012,.010,.008,.005,.003,.00025],
                 tint(hair,1.19),j,(s,.28,0.),.68,2,2)
        for j in range(7):
            a=.24+.116*j
            x,y=s*cos(a),sin(a)
            radial=Vector((x,y,0))
            across=Vector((-s*y,x*s,0))
            root=radial*(.142+.011*(1-y))+up*(1.79+.024*y)
            wave=.011+.011*fine.random()
            w=.008+.007*fine.random()
            length=.76+.39*fine.random()
            path=[]
            for i in range(9):
                t=i/8
                drift=sin(t*6.3+j*.61)*wave
                path.append(root+across*drift+radial*(.013*sin(pi*t)-.012*t)
                            -up*t*(.114-.061*y)*length)
            lock(path,[w*r for r in (.18,.67,1,.93,.91,.75,.44,.21,.014)],
                 tint(hair,fine.uniform(1.1,2.2)),j,radial,.56,2,1)
    for j in range(26):
        a=2*pi*j/26
        radial=Vector((cos(a),sin(a),0))
        side=up.cross(radial)
        pitch=fine.uniform(.36,1.36)
        outward=radial*cos(pitch)+up*sin(pitch)
        fall=radial*sin(pitch)-up*cos(pitch)
        base=Vector((0.,-.009,1.788))+outward*(.173-.013*sin(pitch)**4)
        extent=fine.uniform(.023,.043)
        handedness=fine.choice([-1,1])
        path=[]
        for i in range(8):
            t=i/7
            q=-2.+4.15*t
            # Tuck both ends of the short flyaways back into the mass.
            path.append(base+side*(handedness*extent*cos(q))+fall*extent*sin(q)
                        +outward*(.035*sin(pi*t)-.025+.006*t))
        w=fine.uniform(.0012,.0038)
        lock(path,[w*r for r in (.13,.72,1.,.86,.58,.37,.17,.018)],
             tint(hair,fine.uniform(1.04,2.11)),j,outward,.77,2,1)


def garment(a,part):
    """Tailor the existing rings so the stitch lines share the actual drape."""
    torso=part=="Torso"
    sleeve=part.startswith("Arm")
    denim=part.startswith(("Thigh","Shin"))
    if not (torso or sleeve or denim):return
    n=52 if torso else 36
    # The panel's two end caps bound the unbroken rows of fabric. Their
    # topology stays independent of the ornament and the skin underneath.
    caps=[f for f in a.faces if len(f)==n]
    start=min(caps[0])
    stop=max(caps[1])+1
    rows=(stop-start)//n
    sign=-1 if part.endswith("L") else 1
    def point(r,j):
        return Vector(a.verts[start+r*n+j%n])+a.origin3

    def surface(row,col,lift=0.):
        lo=int(row)
        hi=min(rows-1,lo+1)
        j=math.floor(col)
        p=point(lo,j).lerp(point(hi,j),row-lo)
        q=point(lo,j+1).lerp(point(hi,j+1),row-lo)
        angle=2*pi*col/n
        return p.lerp(q,col-j)+Vector((cos(angle),sin(angle),0))*lift

    for r in range(rows):
        for j in range(n):
            idx=start+n*r+j
            x,y,z=point(r,j)
            ang=j*2*pi/n
            if denim:
                # Washed highlights on the knee, lighter ridges across the
                # instep, and abrasion at the seat and pocket openings.
                front=max(0.,sin(ang))
                fade=(.36*bell(z,.542,.093)+.14*bell(z,.69,.083))*front**3
                fade+=.21*bell(z,.746,.079)*max(0.,-sin(ang))**2
                fade+=.36*bell(z,.202+.037*cos(ang)*sign,.014)*front
                fade+=.15*bell(z,.138,.037)
                shade=1.+fade+.15*abs(cos(ang))**10
                shade+=.056*sin(211*z+3*sin(ang*4))*bell(z,.55,.186)
            else:
                # A washed charcoal tee. Concentrate fading along the high
                # points of each shoulder and the rolled-up lower edges.
                fade=.47*bell(z,1.445,.092)
                fade+=.34*bell(z,1.215 if sleeve else .884,.042)
                fade+=.118*cos(5*ang+6*z)+.066*sin(17*ang-17*z)+.058*cos(78*z+3*ang)
                shade=1.21+fade+.18*abs(cos(ang))**4
            a.families[idx]=.5 if denim else .25
            for c,factor in enumerate((.95,1.01,1.04) if denim else (.97,1.08,1.0)):
                a.cols[idx*4+c]*=shade*factor
    if part.startswith("Thigh"):
        # Tuck both the pocket facings and their rivets under the hanging
        # shirt. Limit the combined silhouette gradually above the seat.
        for i,local in enumerate(a.verts):
            p=Vector(local)+a.origin3
            if p.z<.675:continue
            # The front crease doubles back towards the hip as the thigh
            # lifts. Ease that bulge in the denim and pocket piping together.
            if p.y>0.:
                p.y*=1.-.084*bell(p.z,.785,.052)*min(1.,p.y/.096)
                a.verts[i]=tuple(p-a.origin3)
            if p.z<.713:continue
            t=min(1.,(p.z-.713)/.082)
            r=math.hypot(p.x/.219,p.y/.146)
            if r<=.88:continue
            allowed=.88+.096*(1.-math.exp(-10.*(r-.88)))
            tuck=1.-t*t*(3.-2.*t)*(1.-allowed/r)
            p.x*=tuck
            p.y*=tuck
            a.verts[i]=tuple(p-a.origin3)
        if sign>0:_denim_tear(a,surface,point)
    if denim:return

    if torso:
        # The tee's old pulled threads were thick and evenly spaced. Keep
        # their attachment points, vary their lengths and give the yarn a
        # thin turn at the end. A snag stretches several fibres together.
        rng=random.Random(225)
        thread=0
        for cap in a.faces:
            if len(cap)!=5 or cap[0]-cap[-1]!=4:continue
            root=min(cap)
            p=Vector(a.verts[root])+a.origin3
            if not (.852<p.z<.90) or root+14>=len(a.verts):continue
            rings=[list(range(root+m*5,root+(m+1)*5)) for m in range(3)]
            centres=[sum((Vector(a.verts[i]) for i in group),Vector((0,0,0)))*.2 for group in rings]
            if not .024<centres[0].z-centres[2].z<.058:continue
            phi=math.atan2(p.y/.169,p.x/.238)
            snag=bell(phi,-1.93,.27)+bell(phi,.53,.25)+bell(phi,1.32,.18)
            length=.07+(.49+.72*snag)*rng.random()**1.35
            width=.19+.34*rng.random()
            drift=rng.uniform(-.011,.011)
            for m,group in enumerate(rings):
                center=centres[m]
                if m==2:
                    center=centres[1].lerp(center,length)+Vector((drift,.003*sin(thread),0))
                elif m==1:
                    center=center+Vector((drift*.36,0,.004*sin(phi*4+.5)))
                for i in group:
                    a.verts[i]=tuple(center+(Vector(a.verts[i])-centres[m])*width)
                    a.families[i]=.25
            thread+=1
        # Give the front of the heavy shirt enough room to ride up over
        # each hip. Include loose yarn and tears, leaving the liner inside.
        for i in range(start,len(a.verts)):
            p=Vector(a.verts[i])+a.origin3
            if p.z>1.05 or p.y<=0.:continue
            ease=bell(max(p.z,.869),.869,.086)*bell(abs(p.x),.114,.078)
            p.z+=.006*ease
            p.y+=.016*ease
            a.verts[i]=tuple(p-a.origin3)
        _printed_cotton(a,start,stop)
    else:
        _sleeve_wear(a,stop,sign)

    # Rolled two-layer hem with a dark underside and bleached top edge.
    # Follow each loop all the way around, even across the folded side seam.
    for r,d,w,color in [(.15,.0017,.0037,"26222e"),(.49,.0022,.0022,"655d66")]:
        path=[surface(r,j,d) for j in range(n+1)]
        a.tube(color,path,w,5)
    if sleeve:
        # Short exposed pieces of the inner fold alternate with unworn
        # charcoal along the high points of the rolled sleeve.
        for j in range(n):
            wear=sin(3.7*j+sign)+.43*cos(1.6*j)
            if wear<.15:continue
            curve=[surface(.44+.16*sin(j+v*3.),j+v,.004) for v in (.06,.36,.59,.78)]
            a.tube("948680" if wear>1. else "726871",curve,[.00035,.00144,.00129,.00021],4)
    for j in range(n):
        if (j+sign)%11 in (0,1) or (torso and j in (12,13,14,35)):continue
        for v in (0.,.5):
            if (j+sign)%7==2 and v:continue
            r=1.47+.05*sin(j*4.61)
            a.tube("807473" if (j+sign)%8==0 else "60585f",
                   [surface(r,j+v+t,lift) for t,lift in [(0.,.0008),(.176,.002),(.347,.0009)]],
                   [.00065,.00127,.00059],4)
    if torso:
        # Small folded cotton label on the rear of the left side seam.
        # The pale bars are woven directly into the brick-red facing.
        def label(u,v,h=.0035):
            return surface(.3+3.65*v,27.45+1.24*u,h)
        for j in range(5):
            row=[a.V(label(i/4,j/4),tint("aa4735",.84+.16*sin(j*1.15)),.25) for i in range(5)]
            if j:
                for i in range(4):a.faces.append((prev[i],prev[i+1],row[i+1],row[i]))
            prev=row
        for v in (.15,.87):
            a.tube("5a3133",[label(i/4,v,.0044) for i in range(5)],.0017,5)
        for v in (.38,.58):
            a.tube("dcc4a7",[label(u,v+inc,.005) for u,inc in [(.22,.0),(.5,.117),(.78,0)]],.0016,4)
    elif sign<0:
        # A hand-repaired slit on the outer left sleeve. The stitches pull
        # the edges together in slightly uneven diagonals.
        a.tube("181521",[surface(5.5+.32*t,18.1+.27*t,.001) for t in range(7)],.0029,5)
        for t in range(6):
            row=5.56+.32*t
            col=18.11+.27*t
            a.tube("b59275" if t==2 else "968276",
                   [surface(row+i,col-i,.003+.0028*(1.-abs(i))) for i in (-.51,.0,.48)],
                   [.00084,.0021,.00076],5)
    if torso:_tour_print(a,start,stop)
    _concert_tee(a,start,torso,sign)


def _concert_tee(a,start,torso,sign):
    # Cut the body and both sleeves before the cast's final proportion
    # adjustment. Work on all of the trim and print in the same pass.
    for i in range(start,len(a.verts)):
        if a.flow_coords[i]:continue
        p=Vector(a.verts[i])+a.origin3
        x,y,z=p
        if torso:
            if z>=1.483:continue
            belly=bell(z,1.153,.132)
            hip=bell(min(z,.986),.986,.139)
            shoulder=bell(z,1.363,.075)
            # Keep the side seams mostly straight rather than gripping
            # the waist. The folds break over the leg on either side.
            p.x*=1.+.177*belly+.131*hip+.068*shoulder-.12*bell(z,1.015,.056)
            # Release the bunching where the short version used to meet
            # the waistband. Retain a few standing folds along each seam.
            if abs(p.x)>.24:
                limit=.24+.038*(1.-math.exp(-26.*(abs(p.x)-.24)))
                p.x+=(math.copysign(limit,x)-p.x)*bell(z,1.015,.115)
            p.y*=1.+.173*belly+.139*hip+.023*shoulder
            p.y+=.017*hip*min(1.,max(0.,y/.12))
            p.z-=.069*min(1.,max(0.,(1.273-z)/.302))
            p.z+=.008*hip*min(1.,max(0.,y/.12))
            p.z+=.009*sin(15*x+.62)*hip
        else:
            # Leave the bare elbow untouched. The cloth falls almost to
            # the bend and stands away from the arm below the shoulder.
            drape=min(1.,max(0.,(1.484-z)/.27))
            spread=1.+.179*drape+.056*bell(z,1.385,.075)
            pivot=sign*(.247+.04*drape)
            p.x=pivot+(x-pivot)*spread+sign*.009*drape
            p.y*=spread
            p.z-=.038*drape+.005*bell(z,1.383,.067)
        r,g,b=a.cols[4*i:4*i+3]
        if b>r:
            # Washed black cotton under the faded ink.
            a.cols[4*i:4*i+3]=[1.04*r,1.11*g,.766*b]
        a.verts[i]=tuple(p-a.origin3)


def _tour_print(a,start,stop):
    # Project the artwork onto the stitched chest, preserving each ink
    # layer's depth. Its irregular folds continue through every letter.
    from mathutils.bvhtree import BVHTree
    tree=BVHTree.FromPolygons(a.verts,[f for f in a.faces if start<=f[0]<stop])
    def panel(x,z):
        hit=tree.ray_cast(Vector((x,.33,z))-a.origin3,Vector((0,-1,0)))[0]
        return hit.y+a.origin3.y
    for i in range(stop,len(a.verts)):
        if a.families[i]!=.25:continue
        p=Vector(a.verts[i])+a.origin3
        if p.y<.03 or p.z<1.068:continue
        r,g,b=a.cols[4*i:4*i+3]
        if r<g*1.24 or r<b*1.44:continue
        lift=p.y-panel(p.x,p.z)
        p.z=1.17+(p.z-1.235)*.91
        p.y=panel(p.x,p.z)+max(.002,lift)
        a.verts[i]=tuple(p-a.origin3)
        a.cols[4*i:4*i+3]=[.86*r,.96*g,1.11*b]

    def mark(x,z,lift,color,shade):
        return a.V((x,panel(x,z)+lift,z),tint(color,shade),.25)

    # Angular, individually drawn SWARM lettering. Each stroke follows a
    # curved baseline, with flecks of charcoal breaking through the red.
    glyphs=[
        [(1.02,.98,.26,1.),(.26,1.,.02,.63),(.02,.63,.89,.44),(.89,.44,.75,.21),(.75,.21,-.13,-.09),(-.07,-.04,-.37,-.79)],
        [(.03,1.,.21,.03),(.21,.03,.52,.59),(.52,.59,.73,.03),(.73,.03,1.,1.)],
        [(.005,.01,.48,1.05),(.48,1.05,.97,.01),(.16,.32,.83,.32)],
        [(.11,.0,.11,.95),(.04,.95,.70,.95),(.70,.95,.93,.72),(.93,.72,.62,.46),(.62,.46,.17,.46),(.49,.46,1.,-.03)],
        [(.04,.0,.04,1.),(.04,1.,.54,.37),(.54,.37,.92,1.07),(.92,1.07,1.37,-.76)]]
    rng=random.Random(8812)
    for letter,glyph in enumerate(glyphs):
        for u,v,r,s in glyph:
            w,h=r-u,s-v
            length=math.hypot(w,h)
            steps=max(3,math.ceil(length*9))
            for n in range(steps+1):
                t=n/steps
                gain=rng.uniform(.71,1.15)
                # Keep the long outer spikes pointed.
                point=1.-.87*t*t if s<-.5 else 1.
                pair=[]
                for side in (-1.,1.):
                    offset=side*rng.uniform(.086,.122)*point/length
                    x=-(letter-2)*.063-(u+t*w-offset*h-.5)*.049
                    z=1.337+.059*(v+t*h+offset*w)-1.33*x*x
                    crack=bell(sin(119*x-53*z+.24*sin(308*z)),0.,.19)
                    pair.append(mark(x,z,.0064,"e45642",gain*(1.-.74*crack)*(.92+.08*side)))
                if n:a.faces.append((last[0],pair[0],pair[1],last[1]))
                last=pair
    # Broken circular underprint, showing through the gaps in the wings.
    for j in range(72):
        if j%9==0 or 12<=j<=24:continue
        points=[]
        for t in (.0,.46,.93):
            ang=(j+t)*pi/36
            for r in (.144,.148):
                x=r*cos(ang)
                z=1.179+r*sin(ang)
                points.append(mark(x,z,.0035,"cf9e72",rng.uniform(.43,.91)))
        for v in (0,2):a.faces.append((points[v],points[v+2],points[v+3],points[v+1]))


def _sleeve_wear(a,stop,sign):
    # Turn the torn ends along the rolled edge. Reuse the three existing
    # cross-sections, curving most back towards the stitching.
    rng=random.Random(267+sign)
    for cap in a.faces:
        if len(cap)!=5 or cap[0]-cap[-1]!=4:continue
        first=min(cap)
        if first<stop or first+14>=len(a.verts):continue
        rings=[range(first+5*j,first+5*j+5) for j in range(3)]
        old=[sum((Vector(a.verts[i]) for i in ring),Vector())*.2 for ring in rings]
        base=old[0]+a.origin3
        if not (1.18<base.z<1.234 and .014<old[0].z-old[2].z<.026):continue
        radial=Vector((base.x-sign*.287,base.y+.006,0.)).normalized()
        sweep=Vector((-radial.y,radial.x,0.))*rng.choice((-1.,1.))
        length=rng.uniform(.005,.014)
        drop=rng.uniform(.006,.011)
        mids=[old[0],old[0]+sweep*length*.36+radial*.002-Vector((0,0,drop)),
              old[0]+sweep*length+radial*.0006-Vector((0,0,drop*rng.uniform(.28,1.08)))]
        for j,ring in enumerate(rings):
            for i in ring:
                a.verts[i]=tuple(mids[j]+(Vector(a.verts[i])-old[j])*(.81,1.,1.9)[j])
                a.families[i]=.25
                for c in range(3):
                    a.cols[4*i+c]*=1.24+.18*j


def _printed_cotton(a,start,stop):
    # Shape the ink, seams and underlying cloth in the same pass. Back
    # folds fan from the armholes, with a shallow valley along the spine.
    for i in range(start,len(a.verts)):
        p=Vector(a.verts[i])+a.origin3
        x,y,z=p
        if abs(y)<.044 or not 1.046<z<1.465 or a.flow_coords[i]:continue
        folded=0.
        if y<0.:
            flare=bell(abs(x),.112,.085)
            bias=1.197+.52*abs(x)-.10*x
            ridge=bell(z,bias,.029)-.45*bell(z,bias+.036,.021)
            gather=1.123+.35*abs(x)+.045*x
            ridge+=.84*bell(z,gather,.029)-.54*bell(z,gather+.033,.022)
            blade=bell(z,1.346,.065)
            folded=flare*ridge+blade*(.75*bell(abs(x),.096,.052)-.69*bell(x,0.,.042))
            p.y-=.0083*folded
            p.z+=.004*folded
            a.verts[i]=tuple(p-a.origin3)
        r,g,b=a.cols[4*i:4*i+3]
        if i>=stop and r>1.32*g and r>1.6*b:
            # Overstretched ink goes chalky across ridges and splits where
            # the shirt concertinas. Keep the main vermilion silhouette.
            wear=.07+.058*sin(143*x-36*z+sin(114*z))+.071*sin(193*z+58*x)**6
            cracks=abs(sin(54*z+22*x+.62*sin(89*x)+.13*sin(344*z)))
            wear+=.31*bell(cracks,0.,.15)+.12*max(folded,0.)
            a.families[i]=.25
            for c in range(3):
                a.cols[4*i+c]=a.cols[4*i+c]*(1.-wear+.12*folded)+(.021,.013,.009)[c]*wear
        elif i<stop:
            for c in range(3):
                a.cols[4*i+c]*=1.+.33*folded


def _denim_tear(a,surface,point):
    # Follow the deformed surface, including the bends between the rings.
    # Place the worn area just above the hinge, away from the shin overlap.
    middle=next(i for i in range(16) if point(i,9).z>=.562)
    def cloth(u,v,height):
        width=1.-.17*v*v
        edge=.52+.48*max(0.,1.-u*u)**.4
        return surface(middle+v*2.06*edge-.38*u+.123*sin(6*u+v),9.+2.98*width*u,height)

    for j in range(7):
        row=[]
        for i in range(13):
            u,v=(i-6)/6,(j-3)/3
            rim=max(abs(u),abs(v))
            c="73818a" if rim>.98 else "2f3747" if rim>.74 else "202330"
            row.append(a.V(cloth(u,v,.0021),tint(c,.97+.17*sin(i*4+j)),.5))
        if j:
            for i in range(12):a.faces.append((prev[i],prev[i+1],row[i+1],row[i]))
        prev=row
    for j in range(6):
        v=(j-2.5)*.34
        path=[]
        for i in range(9):
            u=(i-4)/4
            sag=(1.-u*u)*(.065*sin(1.86*i+j*4)-.108)
            path.append(cloth(u,v+sag,.0046))
        if j==3:
            path=path[:6]
            path[-1].z-=.012
        a.tube("b8aea0" if j%2 else "8d9699",path,[.00084]+[.0016]*(len(path)-2)+[.0007],4)
