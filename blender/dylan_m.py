"""Dylan M, with a swept fringe, tapered cheeks and warm brown moustache."""

SKIN="f2b99f"
HAIR="3a2923"
SMILE=.0076
OUTER=.0530
GAP=.0014
_brow_guides={}
_whiskers=set()


def shape(x,y,z):
    a=abs(x)
    front=max(0.,min(1.,(y-.024)/.079))
    front=front*front*(3.-2.*front)
    jaw=bell(z,1.604,.048)
    chin=bell(z,1.569,.032)
    cheeks=bell(a,.089,.033)*bell(z,1.684,.025)
    lean=bell(a,.088,.038)*bell(z,1.642,.036)
    socket=bell(a,.053,.046)*bell(z,1.716,.018)
    brow=bell(a,.052,.046)*bell(z,1.748,.013)
    nose=bell(a,0.,.028)*bell(z,1.672,.018)
    root=bell(a,0.,.021)*bell(z,1.708,.035)
    lips=bell(z,1.633,.023)*bell(a,.0,.064)
    smile=bell(a,.051,.018)*bell(z,1.637,.018)
    cheek_lift=bell(a,.067,.025)*bell(z,1.660,.025)
    alar=bell(a,.017,.013)*bell(z,1.668,.012)
    point=bell(a,.0,.041)*bell(z,1.583,.026)
    # Narrow through the chin, but keep the soft tissue beneath each
    # cheekbone. The jaw angles up toward the ear behind the cheek.
    temple=bell(a,.116,.021)*bell(z,1.719,.049)
    dx=x*(.062*chin+.089*jaw-.006*lean+.017*cheeks-.018*temple)
    # Blend the two changes in slope where the chin meets the ramus.
    # Keep the taper continuous in profile as well as from the front.
    corner=.033*bell(z,1.613,.012)-.025*bell(z,1.599,.012)-.029*bell(z,1.630,.013)
    dx+=x*corner*bell(a,.096,.039)
    dx+=front*(x*(.074*lips+.355*nose+.155*root+.10*alar)
               +socket*(.0014+.025*(a-.053))*math.tanh(x*93.))
    # A broad squared chin carries forward into the lower lip, then
    # recedes into a shallow hollow below each corner of his smile.
    crease=bell(a,.044,.022)*bell(z,1.609,.013)
    masseter=bell(a,.091,.029)*bell(z,1.622,.026)
    dy=front*(.0018*cheeks+.002*lean+.0042*point+.0014*lips-.0022*smile+.0025*cheek_lift)
    dy+=front*(.0029*root-.0048*nose+.0041*alar-.0017*socket+.0030*brow)
    dy+=front*(.0028*masseter-.0024*crease)
    # The eyes lie deep beneath a low, near-continuous arch. The
    # inner brow and side of the nose turn into one continuous plane.
    glabella=bell(a,.015,.023)*bell(z,1.742,.017)
    dx-=front*(.0041*glabella+.0019*socket)*math.tanh(x*80.)
    dy+=front*.0038*glabella
    # Soften the transition from the nasal bridge into the tip and roll
    # the wings back slightly. The ring follows its attached nostril.
    dx+=front*(.0015*nose-.0008*lips)
    dz=-.0030*chin-.001*jaw+.0047*jaw*bell(a,.095,.031)
    dz+=front*(-.0030*nose-.0006*alar-.001*root-.0027*lips+.0005*smile)
    # Lengthen the philtrum, keeping the lip seal and surrounding skin
    # together through the full smile as well as in the resting pose.
    dz-=front*.0054*bell(a,0.,.099)*bell(z,1.627,.026)
    # Ease the upper lip into the philtrum and relax the high corner
    # of his resting smile without pulling the moustache down with it.
    dz-=front*bell(z,1.633,.009)*(.0010*bell(a,0.,.035)+.0007*math.tanh(55.*x))
    dz+=front*(.0026+.001*math.tanh(x*90.))*cheek_lift
    # The brow tapers toward the temple. Leave the inner ridge higher
    # than the upper eyelid as both travel through a blink.
    lid=bell(a,.053,.028)*bell(z,1.729,.010)
    dz+=front*(socket*(.072*(a-.053)-.205*(z-1.716))-.0026*lid+
               brow*(-.0009-.036*(z-1.745)-.0007*math.tanh(x*96.)+.0012*bell(a,.073,.022)))
    # Let the inner ends of the brows sit level, especially in the
    # downcast reading pose where the arch projects over the lid.
    dz+=front*.0019*glabella
    # Lower the brow and the flesh between the lid crease and arch.
    # Both open and closed eye surfaces pass through this same volume.
    dz-=front*.0076*bell(a,.054,.062)*bell(z,1.751,.017)
    dz+=front*.0008*bell(a,.054,.031)*bell(z,1.707,.008)
    # The crease dips toward each canthus and fades into the temple.
    # Shape the fold and its moving surface in the same coordinates.
    if .023<a<.082 and 1.714<z<1.757:
        t=(a-.0525)/.028
        arc=max(0.,1.-t*t)
        top=1.716+math.copysign(.001,x)+.001*t+.0016*arc+.0127*arc**.74*(1.-.11*t)
        fold=top+.005+.002*arc
        dy+=front*arc*(.00058*bell(z,fold-.0036,.0024)-.00095*bell(z,fold,.002))
    # The helix leans back above the attachment of the lobe. Include
    # the small hoops and stud in the same change of coordinates.
    ear=bell(a,.144,.028)*bell(y,.001,.035)*bell(z,1.684,.056)
    dx+=.041*x*ear
    dy-=(.004+.20*(z-1.684))*ear
    dz+=.15*(z-1.689)*ear
    # Broader, flatter crown with a loose side part.
    dz-=.166*max(0.,z-1.795)+.006*bell(z,1.970,.060)*bell(a,0.,.100)
    return x+dx,y+dy,z+dz


def _portrait_color():
    # Temper the lip colour and add a little flush beside the nostrils.
    # Work only on the existing face so the eye layers keep their glints.
    lip_colors=[lin(c)[:3] for c in ("d4867d","e09480","a95246","763337","ac615d","c2796b")]
    rose=lin("de9585")
    for i,(x,y,z) in enumerate(verts):
        if y<.033:continue
        q=i*4
        a,h=abs(x),1.566+z
        if families[i]==.75:
            # Fine outer hairs fade into the skin beyond the arch.
            edge=bell(a,.096,.016)+.43*bell(a,.019,.010)
            for j,gain in enumerate((1.27,1.29,1.24)):
                cols[q+j]*=gain+.50*edge
        elif families[i]==1.:
            if tuple(cols[q:q+3]) in lip_colors:
                for j in range(3):
                    cols[q+j]=cols[q+j]*.61+.39*rose[j]
                continue
            cheek=bell(a,.083,.038)*bell(h,1.676,.024)
            flush=.45*cheek+bell(a,.021,.015)*bell(h,1.665,.013)
            jaw=bell(a,.065,.046)*bell(h,1.596,.030)
            shadow=bell(a,.092,.029)*bell(h,1.650,.039)
            # The fine hairs cast a soft warm shadow across the philtrum,
            # fading at the two outer corners of the upper lip.
            whiskers=bell(h,1.644,.0065)*(.67*bell(a,.021,.028)+.22*bell(a,.0,.012))
            cols[q]*=1.+.075*shadow+.018*flush-.072*jaw-.21*whiskers
            cols[q+1]*=1.+.074*shadow-.072*flush-.045*jaw-.27*whiskers
            cols[q+2]*=1.+.074*shadow-.045*flush-.012*jaw-.38*whiskers


