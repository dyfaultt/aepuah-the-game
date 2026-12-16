"""Iggy's stage jacket. Coordinates follow the sweater before fitting."""

from math import sin, cos, pi


# Shadow, folded cloth, topstitch, face of patch, signal and accent.
PALETTE = {
    "A": ("091949", "1747b5", "80baff", "0c245b", "f2f7ff", "77eeff"),
    "B": ("0d1e32", "334e67", "91abc1", "182d40", "dce5da", "eca153"),
    "C": ("0e2044", "1e3e82", "9cbddc", "10274d", "d9edf9", "f09a67"),
}


def draw(c, route, back):
    shadow, fold, thread, felt, bright, accent = PALETTE[route]
    facing = 1 if back else -1

    # Read the same way from the front and back. The two unequal peaks
    # carry through from the tiny woven patch to the large back print.
    def signal(x, z, size, ink, alpha=1., weight=.081):
        knots = [(-.5, 0), (-.35, 0), (-.23, .17), (-.13, -.18),
                 (.035, .34), (.12, -.26), (.255, .085), (.33, 0), (.5, 0)]
        pts = [(x + facing*u*size, z + v*size) for u, v in knots]
        c.line(pts, size*weight, ink, alpha)

    def badge(x, z):
        # A merrowed edge on a clipped rectangular patch. The bottom
        # shadow sits beyond the stitching, separate from the backing.
        def border(r, drop=0.):
            return [(x+facing*u*r, z+v*r-drop) for u, v in
                    [(-.037, .026), (.022, .026), (.037, .011), (.037, -.026),
                     (-.026, -.026), (-.037, -.015), (-.037, .026)]]
        c.poly(border(1.04, .002), shadow, .66)
        c.poly(border(1.), felt, .98)
        c.line(border(.967), .0026, thread, .80)
        c.stitch(border(.86), .00145, thread, .68)
        if route == "C":
            signal(x-.002*facing, z-.002, .055, accent, .94, .115)
        signal(x, z, .054, bright)
        c.line([(x+facing*.016, z+.020), (x+facing*.024, z+.012)],
               .0035, accent)

    # Ink stays above the ribbing, on the body panel of the hoodie.
    for s in (-1, 1):
        def side(points):
            return [(s*x, z) for x, z in points]

        start = 0. if back else .125
        c.line(side([(start,.991), (.172,.992), (.218,.994)]), .004, shadow, .52)
        c.stitch(side([(start,.995), (.171,.996), (.217,.998)]), .0018, thread, .69)
        # Double row tucked under the raglan seam.
        yoke = [(.094+.091*j/16, 1.492-.161*(j/16)**2) for j in range(17)]
        c.stitch(side(yoke), .0018, thread, .62)

        if back:
            # A curved seam shapes the side panel as it comes in at the waist.
            edge = [(.199,1.35), (.185,1.31), (.168,1.242), (.162,1.17),
                    (.166,1.105), (.189,1.003), (.192,.994)]
            c.poly(side(edge+[(.217,.994), (.197,1.154), (.212,1.35)]),
                   shadow, .24)
            c.line(side(edge), .0032, shadow, .55)
            c.stitch(side([(x-.004,z) for x,z in edge]), .0016, thread, .53)
            continue

        # Pocket bag follows the opening of the existing raised welt.
        # Leave its central 22 mm clear. Add folded edges and bar tacks.
        bag = [(.119,1.13), (.208,1.016), (.192,1.001), (.124,1.001),
               (.114,1.041), (.109,1.115)]
        c.poly(side(bag), fold, .54)
        c.stitch(side([(.12,1.101), (.118,1.047), (.128,1.006),
                       (.19,1.006)]), .0019, thread, .72)
        lip = [(.132,1.143), (.199,1.057)]
        c.line(side(lip), .006, shadow, .44)
        c.stitch(side(lip), .002, thread, .81)
        c.stitch(side([(.116,1.097), (.184,1.01)]), .002, thread, .77)
        for x,z in [(.122,1.13), (.205,1.019)]:
            ends = side([(x-.009,z-.007), (x+.010,z+.008)])
            c.line(ends, .007, shadow, .88)
            c.line(ends, .0034, thread, .91)
        if route == "C":
            c.poly(side([(.127,1.15), (.194,1.105), (.195,1.07)]), accent, .86)
            c.line(side([(.147,1.147), (.194,1.116)]), .004, bright)

    if not back:
        # Wearer's left, opposite the mic hand and outside the drawcord.
        if route == "B":
            c.poly([(-.182,1.32),(-.124,1.32),(-.124,1.217),(-.182,1.217)],
                   shadow, .36)
            c.stitch([(-.178,1.313),(-.178,1.222),(-.129,1.222),(-.129,1.313)],
                     .0018, thread, .84)
            c.line([(-.17,1.237),(-.149,1.237)], .007, accent)
        elif route == "C":
            for j in range(3):
                z = 1.341-.022*j
                c.poly([(.128,z), (.187,z-.039), (.184,z-.053), (.132,z-.010)],
                       accent if j==1 else bright, .84)
        badge(-.154, 1.279)
        return

    # Back artwork is below the hood. Two broken arcs suggest vinyl grooves.
    def groove(r, a, b, w, ink, alpha):
        pts = [(r*cos(t), 1.108+r*sin(t)) for t in
               [pi*(a+(b-a)*j/24)/180 for j in range(25)]]
        c.line(pts, w, ink, alpha)

    if route == "A":
        for offset in (0,180):
            groove(.072, 20+offset, 151+offset, .005, shadow, .48)
            groove(.065, 30+offset, 101+offset, .0025, thread, .48)
        signal(0., 1.108, .185, shadow, .63)
        signal(0., 1.111, .185, thread, .76, .048)
        c.line([(.099,1.111),(.111,1.111)], .006, accent, .87)
    elif route == "B":
        badge(.107, 1.082)
        c.line([(.075,1.05), (.119,1.05)], .003, thread, .83)
        c.line([(.127,1.05), (.14,1.05)], .003, accent)
    else:
        c.ellipse(0.,1.108,.097,.097,felt,.89)
        for offset in (0,180):
            groove(.096, 14+offset, 159+offset, .009, accent, .98)
            groove(.087, 55+offset, 151+offset, .003, bright, .86)
            groove(.073, 18+offset, 152+offset, .009, fold, .89)
            groove(.059, 60+offset, 121+offset, .003, thread, .79)
        signal(-.006, 1.098, .25, accent, .94, .088)
        signal(0., 1.108, .25, felt, 1., .091)
        signal(0., 1.108, .25, bright, 1., .052)
