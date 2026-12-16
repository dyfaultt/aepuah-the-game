"""Dylan J. Lean cheek planes, a long bridge and swept curtains."""
SKIN="e7a382"
HAIR="39221e"
DIRECTION='A'

def shape(x,y,z):
    # Length and flare at the ears. The centre part is high and exposed.
    f=bell(z,1.745,.061)
    front=max(0.,min(1.,(y-.046)/.093))
    # Break the mirrored crest and give the camera-left curtain more
    # weight below the temple. Offset the short side behind it.
    x+=.009*front*bell(z,1.896,.061)
    x+=.011*front*bell(x,.081,.04)*f
    y-=.007*front*bell(z,1.775,.071)
    z-=.013*bell(x,-.065,.073)*front+.015*front*f*bell(x,.105,.056)
    # Let the lock sweep open behind the right temple and leave the
    # opposite curtain low. The roots keep the actual middle part.
    lift=bell(x,-.145,.067)*bell(z,1.784,.072)
    drop=bell(x,.139,.061)*bell(z,1.772,.062)
    z+=.021*lift-.009*drop
    x+=.009*lift-.004*drop
    y-=.019*lift
    if DIRECTION=='C':
        return x*(.967+.095*f),y,z+.001*f+front*.005*bell(z,1.879,.06)
    return x*(.944+.069*f),y,z-.138*max(0.,z-1.823)-.005*f

def _comb(points,weight):
    # Relax only the interior bends. Pin the root and the flick at the end.
    path=[Vector(p) for p in points]
    return [path[0]]+[
        p+(path[i-1]+path[i+1]-2*p)*weight
        for i,p in enumerate(path[1:-1],1)]+[path[-1]]

