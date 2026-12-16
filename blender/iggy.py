"""Iggy. A long, lean face, relaxed smile and layered side-swept cut."""

SKIN="e8ad8c"
HAIR="553d2b"
SMILE=.0069
GAP=.0139
OUTER=.0515

def shape(x,y,z):
    # A low crown opening into a wave just above the ears. Keep the
    # temples close to the skull so that the ears still break the outline.
    h=max(0.,z-1.765)
    radial=sqrt(((x+.005)/.173)**2+((y+.010)/.188)**2+(h/.183)**2)
    scale=1.-.70*min(1.,h/.094)*max(0.,1.-1./max(.01,radial))
    x=(x+.005)*scale-.005
    y=(y+.010)*scale-.010
    z+=h*(scale*(1.-.157*min(1.,h/.135))-1.)
    if z>1.815:return x,y,z
    a=abs(x)
    side=math.tanh(x/.017)
    f=max(0.,min(1.,(y-.041)/.072))
    # Angle the lower cheek in a continuous slope from the ears down
    # toward the chin. The flat of the chin is slightly off-centre.
    jaw=bell(z,1.607,.035)
    chin=bell(z,1.575,.023)
    taper=.023*bell(z,1.698,.065)-.041*jaw+.018*chin
    taper-=.025*chin*bell(a,.036,.032)
    # Roll the angle of the jaw in behind the cheek, preserving the
    # width of the muzzle and the slightly flattened underside of the chin.
    hinge=bell(z,1.613,.041)*bell(a,.098,.036)
    taper+=hinge*(.022+.020*(1.-f))
    # The widest part of his face sits just below the eyes. Hollow the
    # temple and let the cheek turn inward along the masseter.
    taper+=.018*bell(z,1.649,.042)*bell(a,.095,.045)
    taper-=.010*bell(z,1.687,.025)*bell(a,.100,.038)
    taper+=.036*bell(z,1.734,.026)*bell(a,.123,.026)
    dx=-x*taper*min(1.,max(0.,(.157-a)/.025))-.0013*chin
    # Shorten the underside into a soft corner. Roll the front plane
    # back beneath the lower lip without moving the smile or the throat.
    dz=.0041*hinge*(1.-f)+.0068*bell(z,1.551,.036)*(.56+.44*f)
    dy=-.0069*chin*bell(a,0.,.052)+.0013*bell(z,1.609,.017)*bell(a,0.,.035)
    dy-=.0019*bell(z,1.602,.007)*bell(a,0.,.022)
    dy+=.0021*bell(z,1.585,.017)*bell(a,.019,.017)
    # Carry the cheek across the maxilla into the mouth, keeping the
    # edges of the smile tucked in but the cheek pads rounded.
    dy+=.0064*bell(z,1.636,.036)*bell(a,.078,.040)
    dy+=.0037*bell(z,1.654-.19*(a-.055),.017)*bell(a,.060,.021)
    dy-=.0013*bell(z,1.646,.012)*bell(a,.048-.56*(z-1.642),.008)
    # The bridge is tall in profile and rounds over into the tip.
    # Blend the underside into the philtrum gently, avoiding a sharp
    # edge where the wing meets the cheek in three-quarter view.
    nose=bell(z,1.692,.040)*bell(a,0,.021)
    tip=bell(z,1.668,.019)*bell(a,0,.024)
    wing=bell(z,1.664,.013)*bell(a,.017,.012)
    dx+=f*(.062*x*nose+.192*x*wing+.0015*tip)
    dy-=.0038*nose+.0031*tip
    dy+=.0049*bell(a,.010,.010)*bell(z,1.670,.013)
    dy+=.0020*bell(a,.017,.009)*bell(z,1.696,.020)
    dy+=.0018*bell(z,1.655,.011)*bell(a,.011,.016)
    dz-=f*(.0030*nose+.0062*tip+.0028*wing+.0039*bell(a,0,.032)*bell(z,1.666,.036))
    # A soft brow over more widely set blue-grey eyes. Move the socket,
    # iris, upper and lower lids together so that the blink still seals.
    eye=bell(a,.052,.037)*bell(z,1.717,.024)
    brow=bell(a,.051,.057)*bell(z,1.749,.014)
    cheek=bell(a,.071,.039)*bell(z,1.682,.023)
    dx+=side*f*(.0039-.039*(a-.052))*eye
    dz+=f*(.0033*cheek-(.00415+.0025*side)*brow-.118*brow*(z-1.749))
    # Lower the whole brow shelf and let the upper lid cover more iris.
    # Use a single smooth displacement down to the crease for blinking.
    shelf=bell(a,.055,.053)*bell(z,1.748,.022)
    upper=bell(a,.053,.031)*bell(z,1.729,.011)
    dz-=f*(.00565*shelf+.00065*upper)
    # A shallow S along the opening and a rising lower lid on his smile
    # side. Shape both surfaces together, including the closure target.
    canthus=bell(a,.076,.013)*bell(z,1.714,.012)
    roll=bell(a,.056,.021)*bell(z,1.706,.009)
    dz+=f*((.0006-(z-1.716)*.072-.048*(a-.051))*eye
           +.0018*canthus+(.0016+.00027*side)*roll)
    # His brow has a long, low arch. Blend into the temple over the
    # whole ridge so the combed strands follow its curve when he looks up.
    dz+=f*bell(z,1.748,.014)*(.0025*bell(a,.097,.017)-.0022*bell(a,.056,.025))
    dy+=.0004*cheek+.0008*eye+.0019*brow
    dy+=.0021*roll-.0013*canthus
    # Full lower lip, short philtrum, dimple just outside the smile.
    mouth=bell(z,1.629,.019)*bell(a,0.,.043)
    dy-=.0024*bell(a,.056,.008)*bell(z,1.635,.008)
    dy+=.0013*mouth+.0015*bell(z,1.620,.007)*bell(a,0,.027)
    dz-=f*(.0031+.052*(1.627-z))*mouth
    # The corner under the small mark lifts higher than its counterpart.
    # Keep the relaxed mouth close to level by moving the higher part
    # of the cheek further than the lower lip and chin.
    corner=bell(z,1.639,.012)*bell(a,.050,.022)
    dz+=f*(.0012 if x>0 else -.0039)*corner
    dz+=f*.0028*bell(x,.064,.029)*bell(z,1.660,.023)
    return x+dx,y+dy*f,z+dz

def accent(at):
    # Refit the outer sections of the jaw to one ellipse. The shared
    # cheek and chin sections change slope twice close to the mouth.
    # Leave the central surface in place so the smile stays registered.
    count=len(faces[0])
    for base in range(0,len(verts),count):
        z=verts[base][2]+1.566
        if z>1.69:break
        ring=range(base,base+count)
        width=max(abs(verts[i][0]) for i in ring)
        target=.133*sqrt(1.-((1.751-z)/.200)**1.84)
        blend=min(1.,max(0.,(1.69-z)/.038),max(0.,(z-1.557)/.022))
        for i in ring:
            x,y,h=verts[i]
            w=min(1.,max(0.,(abs(x)-.052)/.033))
            verts[i]=(x+x*(target/width-1.)*blend*w*w*(3.-2.*w),y,h)
    # Small warm brown mark on his right, between the nostril and the
    # outside of his upper lip. Feather the edge into the skin.
    x,z=.032,1.643
    centre=V(at(x,z,.00125),"623624",0.)
    ring=[V(at(x+.00265*cos(t*pi/6),z+.00325*sin(t*pi/6),.00096),
            "c68a6a",0.) for t in range(12)]
    for j in range(12):faces.append((centre,ring[(j+1)%12],ring[j]))
    for side in (-1,1):
        # Just the small crease by the outer corner, fading into the lid.
        path=[at(side*x,z,.00026) for x,z in [
            (.061,1.703),(.069,1.704),(.076,1.706),(.081,1.708)]]
        tube(tint(SKIN,.93),path,[.0001,.00027,.00021,.0001],5)