def accent(at):
    rng=random.Random(1403)
    _brow_guides.clear()
    _whiskers.clear()
    _portrait_color()
    for side in (-1,1):
        # Fine overlapping hairs run through the centre of the
        # philtrum. The ends fan outward and thin at the corners.
        start=len(verts)
        for j in range(78):
            t=(j+rng.random())/78
            t+=.008*sin(t*51.+side)*min(1.,40.*t,40.*(1.-t))
            x=-.00065+.047*t
            z=1.650-.0015*t*t+.0020*sin(3.3*t)+.0015*side*t+rng.uniform(-.0031,.0031)
            length=rng.uniform(.0088,.015)*(.88+.077*sin(t*pi)-.22*t*t)
            reach=.0102*t+rng.uniform(-.0032,.0032)
            width=(.72+.19*sin(t*pi)**.53-.21*t*t)*rng.uniform(.00051,.00085)
            strand=[]
            for h,d in [(0.,.00012),(.38,.00091),(.77,.00171),(1.,.00149)]:
                sweep=reach*h**1.33+.0012*sin(pi*h)*sin(j*1.71)
                strand.append(at(side*(x+sweep),z-length*h+.0017*t*h**2,d))
            tube(tint("b98a61",rng.uniform(.54,1.42)),strand,
                 [.00008,width,width*.61,.00004],5)
        _whiskers.update(range(start,len(verts)))
        # Broad feathered brows. The inner hairs point up toward the centre
        # and the tail sweeps out along the high edge of the orbital rim.
        for j in range(61):
            u=j/60.
            x=.008+.082*u
            base=1.744+.0079*sin((u-.13)*pi)+(.0026 if side==1 else 0)-.006*u**4
            span=.0016+.007*(1.-u**2.3)*min(1.,.17+u*9.)
            blade=.00091*min(1.,.16+u*8.)*(1.-.64*u**3)
            dx=.002+.013*sin(.5*pi*u)+rng.uniform(-.002,.002)
            dz=span*rng.uniform(.62,1.30)
            tuft=[at(side*(x+dx*t),base+dz*(2*t-1)+.002*sin(pi*t),d)
                  for t,d in [(0.,.001),(.36,.0039),(.71,.004),(1.,.0017)]]
            first=len(verts)
            tube(tint("694937",rng.uniform(.88,1.92)),tuft,[.0001,blade,blade*.69,.00008],4)
            # Match the shared brow's animation guide along the orbital
            # slope, so the outer hairs travel with the brow on a glance.
            for i,(bx,_,bz) in enumerate(tuft):
                bottom=shape(*at(bx,bz-.003))
                top=shape(*at(bx,bz+.003))
                slope=(bottom[1]-top[1])/(top[2]-bottom[2])
                for j0 in range(4):_brow_guides[first+4*i+j0]=(2.,-3.+slope)
        # A pair of sleepers at the lobe, with a tiny higher stud.
        for j in range(2 if side<0 else 1):
            path=[]
            for i in range(19):
                a=i*pi/9
                path.append((side*(.141+.003*j+.003*sin(a)),.006+.013*sin(a)-.006*j,
                             1.653+.006*j+(.012-.001*j)*cos(a)))
            tube(chrome,path,.00211,7)
        ball(chrome,(.149*side,.021,1.68),(.0034,.0031,.0034),n=9,m=5)
    # A small wire curves under the right alar wing and into the nostril.
    nostril=[(.022,1.671,.000),(.024,1.669,.002),(.024,1.665,.005),
             (.023,1.661,.008),(.021,1.658,.012),(.018,1.658,.013),
             (.016,1.660,.010),(.016,1.663,.000)]
    tube(chrome,[at(x,z,d) for x,z,d in nostril],.00152,8)


def _hair_envelope(p):
    # Roll the fringe into the crown. The front recedes faster than
    # the temples above brow height and the nape tucks toward the neck.
    x,y,z=p
    rear=max(0.,min(1.,(-y-.024)/.072))
    low=rear*bell(z,1.588,.068)
    x*=1.-.154*low
    y+=.016*low
    z+=.009*low
    high=max(0.,min(1.,(z-1.742)/.127))
    high=high*high*(3.-2.*high)
    # A soft radial limit leaves fine curls visible over the larger
    # masses without letting a tip stick out beyond the silhouette.
    radius=sqrt(x*x+y*y)
    outside=radius-(.160-.025*high+.020*rear)
    over=.5*(outside+sqrt(outside*outside+.000055))
    fade=max(0.,min(1.,(z-1.734)/.05))
    scale=fade*over/max(.01,radius)
    x*=1.-.40*scale
    y*=1.-(.62-.34*rear)*scale
    z-=.24*over*fade
    # Soften the few free tips that stand above the crown.
    peak=z-1.942+.94*x*x+.62*y*y
    z-=.26*(peak+sqrt(peak*peak+.000085))
    return (x,y,z)


