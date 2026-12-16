"""Braeden's cut-and-sewn tees. Artwork is registered to the unfitted cloth."""

from math import sin, cos, pi
from random import Random


def _seams(c, route, back):
    thread = {'A':'a89a90', 'B':'c0b5a4', 'C':'ffb933'}[route]
    shadow = '0c0b13'
    rng = Random(731+back)
    for sign in (-1, 1):
        # Follow the raised raglan. Keep both lines inside its rolled edge.
        yoke = [(sign*(.094+.091*t), 1.493-.161*t*t) for t in (j/16 for j in range(17))]
        c.line(yoke,.0046,shadow,.61)
        c.stitch(yoke,.0019,thread,.62)
        c.stitch([(x-.005*sign,z-.003) for x,z in yoke],.0015,thread,.34)
        # Abrasion along the side fold gradually disappears at the waist.
        for i in range(8):
            x = sign*rng.uniform(.187,.207)
            z = rng.uniform(.903,1.252)
            c.line([(x,z),(x-.004*sign,z+.021),(x-.003*sign,z+.034)],
                   rng.uniform(.0015,.0045),thread,rng.uniform(.065,.17))

    # Flat coverstitch above the hem, interrupted at the existing tears.
    for lo,hi in [(-.232,-.101),(-.045,.047),(.055,.233)]:
        edge = [(lo+(hi-lo)*j/14,.886+.0015*sin(j*.75)) for j in range(15)]
        c.line(edge,.006,shadow,.53)
        c.stitch(edge,.0018,thread,.62)
        c.stitch([(x,z+.005) for x,z in edge],.0015,thread,.43)
    # The weft runs past the edge of the hole, with a few short loose
    # fibres left where the seam pulled free of the knitted ground.
    for x,z,w,h in [(-.128,.93,.029,.004),(.157,.97,.025,.005),(-.073,.885,.016,.002)]:
        c.line([(x-w,z-.31*w),(x,z+.001),(x+w,z+.31*w)],.006,"110f19",.83)
        c.line([(x-.8*w,z-.31*w+.003),(x+w,z+.31*w+.004)],.0018,thread,.61)
        for s in (-1,1):
            edge = []
            for i in range(15):
                u = cos(i*pi/14)
                v = s*(h+.004)*sin(i*pi/14)
                edge.append((x+(w+.006)*u,z+v+.31*w*u+rng.uniform(-.002,.002)))
            c.line(edge,.007,'76645e',.18)
            c.stitch(edge,.0016,thread,.41)
            for a,b in edge[1:-1:2]:
                run = rng.uniform(.002,.011)
                c.line([(a,b),(a+run*.35,b+s*run)],.0015,thread,.44)


def _wear(c, x, z, width, rng, faded):
    # Fine breaks where the ink is stretched over the softer cotton.
    # Short branches chip the outer wing panels and tail, leaving eyes clear.
    ink = '343237' if faded else '181621'
    for u,v in [(-.31,-.08),(.22,-.18),(.09,-.257),(-.14,.11),(.32,.28)]:
        a,b = x+width*u,z+width*v
        path = [(a,b)]
        for _ in range(5):
            a += width*rng.uniform(-.009,.013)
            b += width*rng.uniform(.009,.028)
            path.append((a,b))
        c.line(path,.00165,ink,.72 if faded else .47)
        c.line([path[2],(path[2][0]-.007,path[2][1]+.005)],.0014,ink,.49)
    for _ in range(65 if faded else 24):
        a,b = x+width*rng.uniform(-.39,.39),z+width*rng.uniform(-.36,.28)
        if abs(a-x)<.113*width and b>z+.12*width:
            continue
        for _ in range(3):
            c.ellipse(a+rng.uniform(-.006,.006),b+rng.uniform(-.007,.007),
                      rng.uniform(.0014,.0037),.00145,ink,rng.uniform(.41,.87))


def _wing_echo(c):
    # Faint split wing veins across the shoulder blades. The ink wears
    # away in steps toward the tips, like a second pull of the screen.
    for s in (-1,1):
        def vein(path,width,opacity):
            c.line([(s*x,z) for x,z in path],width,'bb7951',opacity)
        vein([(.037,1.355),(.12,1.321),(.166,1.271),(.182,1.211),
              (.148,1.221),(.096,1.259),(.056,1.307)],.0034,.42)
        vein([(.061,1.337),(.105,1.281),(.147,1.241),(.178,1.215)],.0025,.39)
        vein([(.066,1.34),(.132,1.292),(.159,1.252)],.002,.31)
        vein([(.119,1.317),(.132,1.292),(.105,1.281),(.098,1.261)],.002,.35)
        vein([(.056,1.349),(.119,1.377),(.164,1.406)],.004,.43)
        for j in range(5):
            vein([(.109+.013*j,1.245-.009*j),(.101+.013*j,1.242-.009*j)],
                 .002,.42-.05*j)


def _hazard(c,back):
    yellow,red,black = 'ffcc24','ff3722','17101a'
    # Two split flashes and a broken sun sit underneath the fly. The
    # back uses the reverse diagonal so the flashes wrap in one direction.
    s = 1 if back else -1
    z = 1.232
    def slash(points,color):
        c.poly([(s*u,z+v) for u,v in points],color)
    slash([(-.176,-.205),(-.064,-.043),(-.136,-.064),(.108,.201),
           (.032,.067),(.161,.108)],red)
    slash([(-.155,-.235),(-.057,-.056),(-.131,-.11),(.072,.188),
           (.169,.221),(.034,.045),(.132,.077)],yellow)
    slash([(-.084,-.199),(.091,.028),(.143,.047)],red)
    slash([(.164,.184),(.194,.198),(.119,.124)],yellow)
    for i in range(6):
        for j in range(4):
            c.ellipse(s*(-.178+.014*i),z+.043+.015*j+.007*i,
                      .0016+.00062*i,.0016+.00062*i,red,.85)
    r = .128 if back else .143
    c.ellipse(0,z,r,r,black,.97)
    for start,end,ink,w in [(.06,.36,yellow,.008),(.43,.61,red,.004),
                            (.67,.87,yellow,.006),(.899,.99,red,.012)]:
        arc = [(s*r*cos(a),z+r*sin(a)) for a in
               (2*pi*(start+(end-start)*i/22) for i in range(23))]
        c.line(arc,w,ink)
    c.fly(0,z,.254 if back else .352,1.)


def draw(c,route,back):
    _seams(c,route,back)
    rng = Random(7291+back)
    if route=='C':
        _hazard(c,back)
        return
    if route=='A':
        if back:
            _wing_echo(c)
            z,width = 1.353,.153
            c.fly(0,z,width,.91)
        else:
            z,width = 1.25,.39
            c.fly(0,z,width,.97)
    else:
        z,width = (1.375,.126) if back else (1.256,.312)
        # The faint underprint peeks through the older, washed-out ink.
        for i in range(10):
            start = i*.628+rng.uniform(.03,.21)
            r = width*rng.uniform(.414,.438)
            arc = [(r*cos(start+j*.037),z+r*sin(start+j*.037)) for j in range(11)]
            c.line(arc,.0034,'d5ad84',rng.uniform(.21,.42))
        c.fly(0,z,width,.72)
    _wear(c,0,z,width,rng,route=='B')
