"""The reserve team's lightweight joint meshes. Keep every kit one draw in game."""
from math import sin,cos,pi
def jersey(a,c,n):
    a.begin("Torso",(0,0,.956),"Root")
    a.loft(a.pants,[(.835,.109,.089),(.861,.168,.106),(.931,.201,.146),(.97,.184,.122)],16,.76)
    a.loft(a.ink,[(1.36,.16,.114),(1.47,.118,.1),(1.61,.088,.08)])
    def cut(t,z):
        side=cos(t)
        tuck=a.bell(z,1.057,.086)
        seam=a.bell(abs(side),.98,.16)
        pull=.011*cos(6*t-z*3)+.054*tuck*cos(94*z+side*3+n)
        pull+=seam*.051*sin(37*z+2*side)*a.bell(z,1.28,.148)
        return 1+pull,.008*side*tuck,.99+pull*1.53
    sections=[(.919,.236,.181),(.934,.241,.184),(.959,.24,.182),(.98,.243,.176),
        (1.002,.237,.174),(1.029,.223,.170),(1.052,.233,.165),(1.075,.224,.158),
        (1.102,.207,.154),(1.141,.217,.144),(1.248,.229,.141),(1.364,.237,.143),
        (1.408,.25,.149),(1.42,.258,.145),(1.444,.249,.135),(1.47,.223,.112),
        (1.488,.166,.108),(1.502,.127,.107)]
    a.oval_mesh(c,[(z,w,d,0.,0.) for z,w,d in sections],28,cut)
    for z,h,col,w,d in [(.942,.041,a.ink,.249,.19),(.973,.009,a.white,.251,.192),
        (1.49,.031,a.ink,.147,.117),(1.509,.012,a.white,.142,.116)]:
        a.oval_mesh(col,[(z+q*h,w,d,0,0) for q in [-.5,.5]],28,cut)
    for s in (-1,1):
        # Layered number patch with an inset edge. Digits are attached at runtime.
        # Curved appliqué follows the chest. Match the digit segments
        # on the same arc as game/crowd_skin.gd.
        line=[-.119,-.097,-.062,-.032,0.,.032,.062,.097,.119]
        for j in range(2):
            row=[a.V((x,s*(.151-1.12*x*x),1.138+.236*j),a.ink) for x in line]
            if j:
                for i in range(len(row)-1):
                    face=(last[i],last[i+1],row[i+1],row[i])
                    a.faces.append(face[::-1] if s>0 else face)
            last=row
        for sign in (-1,1):
            a.tube("65718b",[(sign*.112,.138*s,z) for z in (1.145,1.367)],.0018,4)
            a.tube(a.white,[(sign*x,s*y,z) for x,y,z in [(.208,.085,1.455),(.153,.117,1.439),(.086,.142,1.417),(0,.154,1.40)]],.008,6)
            a.tube(a.ink,[(sign*x,s*y,z) for x,y,z in [(.199,.085,1.44),(.153,.119,1.425),(.086,.145,1.403),(0,.154,1.388)]],.0035,5)
        a.tube(a.ink,[(s*(w*cut(0 if s>0 else pi,z)[0]+.002),0,z+cut(0 if s>0 else pi,z)[1]) for z,w,d in sections[3:12]],.005,5)
    a.end()