def _ringlet(points,widths,color,seed,normal,depth=.83,steps=2,ribs=2):
    # Relax the guide at bends before sweeping the hair. A transported
    # frame keeps the strands on the same side through the return curl.
    knots=list(map(Vector,points))
    # Tuck the low twists behind the earlobe and into the nape. Keeping
    # the fine ends in this envelope prevents stray hanging side locks.
    for p in knots:
        # Carry volume down behind the ear, keeping the hair clear of
        # the high collar when he leans in to read.
        trail=bell(p.z,1.658,.079)*max(0.,min(1.,(-p.y-.025)/.071))
        p.x*=1.+.22*trail
        p.y-=.008*trail
        p.z-=.009*trail
        # Narrow the temple in front of the ear. The short sideburns
        # are modelled separately from the weight of the longer curls.
        temple=bell(p.y,.046,.055)*bell(p.z,1.757,.055)*bell(abs(p.x),.168,.052)
        p.x*=1.-.080*temple
        p.z+=.006*temple
        if p.z>=1.729 or p.y>.024:continue
        low=max(0.,min(1.,(1.729-p.z)/.090))
        low=low*low*(3.-2.*low)
        side=max(0.,min(1.,(abs(p.x)-.051)/.091))
        p.x*=1.-.174*side*low
        p.y-=.016*side*low
        p.z+=.016*low*side
    smooth=[knots[0]]+[(knots[i-1]+knots[i]*4+knots[i+1])/6.
                       for i in range(1,len(knots)-1)]+[knots[-1].lerp(knots[-2],.23)]
    path=spline_samples(smooth,steps)
    sizes=spline_samples(widths,steps)
    count=12 if ribs>1 else 6
    rings=[]
    up=Vector((0.,0.,1.))
    last=None
    for i,p in enumerate(path):
        t=i/(len(path)-1)
        lo=path[max(i-1,0)]
        hi=path[min(i+1,len(path)-1)]
        direction=(hi-lo).normalized()
        if last is None:
            axis=Vector(normal).cross(direction)
            if axis.length<.001:axis=direction.orthogonal()
            axis.normalize()
        else:
            axis=last.rotation_difference(direction)@axis
        other=direction.cross(axis).normalized()
        last=direction
        r=max(.00012,sizes[i])
        if i and i<len(path)-1:
            # Ease the section into a turn so the short inside arc
            # doesn't fold over itself or cast a sharp black crescent.
            bend=((hi-p).normalized()-(p-lo).normalized()).length
            limit=.40*((p-lo).length+(hi-p).length)/max(.001,bend)
            r=min(r,max(.61*r,limit))
        # Each section is a folded fan of hair. Turn the wide face
        # toward the scalp, gradually rolling as the lock unfurls.
        roll=.40*sin(5.9*t+seed*.87)+.13*sin(11*t+seed)
        flat=axis*cos(roll)+other*sin(roll)
        edge=direction.cross(flat)
        r*=1.-.49*t**3
        depth_here=depth*(.91+.08*sin(7*t+seed))
        azimuth=.5+.4*math.atan2(direction.y,direction.x)/pi
        outer=(p-Vector((0.,-.012,1.765))).normalized()
        p=p+edge*(r*.16*sin(t*13+seed))
        ring=[]
        for j in range(count):
            angle=j*2*pi/count
            a,b=cos(angle),sin(angle)
            ridge=cos(4*angle+.17*seed+.61*t)
            fold=.14*(a*a-.4)+.052*ridge*(1.-a*a)+.091*a*sin(8*t+seed)
            outward=flat*(a*.97)+edge*(depth_here*b+fold)
            scale=1.+.048*ridge+.09*sin(angle+seed+4.2*t)
            high=max(0.,outward.dot(outer))
            light=.80+.12*high+.12*sin(pi*t)+.082*ridge+.035*up.dot(outward)
            strand=(1.+a)*2.60*ribs+.17*sin(3*t+seed)
            ring.append(V(_hair_envelope(p+outward*(scale*r)),tint(color,light),
                          .75+.10*direction.z,(strand,azimuth)))
        rings.append(ring)
    stitch(rings)


