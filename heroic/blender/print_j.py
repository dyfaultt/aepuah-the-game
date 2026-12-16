"""Dylan J's singlet. Paths are measured on the flat front and back panels."""


def _vent(c, rail, side, pitch, contrast):
    # Rail tuples hold height, inside seam and outside seam. Set the rows
    # in half-drop, preserving clearance at each edge as the panel narrows.
    inner = [(side*x, z) for z, x, _ in rail]
    outer = [(side*x, z) for z, _, x in rail]
    c.poly(inner + outer[::-1], '6c6879', .17*contrast)
    z = rail[0][0] + .006
    row = 0
    for (z0, a, b), (z1, d, e) in zip(rail, rail[1:]):
        while z < min(z1, rail[-1][0]-.004):
            t = (z-z0)/(z1-z0)
            left = a + (d-a)*t
            right = b + (e-b)*t
            x = left + .006 + (row % 2)*pitch*.5
            while x < right-.003:
                # A small pale crescent on the lower edge of the knit hole.
                c.ellipse(side*x, z-.00095, .00152, .00196, '9996a7', .28*contrast)
                c.ellipse(side*x, z, .00163, .00203, '070811', .85*contrast)
                x += pitch
            row += 1
            z += pitch*.89
    c.line(inner, .0058, '0d0e19', .47*contrast)
    for dx in (-.00195, .00195):
        c.stitch([(x+side*dx, z) for x, z in inner], .00145, 'ada7ae', .46*contrast)


def _crest(c, x, z, scale, face, edge):
    # A folded dart cut from three pieces of heat-transfer film.
    def facet(path, tone):
        c.poly([(x+scale*u, z+scale*v) for u, v in path], tone, .96)
    facet([(-.031,.021), (.031,-.002), (.007,-.006), (-.004,-.002)], face)
    facet([(-.027,.013), (-.005,-.005), (.011,-.018), (-.008,-.012)], edge)
    facet([(.001,-.008), (.014,-.010), (.015,-.018)], face)


def _racer(c, side, back):
    # Swept bands wrap under the ribs and resolve in a long point. The
    # negative space between the two bands reveals the original jersey.
    def band(points, colour, opacity):
        c.poly([(side*x, z) for x, z in points], colour, opacity)
    if back:
        band([(.128,1.273),(.053,1.175),(.085,1.190),(.151,1.233)],
             'ff4716', .96)
        band([(.120,1.255),(.053,1.175),(.104,1.216)], 'ff9638', .94)
        band([(.164,1.227),(.075,1.161),(.140,1.180)], 'db3416', .86)
    else:
        band([(.176,1.416),(.203,1.296),(.025,1.178),(.112,1.288)],
             'ff4b10', .98)
        band([(.176,1.416),(.137,1.297),(.025,1.178),(.112,1.288)],
             'ff9124', .96)
        band([(.160,1.386),(.105,1.287),(.067,1.247),(.120,1.320)],
             'ffd472', .94)
        band([(.199,1.275),(.063,1.166),(.123,1.180),(.202,1.230)],
             'f84017', .91)
    band([(.142,1.175),(.109,1.151),(.169,.997),(.140,1.129)],
         'ec4216', .83)


def draw(c, route, back):
    street = route == 'B'
    bold = route == 'C'
    strength = .64 if street else 1.
    # Stay inboard of the geometry seam, which tracks the changing waist
    # radius. Split at the armpit to follow the narrow racerback insert.
    rail = [(.956,.190,.211), (.998,.158,.186), (1.042,.139,.167),
            (1.101,.126,.153), (1.151,.128,.156), (1.201,.140,.175)]
    if back:
        rail += [(1.221,.136,.175),(1.249,.103,.146),(1.283,.073,.110),
                 (1.320,.051,.074),(1.355,.040,.053)]
    else:
        rail += [(1.229,.145,.193),(1.282,.146,.185),
                 (1.318,.143,.177),(1.365,.142,.166),(1.405,.149,.159)]
    for side in (-1,1):
        _vent(c, rail, side, .0074 if street else .0067, strength)
        if bold:
            _racer(c, side, back)
        elif not back:
            # Two slim reflective inlays where the strap meets the chest.
            c.poly([(side*x, z) for x,z in [(.134,1.418),(.143,1.422),
                    (.135,1.381),(.104,1.356),(.126,1.385)]],
                   'aaa6a4' if street else 'e85b22', .38 if street else .81)
            c.line([(side*.121,1.405),(side*.116,1.385),(side*.100,1.367)],
                   .0024, 'ede7d7', .47*strength)
    if back:
        # Leave the three raised chevrons on the spine unobstructed.
        for j in range(15):
            for i in range(-4,5):
                x = .0075*(i + .5*(j%2))
                if abs(x) < .010 + j*.00175:
                    c.ellipse(x, 1.374-.007*j, .0016, .0021, '080913', .68*strength)
    else:
        # Follow the actual U neckline, just below its orange binding.
        for depth in (.011, .015):
            c.stitch([(x, 1.38728+2.56*x*x-depth)
                      for x in (.006*j for j in range(-18,19))],
                     .00155, 'b2abba', .41*strength)
        if street:
            _crest(c, -.092, 1.327, .70, 'b8b8ba', '797b81')
        elif bold:
            _crest(c, 0., 1.319, 1.18, 'fff0c5', 'ff7123')
        else:
            _crest(c, -.092, 1.324, 1., 'fff2dc', 'ff6c21')
    for z in (.953,.957):
        c.stitch([(-.209,z),(.209,z)], .00155, 'a39eac', .39*strength)
