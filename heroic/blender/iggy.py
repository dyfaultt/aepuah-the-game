"""Iggy. A long, lean face, relaxed smile and layered side-swept cut."""

SKIN="e6a780"
HAIR="4f3b2b"
DIRECTION="A"

def shape(x,y,z):
    h=max(0.,z-1.796)
    z-=.024*bell(x,.041,.039)*bell(z,1.944,.046)
    z-=.017*bell(x,-.15,.048)*bell(z,1.885,.07)
    y-=.013*bell(y,.134,.047)*bell(z,1.858,.076)
    x+=.009*bell(x,-.175,.036)*bell(z,1.883,.061)
    flare=bell(z,1.785,.064)
    y-=.017*bell(y,.157,.045)*bell(z,1.85,.067)
    z-=.012*bell(x,-.09,.069)*bell(y,.137,.051)
    if DIRECTION=="B":
        return x*(.928+.068*flare),y,z-h*.135
    return x*(.936+.085*flare),y,z-h*.059-.052*x*flare

def haircut():
    # Foreground X is mirrored when looking at the character head-on.
    # The fringe falls out from a part over his right brow, then flicks up
    # past the opposite ear. The shorter side breaks into uneven tufts.
    rng=random.Random(9012)
    hue={"A":HAIR,"B":"56402e","C":"483126"}[DIRECTION]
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
            z=bottom+t*(1.933-bottom)
            r=.151-.024*max(0.,(1.76-z)*6.5)**2
            r*=sqrt(max(.0005,1.-(max(0.,z-1.802)/.131)**2))
            if row==0:r-=.02;z+=.013
            layer.append(V((cos(a)*r,f*r-.014+.015*front,z),
                           tint(hue,.48+.22*t+.062*sin(13*a+t*6)),.75))
        cap.append(layer)
    stitch(cap)

    # Artist guides in millimetres from the centreline, with a separate
    # thickness profile for each group of locks.
    def sweep(points,widths,base=1.,depth=.53,steps=2,flutes=3,split=False):
        # Ease the artist guide around the head while retaining the flicks.
        if DIRECTION=="B":
            # Fuller turn over his left ear, shorter right temple and nape.
            points=[(x*(1.016 if x<0 else .93),y*.976,
                     z-7*bell(z,1930,52)+10*bell(z,1625,43))
                    for x,y,z in points]
            depth*=.89
        elif DIRECTION=="C":
            # Give the crest a strong diagonal; tuck one side behind the ear.
            points=[(x*(.89 if x>0 else 1.018)-9*bell(z,1930,44),
                     y,z+(10-.118*x)*bell(z,1930,59)+10*bell(x,145,29))
                    for x,y,z in points]
            depth*=1.08
        guide=[Vector(p)*.001 for p in points]
        path=[p if i in (0,len(guide)-1) else .15*(guide[i-1]+guide[i+1])+.70*p for i,p in enumerate(guide)]
        radii=[v*.00091 for v in widths]
        normal=(path[0]-Vector((0.,-.012,1.766))).normalized()
        seed=rng.uniform(0.,6.28)
        lock(path,radii,tint(hue,base),seed,normal,depth,steps,flutes)
        # Only the largest fringe clumps get a second bevel. Follow a
        # single edge of the lock to its tip, with no crossing filaments.
        if not split or flutes<3 or max(radii)<.018:return
        edge=[]
        for i,p in enumerate(path):
            d=(path[min(i+1,len(path)-1)]-path[max(i-1,0)]).normalized()
            n=(p-Vector((0.,-.012,1.766))).normalized()
            s=n.cross(d).normalized()
            t=i/(len(path)-1)
            edge.append(p-s*(.65*radii[i]+.005*t**3)+n*(.82*radii[i]*depth))
        lock(edge,[r*.338 for r in radii],tint(hue,base*1.17),seed,normal,.54,2,1)

    # Nape curls, with a second row flipping back over the ears.
    for row,count in enumerate([13,10]):
        for j in range(count):
            a=pi*(1.045+.91*(j+rng.uniform(-.16,.16))/(count-1))
            nx,ny=cos(a),sin(a)
            z=1619+abs(nx)**3*33+row*51+rng.uniform(-10,12)
            end=(1 if nx<0 else -1)*rng.uniform(31,54)
            points=[(nx*r-ny*end*t,ny*r+nx*end*t-12,h)
                    for r,t,h in [(113,-.74,1803+56*row),(151,-.6,1753+58*row),
                                  (145+9*row,.32,z+61),(137+16*row,.3,z+21),
                                  (146+16*row,.68,z+4),(152+18*row,1.22,z+14*rng.random())]]
            sweep(points,[11,26,25,19,7,.3],rng.uniform(.72,1.2),.49,2,2,j%3==1)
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
            x=25-43*t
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
        # Overlapping temple layers fill the hollow between crown and ear.
        # They tuck backwards under the larger wave without crossing it.
        side_guides=[
            [(112,74,1880),(147,73,1844),(168,55,1813),(174,16,1780),(172,-19,1770),(157,-53,1772),(136,-75,1784)],
            [(118,50,1902),(148,42,1870),(171,20,1828),(179,-5,1803),(174,-43,1789),(158,-69,1791),(135,-86,1808)],
            [(118,21,1897),(148,6,1864),(169,-14,1842),(177,-44,1817),(166,-66,1801),(149,-83,1796),(127,-104,1804)]]
        for j,points in enumerate(side_guides):
            sweep([(x*side,y,z+side*(3-j*2)) for x,y,z in points],
                  [10,24,25,25,19,9,.2],1.04+.09*j,.61,3,2)
        sweep([(side*x,y,z) for x,y,z in [(95,99,1815),(114,106,1780),
               (136,92,1764),(144,80,1743),(135,63,1726),(127,64,1705)]],
              [5,13,15,11,6,.2],.98,.57,3,2)

    # A low, tousled fringe. Stagger the starts across the crown so the
    # overlap reads as a broad sweep instead of a central parting.
    # Swept top left by the off-centre cowlick. Two short broken sections
    # over the brow and a much longer arc carried over the other ear.
    guides=[
        ([(57,71,1873),(71,121,1879),(107,131,1841),(117,113,1783),
          (141,92,1752),(169,53,1762),(175,9,1801)], [11,27,30,25,18,10,.2],1.17),
        ([(55,92,1881),(61,135,1853),(81,146,1817),(87,139,1778),
          (112,122,1755),(151,91,1767)], [9,17,18,16,9,.3],1.26),
        ([(64,71,1886),(56,126,1879),(2,157,1834),(-35,164,1806),
          (-89,153,1796),(-139,124,1811),(-161,69,1836)], [10,29,34,30,23,16,.2],1.42),
        ([(62,78,1912),(27,117,1903),(-33,154,1864),(-83,150,1816),
          (-120,132,1802),(-153,97,1817),(-173,51,1857)], [7,28,29,27,20,12,.25],1.23),
        ([(39,51,1898),(-4,107,1922),(-65,132,1895),(-108,136,1848),
          (-146,109,1817),(-179,67,1834),(-181,27,1861)], [6,26,30,26,22,12,.2],1.36),
        ([(60,113,1878),(48,146,1841),(56,158,1814),(45,163,1774),
          (22,151,1755),(7,142,1750)], [7,14,13,11,5,.2],1.41),
        ([(58,117,1866),(30,155,1837),(23,159,1803),(2,160,1776),
          (-33,153,1774),(-68,142,1788)], [7,13,14,10,7,.25],1.14),
        ([(48,112,1871),(18,163,1841),(-16,168,1826),(-59,163,1805),
          (-102,153,1804),(-141,121,1822)], [9,12,15,14,8,.25],1.53),
        ([(48,116,1879),(25,145,1851),(18,167,1832),(26,172,1801),
          (13,159,1766),(-4,144,1751)], [4,6,9,7,4,.2],1.65),
        ([(27,92,1884),(37,139,1901),(-1,154,1873),(-35,165,1831),
          (-84,155,1812),(-121,136,1816),(-153,103,1832)], [6,17,19,15,13,9,.2],1.39)]
    guides.extend([
        ([(37,88,1884),(15,112,1881),(-26,131,1842),(-53,138,1808),
          (-81,129,1788),(-118,105,1786)], [9,25,34,28,19,.2],.89),
        ([(14,114,1876),(-6,142,1846),(-23,155,1810),(-61,142,1784),
          (-112,118,1782),(-136,99,1802)], [7,18,16,12,7,.21],1.28)])
    for j,(points,widths,tone) in enumerate(guides):
        if DIRECTION=="C":
            points=[(x-12*bell(z,1790,55),y,z+14*bell(z,1880,82)+11*bell(x,-152,54)) for x,y,z in points]
        if j==6:
            points=[(x,y,z+17*bell(x,-31,44)) for x,y,z in points]
        sweep(points,widths,tone,.56,3,3,j in (2,5))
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

    # Carry the diagonal sweep back into the whorl and bridge the gap
    # above the ear. The lower layers turn back gently behind the ear.
    for side in (-1,1):
        for j in range(4):
            x=15*j
            sweep([(side*13,52-x,1909),(side*(48+x*.5),86-x,1926),
                   (side*(89+x*.55),101-x,1899),(side*(124+x*.49),97-x,1864),
                   (side*(143+x*.32),63-x*.9,1829),(side*(171+x*.21),32-x,1824),
                   (side*171,-31-x,1845)], [8,22,26,24,18,10,.22],1.09+.068*j,.65,2,2)
            t=j/3
            sweep([(side*112,-62-45*t,1847),(side*(142-32*t),-79-49*t,1797),
                   (side*(144-47*t),-96-44*t,1745),(side*(139-66*t),-109-46*t,1712),
                   (side*(129-69*t),-135-32*t,1694),(side*(127-68*t),-153-30*t,1707)],
                   [7,17,22,20,11,.22],.99+.074*j)