def haircut():
    # Close roots and temples underneath the curtains. Root height dips
    # only slightly at the part and at the ends of the temples.
    portrait=DIRECTION=='B'
    graphic=DIRECTION=='C'
    rng=random.Random(1099)
    rings=[]
    for row in range(14):
        t=max(0.,row-1)/12
        ring=[]
        for i in range(60):
            a=i*pi/30
            x,y=cos(a),sin(a)
            start=1.706+.121*max(y,0.)**.53+.064*min(y,0.)
            start+=.003*sin(17*a)-.006*bell(x,-.07,.15)*max(0.,y)
            z=start+(1.927-start)*t
            r=.145*sqrt(max(.001,1.-(max(0.,z-1.805)/.122)**2))
            if row==0:r-=.014;z+=.006
            ring.append(V((x*r,y*r-.009+.009*max(0.,y),z),tint(hair,.68+.077*sin(i*4.)),.75))
        rings.append(ring)
    stitch(rings)
    # Layered nape with a loose kick below the ears. Stagger the tips and
    # the direction so the rear silhouette has a broken, wind-swept edge.
    for row,count in enumerate((15,14)):
        for j in range(count):
            a=pi*(1.02+.96*(j+rng.uniform(-.14,.14))/(count-1))
            n=Vector((cos(a),sin(a),0))
            cross=Vector((-sin(a),cos(a),0))
            low=1.619+.052*cos(a)**2+.069*row+rng.uniform(-.012,.013)
            if portrait:low-=.009
            if graphic:low+=.015
            twist=.031*sin(a*2.+.86)+rng.uniform(-.018,.018)
            # Carry the nape around the rear of the ear. The short layers
            # curve back, leaving the front edge of the helix visible.
            back=.035*abs(cos(a))**4
            pts=[n*r+cross*(twist*q)+Vector((0,-.013-back*max(0,q),h)) for r,q,h in [
                 (.083,-1.,1.862+.04*row),(.131,-.65,1.812+.05*row),
                 (.152,0.,low+.10),(.154,.67,low+.048),(.144,.92,low+.018),
                 (.141+.013*abs(cos(a)),1.38,low)]]
            lock(_comb(pts,.11),[.012,.028,.027,.021,.009,.00035],tint(hair,rng.uniform(.82,1.58)),j,n,.48,2,2)
    for s in [-1,1]:
        lock([(s*.097,.092,1.817),(s*.127,.073,1.788),(s*.137,.049,1.746),
              (s*.134,.042,1.706),(s*.135,.036,1.686)],
             [.024,.023,.019,.011,.00035],hair,s,(s,.52,0.),.53)
        # The part runs front to back. A fan of layers follows the dome
        # down each side and then turns out and away from the ears.
        for j in range(10):
            t=j/9
            r=sin(t*pi)
            d=cos(t*pi)
            y=.135*d-.009
            z=1.828+.088*r-.029*t
            x=-.009+.008*t+.004*sin(11*t)
            if graphic:x-=.005*(1-t)**2
            if portrait:x+=.012*(1-t)**2
            wave=.011*sin(6.*t+s)+rng.uniform(-.008,.009)
            lift=.005*s+wave
            w=.157+.013*r+rng.uniform(-.004,.009)
            fall=.031*cos(3.58*j+s)+wave
            if portrait:
                fall-=.029*(1.-t)**2+.008*s
                lift-=.009*(1.-t)+.003*s
                z+=.015*bell(t,.32,.22)
            if graphic:
                lift+=.016*s*(1.-t)
                fall+=.025*s*(1.-t)
            sweep=.018*sin(j*4.4+s*.28)
            side=1.-.17*t
            path=[(x,y,z-.008),(x+s*.031,y+.013*d,z+.025+lift*.34),
                  (x+s*.072,y+.011*d,z+.031+lift),
                  (s*.114,y*.844,z+.007+lift),
                  (s*.148*side,y*.75+sweep,z-.035+wave),
                  (s*w*side,y*.607-.018,1.779+.02*r+fall*.44),
                  (s*(w+.009)*side,y*.507-.048,1.748+.018*r+fall*.71),
                  (s*(w-.001+.019*cos(j+s))*side,y*.436-.083,1.742+.015*r+fall)]
            lock(_comb(path,.117),[.009,.027,.033,.033,.032,.026,.015,.00028],
                 tint(hair,rng.uniform(1.04,1.83)),j,(0,d,r+.16),.52,3,3)

    # Paired crests lift from a shallow V. The wide wave rolls back to
    # reveal the brow. The opposite curtain leaves the temple at ear level.
    def fan(side,points,widths,light,serial):
        path=[]
        for i,(x,y,z) in enumerate(points):
            t=i/(len(points)-1)
            if graphic:
                z+=side*6*sin(pi*t)+12*t**3
                x+=12*t*t
            path.append(((side*x-5*(1.-t))*.001,y*.001,1+z*.001))
        lock(_comb(path,.08),[w*.001 for w in widths],tint(hair,light),serial,(0,1,.24),.64,3,3)
    for side in (1,-1):
        # Main wave and its folded lip. Build the two silhouettes separately
        # so the part does not read as mirrored horns.
        if side>0:
            fan(side,[(0,119,824),(17,146,873),(65,151,893),(105,137,860),
                      (113,127,808),(134,101,767),(170,77,756),(187,41,773)],
                      [7,25,35,36,31,26,14,.24],1.43,1)
            fan(side,[(4,129,827),(28,154,860),(69,159,863),(91,154,839),
                      (93,149,806),(107,130,763),(145,111,746),(179,74,750)],
                      [3,16,21,17,16,14,8,.2],1.6,2)
            fan(side,[(1,124,825),(32,161,851),(69,163,839),(83,151,810),
                      (88,145,783),(106,127,754),(140,101,732)],
                      [4,7,9,8,5,3,.21],1.61,11)
        else:
            fan(side,[(1,119,820),(23,152,865),(66,152,874),(102,137,845),
                      (114,126,801),(137,98,779),(158,62,775),(172,23,789)],
                      [8,23,34,30,27,22,15,.19],1.26,3)
            fan(side,[(2,124,824),(30,151,846),(70,157,838),(87,148,812),
                      (103,138,766),(138,98,742),(163,56,753)],
                      [7,14,20,18,16,10,.25],1.51,4)
            fan(side,[(36,152,838),(62,158,824),(78,156,804),(83,149,776),
                      (106,130,754),(138,98,741),(149,88,746)],
                      [4,6,8,6,4,2,.22],1.82,5)
        fan(side,[(2,88,856),(24,119,908),(85,113,919),(129,93,881),
                  (148,78,833),(160,38,794),(171,-12,792),(164,-57,809)],
                  [7,27,37,30,28,21,12,.18],1.5,6)
        fan(side,[(3,124,847),(21,134,892),(76,141,906),(117,126,877),
                  (137,109,829),(155,88,799),(178,44,791),(183,11,806)],
                  [6,14,17,19,17,13,9,.17],1.89,7)
        if side>0:
            fan(side,[(23,128,863),(64,154,857),(79,159,828),(72,161,790),
                      (88,147,765),(120,133,757),(145,106,766)],
                      [6,15,14,12,9,4,.18],1.47,12)
            fan(side,[(22,145,845),(53,159,834),(64,165,802),(59,158,778),
                      (73,151,761),(94,139,747)], [4,9,7,5,3,.2],1.64,13)
        else:
            fan(side,[(49,133,862),(87,151,842),(101,143,812),(107,131,775),
                      (124,117,754),(149,96,731),(169,49,740)],
                      [7,17,15,14,10,4,.24],1.56,14)

        if side<0:
            fan(side,[(7,147,834),(33,163,846),(56,165,837),(74,157,811),
                      (73,154,791),(84,139,772),(103,120,763)],
                      [3,8,9,8,5,3,.2],1.8,21)
        # A continuous low ridge fills the base of the part. The two unequal
        # waves turn directly off the forehead with no floating root cards.
        fan(side,[(2,131,820),(12,147,832),(28,156,844),(55,156,841),
                   (74,145,825),(88,136,790),(104,111,772)],
                   [6,13,23,21,20,12,.2],1.33,17)
        fan(side,[(2,125,813),(16,145,820),(37,148,823),(58,150,818),
                   (75,143,803),(87,139,784)],
                  [3,8,11,13,9,.23],1.58,18)