def limbs(a,s,key,c,pants):
    # Narrow wool sleeves, short cuffs and a leather glove. Each rolled
    # finger is one tapering sweep, not a row of spheres.
    x=s*.247
    elbow=(s*.287,-.017,1.117)
    a.begin("Arm"+key,(x,0,1.417),"Torso")
    def fold(t,z):
        pinch=a.bell(z,1.171,.081)+.89*a.bell(z,.937,.072)
        depth=(.027*cos(t*5+z)+.072*cos(z*81+sin(t*2)))*pinch
        return 1.+depth,.005*sin(2*t-z*4),1.+depth*2.
    a.oval_mesh(c,[(z,w,w*.98,x+s*dx,0.) for z,w,dx in [
        (1.075,.058,.04),(1.105,.085,.04),(1.122,.093,.04),(1.142,.086,.04),
        (1.16,.094,.04),(1.182,.084,.035),(1.20,.09,.034),(1.247,.098,.031),(1.319,.094,.02),
        (1.382,.113,0),(1.43,.104,-.009),(1.465,.082,-.024),(1.489,.049,-.052)]],18,fold)
    for z,r,h in [(1.283,.100,.016),(1.313,.098,.007)]:
        a.oval_mesh(a.white,[(z+v*h,r,r*.98,x+s*(.031-(z+v*h-1.247)*.15),0.) for v in [-.5,.5]],18,fold)
    a.end()
    x=s*.287
    a.begin("Fore"+key,elbow,"Arm"+key)
    a.oval_mesh(c,[(z,r,r,x,.18*(1.02-z)) for z,r in [
        (.849,.054),(.878,.06),(.901,.064),(.929,.076),(.951,.069),(.975,.08),
        (1.01,.078),(1.056,.081),(1.105,.079),(1.131,.072),(1.158,.052)]],16,fold)
    a.band(a.ink,x,.03,.859,.061,.066,.063)
    a.band(a.white,x,.03,.887,.066,.071,.009)
    a.loft(a.ink,[(.739,.029,.045,x,.035),(.762,.041,.057,x,.031),
        (.807,.042,.054,x,.035),(.849,.042,.045,x,.027)],12)
    def finger(pigment,closed,opened,r,n):
        # Transport the ring normals a second time for an open hand.
        # Keep a single set of triangles and store each point's actual
        # displacement, so the tip gets rounder as it unfurls.
        start=len(a.verts)
        a.tube(pigment,closed,r,n)
        end=len(a.verts)
        keep=len(a.faces)
        a.tube(pigment,opened,r,n)
        for i in range(end-start):
            a.flow_coords[start+i]=a.Vector(a.verts[end+i])-a.Vector(a.verts[start+i])
        del a.verts[end:],a.cols[end*4:],a.families[end:],a.flow_coords[end:],a.faces[keep:]
    for j in range(4):
        y=.074-.026*j
        z=.736+abs(j-1)*.004
        top=(x+s*.022,y,z+.043)
        f=(1.5-j)*.004
        last=.681+(.004,0.,.007,.019)[j]
        finger("302e4b",[top,(x+s*.031,y,z+.003),(x,y,z-.008),(x-s*.027,y,z+.021)],
            [top,(x+s*.022,y+f*.48,.74),(x+s*.012,y+f,last+.022),(x-s*.002,y+f*1.24,last)],
            [.014,.013,.012,.009],6)
    root=(x-s*.018,.053,.815)
    finger("3d3a59",[root,(x-s*.046,.073,.779),(x-s*.042,.042,.756)],
        [root,(x-s*.047,.088,.777),(x-s*.058,.1,.742)],[.024,.019,.013],7)
    a.end()
    x=s*.103
    a.begin("Thigh"+key,(x,0,.956),"Root")
    a.loft(pants,[(z,w,d,x,y,g) for z,w,d,y,g in [
        (.476,.071,.089,.014,.79),(.503,.095,.114,.01,.96),(.532,.094,.107,.008,.96),
        (.555,.098,.110,.005,1.24),(.573,.094,.108,.005,.8),(.657,.109,.124,.009,1.),
        (.784,.114,.132,0.,1.15),(.887,.105,.131,0.,1.),(.952,.093,.120,0.,.76)]],18)
    a.tube(a.tint(pants,2.),[(x+s*r,0,z) for z,r in [(.513,.095),(.63,.105),(.781,.115),(.912,.101)]],.004,5)
    a.tube(a.tint(pants,1.65),[(x-s*.063,-.114,.846),(x,-.134,.818),(x+s*.065,-.112,.828)],.004,5)
    a.end()
    a.begin("Shin"+key,(x,.015,.516),"Thigh"+key)
    a.loft(pants,[(z,w,d,x,y,g) for z,w,d,y,g in [
        (.119,.086,.111,.007,.79),(.148,.105,.128,.011,1.1),(.165,.097,.111,.005,.89),
        (.186,.098,.11,.0,1.),(.21,.097,.098,.0,.76),(.255,.087,.092,-.016,1.),
        (.38,.096,.109,-.014,1.17),(.45,.085,.099,.005,.94),(.48,.091,.1,.017,1.),
        (.519,.095,.106,.014,1.),(.557,.081,.098,.01,.81),(.573,.057,.053,.01,.76)]],16)
    a.tube(a.tint(pants,1.74),[(x+s*r,y,z) for z,r,y in [(.128,.095,.011),(.169,.099,.01),(.27,.088,-.012),(.38,.097,-.015),(.519,.096,.016)]],.003,5)
    a.end()
    a.begin("Foot"+key,(x,0,.096),"Shin"+key)
    a.loft("918ba5",[(0.,.076,.16,x,.06),(.016,.082,.171,x,.056)],16,.62)
    a.loft(a.white,[(.014,.082,.171,x,.056),(.046,.084,.17,x,.056),(.054,.079,.161,x,.056),
        (.072,.081,.158,x,.057),(.093,.076,.137,x,.035),(.102,.071,.106,x,.009),(.151,.064,.074,x,-.001)],16,.72)
    for t in [-1,1]:
        a.tube("9197b4",[(x+t*.043,-.088,.119),(x+t*.077,-.051,.087),(x+t*.079,.091,.067),(x+t*.072,.157,.055)],.007,5)
    for i in range(4):
        y=.063+.024*i; z=.142-.014*i
        a.tube("ced0e0",[(x-.039,y,z-.014),(x,y,z),(x+.039,y,z-.014)],.006,5)
    a.end()