def haircut():
    rng=random.Random(826)
    fuzz=random.Random(8251)
    # A cropped base at the temples with an extended nape behind the ear.
    rings=[]
    for i in range(17):
        t=max(0.,(i-1)/15)
        ring=[]
        for j in range(60):
            a=j*pi/30
            c,s=cos(a),sin(a)
            edge=1.741+.058*max(0.,s)-.142*max(0.,-s)**1.1
            edge+=.009*cos(9*a+.2)+.004*sin(17*a+.4)
            z=edge+(1.944-edge)*t
            rise=max(0.,(z-1.811)/.133)
            radius=(.172-.024*max(0.,1.777-z)**2/.19**2)*sqrt(max(.0004,1.-rise*rise))
            flow=cos(13*a-12*t)+.47*sin(23*a+7*t)
            radius+=.0071*flow*(1.-t)
            radius-=.016*bell(z,1.755,.050)*c**6
            if i==0:radius-=.046;z+=.003
            if i==1:radius-=.019;z+=.006
            ring.append(V(_hair_envelope((radius*c,radius*s-.009+.012*max(0.,s),z)),
                          tint(hair,.81+.14*flow),.75,(15*a,.5+.4*sin(a))))
        rings.append(ring)
    stitch(rings)
    for side in (-1,1):
        for j in range(9):
            depth=.003*(j-4.)
            tip=1.705+.005*sin(5*j+side)+.004*abs(j-4)
            _ringlet([(side*.122,.082+depth,1.804),(side*.133,.066+depth,1.763),
                  (side*.146,.052+depth,1.737),(side*.144,.049+depth,tip+.008),
                  (side*.132,.044+depth,tip)],
                 [.006,.008,.007,.004,.0002],tint(hair,.98+.22*cos(j*3.5)),23+j,(side,.32,0),.68,3,1)

    def bunch(path,widths,n,seed,front=False):
        # Each curl splits into a finer neighbouring twist. Keep its
        # separation proportional to the width, rejoining near the tips.
        path=list(map(Vector,path))
        tone=rng.uniform(.99,1.56)
        broad=.93+.14*sin(seed*2.36)+.08*sin(seed*1.73)
        if not front and path[2].z>1.804:broad*=.87
        widths=[w*broad*(1.+.12*sin(seed+6.2*i/len(path))) for i,w in enumerate(widths)]
        _ringlet(path,widths,tint(hair,tone),seed,n,.71+.11*cos(seed*2.81),3 if front else 2)
        wisps=3 if front else 2
        for part in range(wisps):
            strand=[]
            for j,p in enumerate(path):
                t=j/(len(path)-1)
                along=(path[min(j+1,len(path)-1)]-path[max(j-1,0)]).normalized()
                normal=(p-Vector((0.,-.013,1.76))).normalized()
                across=normal.cross(along)
                angle=(5.3+1.11*part)*t+seed+part*2.2
                offset=widths[j]*.87+.006*sin(pi*t)
                strand.append(p+offset*(across*sin(angle)+normal*(.64+.34*cos(angle))))
            strand[-1]=strand[-1].lerp(strand[-2],.42)
            _ringlet(strand,[w*(.44,.24,.12)[part] for w in widths],
                     tint(hair,tone*(1.10+.13*part)),seed+part,n,.78,2,1)
        # Short, tapering flyaways leave the surface of a curl, turn
        # across the grain and sink into a different part of the clump.
        if path[2].z<1.790:return
        for w in range(2 if front or path[2].z>1.86 else 1):
            j=fuzz.randrange(2,len(path)-3)
            point=path[j]
            normal=(point-Vector((0.,-.013,1.76))).normalized()
            across=normal.cross(path[j+1]-path[j-1]).normalized()
            along=across.cross(normal)
            phase=fuzz.uniform(0.,2*pi)
            length=fuzz.uniform(.027,.055)
            reach=widths[j]+fuzz.uniform(.009,.022)
            twist=fuzz.uniform(.006,.015)
            pathlet=[]
            for m in range(7):
                t=m/6.
                spin=phase+5.4*t
                height=reach*sin(pi*t)**.77+.004*cos(spin)
                pathlet.append(point+normal*height+across*(twist*sin(spin))+
                               along*(length*(t-.5)+.008*cos(spin)))
            size=fuzz.uniform(.00082,.00183)
            _ringlet(pathlet,[size*v for v in (.25,.97,1.,.89,.66,.32,.035)],
                     tint(hair,fuzz.uniform(1.26,2.04)),seed+w,normal,.96,2,1)

    # Lay small interlocking curls across the exposed part of the crown.
    # The crown light now breaks over curls instead of the smooth scalp.
    for j in range(19):
        a=.19+j*2.4
        r=.127*sqrt((j+.4)/19)
        point=Vector((r*cos(a),r*sin(a)+.008,1.945-2.34*r*r))
        normal=Vector((5*point.x,5*point.y,1.)).normalized()
        tangent=Vector((-sin(a),cos(a),0.))
        path=[]
        for m in range(8):
            t=m/7.
            arc=5.6*t+.85*j
            path.append(point+tangent*(.078*(t-.5)+.009*sin(arc))+
                        normal.cross(tangent)*(.019*cos(arc))+
                        normal*(.024*sin(pi*t)-.012+.005*sin(arc)))
        _ringlet(path,[.003,.009,.013,.012,.009,.007,.003,.00012],
                 tint(hair,1.15+.25*sin(j)),j,normal,.88,2,1)

    # Wind compact, flattened curls up from the nape and across the crown.
    # The helix radius falls off toward the free tips and shrinks at the ear.
    up=Vector((0,0,1))
    layers=[(8,.041,1.930,1.27),(14,.102,1.907,.86),(19,.149,1.869,.49),
            (20,.170,1.816,.17)]
    count=0
    for row,(num,r,z,pitch) in enumerate(layers):
        for j in range(num):
            a=(j+.42*row+rng.uniform(-.23,.23))*2*pi/num
            c,s=cos(a),sin(a)
            if row==3 and s>.72:continue
            radial=Vector((c,s,0))
            normal=radial*cos(pitch)+up*sin(pitch)
            side=up.cross(radial)
            down=radial*sin(pitch)-up*cos(pitch)
            tilt=rng.uniform(-1.12,1.24)
            across=side*cos(tilt)-down*sin(tilt)
            fall=down*cos(tilt)+side*sin(tilt)
            origin=Vector((0.,-.011,z+rng.uniform(-.015,.015)))+radial*(r+rng.uniform(-.007,.006))
            radius=rng.uniform(.011,.027)
            phase=rng.uniform(-pi,pi)
            angle=rng.choice([-1,1])*rng.uniform(5.1,8.1)
            size=rng.uniform(.84,1.13)
            path=[]
            for i in range(10):
                t=i/9
                swing=phase+t*angle
                u=radius*(sin(swing)+.19*cos(swing*2))
                v=radius*.54*cos(swing)+.081*(t-.49)
                h=-.033*(1-t)**3+.018*sin(pi*t*.94)+.008*cos(swing+.32)-.017*t**4
                p=origin+size*(u*across+v*fall+h*normal)
                if p.y>.067 and p.z<1.767:
                    p=Vector((p.x,p.y,1.767+.006*cos(swing)))
                path.append(p)
            widths=[w*size for w in (.008,.023,.026,.026,.023,.019,.015,.010,.005,.0002)]
            bunch(path,widths,normal,count)
            count+=1

    # Interlock the lower curls. Each starts beneath the crown and curls
    # outward behind the ear, diving back into the next layer at its tip.
    for j in range(21):
        a=.14-(pi+.28)*j/20
        c,q=cos(a),sin(a)
        radial=Vector((c,q,0))
        tangent=up.cross(radial)
        h=1.832+rng.uniform(-.023,.012)
        end=1.688-.097*(-min(0.,q))**.62+rng.uniform(-.019,.012)
        across=1 if j%2 else -1
        # The fuller curls below the occipital ridge turn back on
        # themselves. Offset their turns so the tips break the outline.
        curl=.5+.5*sin(j*4.71+.25)
        sweep=.018*sin(j*2.399)
        for band in range(2):
            pts=[]
            for i in range(11):
                t=i/10
                phi=t*pi*(2.6+curl)+.86*band+1.42*j
                wave=(.018+.013*curl)*sin(phi)*across+sweep*t
                v=-.025*cos(phi)+.012*band-.004
                z=h+(end-h)*t+.022*cos(phi)*t*t-.012*band
                r=.144+.024*sin(pi*t)-.008*cos(2*phi)+.012*band
                r-=.022*abs(c)**4-.017*t*abs(q)
                r-=.025*t**4+.012*band*t**2
                z+=.014*t**3*band
                if not band:v*=.46
                pts.append(Vector((0.,-.021,z))+radial*(r+v*.34)+tangent*(wave+(.023*band-.011)))
            if band:
                _ringlet(pts,[.001,.008,.009,.010,.009,.008,.008,.007,.005,.003,.0002],
                     tint(hair,rng.uniform(1.19,1.90)),j,radial,.79,2,1)
            else:
                bunch(pts,[.009,.023,.025,.024,.022,.020,.018,.016,.013,.007,.0002],radial,count+j)

    # A short return layer tucks sideways into the nape. Broad roots
    # hide the edge of the cap between the longer, twisting locks.
    for j in range(13):
        a=-.22-(pi-.44)*j/12
        radial=Vector((cos(a),sin(a),0))
        tangent=up.cross(radial)
        side=1. if j%3 else -1.
        h=1.715+.053*cos(a)**2+.013*sin(j*1.82)
        pts=[]
        for i in range(9):
            t=i/8
            phi=t*pi*2.5+.88*j
            bend=.038*(t-.5)+.022*sin(phi)
            reach=.139+.023*sin(.94*pi*t)-.008*cos(phi)-.018*t**4
            height=h-.119*t+.016*cos(phi)+.035*t*cos(a)**2
            pts.append(Vector((0.,-.023,height))+radial*reach+tangent*(side*bend))
        _ringlet(pts,[.006,.019,.022,.022,.020,.017,.011,.006,.0002],
             tint(hair,.85+.23*sin(5*j)),j,radial,.79,2,1)
    # Hook the last few locks across the bottom edge rather than
    # leaving a rectangular gap above the neck when the head pitches.
    for side in (-1,1):
        for j in range(3):
            tail=[(.084,-.132,1.708),(.078,-.159,1.674),(.044,-.181,1.651),
                  (.015,-.17,1.625),(.029,-.166,1.596),(.056,-.169,1.592),
                  (.065,-.18,1.614),(.055,-.184,1.624)]
            path=[(side*(x-.038*j),y+.008*cos(i+2*j),z+.008*sin(2*j+side)-.009*j)
                  for i,(x,y,z) in enumerate(tail)]
            _ringlet(path,[.007,.015,.017,.015,.012,.007,.004,.0002],
                 tint(hair,.89+.19*j),37+j,(0,-1,0),.72,2,2)

    # The forehead curls cross each other, revealing skin in staggered
    # windows above the brows. The outer ringlets turn up at each temple.
    fringe=[
        [(-118,53,850),(-140,78,824),(-162,62,810),(-169,49,783),(-159,54,756),(-138,68,744),(-138,87,751),(-146,88,762)],
        [(-106,61,851),(-106,107,831),(-123,123,814),(-131,120,788),(-123,128,768),(-106,130,760),(-92,121,765),(-87,111,778)],
        [(-42,126,892),(-73,142,863),(-92,160,830),(-74,158,811),(-78,157,793),(-94,150,785),(-109,136,786),(-125,116,775)],
        [(-94,118,886),(-117,143,868),(-103,151,844),(-84,170,838),(-82,179,819),(-99,166,803),(-120,157,812),(-114,145,824)],
        [(-13,114,895),(-23,163,862),(-57,176,839),(-68,167,807),(-48,165,793),(-33,163,780),(-38,150,764),(-56,143,758)],
        [(-49,114,887),(-22,146,862),(-4,161,840),(-16,170,808),(-37,174,802),(-50,167,816),(-60,148,827),(-76,140,830)],
        [(9,114,895),(1,157,864),(-13,166,831),(4,171,802),(19,167,790),(17,159,770),(5,154,762),(-11,144,767)],
        [(19,94,894),(48,136,863),(37,169,835),(17,182,821),(8,181,798),(24,174,779),(30,157,768),(26,144,769)],
        [(79,91,866),(50,127,842),(42,154,811),(54,164,794),(70,160,784),(75,148,767),(65,132,752),(52,124,754)],
        [(97,81,860),(86,114,842),(66,142,822),(64,161,801),(86,159,781),(102,143,788),(108,130,780),(101,125,769)],
        [(137,33,844),(133,84,818),(113,121,793),(109,133,780),(129,108,765),(153,97,767),(157,77,749),(149,69,741)]]
    for j,points in enumerate(fringe):
        fall=.013 if j==6 else .0
        path=[(.001*x,.001*y,1.004+.001*z+.006*sin(2.1*j)-fall*i/7)
              for i,(x,y,z) in enumerate(points)]
        bunch(path,[.009,.022,.021,.017,.011,.007,.0037,.0002],(path[0][0]*6,1,.28),j,True)
        # A looser, fine curl escapes the layer over the brow.
        strand=[]
        for i,p in enumerate(path):
            t=i/7.
            strand.append(Vector(p)+Vector((.014*cos(7*t+j),.010+.007*sin(7*t)-.013*t**3,.008*sin(6*t+j))))
        _ringlet(strand,[.002,.007,.008,.007,.005,.003,.001,.00014],tint(hair,1.43),j,(0,1,.2),.73,3,1)
    # A sideways curl just under the part overlaps the ends of the
    # two broad locks above the right temple.
    arc=[(.082,.097,1.878),(.096,.155,1.853),(.073,.183,1.851),
         (.049,.182,1.836),(.058,.179,1.814),(.080,.177,1.817),
         (.082,.180,1.830),(.072,.182,1.834)]
    bunch(arc,[.006,.015,.017,.014,.010,.006,.002,.0002],(.32,1,.15),17,True)
    # Finer free ringlets across his forehead. A small gap on the
    # left lets the eyebrow arch show through when he looks down.
    loose=[
        [(-67,151,810),(-80,159,808),(-102,151,796),(-110,155,779),(-102,149,764),(-88,139,763),(-83,130,774),(-90,121,787)],
        [(-61,144,832),(-53,173,811),(-29,177,810),(-21,166,792),(-38,160,777),(-36,151,759),(-19,144,749),(-12,146,759)],
        [(11,157,814),(26,178,807),(34,171,792),(24,162,779),(9,157,783),(2,168,796),(-4,173,806),(-16,170,807)],
        [(67,138,823),(48,169,805),(63,170,788),(89,151,789),(94,147,770),(85,139,756),(71,139,755),(65,143,766)]]
    for j,points in enumerate(loose):
        path=[(.001*x,.001*y,1.011+.001*z) for x,y,z in points]
        _ringlet(path,[.002,.007,.009,.008,.006,.004,.002,.00009],tint(hair,1.30+.14*j),j,(0,1,.18),.76,3,1)

    # Side locks sweep back over the temple, with a few thin hooked tips
    # breaking across the ear. The lower section nests against the neck.
    side_locks=[
        [(117,64,817),(141,75,800),(161,66,768),(160,38,743),(148,34,731),(140,49,723),(147,51,717)],
        [(137,27,818),(163,46,799),(174,29,777),(166,4,759),(151,-13,755),(149,-11,740),(143,4,741)],
        [(134,-29,812),(157,-8,796),(172,-12,773),(159,-43,749),(153,-54,723),(155,-46,710),(154,-33,712)],
        [(123,-52,776),(141,-64,757),(146,-79,733),(134,-73,700),(145,-50,679),(144,-52,654),(129,-67,643)],
        [(108,-81,755),(138,-93,710),(136,-82,674),(116,-73,646),(117,-91,621),(126,-110,615),(117,-128,632)],
        [(109,-75,699),(119,-64,676),(104,-74,643),(98,-86,624),(87,-98,609),(75,-106,608),(64,-112,618)]]
    for side in (-1,1):
        for j,pts in enumerate(side_locks):
            path=[(.001*x*side,.001*y,1.+.001*z+.005*sin(j+side)+(.014 if j<3 else 0.)) for x,y,z in pts]
            bunch(path,[.007,.019,.023,.020,.013,.009,.0002],(side,.02,0),j)


