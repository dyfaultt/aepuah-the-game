"""Braeden's upper-lip hair, septum and sleeper hoops in MakeHuman space."""

from math import cos, pi, sin
from random import Random


def draw(a, at):
    rng = Random(9268)
    graphic = a.DIRECTION == "C"
    span = .278 if graphic else .266
    gain = {"A": 1.14, "B": .89, "C": .76}[a.DIRECTION]

    def edge(u, s):
        # A shallow break below the septum. The tail follows each
        # raised mouth corner, rolling into the smile crease.
        top = 6.779 - .062*u*u + .007*sin(9*u+s*.43)
        bottom = 6.704 + .036*(1.-u)**9 - .021*u**3
        bottom += .004*sin(14*u+s*.72) + .006*u**8
        if graphic:
            top += .006*sin(pi*u)
        return top, bottom

    def sweep(u, v):
        return .003 + span*u + v*(.023*sin(pi*u) + .012*u)

    def hair(x, y, d, ink, weight):
        return a.V(at(x, y, d+.0012), a.tint(ink, gain*weight), .75)

    def join(lo, hi, flip=False):
        for j in range(len(lo)-1):
            q = (lo[j], lo[j+1], hi[j+1], hi[j])
            a.faces.append(q[::-1] if flip else q)

    for s in (-1, 1):
        # A low nap sits against the changing surface of the upper lip.
        # Warm, sparse roots fade into a darker band of parted hairs.
        for i in range(25):
            u = i/24
            top, bottom = edge(u, s)
            top += rng.uniform(-.006, .005)
            bottom += rng.uniform(-.004, .005)
            tone = rng.uniform(.86, 1.26)*(1.+.68*(2*u-1)**6)
            col = []
            for v,d,pigment in ((0.,.0027,"ba795b"),(.30,.0074,"8e5d43"),
                                 (.69,.0088,"603c2e"),(1.,.0031,"ae7254")):
                x = s*sweep(u,v)
                col.append(hair(x, top+(bottom-top)*v, d, pigment, tone))
            if i:
                join(prev, col, s<0)
            prev = col

        # Short overlapping brush strokes, each with its own bend and
        # length. Keep the grain running outward as it meets the cheek.
        for i in range(21):
            u = (i+rng.uniform(.09,.9))/21
            top, bottom = edge(u,s)
            top += rng.uniform(-.009,.008)
            bottom += rng.uniform(-.006,.021)
            curl = rng.uniform(-.006,.008)
            lean = rng.uniform(-.006,.013)
            tone = rng.uniform(.55,1.55)
            for v,d,w in ((0.,.006,.0008),(.54,.014,.0043),(1.,.007,.0005)):
                x = s*(sweep(u,v)+lean*v+curl*sin(pi*v))
                y = top+(bottom-top)*v
                row = [hair(x+offset,y,d,"674032",tone) for offset in (-w,w)]
                if v:
                    join(prev,row,True)
                prev = row

        # Tilt the sleeper across the lobe so it remains visible from the
        # front. Both ends meet within the tissue above its lowest point.
        hoop = []
        for i in range(13):
            t = 2.*pi*i/12
            hoop.append((s*(.722+.024*sin(t)), 6.818+.067*cos(t), .581+.054*sin(t)))
        a.tube(a.chrome, hoop, .0086, n=6)

        # The ring enters the alar underside and clears the philtrum.
        # Depth follows the modified nose, keeping the metal circular.
        depth = at(0.,6.802,.024)[2]
        hook = []
        for i in range(8):
            t = -.75+2.00*i/7
            hook.append((s*.044*cos(t), 6.818-.041*sin(t),
                         depth-.023*(1.-i/7)**2))
        a.tube("817b79",hook,.0066,n=5)
        a.ball(a.chrome,hook[-1],(.0095,.0095,.0095),n=6,m=3)
