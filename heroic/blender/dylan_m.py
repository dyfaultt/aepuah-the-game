"""Dylan M, with a swept fringe, tapered cheeks and warm brown moustache."""

SKIN="e8ac94"
HAIR="45302a"
DIRECTION="A"


def shape(x,y,z):
    # Short sides leave space for his earrings. Draw the front crest across
    # one brow and taper into a small receding sweep behind each ear.
    side=bell(abs(x),.158,.056)
    front=bell(y,.152,.061)
    flare=bell(z,1.779,.067)
    h=max(0.,z-1.773)
    # Round out the square corner above the ear. Keep the forelock low,
    # shift the highest point toward his part and let one side fall longer.
    upper=bell(z,1.909,.07)
    z+=upper*(.017-.048*(abs(x)/.174)**2-.063*x)
    x+=upper*.011
    x*=1.-.066*upper
    z-=.013*upper
    z+=.014*bell(x,.041,.029)*front*flare
    z-=.016*front*bell(x,.05,.058)*flare
    if DIRECTION=="B":
        return x*(.916-.034*side),y*.976,z-.104*h-.009*front*flare
    return x*.942,y*.965,z-.114*h-.009*front*flare-.076*x*front

def haircut():
    rng=random.Random(826)
    portrait=DIRECTION=="B"
    graphic=DIRECTION=="C"
    # A cropped base at the temples with an extended nape behind the ear.
    rings=[]
    for i in range(17):
        t=max(0.,(i-1)/15)
        ring=[]
        for j in range(60):
            a=j*pi/30
            c,s=cos(a),sin(a)
            edge=1.740+.070*max(0.,s)-.161*max(0.,-s)**1.1
            if portrait:edge+=.010*c*c-.013*max(0.,s)
            if graphic:edge-=.006*max(0.,s)
            edge+=.028*max(0.,-s)**3
            edge+=.009*cos(9*a+.2)+.004*sin(17*a+.4)
            z=edge+(1.944-edge)*t
            rise=max(0.,(z-1.811)/.133)
            radius=(.169-.019*max(0.,1.777-z)**2/.19**2)*sqrt(max(.0004,1.-rise*rise))
            flow=cos(15*a-11*t)+.47*sin(32*a+7*t)
            radius+=.0048*flow*(1.-t)
            if portrait:
                radius-=.009*bell(z,1.886,.06)
                z-=.009*t**2
            if i==0:radius-=.046;z+=.003
            if i==1:radius-=.019;z+=.006
            ring.append(V((radius*c,radius*s-.009+.012*max(0.,s),z),tint(hair,.59+.103*flow),.75))
        rings.append(ring)
    stitch(rings)
    for side in (-1,1):
        lock([(side*x,y,z) for x,y,z in [(.122,.082,1.804),(.129,.063,1.769),
             (.132,.051,1.737),(.131,.045,1.703)]],[.007,.015,.011,.002],
             tint(hair,.71),23,(side,.32,0),.44,3,2)

    def bunch(path,widths,n,seed,front=False):
        # Keep one solid, fluted sweep per curl. The ribs carry the
        # highlights all the way to the tip without separate wires.
        path=list(map(Vector,path))
        tone=rng.uniform(.79,1.38)
        if len(path)>4:
            path[0].z-=.008*bell(path[0].z,1.938,.06)
            path[0].x*=.957
            path[0].y*=.96
        if portrait:
            widths=[w*(.91+.10*sin(seed*1.7)) for w in widths]
            tone*=.88
        if graphic:
            widths=[w*((1.10 if front else 1.12)+.13*cos(seed*1.72)) for w in widths]
            for p in path:
                p.x+=.024*bell(p.z,1.933,.066)
                p.z+=.019*bell(p.z,1.921,.09)*bell(p.x,.066,.083)
            tone*=1.12
        lock(path,widths,tint(hair,tone),seed,n,.61,2,2 if front or seed%3 else 1)

    # Wind compact, flattened curls up from the nape and across the crown.
    # The helix radius falls off toward the free tips and shrinks at the ear.
    up=Vector((0,0,1))
    layers=[(8,.041,1.932,1.27),(14,.099,1.908,.86),(19,.148,1.874,.49),
            (20,.171,1.815,.17)]
    if graphic:
        layers=[(6,.048,1.932,1.16),(11,.106,1.902,.82),
                (14,.146,1.862,.53),(15,.163,1.813,.08)]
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
            radius=rng.uniform(.014,.024)
            phase=rng.uniform(-pi,pi)
            angle=rng.choice([-1,1])*rng.uniform(6.4,8.2)
            if graphic:
                angle*=.91
                radius*=.94
            if portrait:radius*=.83
            size=rng.uniform(.84,1.13)
            path=[]
            for i in range(10):
                t=i/9
                swing=phase+t*angle
                u=radius*(sin(swing)+.19*cos(swing*2))
                v=radius*.61*cos(swing)+.090*(t-.49)
                h=-.033*(1-t)**3+.014*sin(pi*t*.94)+.008*cos(swing+.32)
                p=origin+size*(u*across+v*fall+h*normal)
                if portrait:
                    p.y-=.011*max(0.,s)**2
                    p.z-=.010*t**3
                if p.y>.067 and p.z<1.767:
                    p=Vector((p.x,p.y,1.767+.006*cos(swing)))
                path.append(p)
            widths=[w*size for w in (.008,.022,.025,.024,.022,.016,.012,.008,.004,.0002)]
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
        end=1.668-.074*(-min(0.,q))**.62+rng.uniform(-.021,.009)
        if portrait:end+=.048*c*c
        if graphic:end+=.011
        across=1 if j%2 else -1
        pts=[]
        for i in range(11):
            t=i/10
            phi=t*pi*2.26+.18*j
            wave=.021*sin(phi)*across
            v=-.027*cos(phi)-.007
            z=h+(end-h)*t+.018*sin(2*phi)*t*t
            r=.141+.030*sin(pi*t)-.009*cos(2*phi)
            r-=.015*abs(c)**4+.008*t
            if portrait:
                r-=.010*t*abs(c)**3
                wave+=.009*sin(5*j+9*t)
            pts.append(Vector((0.,-.021,z))+radial*(r+v*.16)+tangent*(wave-.011))
        bunch(pts,[.009,.023,.025,.025,.024,.022,.019,.015,.012,.006,.0002],radial,count+j)

    # The forehead curls cross each other, revealing skin in staggered
    # windows above the brows. The outer ringlets turn up at each temple.
    fringe=[
        [(-118,53,850),(-140,78,824),(-162,62,810),(-169,49,783),(-159,54,756),(-138,68,744),(-138,87,751),(-146,88,762)],
        [(-106,61,851),(-106,107,831),(-136,115,810),(-140,121,783),(-120,126,765),(-98,133,773),(-96,147,793),(-106,151,799)],
        [(-42,126,892),(-73,142,863),(-92,160,830),(-74,158,811),(-81,147,785),(-104,151,779),(-116,145,799),(-104,137,813)],
        [(-13,114,895),(-23,163,862),(-57,176,839),(-68,167,811),(-49,155,794),(-32,160,790),(-28,156,771),(-42,157,763)],
        [(-49,114,887),(-22,146,862),(-4,161,840),(-16,170,808),(-37,174,802),(-45,173,820),(-33,180,825),(-26,179,819)],
        [(9,114,895),(1,157,864),(-13,166,831),(4,171,802),(19,167,790),(11,155,769),(-6,160,777),(-4,165,789)],
        [(19,94,894),(48,136,863),(37,169,835),(17,182,821),(8,181,798),(24,174,779),(25,166,752),(11,161,748)],
        [(79,91,866),(50,127,842),(42,154,811),(54,164,794),(70,160,784),(67,151,767),(47,151,757),(42,161,769)],
        [(97,81,860),(86,114,842),(66,142,822),(64,161,801),(86,159,781),(102,143,788),(108,130,780),(101,125,769)],
        [(137,33,844),(133,84,818),(113,121,793),(109,133,780),(129,108,765),(153,97,767),(157,77,749),(149,69,741)]]
    if graphic:
        # Keep the strong diagonal part, then double back toward the
        # forehead in staggered spirals. Open loops frame the raised brow.
        fringe=[
            [(-78,78,909),(-110,110,883),(-143,102,854),(-159,84,822),(-161,76,783),(-142,84,760),(-121,106,771),(-125,115,794),(-136,105,802),(-140,96,789)],
            [(-80,99,904),(-112,135,870),(-111,151,835),(-85,161,821),(-70,166,798),(-84,166,776),(-108,154,773),(-123,145,793),(-117,143,807),(-102,139,805)],
            [(-83,95,911),(-76,148,888),(-63,174,854),(-31,175,836),(-13,181,807),(-25,186,780),(-51,182,773),(-65,171,795),(-50,167,808),(-37,164,799)],
            [(-77,81,919),(-47,147,911),(-13,166,891),(22,180,864),(23,185,833),(4,190,819),(-11,186,832),(-4,177,848),(9,176,839),(4,173,824)],
            [(-49,83,921),(-7,135,916),(34,165,885),(50,177,849),(33,182,826),(20,179,796),(38,173,770),(26,159,748),(5,155,750),(-2,154,762)],
            [(4,99,921),(52,144,900),(81,155,865),(82,159,836),(64,171,811),(69,169,783),(96,149,774),(111,146,796),(104,144,809),(94,138,801)],
            [(44,64,914),(94,112,891),(139,113,856),(146,104,818),(123,124,793),(126,119,766),(150,99,762),(165,82,779),(156,81,793),(146,87,784)]]
    for j,points in enumerate(fringe):
        path=[(.001*x,.001*y,.997+.001*z) for x,y,z in points]
        if portrait:
            # The curl over the right brow drops farther, leaving a
            # wedge of visible forehead over the opposite temple.
            path=[(x+.010*t,y-.007*t,z+(.012+.010*sin(j*2.1)-.018*bell(x,.059,.045))*t)
                  for t,(x,y,z) in ((i/7.,p) for i,p in enumerate(path))]
        widths=([.008,.021,.024,.023,.020,.017,.014,.010,.006,.0002] if graphic
                else [.009,.022,.023,.019,.014,.010,.005,.0002])
        # Pin the roots and stagger the curl ends to open small gaps.
        path=[(x+.009*sin(j*3.1+i*.74),y+.007*sin(3.71*j+i*.65),
               z+.013*sin(j*1.74)*(i/(len(path)-1))) for i,(x,y,z) in enumerate(path)]
        bunch(path,widths,(path[0][0]*6,1,.28),j,True)
        if j%2==0:
            breakaway=[(x+.018*sin(i*.67),y+.014*sin(i*.47),z-.012*sin(j+i*.61)) for i,(x,y,z) in enumerate(path)]
            lock(breakaway,[w*.34 for w in widths],tint(hair,1.65),j,(.6,1,.22),.58,2,1)

    # Side locks sweep back over the temple, with a few thin hooked tips
    # breaking across the ear. The lower section nests against the neck.
    side_locks=[
        [(117,64,817),(141,75,800),(161,66,768),(160,38,743),(148,34,731),(140,49,723),(147,51,717)],
        [(137,27,818),(163,46,799),(174,29,777),(166,4,759),(151,-13,755),(149,-11,740),(143,4,741)],
        [(134,-29,812),(157,-8,796),(172,-12,773),(159,-43,749),(153,-54,723),(155,-46,710),(154,-33,712)],
        [(123,-52,776),(141,-64,757),(146,-79,733),(134,-73,700),(145,-50,679),(144,-52,654),(129,-67,643)],
        [(108,-81,755),(138,-93,710),(136,-82,674),(116,-73,646),(117,-91,621),(126,-110,615),(117,-128,632)],
        [(109,-75,699),(119,-64,676),(104,-74,643),(98,-86,624),(87,-98,603),(89,-106,581),(95,-102,577)]]
    if graphic:
        # The hooks above the ears tuck inward around the helix.
        side_locks[:3]=[
            [(108,57,864),(145,76,846),(164,49,812),(172,54,781),(158,76,760),(144,91,769),(140,78,789)],
            [(122,-26,856),(159,-17,831),(172,23,815),(181,35,780),(176,7,758),(169,-17,772),(161,-8,793)],
            [(106,-73,821),(148,-64,790),(170,-30,768),(162,-29,731),(153,-60,717),(149,-81,738),(154,-68,765)]]
    for side in (-1,1):
        for j,pts in enumerate(side_locks):
            if j==5 and DIRECTION!="A":continue
            path=[(.001*x*side,.001*y,1.+.001*z+.005*sin(j+side)) for x,y,z in pts]
            if portrait:path=[(.958*x,y-.008,z+.012) for x,y,z in path]
            bunch(path,[.007,.019,.023,.020,.013,.009,.0002],(side,.02,0),j)

    # A finer perimeter below the haircut, leaving the hoops clear.
    for side in (-1,1):
        for j in range(10):
            a=(-.84+.133*j)
            pts=[]
            for i in range(9):
                t=i/8
                u=a+.15*sin(5*t+j)
                r=.155+.016*sin(5.5*t+j*.633)
                z=1.826-t*(.087+.018*cos(2*j))+.012*cos(8*t+j)
                pts.append((side*r*cos(u),r*sin(u),z))
            lock(pts,[.008,.012,.011,.01,.008,.007,.006,.004,.0002],
                 tint(hair,1.24+.28*sin(j)),j,(side,0,.26),.52,2,1)

        # Sweep loose curls from the crown over the cap. Their roots lie
        # under the front curls and the tips form the short temple edge.
        for j in range(7):
            t=j/6
            u=1.19-1.69*t
            pts=[]
            for i in range(12):
                v=i/11
                a=u+.149*sin(v*6+j)+.04*cos(9*v)
                r=.073+.112*sin(v*2.14)+.009*cos(8*v+j)
                z=1.902+.008*sin(4*j)-.101*v*v+.015*sin(9*v+j+side)
                pts.append((side*r*cos(a),r*sin(a)-.012,z))
            lock(pts,[.003,.013,.019,.024,.025,.022,.021,.018,.014,.011,.006,.0002],
                 tint(hair,1.11+.34*cos(j*1.8)),j+side,(side,.2,.6),.61,2,2)