def _stripe_rows(a,sleeve):
    """Follow continuous courses of yarn, including their original wrinkles."""
    # The body and upper sleeves are stitched elliptical sections. Sample
    # the unstrained height once per course, then add a tight pair of rows
    # at each colour change. This avoids a fuzzy gradient or a level cut
    # across a fold. The stripe sits higher on the short outer sleeve.
    n=36 if sleeve else 52
    start=next(i for i,f in enumerate(a.faces) if len(f)==n)
    end=next(i for i in range(start+1,len(a.faces)) if len(a.faces[i])==n)
    lo=min(a.faces[start])
    hi=max(a.faces[end])
    rows=[list(range(i,i+n)) for i in range(lo,hi+1,n)]
    levels=[a.origin3.z+sum(a.verts[i][2] for i in row)/n for row in rows]
    bands=(1.212,1.238,1.298) if sleeve else (1.178,1.205,1.272)
    cuts=[next(j for j,h in enumerate(levels) if h>=edge) for edge in bands]
    strip=[]
    heights={}
    for k,row in enumerate(rows):
        h=levels[k]
        if k in cuts:
            for t in (.414,.586):
                seam=[]
                level=levels[k-1]*(1.-t)+h*t
                for u,v in zip(rows[k-1],row):
                    p=Vector(a.verts[u]).lerp(Vector(a.verts[v]),t)
                    color=tuple(a.cols[4*u+j]*(1.-t)+a.cols[4*v+j]*t for j in range(4))
                    seam.append(a.V(p+a.origin3,color,.25))
                    heights[seam[-1]]=level
                strip.append(seam)
        strip.append(row)
        for i in row:heights[i]=h
    del a.faces[start:end+1]
    if sleeve:
        # Roll the flat top of the sleeve into the shoulder instead of
        # leaving a capped oval above the raglan seam as the arm turns.
        last=strip[-1]
        center=sum((Vector(a.verts[i]) for i in last),Vector((0.,0.,0.)))/n
        for angle in (.39,.78,1.17,1.51):
            cap=[]
            for i in last:
                p=center.lerp(Vector(a.verts[i]),cos(angle))
                p.z+=.009*sin(angle)
                p.x-=math.copysign(.013*sin(angle),a.origin3.x)
                cap.append(a.V(p+a.origin3,tuple(a.cols[4*i:4*i+4]),.25))
            strip.append(cap)
    # Turn piping ends under the knit. Stitch tubes have pentagonal
    # sleeve caps or a seven-sided cap along the diagonal chest panel.
    for cap in a.faces:
        if len(cap)!=(5 if sleeve else 7):continue
        tip=sum((Vector(a.verts[i]) for i in cap),Vector((0.,0.,0.)))/len(cap)
        tip+=a.origin3
        if sleeve:
            if tip.z<1.47 or min(cap)<hi:continue
            direction=-1
        else:
            if tip.z<1.431 or not .091<abs(tip.x)<.108:continue
            direction=1
        for j,tuck in enumerate((1.,.48,.12)):
            rail=[i+direction*j*len(cap) for i in cap]
            if min(rail)<0 or max(rail)>=len(a.verts):continue
            mid=sum((Vector(a.verts[i]) for i in rail),Vector((0.,0.,0.)))/len(cap)
            for i in rail:
                p=Vector(a.verts[i]).lerp(mid,.76*tuck)
                p.z-=.006*tuck
                p.y-=math.copysign(.008*tuck,tip.y)
                a.verts[i]=tuple(p)
    a.stitch(strip)
    # Position the dye change precisely between the new rows.
    transitions=[(levels[j-1]+levels[j])*.5 for j in cuts]
    forest=a.lin('516141')
    moss=a.lin('57694c')
    charcoal=a.lin('353443')
    bottom,mid,top=transitions
    def yarn(i,z):
        h=heights.get(i,z)
        if h>=top:return forest
        if bottom<=h<mid:return moss
        return charcoal
    return yarn


