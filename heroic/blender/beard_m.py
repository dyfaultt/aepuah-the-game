"""Dylan M's light moustache and silver hoops in MakeHuman head space."""

from math import cos, pi, sin
from random import Random


def _whiskers(a, at):
    # Short tapered cards follow the upper lip. The two halves overlap
    # slightly in the centre and fan out toward the corners of the mouth.
    rng = Random(6128)
    density = {"A": 1., "B": 1.28, "C": 1.46}.get(a.DIRECTION, 1.)
    for side in (-1, 1):
        # A low matte underlayer runs beneath the overlapping cards.
        prev=None
        for i in range(31):
            t=i/30
            rise=6.75-.048*t*t
            length=(.047 if a.DIRECTION=="C" else .039)*(.61+.42*sin(pi*t))
            row=[]
            for v,color in ((0.,"8c6046"),(.42,"67422d"),(.82,"69432e"),(1.,"8e6248")):
                x=side*(.001+.236*t+.019*t*v)
                y=rise-length*v
                row.append(a.V(at(x,y,.004+.004*sin(v*pi)),a.tint(color,.93+.17*sin(i*3.42)),.75))
            if prev:
                for j in range(3):
                    q=(prev[j],row[j],row[j+1],prev[j+1])
                    a.faces.append(q if side==1 else q[::-1])
            prev=row
        # Interleave longer swept hairs with a soft, uneven layer
        # of finer growth along the top edge beneath the nose.
        for i in range(120):
            fine = i % 2
            t = (i + rng.random()) / 120
            x0 = -.004 + .251*t + rng.uniform(-.0025, .0025)
            wave = sin(pi*t)
            y0 = 6.762 + .009*wave - .044*t*t + rng.uniform(-.012, .012)
            length = rng.uniform(.058, .078)*(.98 + .09*wave - .20*t*t)
            reach = .004 + .039*t + rng.uniform(-.013, .013)
            bend = rng.uniform(-.008, .008)
            half = rng.uniform(.0020, .0038)*(.77 + .21*wave - .25*t**3)*density
            height = rng.uniform(.008, .015)
            shade = rng.uniform(.63, 1.43)
            dye = rng.choice(("68412d", "643e2a", "7a4c31", "8b5d3b"))
            if fine:
                y0 += rng.uniform(-.017, .013)
                length *= .57
                reach *= .62
                half *= .69
                height *= .67
                shade *= 1.29
            prev = None
            # CCW from +Z. Both edges touch the projected skin at the
            # root and peel away from it gradually toward the tip.
            rows = ((0., .23, .20, .80), (.36, 1., .79, .97), (.72, .68, 1., 1.17))
            for f, w, lift, value in rows[:2 if fine else 3]:
                x = side*(x0 + reach*f**1.31 + bend*sin(pi*f))
                y = y0 - length*f
                color = a.tint(dye, shade*value)
                pair = tuple(a.V(at(x + k*w*half, y, height*lift), color, .75)
                             for k in (-1, 1))
                if prev is not None:
                    a.faces.append((prev[0], pair[0], pair[1], prev[1]))
                prev = pair
            point = at(side*(x0 + reach), y0 - length, height*.78)
            tip = a.V(point, a.tint(dye, shade*1.40), .75)
            a.faces.append((prev[0], tip, prev[1]))


def _piercings(a, at):
    # The lower rim of the nostril is an overhang. Anchor the hoop on
    # the outer wing, then curve beneath it and into the nasal opening.
    x, y, z = at(-.134, 6.897)
    hoop = [(x + dx, y + dy, z + dz) for dx, dy, dz in (
        (.000, .000, -.012), (-.003, -.009, -.004),
        (-.003, -.021, .002), (.000, -.034, .006),
        (.007, -.044, .009), (.017, -.051, .010),
        (.029, -.052, .008), (.040, -.048, .004),
        (.048, -.040, -.002), (.052, -.031, -.008),
        (.053, -.021, -.014), (.053, -.012, -.020))]
    a.tube(a.chrome, hoop, .0058, 7)
    a.ball(a.chrome, (x, y, z), (.008, .008, .008))

    # Follow the slope of the lobes towards the back of the ear.
    # The small second sleeper is on his left, just above the first.
    for side in (-1, 1):
        loops = [(.729, 6.837, .572, .048)]
        if side == 1:
            loops.append((.747, 6.873, .506, .039))
        for x, y, z, radius in loops:
            path = []
            for j in range(21):
                angle = pi*j/10
                u = radius*sin(angle)
                path.append((side*(x + .91*u), y + radius*cos(angle), z + .414*u))
            a.tube(a.chrome, path, .0077, 7)
        a.ball(a.chrome, (side*.745, 6.930, .549), (.013, .013, .013))


def draw(a, at):
    _whiskers(a, at)
    _piercings(a, at)
