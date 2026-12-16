"""Dylan M's quarter-zip. Coordinates follow the pullover before posing."""


def _terminal(c,back):
    # Embroidered pair of angled keys with a small cursor underneath.
    x,z=(0.,1.418) if back else (.100,1.389)
    def mark(points):
        return [(x+u*(1 if back else -1),z+h) for u,h in points]
    for u,color in ((-.025,'b6c9dd'),(-.011,'76c9d6')):
        outline=mark([(u,.015),(u+.016,.002),(u,-.011)])
        c.line(outline,.010,'0a1322',.93)
        c.line(outline,.0064,color,.98)
        c.stitch(outline,.0015,'e0f8ff',.74)
    c.line(mark([(.008,-.011),(.023,-.011)]),.006,'abe5e9',.96)


def _ridge(c,back):
    # Warm ochre sunset and a two-tone mountain stitched onto the knit.
    x,z=(0.,1.419) if back else (.100,1.392)
    c.ellipse(x,z,.030,.030,'0a2324',.94)
    c.ellipse(x,z,.027,.027,'e4bd84',.98)
    c.ellipse(x,z,.0245,.0245,'2c4942')
    c.ellipse(x-.010,z+.007,.008,.008,'ed9c52')
    for s,h,color in ((-1,.006,'7cb09c'),(1,.014,'efe4c5')):
        c.poly([(x-.020*s,z-.009),(x+.006*s,z+h),
                (x+.021*s,z-.009)],color)
        c.poly([(x+.006*s,z+h),(x+.007*s,z-.009),
                (x+.021*s,z-.009)],'213835',.88)
    c.line([(x-.012,z-.014),(x+.012,z-.014)],.0024,'d0c8a4')


def _prism(c,back):
    # Small two-tone enamel pin on an otherwise quiet quarter-zip.
    x,z=(0.,1.423) if back else (.097,1.386)
    for s,color in ((1,'7aaab7'),(-1,'4c7586')):
        c.poly([(x,z+.034),(x+.029*s,z+.016),(x+.029*s,z-.013),
                (x,z-.034)],'061625',.92)
        c.line([(x,z+.030),(x+.024*s,z+.015),(x+.024*s,z-.010),
                (x,z-.029)],.004,color)
        c.poly([(x,z+.015),(x+.012*s,z+.007),(x,z-.017)],color)
    if back:
        for side in (-1,1):
            c.stitch([(side*.036,1.414),(side*.136,1.415),(side*.18,1.44)],.002,'66828d',.64)


def draw(c,route,back):
    shadow,face,thread,tab={
        'A':('111427','3f455f','8593af','8ad0dc'),
        'B':('102223','496452','aec0a3','eeb166'),
        'C':('10101a','29313e','637780','6dafb4')
    }[route]
    if route=='B':
        # The two dark horizontal stripes from the forest-green pullover.
        for z in (1.174,1.243):
            c.poly([(-.26,z),(.26,z),(.26,z+.041),(-.26,z+.041)],'171c25',.88)
            c.line([(-.26,z+.044),(.26,z+.044)],.002,'9da886',.48)
    if back:
        line=[(i*.009,1.349+.032*abs(i*.009/.19)**1.7) for i in range(-21,22)]
        c.poly(line+[(.19,1.53),(-.19,1.53)],face,.40)
        c.stitch([(x,z+.012) for x,z in line],.0018,thread,.84)
    for s in (-1,1):
        # Match the drop of the existing front raglan towards the collar.
        raglan=[(.102+.091*t,1.499-.161*t*t-(0 if back else .036*(1-t)**2))
                for t in (i/16 for i in range(17))]
        raglan.extend([(.177,1.257),(.166,1.125),(.183,.981)])
        edge=[(s*x,z) for x,z in raglan]
        c.poly(edge+[(.28*s,.981),(.28*s,1.531),(.102*s,1.531)],shadow,.50)
        c.line(edge,.0054,shadow,.85)
        c.stitch([(s*(x-.010),z) for x,z in raglan],.0019,thread,.68)
        if not back:
            # Concealed hand pockets with woven bar tacks at either end.
            welt=[(.142*s,1.148),(.081*s,1.035)]
            c.line(welt,.016,face,.62)
            c.line(welt,.008,shadow,.91)
            c.stitch([(x+.010*s,z) for x,z in welt],.0016,thread,.67)
            for x,z in welt:
                c.line([(x-.006*s,z+.003),(x+.006*s,z-.003)],.003,tab,.80)
            c.stitch([(.018*s,1.403),(.018*s,1.291),(.002*s,1.286)],.002,thread,.72)
    c.line([(-.24,.989),(.24,.989)],.005,shadow,.82)
    c.stitch([(-.24,.995),(.24,.995)],.0018,thread,.74)
    {'A':_terminal,'B':_ridge,'C':_prism}[route](c,back)