def _style_torso(a):
    """Brushed merino, inset shoulder panel and a fitted collar lining."""
    from mathutils.bvhtree import BVHTree
    yarn=_stripe_rows(a,False)
    ground=a.lin(a.shirt)[0]
    cloth=BVHTree.FromPolygons(a.verts,a.faces)
    def on_body(x,z,side=1,lift=.0032):
        # Sample the posed weave itself so the topstitch sits on the ridges.
        point=cloth.ray_cast(Vector((x,.45*side,z))-a.origin3,Vector((0,-side,0)),.45)[0]
        if point is None:
            raise ValueError("Quarter zip pattern misses chest at "+str((x,z)))
        return point+a.origin3+Vector((0,lift*side,0))

    # Tone-on-tone shoulder facing with a brushed nap and shaped shoulder
    # darts. Pull the squeeze at the waist to one side, relaxing the back.
    trouser_dye=a.lin(a.pants)
    for i,local in enumerate(a.verts):
        x,y,z=Vector(local)+a.origin3
        band=bell(z,1.068,.091)
        front=1. if y>0 else -1.
        line=1.349+.032*(abs(x)/.19)**1.7 if y<0 else 1.404+.09*abs(x)
        q=4*i
        dye=a.cols[q:q+3]
        # The seat liner moves with the waist, but belongs to the trousers.
        if z<.98 and abs(dye[2]*trouser_dye[0]-dye[0]*trouser_dye[2])<.000001:
            # The top of the rise is shaded by the overhanging ribbing.
            # Keep its central panel continuous with both pressed legs.
            lift=1.39+.42*bell(y,.122,.055)*bell(z,.892,.095)
            for j,gain in enumerate(_WORSTED):
                a.cols[q+j]*=gain*lift
            a.families[i]=.25
            continue
        # Deepen the drape of the silver curb links over the ivory tee.
        # Pick up a sharp glint where each one rolls toward the light.
        if z>1.466 and y>.118 and tuple(dye)==a.lin(chrome)[:3]:
            dip=max(0.,1.-(x/.078)**2)
            z-=.019*dip
            y+=.0095*dip
            a.verts[i]=tuple(Vector((x,y,z))-a.origin3)
            sheen=.71+.38*math.tanh((y-.127-.0275*dip)*510.)
            a.cols[q:q+3]=a.tint('e8edf0',sheen)[:3]
            a.families[i]=.125
            continue
        if dye[2]>1.4*dye[0] and dye[2]<.25:
            yoke=max(0.,min(1.,(z-line+.006)*83.))
            broad=bell(z,1.232,.298)
            # Cut the facing across the grain. Keep the collar lining,
            # waistband and side inserts darker than the back.
            facing=yoke*(1. if y<0 else .48)*(1.-.81*bell(z,1.547,.055))
            underarm=bell(abs(x),.197,.048)*bell(z,1.25,.135)
            border=bell(z,.967,.026)
            grain=.088*cos(145*x+3*cos(15*z))+.063*sin(223*z-7*x)
            value=min(2.36,dye[0]/ground)*(1.+broad*grain-.29*underarm-.38*border)
            color=yarn(i,z)
            for j,gain in enumerate((.52,.68,.83)):
                a.cols[q+j]=color[j]*value*(1.+facing*gain)
            a.families[i]=.25
        if .917<z<1.275:
            # The ivory underlayer tucks into the dark ribbed edge.
            if min(dye)>.5 and z<.972:
                angle=math.atan2(y,x)
                z+=.004+.007*sin(3*angle-.4)+.003*cos(6*angle)+.009*(x/.24)**4
                tuck=max(0.,min(1.,(z-.932)/.028))
                x*=.954-.081*tuck
                y*=.945-.079*tuck
                a.families[i]=.25
            else:
                x*=1.-.059*band
                y*=1.-.035*band
                # Ease the pile up over the ribbing without erasing the
                # diagonal folds which pull towards each hip.
                gather=bell(z,1.038,.049)
                x-=math.copysign(.81*max(0.,abs(x)-.214)*gather,x)
                y-=math.copysign(.57*max(0.,abs(y)-.155)*gather,y)
                # Break up the former horizontal stack of folds.
                gathers=.018*bell(z,1.119+.29*x,.023)-.011*bell(z,1.14+.29*x,.011)
                y+=front*gathers*bell(x,-.035,.131)
                z+=.011*band*sin(16.*x+z*18.)
            a.verts[i]=tuple(Vector((x,y,z))-a.origin3)

    # Stand collar with a contrasting facing, knit cords and short
    # buttonhole stitches. Sample the existing bevel around the neckline.
    def collar(i,upper):
        w,d,z,opening=(.141,.117,1.568,.68) if upper else (.126,.106,1.524,.54)
        angle=opening+(2*pi-2*opening)*i/44
        corner=abs(i/22-1.)**9
        return Vector((sin(angle)*w,cos(angle)*d+.042*corner,z-.035*corner+.008*sin(3*angle)))
    upper=[collar(i,True) for i in range(45)]
    lower=[collar(i,False) for i in range(45)]
    def facing(i,v,lift):
        f=min(43,int(i))
        u=i-f
        p=lower[f].lerp(lower[f+1],u).lerp(upper[f].lerp(upper[f+1],u),v)
        return p+Vector((p.x,p.y,0.)).normalized()*lift
    for t,r,dye in [(.24,.0026,'242d22'),(.32,.0012,'849376'),(.85,.0014,'c1cbbb')]:
        a.tube(dye,[facing(i,t,.002) for i in range(45)],r,5)
    for j in range(88):
        f=j*.5+.2
        a.tube('849979',[facing(f,.36,.001),facing(f,.8,.001)],.0011,4)
    # Double-bound crew neck peeking through the open stand collar.
    for z0,d,r,col in [(1.495,.134,.0019,'bea899'),(1.499,.133,.0031,'efe4ce')]:
        a.tube(col,[(.078*t,d-.011*t*t,z0+.011*t*t)
                   for t in (j/14 for j in range(-14,15))],r,6)
    # Raised cord along the yoke. A folded edge on each dart tapers
    # into the knit at mid-back, shaded by the original inset seam.
    path=lambda x:1.349+.032*(abs(x)/.19)**1.7
    edge=[on_body(i*.009,path(i*.009)+.005,-1,.003) for i in range(-20,21)]
    a.tube('a1b094',edge,[.0018]+[.0035]*39+[.0018],6)
    for i in range(-18,19):
        x=i*.009
        a.tube('c4ceb6',[on_body(u,path(u)+.014,-1,.003) for u in (x-.0025,x+.0025)],.0011,4)
    for side in (-1,1):
        dart=[on_body(side*(.113-.037*i/15),1.352-.144*i/15,-1,.002) for i in range(16)]
        a.tube('738368',dart,[.0048-.0045*(i/15)**2 for i in range(16)],6)
    # Narrow chest welt, herringbone bar tacks and a matching suede pull.
    for dz,dye,r in [(-.006,"222642",.005),(.0,"11142a",.003),(.005,"68748c",.00145)]:
        a.tube(dye,[on_body(-.066-.008*i,1.335+.0014*i+dz) for i in range(13)],r,6)
    for i in [0,12]:
        x=-.066-.008*i
        z=1.335+.0014*i
        a.tube('85624d',[on_body(x,z-.008),on_body(x,z+.009)],.0028,5)
        a.ball(chrome,on_body(x,z,1,.006),(.0024,.0019,.0024),n=7,m=4)
    # A satin-stitched terminal mark echoes the laptop's lid. The wider
    # back version remains readable from the chase camera.
    for side in [-1,1]:
        x0=.0 if side<0 else .124
        z0=1.416 if side<0 else 1.359
        size=2.08 if side<0 else 1.18
        for coords in [[(.016,.01),(.005,.0),(.016,-.010)],[(-.002,-.009),(-.017,-.009)]]:
            edge=[on_body(x0+u*side*size,z0+v*size,side,.005) for u,v in coords]
            a.tube('1f334d',[p+Vector((.001,-.004*side,-.002)) for p in edge],.0035*size,6)
            a.tube('b2e3e2',edge,.0027*size,7)
    # Fine collar-to-zip tape on the exposed top edge.
    for side in (-1,1):
        a.tube('434961',[on_body(.014*side,1.30+.008*i,1,.003) for i in range(12)],.0021,5)