def haircut():
    # Foreground X is mirrored when looking at the character head-on.
    # The fringe falls out from a part over his right brow, then flicks up
    # past the opposite ear. The shorter side breaks into uneven tufts.
    rng=random.Random(9012)
    hue=HAIR
    # A fitted shadow under the fringe closes gaps as the head turns.
    cap=[]
    for row in range(14):
        layer=[]
        for j in range(56):
            a=j*pi/28
            f=sin(a)
            front=max(0.,f)
            bottom=1.713+.100*front**.72+.088*min(0.,f)+.006*sin(a*9)
            t=max(0.,row-1)/12
            z=bottom+t*(1.928-bottom)
            r=.148-.024*max(0.,(1.76-z)*6.5)**2
            r*=sqrt(max(.0005,1.-(max(0.,z-1.802)/.126)**2))
            if row==0:r-=.02;z+=.013
            layer.append(V((cos(a)*r,f*r-.014+.015*front,z),
                           tint(hue,.48+.22*t+.062*sin(13*a+t*6)),.75))
        cap.append(layer)
    stitch(cap)

    # Artist guides in millimetres from the centreline, with a separate
    # thickness profile for each group of locks.
    def sweep(points,widths,base=1.,depth=.53,steps=2,flutes=3,split=False):
        # Ease the artist guide around the head while retaining the flicks
        # at its end. Split the surface into broad, medium and fine tapers.
        guide=[]
        seed=rng.uniform(0.,6.28)
        for j,(x,y,z) in enumerate(points):
            # Flick the long side away from the temple. Expose the ear
            # on the short side to interrupt the circular silhouette.
            wing=bell(x,-161,37)*bell(z,1761,53)*bell(y,31,87)
            short=bell(x,153,39)*bell(z,1745,56)
            fan=bell(abs(x),147,42)*bell(z,1711,65)*bell(y,-49,72)
            wave=bell(abs(x),160,38)*bell(z,1772,49)*bell(y,68,64)
            # Vary the direction of the outer layers. The front breaks
            # into overlapping, airy waves and the nape hooks back up.
            t=j/(len(points)-1)
            front=bell(y,151,59)*bell(z,1811,85)
            fall=front*sin(t*5.6+seed)*t
            flutter=sin(seed+4.*t)*t*t
            lift=bell(abs(x),153,48)*bell(z,1758,71)
            # Stop the long side from ending in one hard shelf. The
            # lower tips fall further and turn back behind the temple.
            curl=bell(x,-146,59)*bell(y,105,71)*bell(z,1797,50)
            guide.append(Vector((x-13*wing+6*short+(1 if x>0 else -1)*(13*fan+10*wave)
                                 +9*fall+11*flutter*lift,
                                 y-10*short-7*fan+front*(5+9*cos(seed+5*t))+7*lift*flutter-15*curl*t,
                                 z+9*wing+6*short-8*fan+6*wave+7*fall+11*flutter*lift
                                 -curl*(11+15*sin(seed)+8*t))) *.001)
        path=[p if i in (0,len(guide)-1) else .15*(guide[i-1]+guide[i+1])+.70*p for i,p in enumerate(guide)]
        radii=[v*.00091*(1.-.19*bell(x,0,142)*bell(y,152,45)) for v,(x,y,z) in zip(widths,points)]
        normal=(path[0]-Vector((0.,-.012,1.766))).normalized()
        lock(path,radii,tint(hue,base),seed,normal,depth,steps,flutes)
        if not split:return
        frames=[]
        for i,p in enumerate(path):
            d=(path[min(i+1,len(path)-1)]-path[max(i-1,0)]).normalized()
            n=(p-Vector((0.,-.012,1.766))).normalized()
            frames.append((n,n.cross(d).normalized(),i/(len(path)-1)))
        for strand in range(2 if flutes>2 else 1):
            phase=seed+2.9*strand
            sign=1 if strand else -1
            width=.142 if strand else .315
            split_path=[]
            for i,(n,s,t) in enumerate(frames):
                wave=sin(phase+6.7*t)
                lateral=radii[i]*(.57*sign+.54*wave)+(.014*sign+.013*wave)*t**3
                forward=radii[i]*depth*(.95+.19*wave)+(.008 if strand else .003)*t
                split_path.append(path[i]+s*lateral+n*forward)
            lock(split_path,[r*width for r in radii],tint(hue,base*(1.52 if strand else 1.24)),
                 phase,normal,.48,2,1)

    # Nape curls, with a second row flipping back over the ears.
    for row,count in enumerate([13,10]):
        for j in range(count):
            a=pi*(1.045+.91*(j+rng.uniform(-.16,.16))/(count-1))
            nx,ny=cos(a),sin(a)
            z=1621+abs(nx)**3*29+row*47+rng.uniform(-16,18)
            end=(1 if nx<0 else -1)*rng.uniform(31,64)
            points=[(nx*r-ny*end*t,ny*r+nx*end*t-12,h)
                    for r,t,h in [(113,-.74,1803+56*row),(151,-.6,1753+58*row),
                                  (145+9*row,.32,z+61),(137+16*row,.3,z+21),
                                  (144+14*row,.68,z+6),(157+13*row,1.14,z+21*rng.random())]]
            sweep(points,[11,24,20,15,6,.3],rng.uniform(.72,1.2),.49,2,2,j%3==1)
    # Overlap the crown and nape so the back has a fan of uneven layers.
    for j in range(9):
        t=j/8.-.5
        x=222*t
        z=1747+rng.uniform(-25,23)
        y=82*t*t
        sweep([(x*.18,-24,1891),(x*.48,-76,1928-80*t*t),
               (x*.71,-126+y,1881),(x-19,-150+y,1839),(x-11,-167+y,1802),
               (x+17,-174+y,z+18),(x+31,-155+y,z)],
              [9,24,24,24,18,11,.2],rng.uniform(.78,1.23),.51,2,2,True)
    for side in [-1,1]:
        for j in range(8):
            t=j/7
            x=46-64*t
            y=70-158*t
            rise=1938-42*t*t+rng.uniform(-8,5)
            wide=rng.uniform(153,169)+5*(side<0)-15*t-24*t**4
            length=1748+13*sin(7*t)-42*t*t+rng.uniform(-16,11)
            sway=rng.uniform(-20,22)
            sweep([(x,y-13,1848),(x+side*17,y+2,rise-25),
                   (x*.32+side*55,y+16,rise+6),
                   (side*(wide-46),y+16+sway,rise-24),
                   (side*(wide-15),y+13+sway,length+77),
                   (side*(wide-2),y+20,length+21),
                   (side*(wide+3),y-.5*sway,length+4),
                   (side*(wide+rng.uniform(4,14)),y-25,length+8),
                   (side*(wide+7),y-40,length+24)],
                  [4,16,25,26,25,18,12,7,.2],rng.uniform(.79,1.22),.57,3,2,j%2==0)
        sweep([(side*108,66,1838),(side*134,61,1802),(side*141,49,1756),
               (side*134,45,1724),(side*130,49,1699)],
              [19,24,18,8,.2],.79,.5,2,2,True)
        # Break the straight edge of the part at the rear of the crown.
        # Stagger these from the top down across the side fan.
        for j in range(5):
            shift=j*13
            sweep([(side*12,-31-shift*.42,1890),
                   (side*(53+shift*.47),-37-shift,1936-shift*.32),
                   (side*(103+shift*.26),-49-shift,1917-shift*.88),
                   (side*(147-shift*.26),-46-shift*1.14,1874-shift*1.26),
                   (side*(162-shift*.51),-63-shift*1.26,1811-shift*1.28),
                   (side*(143-shift*.87),-98-shift*1.15,1789-shift*1.16),
                   (side*(129-shift*.92),-122-shift*.99,1804-shift*1.63)],
                  [5,18,23,21,16,8,.2],1.12+.12*cos(j*8),.55,3,2,j%2==0)
        # Broken, forward falling waves catch at the top of the ear.
        # Alternate their direction so the tips splay to different heights.
        for j in range(4):
            z=1707+16*j+rng.uniform(-8,8)
            off=6*sin(side*3+j*4)
            sweep([(side*101,79,1852+9*j),(side*(131+off),89,1816+11*j),
                   (side*(158+j*4),68,z+37),(side*(161+j*5),43,z+12),
                   (side*(168+j*4),16,z+2),(side*(171+j*3),-12,z+7+j*3),
                   (side*(158+j*2),-30,z+29+6*j)],
                  [9,22,23,17,13,7,.2],.89+j*.13,.54,3,2,True)
        side_guides=[
            [(129,49,1810),(167,19,1779),(176,22,1740),(162,47,1724),(152,67,1712),(153,68,1693)],
            [(133,15,1801),(152,29,1763),(176,42,1746),(171,39,1712),(144,36,1698),(141,53,1710)],
            [(95,99,1815),(114,106,1780),(136,92,1764),(144,80,1743),(135,63,1726),(127,64,1705)],
            [(121,71,1807),(149,98,1794),(155,74,1766),(151,59,1747),(163,34,1732),(181,5,1749)],
            [(78,94,1876),(115,124,1832),(151,109,1805),(164,72,1779),(148,60,1760),(142,57,1738)]]
        for j,points in enumerate(side_guides):
            sweep([(x*side,y,z+side*(3-j*2)) for x,y,z in points],
                  [5,13,15,11,6,.2],1.08+.21*sin(j*9),.57,3,2,True)
        # Three staggered flips leave a small notch for the upper ear.
        # The bottom one hooks back toward the neck behind the lobe.
        for j,(lo,root) in enumerate([(1734,114),(1699,80),(1645,47)]):
            curve=[(111,root,lo+85),(145,root-18,lo+62),
                   (160,root-41,lo+28),(167-j*12,root-78,lo),
                   (188-j*15,root-105,lo+9),(185-j*14,root-126,lo+26)]
            sweep([(x*side,y-18*j,z+side*(j*4-6)) for x,y,z in curve],
                  [5,15,16,12,7,.2],1.14-.08*j,.56,3,2,j==0)

    # The lower fringe leaves a sliver of forehead over his right brow.
    # Diagonal layers lie over the long side, turn under at the temple
    # and lift away again above the ear.
    guides=[
        ([(63,75,1873),(72,121,1854),(90,137,1817),(114,118,1786),(138,87,1764),(144,56,1779)],
         [8,25,23,20,12,.3],.91),
        ([(51,86,1851),(59,137,1840),(53,151,1812),(36,155,1791),(12,152,1785),(-15,147,1778)],
         [8,21,18,13,7,.2],.97),
        ([(59,65,1898),(77,119,1875),(95,146,1840),(132,125,1814),(143,98,1772),(155,55,1766),(172,27,1789)],
         [8,24,27,23,18,9,.4],1.1),
        ([(51,59,1892),(75,113,1875),(90,138,1825),(90,138,1793),(104,129,1773),(129,98,1761)],
         [6,25,23,16,11,.3],1.16),
        ([(34,71,1884),(21,128,1852),(-8,147,1815),(-33,148,1789),(-71,147,1773),(-96,138,1778),(-114,120,1788)],
         [7,27,26,23,13,7,.3],.83),
        ([(8,55,1895),(-28,118,1878),(-69,151,1844),(-91,151,1796),(-121,137,1766),(-149,104,1775),(-160,63,1797)],
         [9,30,27,22,17,8,.2],.97),
        ([(16,44,1908),(-34,94,1894),(-79,126,1860),(-104,128,1820),(-134,111,1789),(-169,82,1803),(-179,41,1822)],
         [9,30,26,25,19,11,.3],1.18),
        ([(66,65,1883),(54,113,1883),(28,149,1842),(-3,161,1814),(-17,164,1783),(-36,154,1761),(-68,140,1754)],
         [6,26,26,22,11,6,.2],1.08),
        ([(39,46,1899),(53,95,1917),(28,138,1873),(-14,166,1842),(-35,171,1806),(-74,161,1788),(-111,128,1792)],
         [6,24,26,21,15,9,.2],1.21),
        ([(40,39,1888),(10,81,1920),(-17,125,1891),(-57,147,1852),(-91,148,1832),(-126,124,1823),(-167,85,1841)],
         [7,25,28,26,21,13,.2],1.13),
        ([(34,56,1888),(57,91,1921),(96,123,1891),(124,124,1842),(140,101,1813),(166,49,1828)],
         [4,21,25,22,15,.3],1.24),
        ([(57,76,1903),(76,117,1866),(75,155,1823),(67,152,1798),(43,151,1788)],
         [6,16,17,10,.2],1.34),
        ([(57,101,1882),(35,142,1851),(26,163,1824),(0,168,1795),(-30,157,1784),(-54,147,1763)],
         [4,16,13,10,6,.2],1.26),
        ([(54,68,1886),(74,108,1908),(105,121,1868),(125,129,1831),(151,98,1808),(157,61,1815)],
         [7,13,16,11,8,.2],1.31),
        ([(-20,62,1890),(-62,107,1910),(-89,128,1870),(-119,124,1834),(-160,87,1850)],
         [6,15,15,9,.24],1.23)]
    for j,(points,widths,tone) in enumerate(guides):
        # Tip the long wave up at the temple and give the front of the
        # part a shallow hollow instead of one dome across the two sides.
        shifted=[(x,y,z+9*bell(x,-124,47)*bell(z,1776,46)
                  -12*bell(x,37,38)*bell(z,1908,37)) for x,y,z in points]
        sweep(shifted,[r*.84 for r in widths],tone,.52,3,3,True)

    # The wisps in the middle curve across the forehead in the opposite
    # direction from the main wave. Keep the tips away from the eyelids.
    fringe=[
        [(51,101,1891),(41,151,1855),(53,163,1823),(50,163,1799),(34,160,1779),(17,151,1771),(9,146,1760)],
        [(44,118,1882),(23,165,1843),(14,171,1807),(23,165,1787),(22,161,1769),(9,154,1757),(-4,148,1753)],
        [(36,104,1873),(61,151,1850),(79,163,1819),(86,159,1799),(74,154,1779),(53,145,1773),(40,140,1776)],
        [(45,111,1901),(79,142,1867),(89,154,1824),(98,146,1793),(124,124,1774),(154,93,1777),(173,63,1799)],
        [(40,117,1895),(28,157,1856),(0,177,1839),(-36,176,1830),(-68,166,1804),(-82,157,1780),(-108,133,1768)]]
    for j,points in enumerate(fringe):
        w=[.68,.39,.72,1.3,.83][j]
        sweep(points,[r*w for r in (2,13,17,12,7,3,.15)],1.08+j*.058,.49,3,3,True)

    # Fine flyaways have less curl and fall lower over the forehead.
    stray=[
        [(66,109,1868),(59,150,1844),(62,162,1815),(52,158,1797),(32,157,1787),(17,151,1774)],
        [(41,123,1875),(47,158,1844),(32,166,1810),(4,166,1791),(-25,153,1770),(-46,142,1768)],
        [(46,129,1873),(13,162,1844),(-6,178,1814),(-44,166,1796),(-69,152,1781),(-81,135,1764)],
        [(53,107,1881),(87,143,1848),(93,151,1815),(105,136,1789),(136,101,1765),(162,71,1784)],
        [(79,112,1860),(100,141,1834),(101,145,1804),(102,119,1760),(121,101,1747),(148,74,1762)],
        [(-42,131,1865),(-66,157,1829),(-96,154,1810),(-127,133,1805),(-154,99,1791),(-178,53,1800)],
        [(-6,136,1856),(-29,172,1821),(-66,164,1785),(-99,146,1776),(-135,117,1788),(-155,86,1812)],
        [(-38,95,1901),(-65,144,1868),(-106,146,1839),(-131,123,1820),(-159,94,1800),(-177,59,1814)],
        [(44,43,1914),(37,103,1920),(13,149,1882),(-12,166,1859),(-57,177,1829),(-103,145,1818)]]
    for j,points in enumerate(stray):
        sweep(points,[3,9,10,6,3,.16],1.13+j%3*.17,.43,3,2,j%2==0)
    # Stagger the three curls at the temple. One tucks under the wave,
    # one flips up past the ear, the last falls across the sideburn.
    sweep([(-39,159,1859),(-73,167,1821),(-74,167,1794),(-93,155,1774),
           (-122,123,1765),(-137,86,1774)],
          [4,12,12,10,4,.2],1.21,.54,3,2,True)
    sweep([(-69,136,1858),(-99,153,1826),(-124,144,1793),(-158,108,1777),
           (-185,77,1780),(-195,46,1801)],
          [6,15,18,11,6,.2],1.24,.57,3,2,True)
    sweep([(-123,93,1829),(-143,115,1805),(-148,117,1778),(-135,106,1757),
           (-129,82,1736),(-138,68,1716)],
          [4,11,14,9,5,.3],1.07,.46,3,2,True)

    # Bridge the seam between the rear fan and the forward temple layers.
    # These guides travel diagonally over the part, tucked into the nape.
    for side in (-1,1):
        for j in range(4):
            offset=15*j
            drift=4*side+3*sin(j*4.)
            sweep([(side*18,23-offset,1896),
                   (side*62,35-offset,1939+drift),
                   (side*113,30-offset,1927+drift),
                   (side*146,17-offset,1893+drift),
                   (side*164,5-offset,1855+drift),
                   (side*168,-16-offset,1821+drift),
                   (side*156,-50-offset,1799+drift),
                   (side*142,-66-offset,1805+drift)],
                  [6,19,22,23,23,18,10,.24],1.04+.12*cos(j*4),.51,3,2,j==1)
        for j in range(2):
            offset=j*23
            sweep([(side*42,63+offset,1898),(side*77,62+offset,1921),
                   (side*117,65+offset,1898),(side*151,63+offset,1854),
                   (side*166,54+offset,1825),(side*165,25+offset,1812),
                   (side*153,5+offset,1821)],
                  [5,18,21,19,13,8,.21],1.13-.14*j,.53,3,2,False)
        # A loose fan behind each ear. Let the tips turn back up at
        # uneven heights, stopping short of the collar when he looks up.
        for j in range(4):
            curl=sin(j*4.+side)
            x=151-8*j+5*curl
            y=-19-25*j
            z=1694-18*j+12*curl
            sweep([(side*(x-35),y,1805),(side*x,y+7,1778-11*j),
                   (side*(x+12),y+8,z+46),(side*(x+15),y+3,z+9),
                   (side*(x+9),y-9,z),(side*(x+14+6*curl),y-27,z+3),
                   (side*(x+25+8*curl),y-39,z+20+11*curl)],
                  [5,15,16,11,7,4,.2],1.02+.19*curl,.54,2,2,j%2==0)
        # Short windblown strands overlap the broad waves on the front.
        # These offset arcs soften the silhouette above the temples.
        for j in range(5):
            fly=sin(2.4*j+.9*side)
            z=1810-19*j+6*fly
            y=117-14*j+9*fly
            x=162+j*3+6*fly
            sweep([(side*83,y+3,z+69),(side*122,y+6,z+57),
                   (side*(x-14),y+3,z+18),(side*x,y-21,z+5),
                   (side*(x+13),y-48,z+8),(side*(x+22),y-69,z+23+12*fly)],
                  [3,8,8,6,3,.18],1.37+.25*fly,.51,2,1,j==1)
    # Offset the loose curl in the centre from the pair that turns
    # toward the temple. Leave a light gap above the moving right brow.
    wisps=[
        [(42,121,1874),(33,159,1839),(13,171,1805),(15,166,1778),(5,154,1760),(-10,148,1754)],
        [(37,134,1850),(49,163,1824),(47,170,1791),(35,164,1775),(33,157,1766),(41,150,1762)],
        [(65,128,1868),(74,158,1836),(69,167,1808),(73,163,1784),(90,147,1775),(108,131,1779)]]
    for j,points in enumerate(wisps):
        sweep(points,[2,4,4,2,1,.2],1.17+.14*j,.43,2,1)

    # One broad wave under the part and finer hooked ends that stand
    # above the old outline near both ears, as in the restaurant photo.
    breaks=[
        [(44,72,1892),(56,114,1888),(38,158,1852),(32,174,1818),
         (45,169,1786),(69,156,1777),(89,133,1787)],
        [(36,85,1891),(19,148,1867),(2,172,1837),(4,176,1808),
         (-9,169,1785),(-32,155,1774),(-45,146,1776)],
        [(12,116,1896),(-39,155,1868),(-49,178,1831),(-67,177,1804),
         (-92,159,1781),(-116,137,1787),(-128,120,1801)],
        [(-76,89,1877),(-113,130,1831),(-119,147,1809),(-151,119,1785),
         (-176,95,1787),(-187,65,1806),(-185,32,1826)],
        [(80,103,1871),(116,128,1833),(127,126,1801),(146,101,1785),
         (169,78,1784),(184,44,1797),(182,19,1811)]]
    for j,path in enumerate(breaks):
        w=(.91,.61,.82,.71,.67)[j]
        sweep(path,[r*w for r in (3,12,14,11,8,5,.25)],1.14+.24*sin(j*4),.58,3,2,True)
    # Soft counterflow over the part. Vary each tip's height and depth
    # to keep the edge broken as the head turns.
    for j in range(7):
        x=58-21*j
        curl=sin(j*2.15)
        z=1766+8*curl+2*j
        sweep([(39+.4*x,101,1886),(x*.63+37,153,1856),
               (x+14,172,1824+10*curl),(x+14*curl,179-2*j,1797+13*curl),
               (x-13,166-2*j,z+7),(x-24,157-4*j,z),(x-31,147-4*j,z+5*curl)],
              [1,6,7,6,4,2,.17],1.27+.28*curl,.51,3,1)


