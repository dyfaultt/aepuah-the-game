"""Varsity runner. Keep the team-color retint on every panel of the cap."""


def headwear(a,c):
    # The visor has a broad arch and a slight downward tilt. The underside
    # is a matte lining and the leading edge has a narrow folded tape.
    def peak(u,t,dz):
        root=.035+.094*(1.-u*u)
        edge=.281-.064*u*u-.122*u**6
        return (.169*u,root+t*(edge-root),1.848-.019*t-(.023+.008*t)*u*u+dz)

    def panel(rows):
        prev=None
        for row in rows:
            line=[a.V(p,col) for p,col in row]
            if prev is not None:
                for i in range(1,len(line)):
                    a.faces.append((prev[i-1],prev[i],line[i],line[i-1]))
            prev=line

    steps=[i/10. for i in range(-10,11)]
    for col,height,ts in [(c,0.,range(4)),("302c43",-.014,reversed(range(4)))]:
        panel([[(peak(u,t/3.,height),col) for u in steps] for t in ts])
    rim=[(-1.,t/3.) for t in range(3)]+[(u,1.) for u in steps]+[(1.,t/3.) for t in reversed(range(3))]
    panel([[(peak(u,t,h),col) for u,t in rim] for h,col in
           [(0.,c),(-.003,c),(-.008,"bbb6b1"),(-.014,a.ink)]])
    for offset,col,width in [(.932,a.white,.0018),(.849,a.ink,.00135)]:
        a.tube(col,[peak(u*.983,offset,.00075) for u in steps],width,4)

    # Eyelets align with facets of the curved upper shell. Small pale
    # rolled rims stay readable at the same scale as the crown stripes.
    a.ball(a.white,(0.,-.001,1.955),(.024,.025,.009),n=8,m=4)
    for side in (-1,1):
        at=(side*.149,-.025,1.874)
        for rad,col in [(.011,a.white),(.0065,a.ink)]:
            a.ball(col,(at[0]+side*(.005 if rad<.01 else 0.),at[1],at[2]+(.003 if rad<.01 else 0.)),
                   (rad*.64,rad,rad), (0.,side*.48,0.),n=7,m=3)

    # Webbing arcs over the rear adjuster, following the back of the head.
    def rear(u,h,d=.0):
        x=.121*u
        y=.172*(1.-(abs(x)/.174)**2.565)**.39
        return (x,-y-d,1.814+h-.007*u*u)
    # Fold the same band around both temples. It narrows at the ear
    # pads and disappears under the bill. Both ends share the rear grid.
    edge=[(.142,-.120,1.808,.85),(.161,-.087,1.811,.72),
          (.172,-.052,1.816,.59),(.176,-.014,1.820,.48),
          (.1748,.042,1.821,.45),(.165,.079,1.821,.42),
          (.151,.111,1.821,.4),(.116,.133,1.823,.32)]
    def binding(h):
        back=[rear(j/6.,h) for j in range(-6,7)]
        side=[(x,y,z+h*k) for x,y,z,k in edge]
        return [(-x,y,z) for x,y,z in reversed(side)]+back+side
    panel([[(vertex,col) for vertex in binding(h)] for h,col in
           [(-.015,a.ink),(-.011,"36304a"),(.010,"36304a"),(.013,a.ink)]])
    for j in range(4):
        a.ball(a.ink,rear(.032+.143*j,0,.001),(.005,.003,.005),n=6,m=3)
    buckle=[rear(u,h,.003) for u,h in [(-.38,.014),(-.17,.014),(-.17,-.014),(-.38,-.014),(-.38,.014)]]
    a.tube(a.chrome,buckle,.0038,5)


def detail(a,part,c):
    if part not in ("FootL","FootR"):return
    # Sew the tongue and heel panels directly onto the shoe's contour.
    # Find the loft by its seven rows of white leather before lace detail.
    x=a.origin3.x
    white=a.lin(a.white)
    shoe=[a.Vector(v)+a.origin3 for i,v in enumerate(a.verts)
          if tuple(a.cols[i*4:i*4+4])==white]
    assert len(shoe)==7*16
    def upper(row,col):
        return shoe[16*row+col%16]
    def panel(rows):
        prev=None
        for row in rows:
            if prev:
                for j in range(len(row)-1):
                    a.faces.append((prev[j],prev[j+1],row[j+1],row[j]))
            prev=row

    # Narrow the lace bed towards the toe; the last binding crosses under
    # the hem. Its bright flat laces pick up the crown's white striping.
    lace,trim=a.lin("ced0e0"),a.lin("9197b4")
    for i,v in enumerate(a.verts):
        color=tuple(a.cols[4*i:4*i+4])
        if color==trim:
            # Tuck both ends of the shared piping into the new quarter.
            side=1 if v[0]>0 else -1
            if v[1]<-.07:
                a.verts[i]=(v[0]-.005*side,v[1]+.006,v[2]-.027)
            elif v[1]<0:
                a.verts[i]=(v[0]-.004*side,v[1]+.015,v[2])
            elif v[1]>.12:
                a.verts[i]=(v[0]-.010*side,v[1]-.005,v[2]-.002)
            continue
        if color!=lace:continue
        j=round((v[1]-.063)/.024)
        z=(.117,.104,.100,.094)[j]
        lift=z-(.142-.014*j)+.007*min(1.,abs(v[0])/.038)
        a.verts[i]=(v[0],v[1]+.041,v[2]+lift)
        a.cols[4*i:4*i+4]=white
    tongue=[]
    for row in [3,4,5,6]:
        mid=upper(row,4)
        line=[]
        for j in (3,4,5):
            pt=mid.lerp(upper(row,j),.62 if row==3 else .98)
            pt.z+=.0023
            line.append(a.V(pt,c))
        tongue.append(line)
    panel(tongue)
    # Two asymmetric lock-down tapes follow each quarter from the heel.
    heel=[]
    for layer,col in [(0.,a.ink),(.15,c),(.87,c),(1.,a.ink)]:
        line=[]
        for j in range(-5,6):
            high=5 if abs(j)<3 else 4 if abs(j)==3 else 3
            low=1 if abs(j)<4 else 2
            foot=upper(low,j-4)
            pt=foot.lerp(upper(high,j-4),layer)
            radial=a.Vector((pt.x-x,pt.y-.055,0.)).normalized()
            line.append(a.V(pt+radial*.006,col))
        heel.append(line)
    panel(heel)
    for side in [-1,1]:
        # Pairs of topstitched seams terminate in a dark outsole.
        for d in (0.,.02):
            a.tube(a.white,[(x+side*.086,-.01+d,.053),
                      (x+side*.084,.018+d,.078),
                      (x+side*.070,.057+d,.103)],.0035,4)
    a.loft(c,[(.018,.083,.172,x,.056),(.025,.084,.173,x,.056)],16,.67)