_WORSTED=(1.89,1.98,1.42)


def _tailor(a,upper):
    """Worsted trousers with slant pockets, rear welts and turned cuffs."""
    from mathutils.bvhtree import BVHTree
    cx=a.origin3.x
    side=1. if cx>0. else -1.
    bottom=a.faces[0][::-1]
    # Press in a narrow crease to the front. Let it open over the knee
    # and collapse into a single soft diagonal break above the shoe.
    for i,v in enumerate(a.verts):
        p=Vector(v)+a.origin3
        x,y,z=p.x-cx,p.y,p.z
        outer=side*x
        if upper:
            seat=bell(z,.856,.088)
            roll=bell(z,.797-.56*outer,.027)
            p.y+=.007*seat*bell(x,0.,.027) if y<0 else .004*roll
            p.x-=side*.004*bell(outer,.070,.024)*roll
        else:
            bend=bell(z,.226+.35*outer,.022)
            crease=bell(z,.249+.35*outer,.015)
            p.y+=(.013*bend-.009*crease)*bell(y,.077,.067)
            p.x+=x*(.033*bend-.046*crease-.047*bell(z,.315,.088))
        # Give each fold a ridge and a shaded return, strongest across
        # the flat of the thigh and shin. The rear crease ends at the seat.
        t=side*x-.003*sin(19*z)
        height=1.-.89*bell(z,.517,.063)-.87*bell(z,.169,.073)
        if y<0:height*=1.-.93*bell(z,.859,.118)
        face=height*bell(abs(y),.113,.065)
        press=face*bell(t,0.,.015)
        shade=face*bell(t,.022,.013)
        p.y+=(1. if y>0 else -1.)*(.0065*press-.002*shade)
        a.verts[i]=tuple(p-a.origin3)
        # Cool the side thread and use a softer graphite tone beneath
        # the sweater to separate the wool from the midnight knit.
        q=4*i
        factor=.39 if a.cols[q]>.14 else 1.05+.06*cos(y*95+z*31)+.41*press-.28*shade
        for j,gain in enumerate(_WORSTED):
            a.cols[q+j]*=gain*factor
        a.families[i]=.25
    if not upper:
        # Fold back the hem from the exporter's true bottom edge so the
        # cuff follows the raised vamp, with a shadow seam under its lip.
        rows=[]
        for height,ease,gain in ((.001,.0,.49),(.004,.007,1.),(.03,.011,1.31),(.034,.010,1.18),(.034,-.004,.43)):
            row=[]
            for vertex in bottom:
                p=Vector(a.verts[vertex])+a.origin3
                radial=Vector((p.x-cx,p.y-.023,0.)).normalized()
                p+=radial*ease+Vector((0.,0.,height))
                row.append(a.V(p,a.tint(a.pants,gain),.25))
            rows.append(row)
        for low,high in zip(rows,rows[1:]):
            for j in range(len(low)):
                a.faces.append((low[j-1],low[j],high[j],high[j-1]))
        for row,r,dye in [(rows[1],.0014,'565975'),(rows[-2],.0021,'444863')]:
            a.tube(dye,[Vector(a.verts[j])+a.origin3 for j in row+[row[0]]],r,5)
        return

    cloth=BVHTree.FromPolygons(a.verts,a.faces)
    def surface(angle,z,d=.002):
        n=Vector((side*sin(angle),cos(angle),0.))
        start=Vector((cx,0.,z))-a.origin3
        pt=cloth.ray_cast(start,n,.4)[0]
        return pt+a.origin3+n*d
    # Double welt with inset dark opening and a small horn stay button.
    def rear(u,dz=.0,lift=.002):
        return surface(pi-.07-.425*u,.845+.007*u+dz,lift)
    for dz,r,dye in ((-.009,.005,'535b71'),(.0,.004,'191b2a'),(.008,.0045,'616881')):
        a.tube(dye,[rear(i/10,dz) for i in range(-10,11)],r,6)
    for edge in (-1,1):
        a.tube('565875',[rear(edge,dz,.005) for dz in (-.013,.012)],.0021,5)
    button=rear(0.,-.028,.004)
    a.ball('171928',button,(.009,.003,.009),n=10,m=5)
    a.ball('666275',button+Vector((0.,-.002,0.)),(.007,.002,.007),n=10,m=5)
    a.tube('252839',[button+Vector((dx,-.004,0.)) for dx in (-.003,.003)],.0016,5)
    # Side slits, pitched towards the seat with small bar tacks.
    def slit(t,offset,lift=.003):
        return surface(.583+.748*t+.052*sin(t*pi)+offset,.908-.104*t,lift)
    for offset,r,dye in ((0.,.0048,'191a30'),(.055,.0034,'484d6a'),(-.052,.0014,'575c73')):
        a.tube(dye,[slit(i/15,offset) for i in range(16)],r,6)
    for t in (0.,1.):
        a.tube('807586',[slit(t,u,.006) for u in (-.068,.072)],.0022,6)