def garment(a,part):
    """Tailored trims follow the same cut as the surrounding cloth panels."""
    if part=="Head":
        # Match the lighter brows and soften the row of enamel under the
        # upper lip. Use the authored smile width to pick out the incisors.
        scale=a.proportions.HEAD[1]
        brow=a.lin("735445")
        # Set the small combed strokes into the eyebrow. Their coarse
        # four-sided sections otherwise cast a row of dark parallel bars.
        for face in a.faces:
            if len(face)!=4 or face[0]!=face[-1]+3:continue
            start=face[-1]
            flow=a.flow_coords[start]
            if not flow or flow[0]!=2. or a.families[start]!=.75:continue
            if tuple(face)!=tuple(range(start+3,start-1,-1)):continue
            for base in (start,start+4,start+8):
                p=sum((a.Vector(v) for v in a.verts[base:base+4]),a.Vector((0,0,0)))*.25
                for i in range(base,base+4):
                    v=p.lerp(a.Vector(a.verts[i]),.58)
                    v.y-=.00107*scale
                    a.verts[i]=tuple(v)
        for i,(x,y,z) in enumerate(a.verts):
            tag=a.families[i]
            flow=a.flow_coords[i]
            if tag==.75 and flow and flow[0]==2.:
                c=a.cols[4*i:4*i+4]
                a.cols[4*i:4*i+4]=tuple(.26*v+.74*w for v,w in zip(c,brow))
            elif tag==.0625 and flow and flow[0] in (3.,4.):
                # Bring both irises a little towards the bridge along
                # the same corneal arc. Carry the glints with them.
                shift=-math.copysign(.00116*scale,x)
                a.verts[i]=(x+shift,y-shift*flow[1]-5.*shift*shift,z)
                r,g,b=a.cols[4*i:4*i+3]
                if g>r and g>b:
                    lower=a.bell(z,.121*scale,.007)
                    a.cols[4*i:4*i+3]=r*(.93+.11*lower),g*(.97+.19*lower),b*(1.11+.18*lower)
                elif flow[0]==4.:
                    a.cols[4*i:4*i+3]=r*.82,g*.86,b*.88
            elif tag==.0625:
                # Shade the junction of the sclera and the lower waterline.
                shade=.89-.13*a.bell(z,.119*scale,.004)
                a.cols[4*i:4*i+3]=[shade*v for v in a.cols[4*i:4*i+3]]
            elif tag==0. and flow and 8.<flow[0]<12.:
                col=a.cols[4*i:4*i+4]
                if col[0]>.26:
                    u=abs(x)/(.823*scale*OUTER)
                    divider=sum(a.bell(u,t,.025) for t in (0.,.30,.55,.75))
                    # The rear teeth fall into the shadow of the cheeks.
                    # Tuck them behind the inner mouth at the corners.
                    shadow=min(1.,max(0.,(u-.5)/.30))**2
                    a.cols[4*i:4*i+4]=a.tint(col,(.87-.134*divider)*(1.-.67*shadow))
                    a.verts[i]=(x,y-.00116*shadow,z)
                elif tuple(col)==a.lin("4b1d26"):
                    a.cols[4*i:4*i+4]=a.lin("693537")
        return
    if part=="Mic":
        # Seat the handle in the curl between the thumb and fingertips.
        # The performance pose tracks the grille centre in forearm space.
        a.verts[:]=[(x-.003,y,z-.012) for x,y,z in a.verts]
        return
    def sections(sides,pigment=None):
        # Each continuous loft has a reverse-wound bottom cap and an upper
        # cap. Follow its actual section vertices, including folded edges.
        start=None
        for face in a.faces:
            if len(face)!=sides:continue
            if face[0]>face[-1]:
                if pigment and tuple(a.cols[4*face[0]:4*face[0]+3])!=a.lin(pigment)[:3]:
                    continue
                start=face[-1]
            elif start is not None:
                yield range(start,face[-1]+1,sides)
                start=None

    def rings(sides,pigment=None):
        return next(sections(sides,pigment))

    if part.startswith(("Thigh","Shin")):
        # A softer, continuous wash on the main denim panels. Preserve the
        # thread and pocket colours and the deeper wear at the hem.
        indigo=a.lin(a.pants)
        for base in rings(36):
            for i in range(base,base+36):
                z=a.origin3.z+a.verts[i][2]
                blend=.46*min(1.,max(0.,(z-.12)/.18))
                for j in range(3):
                    a.cols[4*i+j]+=blend*(.96*indigo[j]-a.cols[4*i+j])
        return

    def world(index):
        return a.Vector(a.verts[index])+a.origin3

    def centre(base,n):
        return sum((world(base+i) for i in range(n)),a.Vector((0,0,0)))/n

    def press(rows,n,strength):
        # The interfacing stiffens the ripples in the direction of the
        # stitch line. Leave the rest of each panel loose.
        weights={}
        for base in rows[1:-1]:
            for i in range(base,base+n):
                weight=strength(world(i))
                if weight>.005:weights[i]=weight
        for _ in range(4):
            offsets={i:(world(i-n)+world(i+n)-2.*world(i))*w*.4 for i,w in weights.items()}
            for i,delta in offsets.items():
                a.verts[i]=tuple(world(i)-a.origin3+delta)

    def facing(previous,row,reverse=False):
        if not previous:return
        for i in range(1,len(row)):
            q=(previous[i-1],previous[i],row[i],row[i-1])
            a.faces.append(q[::-1] if reverse else q)

    if part in ("ArmL","ArmR","ForeL","ForeR"):
        # A soft woven facing picks up the shoulder seam, curls around the
        # outside of the elbow and finishes just under the gathered cuff.
        s=1 if part.endswith("R") else -1
        upper=part.startswith("Arm")
        n=36
        rows=rings(n)
        press(rows,n,lambda p:a.bell(p.z,1.16,.145)*a.bell(p.y,-.011,.065))
        # Both sleeves rotate around the same axis. Fit the adjoining
        # rings to one arc and tuck their end caps just inside the cloth.
        elbow=[(1.106,.084),(1.116,.09),(1.124,.093)] if upper else [
            (1.127,.085),(1.114,.09),(1.097,.09)]
        for j,(z,radius) in enumerate(elbow):
            base=rows[j] if upper else rows[-1-j]
            blend=(1.,.94,.63)[j]
            for i in range(n):
                angle=i*2*pi/n
                p=a.Vector((.289*s+radius*cos(angle),-.017+radius*sin(angle),z))
                a.verts[base+i]=tuple(world(base+i).lerp(p,blend)-a.origin3)
                old=a.cols[4*(base+i):4*(base+i+1)]
                a.cols[4*(base+i):4*(base+i+1)]=tuple(
                    lo+.74*blend*(hi-lo) for lo,hi in zip(old,a.lin(a.shirt)))
        lip=[]
        edge=[]
        piping=[]
        previous=[]
        for j,base in enumerate(rows):
            t=j/(len(rows)-1)
            # Finish the bright thread just before the elbow gusset. The
            # two pieces cross here in a deep bend, especially at the mic.
            z=centre(base,n).z
            turn=min(1.,abs(z-1.122)/.132)
            fade=turn*turn*(3.-2.*turn)
            alpha=(0. if s>0 else pi)+s*((-.18+.46*t-.08*sin(t*pi)) if upper else .23-.41*t)
            taper=((1.-.8*t**11) if upper else .75+.25*t)*(.6+.4*fade)
            piping.append(.0003+.0012*fade)
            row=[]
            for u,h,c in [(-.27,.0003,"122893"),(-.235,.003,"12266c"),(-.18,.003,"2a54b8"),
                          (0.,.0024,"20388a"),(.15,.003,"1c348c"),(.18,.0038,"8dbcf0"),
                          (.23,.0038,"c1dbf6"),(.27,.0004,"213c9d")]:
                theta=alpha+u*taper
                col=(theta*n/(2*pi))%n
                i=int(col)
                point=world(base+i).lerp(world(base+(i+1)%n),col-i)
                point+=a.Vector((cos(theta),sin(theta),0))*h
                if u==-.235:edge.append(point)
                if u==.23:lip.append(point)
                dye=tuple(a0+fade*(a1-a0) for a0,a1 in zip(a.lin("233e9d"),a.lin(c)))
                row.append(a.V(point,dye,.25))
            facing(previous,row)
            previous=row
        a.tube("4562ac",edge,piping,5)
        a.tube("76a7e4",lip,piping,5)
        if upper:return
        # Contrast yarn courses on the rib cuff.
        for height,radius,colour in [(.844,.0021,"a5c6ed"),(.851,.0013,"7fafe3"),(.882,.0017,"122d85")]:
            path=[(.289*s+.063*cos(i*pi/18),.026+.069*sin(i*pi/18),height) for i in range(37)]
            a.tube(colour,path,radius,5)
        return
    if part!="Torso":return
    # Cut the slot and folded welt on the front of the actual rippled
    # jacket, reusing the two original pocket sections on each side.
    rows=rings(52)
    press(rows,52,lambda p: a.bell(p.z,1.057,.079)*a.bell(abs(p.x),.178,.064)
          if p.y>.035 else 0.)
    # The high blue chest shell used to poke through the inside of
    # the white band. Cut the front in a scoop behind the neck seam.
    for base in rows:
        for i in range(base,base+52):
            p=world(i)
            if p.z<1.403:continue
            u=min(1.,(p.z-1.403)/.116)
            front=min(1.,max(0.,(p.y+.046)/.076))
            scoop=u*u*(3.-2.*u)*front*math.exp(-(p.x/.139)**4)
            a.verts[i]=tuple(p-a.origin3-a.Vector((0.,.007*scoop,.051*scoop)))
    shell=[[world(base+i) for i in range(27)] for base in rows]
    def jacket_depth(x,z):
        def at_x(ring):
            for left,right in zip(ring,ring[1:]):
                if right.x<=x:break
            t=max(0.,min(1.,(x-left.x)/(right.x-left.x)))
            return left.lerp(right,t)
        lower=at_x(shell[0])
        for ring in shell[1:]:
            upper=at_x(ring)
            if upper.z>=z:break
            lower=upper
        return lower.lerp(upper,(z-lower.z)/(upper.z-lower.z)).y

    for n,c,section in [
        (8,"0c1b59",[(-8,-1,"213e96"),(-7,3,"203471"),(-5,5,"102875"),
                     (0,5,"121f58"),(5,5,"1f4396"),(7,4,"183e95"),
                     (8,1,"284b9a"),(6,-2,"284b9a")]),
        (7,"336fe0",[(2,0,"173573"),(3,7,"183985"),(5,9,"537fe4"),
                     (8,9,"2d56bb"),(20,6,"284db6"),(23,6,"5177c3"),(24,-1,"14306d")])]:
        for loft in list(sections(n,c)):
            side=1 if centre(loft[0],n).x>0 else -1
            for j,base in enumerate(loft):
                t=j/(len(loft)-1)
                end=j in (0,len(loft)-1)
                for i,(u,lift,dye) in enumerate(section[:: -side]):
                    u*=.0008 if end else .001
                    x=side*(.119+.073*t-.84*u)
                    z=1.148-.109*t-.54*u
                    y=jacket_depth(x,z)+.001*lift
                    a.verts[base+i]=tuple(a.Vector((x,y,z))-a.origin3)
                    a.cols[4*(base+i):4*(base+i+1)]=a.tint(dye,.70 if end else 1.)
                    a.families[base+i]=.25
    # Reinforce both ends of the pocket slit. An extra turn of twill
    # bridges the opening, secured by a short pair of waxed bartacks.
    def pocket(t,u,s,h):
        x=s*(.119+.073*t-.84*u)
        z=1.148-.109*t-.54*u
        return a.Vector((x,jacket_depth(x,z)+h,z))
    for s in (-1,1):
        for t in (.022,.978):
            previous=[]
            for step in (-.048,-.033,.033,.048):
                h=.009 if abs(step)<.04 else .004
                row=[]
                for u,c in [(-.012,"183597"),(-.01,"4565b9"),(0.,"2348aa"),
                            (.021,"2547ac"),(.025,"436ac9"),(.026,"213782")]:
                    edge=u in (-.012,.026)
                    p=pocket(t+step,u,s,.001 if edge else h+.0015)
                    row.append(a.V(p,c,.25))
                facing(previous,row,s>0)
                previous=row
            for offset in (-.017,.017):
                a.tube("82a6d9",[pocket(t+offset,u,s,.011) for u in (-.009,.005,.021)],.0012,5)
        for i in range(11):
            t=.082+.077*i
            a.tube("587bc7",[pocket(t,.017,s,.0076),pocket(t+.045,.017,s,.0076)],.0011,4)

        # Dark workwear snaps sit just below the openings.
        snap=pocket(.78,.046,s,.003)
        normal=a.Vector((.43*s,1.,.08)).normalized()
        a.hardware(snap,normal,[(-.004,.008,"102036",0),(.002,.009,"1c2430",0),
                   (.004,.008,"515860",1),(.0046,.005,"242738",0),(.0048,.003,"343d51",0)],12)
    # The scarlet chest embroidery on his blue jacket, drawn as a tiny
    # sound wave so the mark still belongs to the performer.
    for j,h in enumerate((.012,.026,.042,.019,.03,.012)):
        x=-.146-.0068*j
        z=1.272+.006*(j/5)
        h*=.81
        pts=[a.Vector((x,jacket_depth(x,z+h*t)+.0027,z+h*t)) for t in (-.5,-.4,0,.4,.5)]
        a.tube("d1223a" if j!=2 else "ef3941",pts,[.0013,.0025,.0027,.0025,.0013],6)
    # Flatten the old rolled collar into an overlocked edge, seating the
    # knitted band on the varying depth and pitch of the underlying shirt.
    rim=rings(9,"fff8ee")
    for i in range(rim.start-1,-1,-1):
        r,g,b=a.cols[i*4:i*4+3]
        if not (r>0 and abs(g/r-.963)<.005 and abs(b/r-.874)<.005):break
        a.families[i]=.25
    previous=[]
    hem=[]
    def neckline(t):
        return a.Vector((.126*t,.127-.016*t*t,1.487+.024*t*t+.004*t))
    for j,base in enumerate(rim):
        t=2*j/(len(rim)-1)-1.
        midpoint=centre(base,9)
        top=neckline(t)
        for i in range(9):
            p=top+(world(base+i)-midpoint)*.47
            a.verts[base+i]=tuple(p-a.origin3)
            a.families[base+i]=.25
        row=[]
        for dz,dy,shade in [(0,.002,1.),(.004,.0045,.96),(.017,.0035,.88),
                           (.021,.004,.68),(.024,.001,.93)]:
            u=dz/.037
            p=top+a.Vector((.002*t*u,dy+u*(.021-.005*t*t),-dz))
            row.append(a.V(p,a.tint("f9f7f0",shade),.25))
            if dz==.021:hem.append(p)
        facing(previous,row,True)
        previous=row
    a.tube("ede5d5",hem,.0011,5)

    # A single closed yoke joins the front inset to the side seams and
    # wraps under the hood. Its inner edge rolls down inside the neck.
    # The front quarter shares the existing topstitch's exact stations.
    loops=[]
    front_count=3*(len(rim)-1)
    for j in range(4*front_count):
        theta=pi*.5*(j/front_count-.5)
        sx,cy=sin(theta),cos(theta)
        if j<=front_count:
            outside=neckline(2*j/front_count-1.)
        else:
            # Continue both ends of the front curve around the shoulder.
            # Bury the outer edge in the jacket so it has no free points.
            transition=min(1.,max(0.,(.707107-cy)/.53))
            drop=transition*transition*(3.-2.*transition)
            outside=a.Vector((sx*(.126*sqrt(2.)-.017*drop),
                              cy*(.111*sqrt(2.)-.048*drop),
                              1.511+.004*sqrt(2.)*sx-.049*drop))
        band_edge=a.Vector((.086*sx,.004+.078*cy,1.515-.012*cy+.002*sx))
        radial=a.Vector((sx,cy,0.))
        up=a.Vector((0.,0.,1.))
        rib=cos(theta*96)
        row=[]
        for t,arch,shade in [(0.,0.,.94),(.24,.001,.98),(.57,.002,.93),(.84,.001,.86),(1.,0.,.76)]:
            point=outside.lerp(band_edge,t)+up*arch
            row.append(a.V(point,a.tint("f5f1e7",shade),.25))
        for offset,height,gain in [(0.,.002,.89),(-.001,.0035,1.03),
                                   (-.005,.005,.96),(-.010,.004,.88),
                                   (-.015,.001,.71),(-.02,-.006,.54)]:
            point=band_edge+radial*offset+up*(height+.00043*rib)
            row.append(a.V(point,a.tint("f9f6ed",gain+.094*rib),.25))
        loops.append(row)
    for j,row in enumerate(loops):
        facing(loops[j-1],row)
    def restitch(old,n,stations):
        # Subdivide the supplied loft in place. Keep the original vertices
        # in use so the drawcord guides stay aligned with the palette.
        first=a.faces.index(tuple(reversed(range(old.start,old.start+n))))
        del a.faces[first:first+2+(len(old)-1)*n]
        loops=[]
        for j,station in enumerate(stations):
            row=[]
            for k,(p,dye,material,flow) in enumerate(station):
                if j<len(old):
                    i=old[j]+k
                    a.verts[i]=tuple(p-a.origin3)
                    a.cols[4*i:4*i+4]=a.lin(dye)
                    a.families[i]=material
                    a.flow_coords[i]=flow
                else:i=a.V(p,dye,material,flow)
                row.append(i)
            loops.append(row)
        a.stitch(loops)

    def round_row(p,axis,n,r,colour,material,flow):
        across=axis.cross(a.Vector((1,0,0))).normalized()
        up=axis.cross(across)
        return [(p+r*(cos(2*pi*i/n)*across+sin(2*pi*i/n)*up),colour,material,flow)
                for i in range(n)]

    # Cotton cord comes out of a metal eyelet, droops over the placket,
    # then returns to vertical. Its knot and aglet move as one unit.
    cords=list(sections(8,"faf2dc"))
    tips=list(sections(8,a.chrome))
    stops=list(sections(20,a.ink))
    for cord,aglet,stop in zip(cords,tips,stops):
        start=centre(cord[0],8)
        side=1 if start.x>0 else -1
        path=a.spline_samples([start+a.Vector((side*x,y,z)) for x,y,z in [
            (0,0,0),(.001,.017,-.012),(.006,.031,-.041),
            (.011+.006*side,.039,-.082),(.008+.01*side,.037,-.117),
            (.001+.011*side,.033,-.168-.023*side)]],4)
        rope=[]
        for i,p in enumerate(path):
            axis=(path[min(i+1,len(path)-1)]-path[max(i-1,0)]).normalized()
            t=(start.z-p.z)/(start.z-path[-1].z)
            row=round_row(p,axis,8,.0051,"f4eede",.25,(2.,t*t))
            for j in range(8):
                gain=1.+.17*sin(pi*.5*j+i*1.55)
                row[j]=(row[j][0],a.tint("f4eede",gain),.25,(2.,t*t))
            rope.append(row)
        restitch(cord,8,rope)
        end=path[-1]
        for rows,n,profile in [
            (aglet,8,[(-3,5,"324780"),(-2,7,"91b1cf"),(0,7,"e1e4de"),
                  (2,6,"586e99"),(4,6,"92abce"),(18,6,"bed6e5"),
                  (20,5,"607496"),(20,4,"304370")]),
            (stop,20,[(-11,5,"aea99c"),(-10,6,"ebe4d5"),(-6,7,"e2daca"),(-3,5,"8f9bb7")])]:
            stations=[round_row(end+axis*(dz*.001),axis,n,r*.001,c,
                                .125 if n==8 else .25,(2.,1.)) for dz,r,c in profile]
            restitch(rows,n,stations)

    # Press the outer edge of the zipper tape into a narrow fold. Place
    # the lockstitches on the raised side where the seam catches light.
    for edge in list(sections(6,"547dea")):
        side=1 if centre(edge[0],6).x>0 else -1
        stations=[]
        previous=None
        for base in edge:
            mid=centre(base,6)
            def tape(u,v):
                return mid+a.Vector((u*side*.001,v*.001,0.))
            profile=[(-8,2,"193e97"),(-6,4,"3254b9"),(-1,3,"4466cb"),
                     (2,1,"1a3f9c"),(6,-2,"2345ae"),(7,-6,"163681")]
            stations.append([(tape(u,v),c,.25,0.) for u,v,c in profile[:: -side]])
            thread=tape(-2,3.5)
            if previous is not None:
                a.tube("7693d2",[previous.lerp(thread,.18),previous.lerp(thread,.72)],.0011,4)
            previous=thread
        restitch(edge,6,stations)

    # The gray inner layer peeks through the open lapels. Roll it over
    # the cream crewneck on one side and let the other fall more loosely.
    for opening in list(sections(10,"274ac5")):
        side=1 if centre(opening[0],10).x>0 else -1
        loops=[]
        for base in opening:
            root=centre(base,10)
            if root.z<1.224:continue
            t=(root.z-1.224)/.262
            span=.019+(.038+.006*side)*t**1.3
            ring=[]
            for u,depth,dye in [(0.,.008,"434854"),(.21,.017,"6b727e"),
                    (.48,.019,"8d9293"),(.75,.023,"a4a6a6"),
                    (.91,.022,"b2b4b4"),(1.,.016,"878c91"),(.9,.008,"676e75")]:
                fold=.004*sin(t*13+side*1.1)*u
                p=root+a.Vector((-side*u*span,depth+fold,.012*t**4*u))
                ring.append(a.V(p,dye,.25))
            loops.append(ring[::side])
        a.stitch(loops)

    # The soft gray inner hood sits below the folded canvas collar.
    # Carry the colour and the small drop through both rows of stitching.
    def settle(p):
        return a.Vector((p.x*.96,p.y,p.z-.02*a.bell(p.z,1.54,.077)-.027*p.x))
    hood=rings(42)
    press(hood,42,lambda p:min(.92,(p.x/.135)**2))
    for base in hood:
        for i in range(base,base+42):
            p=world(i)
            a.verts[i]=tuple(settle(p)-a.origin3)
            a.cols[i*4:i*4+4]=a.tint("a2a5a6",.27+1.18*a.cols[i*4+2])
            a.families[i]=.25
    for n,c,new in [(7,"122986","5d636b"),(5,"6192ea","b4b9bc")]:
        for rows in list(sections(n,c)):
            for i in range(rows.start,rows.stop):
                a.verts[i]=tuple(settle(world(i))-a.origin3)
                a.cols[i*4:i*4+4]=a.lin(new)
                a.families[i]=.25

    # Wrap the hood facing over a dark lining, with a continuous topstitch.
    linings=list(sections(9,"193082"))
    facings=[row for row in sections(10,a.blue) if len(row)==8]
    piping=list(sections(6,"436aed"))
    for lining,outer,edge in zip(linings,facings,piping):
        side=1 if centre(lining[0],9).x>0 else -1
        path=a.spline_samples([settle(centre(base,9)) for base in lining],3)
        inside=[]
        outside=[]
        trim=[]
        seam=[]
        for j,p in enumerate(path):
            axis=(path[min(j+1,len(path)-1)]-path[max(j-1,0)]).normalized()
            out=-side*axis.cross(a.Vector((0,0,1))).normalized()
            up=side*axis.cross(out)
            def point(u,v):
                return p+.00083*(u*out+v*up)
            for channel,section in [
                (inside,[(-19,-18,"4c515b"),(-6,-28,"595e69"),(14,-23,"666d77"),
                         (16,15,"727885"),(7,25,"878d93"),(-8,26,"96999c"),
                         (-19,21,"8a9197"),(-21,15,"777d81"),(-21,-9,"60666a")]),
                (outside,[(6,-25,"595f64"),(19,-25,"777c84"),(26,-21,"8b8f92"),
                          (28,-16,"939a9f"),(26,-13,"797e84"),(28,9,"a4a6a7"),
                          (26,17,"afb3b8"),(20,24,"b9bbba"),(10,26,"b9bcbf"),(4,19,"868e94")])]:
                channel.append([(point(u,v),c,.25,0.) for u,v,c in section[::side]])
            trim.append(round_row(point(19,24),axis,6,.0021,"c1c4c3",.25,0.))
            seam.append(point(28,-12))
        restitch(lining,9,inside)
        restitch(outer,10,outside)
        restitch(edge,6,trim)
        for p,q in zip(seam,seam[1:]):
            a.tube("bdbfc2",[p.lerp(q,.12),p.lerp(q,.72)],.0013,4)

    # Roll each half of the shirt collar out from the neckline and over
    # the shoulder. The right point sits a little lower, with one snap.
    for side in (-1,1):
        def curve(points):
            return a.spline_samples([a.Vector((side*x,y,z)) for x,y,z in points],4)
        root=curve([(.115,.144,1.461),(.127,.119,1.487),(.143,.081,1.502),
                    (.153,.022,1.511),(.149,-.042,1.504),(.122,-.112,1.483)])
        edge=curve([(.185,.137,1.378-.012*side),(.204,.129,1.388-.011*side),
                    (.224,.099,1.418),(.232,.033,1.452),(.206,-.047,1.475),(.163,-.112,1.478)])
        loops=[]
        seam=[]
        for j,(p,q) in enumerate(zip(root,edge)):
            along=root[min(j+1,len(root)-1)]-root[max(0,j-1)]
            front=side*along.cross(q-p).normalized()
            def fold(t,h):
                return p.lerp(q,t)+front*(h+.012*sin(t*pi)+.004*cos(.39*j)*sin(2*t*pi))
            ring=[]
            for t,h,gain in [(0.,-.003,.62),(.04,.001,.94),(.20,.003,1.21),
                             (.51,.002,1.12),(.84,.002,.98),(.96,.003,1.18),
                             (1.,0.,.93),(.98,-.004,.52),(.49,-.006,.62),(.14,-.005,.72)]:
                ring.append(a.V(fold(t,h),a.tint(a.blue,gain),.25))
            loops.append(ring[:: -side])
            seam.append(fold(.90,.0032))
            if j==3 and side>0:
                a.hardware(fold(.72,.003),front,[(-.003,.006,"233049",0),
                           (.002,.007,"212a38",0),(.003,.005,"37435b",1)],12)
        a.stitch(loops)
        for p,q in zip(seam,seam[1:]):
            a.tube("7192bc",[p.lerp(q,.15),p.lerp(q,.72)],.0011,4)

    # Ease the jacket away from the waist and let the open placket drift.
    # All trim and seam points take the same displacement as their panel.
    tooth=a.lin("d6deed")
    for i,(x,y,z) in enumerate(a.verts):
        height=z+a.origin3.z
        ease=a.bell(height,1.125,.117)
        dx=x*.066*ease+.009*ease*a.bell(x,.0,.179)*a.bell(y,.17,.09)
        drop=.012*a.bell(height,1.485,.066)*a.bell(x,.0,.098)*a.bell(y,.136,.043)
        if tuple(a.cols[4*i:4*i+4])==tooth:
            dx+=.002 if x>0 else -.002
            a.cols[4*i:4*i+4]=a.lin("b8b9b1")
            a.families[i]=.125
        a.verts[i]=(x+dx,y,z-drop)