def _sleeve_edge(a,side,forearm):
    """A narrow folded facing from the shoulder to the wrist binding."""
    from mathutils.bvhtree import BVHTree
    cloth=BVHTree.FromPolygons(a.verts,a.faces)
    # Sample from outside so a sleeve underlay or an elbow cap can't
    # catch the cord. Match the seam angle on either side of the joint.
    def outside(z,offset,depth):
        shoulder=max(0.,(z-1.235)/.234)
        x=side*(.287-.061*shoulder**1.5)
        y=.19*(1.02-z) if forearm else -.009
        center=Vector((x,y,z))-a.origin3
        angle=-.66+.28*shoulder+.24*bell(z,.892,.106)+offset
        normal=Vector((side*cos(angle),sin(angle),0.))
        point=cloth.ray_cast(center+.2*normal,-normal,.20)[0]
        return point+a.origin3+normal*depth
    low,high,n=(.894,1.096,19) if forearm else (1.149,1.471,29)
    heights=[low+(high-low)*i/n for i in range(n+1)]
    for offset,depth,r,dye in ((0.,.001,.0059,'283031'),(.012,.005,.0027,'889780'),(-.112,.002,.0013,'788475')):
        cord=[outside(z,offset,depth) for z in heights]
        a.tube(dye,cord,[r*.42,r*.78]+[r]*(n-3)+[r*.78,r*.42],6)
    # Bind off across each side of the flexible elbow. Keeping the
    # facing out of the crease lets the wool twist with the forearm.
    for delta,col in ((.001,'324863'),(.005,'a2b6c0')):
        z=high-delta if forearm else low+delta
        a.tube(col,[outside(z,offset,.006) for offset in (-.135,-.047,.06)],.0021,5)


def _expression(a):
    # The mouth is keyed between a greeting and a resting pose. Relax
    # the cheeks and moustache on the same channel as the lip corners.
    scale=a.proportions.HEAD[a.k]
    for i,(x,y,z) in enumerate(a.verts):
        if y<.044 or z<.029 or z>.104 or a.flow_coords[i]:continue
        if i in _whiskers:a.families[i]=0.
        elif a.families[i]!=1.:continue
        lateral=abs(x)/(.823*scale)
        h=a.origin3.z+(z-.008)/(.799*scale)
        corner=bell(lateral,.053,.022)*bell(h,1.642,.018)
        cheek=bell(lateral,.067,.023)*bell(h,1.662,.019)
        down=(.0038 if i in _whiskers else .0067)*corner+.0027*cheek
        if down<.0001:continue
        depth=.0019*cheek-.0008*corner
        a.flow_coords[i]=(10.+64.*depth*.803*scale,-64.*down*.799*scale)
    for i,guide in _brow_guides.items():
        a.families[i]=.75
        a.flow_coords[i]=guide


def garment(a,part):
    if part=="Head":
        _expression(a)
    elif part=="Torso":
        _style_torso(a)
        # Scoop the front neckline a little lower so the chin clears the
        # crew as he reads. Leave the skin and the zip slider unmoved.
        for i,(x,y,z) in enumerate(a.verts):
            h=z+a.origin3.z
            if h<1.437 or y<.094:continue
            drop=.009*bell(x,0.,.086)*bell(h,1.509,.039)
            a.verts[i]=(x,y,z-drop)
    elif part.startswith(("Thigh","Shin")):
        _tailor(a,part.startswith("Thigh"))
    elif part.startswith(("Arm","Fore")):
        side=1 if part[-1]=="R" else -1
        yarn=_stripe_rows(a,True) if part.startswith("Arm") else None
        ground=a.lin(a.shirt)[0]
        charcoal=a.lin('353443')
        for i,local in enumerate(a.verts):
            x,y,z=Vector(local)+a.origin3
            if z<.827:continue
            q=4*i
            if a.cols[q+2]<1.3*a.cols[q]:continue
            a.families[i]=.25
            # Bias-cut folds collect over the cuff and relax above the elbow.
            elbow=bell(z,1.144,.107)
            stretch=.063*bell(z,1.24,.102)+.052*bell(z,.973,.066)
            pinch=bell(z,1.086+.34*y+.14*side*(x-a.origin3.x),.018)
            tuck=bell(z,1.112+.34*y+.14*side*(x-a.origin3.x),.015)
            change=1.-stretch-.046*pinch+.033*tuck
            x=a.origin3.x+(x-a.origin3.x)*change
            y*=change
            # Tuck the cut edge of the upper sleeve into the elbow fold.
            # Its outer lip otherwise sticks up when the hand rolls over.
            if part.startswith("Arm"):
                taper=.20*max(0.,min(1.,(1.132-z)/.027))
                pivot=side*.287
                x+=(pivot-x)*taper
                y+=(-.017-y)*taper
            z+=.008*elbow*sin(32*y+3*side)
            a.verts[i]=tuple(Vector((x,y,z))-a.origin3)
            # The saddle and the outward-facing sleeve have a cooler nap
            # than the inset at the elbow or the reverse of the cuff.
            outer=max(0.,side*(x-a.origin3.x)/.10)
            panel=.72*outer+.39*bell(z,1.427,.098)
            gusset=bell(z,1.122+.17*(y+.054),.036)*bell(y,-.062,.075)
            color=yarn(i,z) if yarn else charcoal
            value=a.cols[q]/ground
            value*=(1.-.26*pinch+.12*tuck-.41*bell(z,.857,.042))*(1.-.54*gusset)
            for j,gain in enumerate((.27,.33,.38)):
                a.cols[q+j]=color[j]*value*(1.+panel*gain)
        if part.startswith("Fore"):
            # Double rib binding and small hand-finished cuff tabs.
            x=a.origin3.x
            for z,dye in [(.835,'64697c'),(.842,'434b68'),(.886,'15182c')]:
                a.tube(dye,[(x+.063*cos(j*pi/18),.026+.069*sin(j*pi/18),z) for j in range(37)],.00195,5)
            for i,dye in enumerate(['322936','83563f','4a3840']):
                a.tube(dye,[(x+.063*side*cos(j*.096),.026+.069*sin(j*.096),.855+.007*i) for j in range(-4,5)],.005,5)
            a.ball(chrome,(x+.069*side,.034,.862),(.003,.0036,.0036),n=7,m=4)
            # A close wrist opening clears the laptop during the pickup.
            # Fit its knit ribs, suede tab and button as a single unit.
            for i,v in enumerate(a.verts):
                p=Vector(v)+a.origin3
                if p.z<.823 or p.z>.92:continue
                if a.families[i]==1.:continue
                fit=max(0.,min(1.,(.92-p.z)/.041))
                p.x+=(x-p.x)*.18*fit
                p.y+=(.026-p.y)*.13*fit
                a.verts[i]=tuple(p-a.origin3)
        _sleeve_edge(a,side,part.startswith("Fore"))
