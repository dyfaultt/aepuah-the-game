"""Dylan J. Long bridge, high smile and a sweeping, off-centre part."""
SKIN="edab8d"
HAIR="3f2b24"
SMILE=.0088
GAP=.0113
OUTER=.0558

def shape(x,y,z):
    # Move landmarks in the shared mesh and its fitted lid, lip and brow
    # surfaces together, leaving the underside at the rig's neck pivot.
    a=abs(x)
    f=max(0.,min(1.,(y-.012)*13.))
    jaw=bell(z,1.605,.036)
    cheek=bell(z,1.686,.029)
    temple=bell(z,1.738,.037)
    socket=bell(z,1.716,.017)*bell(a,.055,.032)
    arch=bell(z,1.748,.015)*bell(a,.059,.052)
    tip=bell(z,1.67,.016)*bell(a,0.,.019)
    bridge=bell(z,1.704,.037)*bell(a,0.,.015)
    wing=bell(a,.020,.012)*bell(z,1.667,.012)
    chin=bell(z,1.579,.021)*bell(a,0.,.041)
    mouth=bell(z,1.627,.021)*bell(a,0.,.055)
    # Keep the canthi and lip corners in place. Blend out to a single
    # taper through the angle of the jaw, without a second bulge beneath
    # the smile. Fade to the hair volume above the temples.
    contour=.939-.008*temple-.028*jaw
    width=1.+(contour-1.)*min(1.,a/.091)
    outer=max(0.,min(1.,(a-.049)/.06))
    taper=.051*bell(z,1.674,.064)+.047*bell(z,1.61,.040)
    width-=outer*outer*(3.-2.*outer)*taper
    # Ease the outer rings out above the smile and in below it. The
    # chin keeps its depth and the corners of the mouth stay fixed.
    round_chin=.111*bell(z,1.559,.029)+.043*bell(z,1.594,.023)
    width-=round_chin
    width+=outer*outer*(3.-2.*outer)*(.068*bell(z,1.644,.03)-.023*bell(z,1.606,.018))
    dx=.0044*bell(a,.055,.036)*bell(z,1.72,.035)+.0024*wing
    x=x*width+math.copysign(dx*f*min(1.,a/.022),x)
    # Narrow the iris and pupil together without pinching the corners.
    x-=f*math.copysign(1.,x)*.142*(a-.051)*bell(a,.051,.021)*bell(z,1.718,.026)
    # Round the end of the straight bridge in both profile and plan.
    # The wings fall behind the tip and turn in under the nostrils.
    x-=f*(.0014*tip+.0011*mouth)
    relief=.0058*tip+.0028*bridge+.0023*wing+.0006*chin
    relief-=.0039*bell(a,0.,.017)*bell(z,1.676,.017)
    relief-=.0054*bell(z,1.683,.021)*bell(a,0.,.018)
    relief+=.0013*bell(a,.011,.007)*bell(z,1.67,.012)
    relief+=.0023*bell(a,.015,.009)*bell(z,1.69,.017)
    relief-=.0022*bell(a,.024,.007)*bell(z,1.699,.023)
    relief-=.002*bell(a,0.,.01)*bell(z,1.579,.014)
    # Shallow dimples, a soft lower lip that sits well inside the nose's
    # projection, and a continuous cheek pad under the outer canthus.
    smile_fold=bell(a,.038+.96*(1.658-z),.008)*bell(z,1.646,.013)
    # Tuck the eye underneath a low brow, with a short raised lower lid
    # that turns up at its outer end before meeting the tear trough.
    rim=1.705+.12*(a-.052)
    relief+=.0035*arch-.0047*socket+.0009*bell(a,.083,.029)*cheek
    relief+=.0025*bell(a,.054,.027)*bell(z,rim,.006)
    relief-=.0017*bell(a,.042,.020)*bell(z,rim-.007,.006)
    relief-=.0021*bell(a,.087,.02)*bell(z,1.722,.015)
    relief+=.0044*bell(a,.091,.028)*bell(z,1.645,.034)
    relief+=(.003+.0009*bell(x,.067,.028))*bell(a,.059,.036)*bell(z,1.666,.027)
    relief-=.0005*smile_fold+.0015*bell(a,.057,.014)*bell(z,1.636,.012)
    # Set the middle of the lips back and curve the lower lip forward
    # over the chin groove. Keep the corners against the cheek.
    relief-=.0025*mouth+.0008*bell(a,0.,.032)*bell(z,1.606,.01)
    relief+=.0011*bell(a,.017,.018)*bell(z,1.619,.009)
    relief+=.0016*bell(a,.028,.021)*bell(z,1.589,.023)
    y+=f*relief
    # Keep the tear ducts level with the outer corners in the smile.
    # The slope gradually dissipates before the brow and bridge.
    eye=bell(z,1.716,.020)*bell(a,.052,.049)
    upper_lid=bell(z,1.730,.010)*bell(a,.052,.028)
    z+=f*eye*(.0011-.072*(a-.052)-.123*(z-1.718))
    # The lower lid rides up over the stronger cheek. The upper margins
    # overlap the irises slightly, even at rest.
    z-=f*.00365*upper_lid
    z+=f*(.0011+.0007*bell(x,.059,.03))*bell(z,1.71,.011)*bell(a,.055,.026)
    z+=f*.0024*bell(x,.053,.024)*bell(z,1.64,.018)
    z-=f*.0007*bell(a,.023,.015)*bell(z,1.629,.013)
    z+=f*.0016*bell(z,1.69,.023)*bell(a,.077,.042)
    brow_centre=1.743+.006*bell(a,.067,.033)+.003*bell(x,.056,.049)
    z+=f*arch*(-.0006+.0023*bell(a,.025,.021)-.35*(z-brow_centre))
    z+=f*(-.0023*tip-.0021*wing-.0026*mouth-.0012*bell(a,.055,.014)*bell(z,1.633,.018))
    u=max(0.,min(1.,(z-1.665)/.044))
    z+=.010*u*u*(3.-2.*u)
    # Shorten the lower face evenly through the mouth, easing out at the
    # nose bridge and the back of the skull. This includes the lip guides.
    lower=max(0.,min(1.,(1.715-z)/.106))
    z+=.0089*lower*lower*(3.-2.*lower)*max(0.,min(1.,(y+.052)/.105))
    z-=.0022*bell(z,1.566,.018)*bell(a,0.,.046)
    # A shallow, off-centre part, with the weight of the wave carried
    # toward the temples instead of stacked over the forehead.
    high=max(0.,z-1.823)
    slope=.43+.105*bell(x,-.089,.076)-.045*bell(x,.054,.054)
    z-=high*slope
    x+=high*(.053-.139*bell(x,.097,.077))
    return x,y,z

def _brow(x,y,z,at):
    # Soften the inner end and vary the length of the hairs on both
    # margins. Preserve the original distance from the curved brow ridge.
    u=max(0.,min(1.,(abs(x)-.017)/.086))
    centre=1.743+.0078*sin(u*pi*.98)+(.004 if x>0. else 0.)-.007*u**5
    distance=z+1.566-centre
    edge=min(1.,abs(distance)/.005)
    grain=.63*sin(784*x+.7)+.37*cos(433*x+229*distance)
    dz=distance*(.16*grain-.12)+.00042*sin(239*x)
    dz-=.0011+.0034*sin(u*pi)**2
    dy=at(x,z+1.566+dz)[1]-at(x,z+1.566)[1]
    fade=.023+.104*bell(u,.015,.102)+.05*bell(u,1.,.18)
    fade+=edge*(.037+.027*grain)
    return (x,y+dy,z+dz),fade

def accent(at):
    # The iris, lids, lashes and glints retain their material tags and
    # motion guides. Only the eyebrows use a different edge silhouette.
    if "cols" in globals() and "families" in globals():
        lip_dyes={lin(before)[:3]:lin(after)[:3] for before,after in [
            ("c67f6f","cd8376"),("d78a7a","d98b83"),("df9984","e1968b"),
            ("ce8070","d2837a"),("8d4442","9e514e"),("773438","8a4644"),
            ("b15c54","b96762"),("bf7064","c3766e"),("ce8675","d1897d")]}
        skin_rgb=lin(skin)[:3]
        for i,(x,y,z) in enumerate(verts):
            rgb=tuple(cols[4*i:4*i+3])
            r,g,b=rgb
            if families[i]==.0625 and r>1.8*g and r>.073:
                # A honey ring about the pupil grades into an olive limbus.
                h=1.719+math.copysign(.001,x)
                dist=math.hypot(abs(x)-.0505,z+1.566-h)
                edge=max(0.,min(1.,(dist-.0074)/.0044))
                rgb=(r*(1.16-.53*edge),g*(1.55-.24*edge),b*(1.43+.31*edge))
            elif families[i]==.0625 and r>.11:
                # Cool the sclera in the shade of the upper lid, while
                # retaining the smaller, brighter catchlight in each eye.
                value=.72 if r>.96 else .84-.24*bell(z,.160,.008)
                rgb=(r*value,g*value,b*value)
            elif families[i]==.75:
                verts[i],fade=_brow(x,y,z,at)
                rgb=tuple(v*(1.-fade)+base*fade
                          for v,base in zip((r*1.45,g*1.67,b*1.89),skin_rgb))
            elif rgb in lip_dyes:
                rgb=lip_dyes[rgb]
            else:continue
            cols[4*i:4*i+3]=rgb
    # Small shifts in value at the tear trough, alar crease and mouth corner.
    for s in (-1,1):
        def crease(points,thickness,power):
            tube(tint(skin,power),[at(x*s,z,.00078) for x,z in points],thickness,5)
        crease([(.021,1.658),(.025,1.661),(.026,1.665),(.024,1.67)],
               [.0001,.00075,.0006,.0001],.56)
        crease([(.052,1.632+s*.002),(.056,1.636+s*.002),(.059,1.644+s*.002)],
               [.0001,.00064,.0001],.72)

def _curtain(path,radius,*args):
    # The smaller wave sweeps back clear of the far brow. Bend the
    # underlying locks with the fine strands before computing tangents.
    swept=[]
    for x,y,z in path:
        amount=bell(x,-.116,.063)*bell(z,1.741,.063)*max(0.,min(1.,(y+.008)/.081))
        tuck=max(0.,min(1.,(abs(x)-.134)/.066))
        tuck*=bell(z,1.757,.092)*max(0.,min(1.,(y+.126)/.115))
        swept.append((x-.013*amount-math.copysign(.018*tuck,x),
                      y-.018*amount-.017*tuck,z+.032*amount-.015*tuck))
    lock(swept,radius,*args)

def haircut():
    # Close roots and temples underneath the curtains. Root height dips
    # only slightly at the part and at the ends of the temples.
    rng=random.Random(1099)
    rings=[]
    for row in range(14):
        t=max(0.,row-1)/12
        ring=[]
        for i in range(60):
            a=i*pi/30
            x,y=cos(a),sin(a)
            start=1.723+.106*max(y,0.)**.53+.052*min(y,0.)
            start+=max(0.,-y)*(.013*sin(8*a)+.008*cos(13*a))
            start+=.002*sin(19*a)+max(y,0.)*(.012*bell(x,.39,.35)-.004*bell(x,-.07,.14))
            z=start+(1.927-start)*t
            r=.145*sqrt(max(.001,1.-(max(0.,z-1.805)/.122)**2))
            if row==0:r-=.016+.043*max(0.,-y);z+=.009
            ring.append(V((x*r,y*r-.009+.009*max(0.,y),z),tint(hair,.68+.077*sin(i*4.)),.75))
        rings.append(ring)
    # This hairline runs from the nape to the forehead. A single closing
    # polygon across it used to cut a diagonal edge behind the ears.
    cap=len(faces)
    stitch(rings)
    del faces[cap]
    # A curved underlayer follows the neck up into the hair above the
    # ears. Keep its edge inside the staggered, thinner surface locks.
    nape=[
        (1.608,.049,.029,0.,-.061),(1.619,.084,.046,0.,-.065),
        (1.635,.111,.061,0.,-.072),(1.653,.125,.073,0.,-.073),
        (1.68,.138,.086,0.,-.068),(1.71,.145,.095,0.,-.06),
        (1.74,.147,.096,0.,-.055),(1.774,.128,.076,0.,-.046)]
    loft(tint(hair,.76),nape,36,.88)
    # Fine comb lines follow the same superellipse as the underlayer.
    # Both tips are buried so the nape silhouette stays unchanged.
    for s in (-1.,1.):
        for j in range(15):
            path=[]
            for k0,(z,rx,ry,_,cy) in enumerate(nape[:6]):
                t=k0/5
                angle=-.38+.087*j+.59*t+.084*sin(5*t+.86*j+s)
                offset=.0012*sin(pi*t)-.0025*(2*t-1)**6
                x=(rx+offset)*cos(angle)**.88
                y=cy+(ry+offset)*math.copysign(abs(sin(angle))**.88,angle)
                path.append((s*x,y,z))
            lock(path,[.0001,.0014,.0023,.002,.0016,.0001],
                 tint(hair,1.68+.53*cos(j*2.41+s)),j,(s,0.,0.),.51,3,1)
    # Layered nape with a loose kick below the ears. Stagger the tips and
    # the direction so the rear silhouette has a broken, wind-swept edge.
    for row,count in enumerate((15,14)):
        for j in range(count):
            a=pi*(1.02+.96*(j+rng.uniform(-.14,.14))/(count-1))
            n=Vector((cos(a),sin(a),0))
            cross=Vector((-sin(a),cos(a),0))
            low=1.625+.047*cos(a)**2+.056*row+rng.uniform(-.012,.013)
            twist=-.035*cos(a)+.032*sin(a*3.+.41)+rng.uniform(-.016,.016)
            flare=.015*abs(cos(a))**2
            curve=.017*abs(sin(a))**2
            pts=[n*r+cross*(twist*q)+Vector((0,-.013,h)) for r,q,h in [
                 (.083,-1.,1.862+.04*row),(.131,-.65,1.812+.05*row),
                 (.154+curve,0.,low+.097),(.155+.46*curve,.55,low+.049),(.142+.42*flare,.83,low+.019),
                 (.131+flare,1.02,low),(.137+flare,1.22,low+.009*sin(j*7.))]]
            lock(pts,[.012,.028,.028,.022,.013,.006,.00035],tint(hair,rng.uniform(.88,1.61)),j,n,.58,3,2)
            if row==0 and j%3!=0:
                # Loose tapered ends turn back from a low curl. Stagger
                # the split along the nape so there is no straight edge.
                tips=[pts[2],pts[3]+n*.008,pts[4]+n*.011,
                      pts[5]+n*.010+Vector((0,0,-.004)),pts[6]+n*.014+cross*.007]
                lock(tips,[.004,.008,.006,.0035,.00016],
                     tint(hair,1.48+.2*sin(j)),j,n,.6,3,1)
    for s in [-1,1]:
        # The swept layers behind the ear cross the vertical nape locks.
        # Their ends separate into smaller hooks at different depths.
        for i in range(5):
            u=i/4
            h=.009*sin(3.4*i+s)+.005*s
            path=[(s*.116,.012-.091*u,1.84),
                  (s*(.155-.043*u),.025-.134*u,1.792+h),
                  (s*(.162-.055*u),-.012-.138*u,1.738+h),
                  (s*(.157-.061*u),-.038-.109*u,1.709-.046*u+h),
                  (s*(.142-.071*u),-.063-.082*u,1.678-.043*u+h),
                  (s*(.129-.075*u),-.082-.067*u,1.661-.036*u+h),
                  (s*(.128-.084*u),-.105-.054*u,1.666-.032*u+h)]
            lock(path,[.009,.024,.026,.025,.021,.011,.00025],
                 tint(hair,1.29+.31*sin(3*i+s)),i,(s,-u,0),.6,3,3)
            child=[Vector(p)+Vector((s*.011,.004*cos(j+i),.012*sin(j*1.1+s+i)))
                   for j,p in enumerate(path[2:])]
            lock(child,[.003,.005,.004,.002,.00018],tint(hair,1.8),i,(s,-u,0),.57,3,1)
        # Sweep a continuous temple section beneath the separate wisps.
        # At the part it tucks under the roots and rolls around the ear.
        for j in range(3):
            h=.014*j+.007*s
            path=[(s*.046,.131,1.834),(s*.075,.139,1.811+h),
                  (s*.093,.135,1.778+h),(s*.12,.115,1.752+h),
                  (s*.151,.076,1.737+h),(s*.167,.029,1.745+h),
                  (s*.162,-.014,1.765+h)]
            _curtain(path,[.008,.021,.026,.028,.024,.018,.002],
                 tint(hair,.95+.14*j),j,(s*.3,1.,0.),.8,3,3)
        _curtain([(s*.097,.092,1.817),(s*.127,.073,1.788),(s*.137,.049,1.746),
              (s*.141,.041,1.717),(s*.139,.031,1.695)],
             [.024,.023,.019,.010,.00035],hair,s,(s,.52,0.),.53)
        # The part runs front to back. A fan of layers follows the dome
        # down each side and then turns out and away from the ears.
        for j in range(10):
            t=j/9
            r=sin(t*pi)
            d=cos(t*pi)
            y=.135*d-.009
            z=1.828+.088*r-.029*t+.024*bell(t,.36,.227)
            x=-.017+.019*t+.009*sin(11*t)-.005*bell(t,.29,.18)
            wave=.011*sin(6.*t+s)+rng.uniform(-.008,.009)
            lift=.012*s+wave+.012*sin(j*2.61+s)
            w=.159+.018*r+rng.uniform(-.005,.012)
            fall=.023*cos(3.58*j+s)+wave
            sweep=.018*sin(j*4.4+s*.28)
            side=1.-.17*t
            # Overlap the roots across the crown, carrying the heavier
            # crest diagonally into the part instead of mirroring it.
            path=[(x-s*.012,y,z+.002),(x+s*.019,y+.013*d,z+.031+lift*.34),
                  (x+s*.057,y+.011*d,z+.029+lift),
                  (s*.107,y*.844,z+.005+lift),
                  (s*.148*side,y*.75+sweep,z-.030+wave),
                  (s*w*side,y*.607-.018,1.779+.02*r+fall*.44),
                  (s*(w+.009)*side,y*.507-.048,1.753+.018*r+fall*.71),
                  (s*(w+.005+.014*cos(j+s))*side,y*.436-.093,1.758+.015*r+fall)]
            _curtain(path,[.009,.027,.033,.033,.032,.026,.015,.00028],
                 tint(hair,rng.uniform(1.04,1.83)),j,(0,d,r+.16),.52,3,3)
        # Broad waves tuck over the upper ear and roll toward the nape.
        for j in range(3):
            h=(.013,.036,.049)[j]+.005*s
            y=-.024*j
            path=[(s*.077,.119+y,1.843+h*.48),(s*.120,.102+y,1.808+h*.52),
                  (s*.146,.089+y,1.756+h),(s*.163,.072+y,1.721+h),
                  (s*(.171+.004*j),.035+y,1.721+h+.008*sin(j+s)),
                  (s*(.175+.004*j),.002+y,1.714+h+.009*sin(j+s)),
                  (s*(.168+.006*cos(j)),-.049+y,1.718+h+.01*sin(j+s))]
            _curtain(path,[.012,.025,.024,.019,.013,.006,.00023],
                 tint(hair,1.36+.31*cos(j*5+s)),j,(s*.42,1,0),.56,3,3)
            # A lighter strand crosses each wave from the temple, then
            # bends toward the ear and splits away at a different height.
            sweep=[Vector(p)+Vector((s*.012*sin(t*pi/6),.007*cos(t*.6),
                    .009*sin(t*1.4+j+s))) for t,p in enumerate(path)]
            _curtain(sweep,[.002,.004,.005,.0047,.0038,.0019,.00013],
                 tint(hair,1.87+.26*sin(j+.8*s)),7+j,(s,.41,.3),.55,3,2)
            for n in ((-1,1) if s<0 else (-1,)):
                # Split the temple curl into flyaways at different
                # heights. Keep the roots buried in the parent lock.
                tips=[]
                for q,p in enumerate(path[2:]):
                    u=q*.25
                    drift=.011*sin(4*j+s)*u
                    tips.append(Vector(p)+Vector((s*.003*u,.009*n*u,
                                .004*n+.004*sin(q*1.4+s)+drift+.005*u*u)))
                _curtain(tips,[.004,.005,.003,.0019,.00014],
                     tint(hair,1.57+.3*sin(n+j)),j+n,(s,.4,0),.67,3,1)

    # Each foreground wave has its own path and secondary filaments.
    # Measurements in mm above a metre, +X appears on the viewer's left.
    waves=[
        [(-26,124,839),(-3,147,897),(49,155,909),(103,137,867),(127,118,817),(149,95,783),(173,48,777),(159,-16,790)],
        [(-20,128,835),(7,151,873),(49,166,875),(99,149,837),(109,143,805),(137,127,776),(171,78,759),(164,27,764)],
        [(-11,135,832),(11,152,857),(48,163,857),(78,164,827),(85,156,787),(107,140,758),(144,106,747),(156,52,729)],
        [(-25,108,868),(-4,122,920),(38,137,931),(91,124,914),(138,97,856),(162,61,821),(163,14,820),(157,-28,847)],
        [(-10,115,839),(-39,147,880),(-76,146,866),(-104,134,814),(-119,116,779),(-144,89,754),(-178,49,752),(-188,3,768)],
        [(-10,128,832),(-43,148,851),(-76,155,832),(-81,156,800),(-95,145,768),(-128,117,745),(-166,86,749),(-187,51,780)],
        [(-8,109,872),(-41,127,898),(-81,130,883),(-119,113,849),(-136,89,807),(-156,59,787),(-165,19,788),(-178,-21,806)]]
    for i,coords in enumerate(waves):
        path=[Vector((x*.001,y*.001,1.+z*.001)) for x,y,z in coords]
        scale=(1.,.75,.54,.88,.99,.69,.92)[i]
        path=[Vector((p.x,p.y-.011*sin(j*pi/7),p.z)) for j,p in enumerate(path)]
        widths=[w*scale for w in (.004,.019,.025,.025,.023,.019,.01,.00028)]
        _curtain(path,widths,tint(hair,1.36+.30*sin(3.72*i)),i,(0,1,.18),.56,4,4)
        # Ribbon-thin highlights following the curved face of each wave.
        # A shallow lift near the end separates the finest hairs from
        # the main mass before they turn back into the lock at the tip.
        for j in range(3):
            strand=[]
            for n,(p,w) in enumerate(zip(path,widths)):
                u=n/7
                tangent=(path[min(7,n+1)]-path[max(0,n-1)]).normalized()
                across=(p-Vector((0,-.012,1.766))).cross(tangent).normalized()
                out=tangent.cross(across).normalized()
                t=.54*(j-1)+.18*sin(6*u+i+3*j)
                lift=.005*bell(u,.71,.19) if j==1 else .001
                strand.append(p+across*(w*t)+out*(.55*w*sqrt(1.-t*t)+lift))
            shade=1.95+.58*sin(i*3.7+j*1.4)
            _curtain(strand,[.0001,.00085,.00115,.0014,.0011,.00081,.0006,.0001],
                     tint(hair,shade),8+i+j,(0,1,.2),.72,3,1)
        for sign in (-1,1):
            strand=[]
            for j,(p,w) in enumerate(zip(path,widths)):
                off=(p-Vector((0.,0.,1.77))).normalized()
                tangent=(path[min(7,j+1)]-path[max(0,j-1)]).normalized()
                spread=off.cross(tangent).normalized()
                strand.append(p+off*(w*.42+.002*sin(j*.93+i))+spread*sign*(.35*w+.004*sin(j+i)))
            bend=sin(4.7*i+1.3*sign)
            strand[-2]+=Vector((.006*bend,.009*sign,.008*bend))
            strand[-1]+=Vector((.004*sign,-.003,.007*bend))
            _curtain(strand,[.0001,.0026,.0036,.003,.0027,.0024,.0017,.0001],
                 tint(hair,1.92+.57*cos(i+sign)),i+sign,(0,1,.25),.62,3,1)
    # Small, overlapping locks on the high side catch light across the
    # part. Each turns away at a different point along the larger wave.
    for j in range(4):
        d=.007*j
        path=[(-.031+d,.083+d,1.884),(-.021+d,.116+d,1.916),
              (.014+d,.132+d,1.926+.009*sin(j*2.7)),
              (.057+d,.142+d,1.910-.012*j),
              (.082+d,.147,1.863-.013*j),
              (.106+d,.135,1.844-.022*j),(.129+d,.112,1.802-.011*j)]
        lock(path,[.002,.009,.011,.010,.008,.004,.0001],
             tint(hair,1.57+.39*sin(j*7.7)),20+j,(0,.7,.7),.56,3,2)
    # These fine edge locks follow the adjacent temple waves all the
    # way out, leaving an open brow and a broken, brushed-back outline.
    for i,path in enumerate([
        [(-.041,.146,1.848),(-.072,.157,1.822),(-.072,.159,1.798),
         (-.074,.156,1.779),(-.088,.15,1.764),(-.116,.133,1.754),(-.148,.114,1.767)],
        [(.022,.149,1.862),(.053,.161,1.850),(.071,.164,1.822),
         (.077,.157,1.803),(.089,.154,1.787),(.119,.137,1.778),(.139,.117,1.788)]]):
        _curtain(path,[.004,.008,.0073,.0051,.0038,.002,.00018],
             tint(hair,1.52+.21*i),9+i,(0,1,0),.52,4,2)
        wisps=[Vector(p)+Vector((.0035*sin(i+j),.004,.004*cos(i+j))) for j,p in enumerate(path)]
        _curtain(wisps,[.0002,.0018,.0016,.0015,.001,.0008,.00012],
             tint(hair,2.03),13+i,(0,1,0),.56,3,1)
    # Short regrowth at the centre. Roots should blend into the hairline
    # before the longer front locks lift away from the forehead.
    for s in (-1,1):
        for i in range(7):
            u=i/6
            x=s*.05*u-.015
            h=.009*bell(x,.03,.035)+.003*sin(i*2.4)
            path=[(x,.135,1.826+h),(x+s*.006,.148,1.837+h),
                  (x+s*.019,.156,1.846+h),(x+s*.036,.158,1.854+h-.014*u),
                  (x+s*.049,.151,1.854-.021*u)]
            lock(path,[.0003,.0046,.0058,.005,.00023],tint(hair,1.31+.32*sin(i)),i,(0,1,0),.44,3,1)
        for i in range(4):
            q=i*.0035
            path=[(s*(.064+q),.142,1.837+q),(s*(.078+q),.151,1.821+q),
                  (s*(.078+q),.153,1.788+q),(s*(.088+q),.148,1.768+.009*s),
                  (s*(.099+q*2),.131,1.752+.015*s+.012*sin(i))]
            _curtain(path,[.0007,.0021,.0018,.0013,.0001],tint(hair,1.68+.49*sin(i)),i,(0,1,0),.64,3,1)


def _pieces(a):
    # Each loft or panel is one contiguous island. Read its gauge from the
    # end cap or first quad so finer vertical tessellation still fits.
    end=-1
    pieces=[]
    for face in a.faces:
        if min(face)>end:
            start=min(face)
            width=len(face) if len(face)>4 else max(face)-start-1
            pieces.append((start,width))
        end=max(end,max(face))
    pieces.append((len(a.verts),0))
    for (first,n),(stop,_) in zip(pieces,pieces[1:]):
        yield n,[range(i,i+n) for i in range(first,stop,n)]


def _retain(a,panels):
    # Remove the old separate binding tubes before laying continuous tape.
    ids=[i for rows in panels for row in rows for i in row]
    index={old:new for new,old in enumerate(ids)}
    a.faces[:]=[tuple(index[i] for i in f) for f in a.faces if f[0] in index]
    a.cols[:]=[a.cols[4*i+j] for i in ids for j in range(4)]
    for attr in (a.verts,a.families,a.flow_coords):
        attr[:]=[attr[i] for i in ids]
    return [[[Vector(a.verts[index[i]])+a.origin3 for i in row] for row in rows] for rows in panels]


def _trim(a,c,path,r,sides=5):
    start=len(a.verts)
    tube(c,path,r,sides)
    a.families[start:]=[.25]*(len(a.verts)-start)


def _at(row,u):
    j=math.floor(u)
    return row[j%len(row)].lerp(row[(j+1)%len(row)],u-j)


def _singlet(a):
    from mathutils.bvhtree import BVHTree
    # The shoulder panels and narrow binding both have nine vertices per
    # row. Keep the uncapped panels only.
    caps={min(f) for f in a.faces if len(f)>4}
    kept=[r for width,r in _pieces(a) if width>=20 or (width==9 and r[0][0] not in caps)]
    gusset,body,waist,hem,rear,front,left,right=kept
    # Keep the lower edge of the lats inside the compression panel.
    for row in body:
        for i in row:
            x,y,z=Vector(a.verts[i])+a.origin3
            t=bell(z,1.244,.036)*bell(abs(x),.177,.061)
            # Ease the short ledge between the shoulder point and the
            # trapezius so the deltoid picks up the clavicle's slope.
            z-=.003*bell(abs(x),.18,.031)*bell(z,1.513,.027)
            z+=.004*bell(abs(x),.225,.036)*bell(z,1.503,.023)
            a.verts[i]=tuple(Vector((x*(1.-.097*t),y*(1.-.104*t),z))-a.origin3)
    # Ease the two sharp ridges where the scapula meets the outer lat.
    # Adjacent columns fall in the same anatomical cross section, so this
    # filter preserves the elevation of the shoulder and its joint anchor.
    for row in body:
        pts=[Vector(a.verts[i])+a.origin3 for i in row]
        dyes=[Vector(a.cols[4*i:4*i+3]) for i in row]
        for j,(p,i) in enumerate(zip(pts,row)):
            if p.y>-.04:continue
            blend=.96*bell(abs(p.x),.171,.077)*bell(p.z,1.375,.088)
            def average(values):
                n=len(values)
                smooth=values[j]*.28
                for d,w in [(1,.22),(2,.11),(3,.03)]:
                    smooth+=(values[(j-d)%n]+values[(j+d)%n])*w
                return values[j].lerp(smooth,blend)
            a.verts[i]=tuple(average(pts)-a.origin3)
            a.cols[4*i:4*i+3]=average(dyes)
    under=BVHTree.FromPolygons(a.verts,[f for f in a.faces if body[0][0]<=f[0]<=body[-1][-1]])
    def point(i):return Vector(a.verts[i])+a.origin3
    def paint(i,c,tag=.25):
        a.cols[i*4:i*4+4]=lin(c)
        a.families[i]=tag
    def fit(p,gap):
        q,normal,_,_=under.find_nearest(p-a.origin3)
        return q+a.origin3+normal*gap
    jersey="403950"
    mesh="5a566f"
    # Cut a shallow rounded seat at the base of each armhole. Ease the
    # fabric into it across several rows so the top edge stays unfolded.
    for j,row in enumerate(waist[-6:]):
        for h,i in enumerate(row):
            t=min(h%28,28-h%28)/3.
            p=point(i)
            p.z-=.014*max(0.,1.-t*t)*(j/5.)**2
            p.x*=1.-.091*bell(t,0.,1.49)*(j/5.)
            a.verts[i]=tuple(p-a.origin3)
    # This loft meets the chest panels here. A horizontal cap would
    # bevel the last course inward and leave a highlight under the pecs.
    a.faces[:]=[f for f in a.faces if len(f)!=56 or f[0]!=waist[-1][0]]
    # Fit the first course of both bibs to the actual perimeter of the
    # waist. The old overlapping panels left a gap above the obliques.
    rim=[point(i) for i in waist[-1]]
    for panel,mid,side in [(front,14,-1),(rear,42,1)]:
        base_height=[point(i).z for i in panel[0]]
        for j,row in enumerate(panel):
            v=j/(len(panel)-1)
            for h,i in enumerate(row):
                u=2*h/(len(row)-1)-1.
                p=point(i)
                base=_at(rim,mid+side*11*math.asin(.94*u)/math.asin(.94))
                cut=(p.z-base_height[h])*.85
                w=min(1.,v*3.9)
                z=(base.z+cut)*(1.-w)+p.z*w
                p=base.lerp(p,w)
                p.z=z
                if panel is front:
                    # Drop the scoop at the sternum, then bring the
                    # straps outward where the neckline turns upward.
                    rise=max(0.,(v-.45)/.55)**1.4
                    scoop=max(0.,1.-(u/.65)**2)**.69
                    p.z-=.034*rise*scoop
                    p.x*=1.+rise*(.176-.24*abs(u))
                if v<.27:
                    # Continue the arc out of the seat before easing
                    # into the front and back contours at the ribs.
                    turn=.061*(1.-math.exp(-9.*v))
                    blend=max(0.,(abs(u)-.72)/.28)**2*(1.-(v/.27)**2)**2
                    p.y+=(base.y-side*turn-p.y)*blend
                if panel is front and v>.07:
                    # Measure thickness along the chest depth, keeping
                    # knit clear of the sternum and each pectoral ridge.
                    hit=under.ray_cast(Vector((p.x,.4,p.z))-a.origin3,Vector((0,-1,0)))[0]
                    if hit is not None:
                        ease=.008+.006*(1.-u*u)
                        weight=min(1.,(v-.07)*4.2)
                        p.y+=(hit.y+a.origin3.y+ease-p.y)*.91*weight
                elif v>.52:
                    weight=min(1.,(v-.52)*2.4)
                    p=p.lerp(fit(p,.010+.007*(1.-u*u)),weight*.83)
                a.verts[i]=tuple(p-a.origin3)
                shade=.95+.16*sin(pi*v)+.039*sin(57*p.z+21*p.x)
                if panel is rear and abs(u)<.64:
                    paint(i,tint("504d65",shade),.32)
                elif abs(u)>.83:
                    paint(i,tint(mesh,shade),.32)
                else:paint(i,tint(jersey,shade))
        # Round off the seam into the armhole instead of a hard corner.
        for _ in range(3):
            for h in list(range(5))+list(range(len(panel[0])-5,len(panel[0]))):
                rail=[point(row[h]) for row in panel]
                for j,row in enumerate(panel[1:-1],1):
                    p=rail[j].lerp((rail[j+1]+rail[j-1])*.5,.61)
                    a.verts[row[h]]=tuple(p-a.origin3)
    for panel in [left,right]:
        s=1 if point(panel[0][0]).x>0 else -1
        for j,row in enumerate(panel):
            v=j/(len(panel)-1)
            for h,i in enumerate(row):
                u=h/(len(row)-1)
                p=point(i)
                p.x+=s*(.004-.015*u)*(.55+.45*sin(pi*v))
                p=fit(p,.008+.0015*sin(pi*u))
                if j==0 or j==len(panel)-1:
                    end=front if j==0 else rear
                    t=.65+.35*u if j==0 else 3/7+4/7*u
                    p=_at([point(v) for v in end[-1]],(1+s*t)*(len(end[-1])-1)*.5)
                a.verts[i]=tuple(p-a.origin3)
                paint(i,tint("534e66",.9+.26*sin(pi*u)),.32)
        # Ease the course over the top of the shoulder. This removes the
        # triangular creases that would otherwise form over a sharp clavicle.
        for _ in range(3):
            strips=[[point(i) for i in row] for row in panel]
            for r in range(1,len(panel)-1):
                for h,i in enumerate(panel[r]):
                    p=strips[r][h].lerp((strips[r-1][h]+strips[r+1][h])*.5,.57)
                    a.verts[i]=tuple(p-a.origin3)
    # Dissipate the stronger stacked folds toward the elastic waist. Keep
    # the oblique folds and the double-turned hem intact.
    rows=[[point(i) for i in row] for row in waist]
    for j,row in enumerate(waist[2:-2],2):
        for h,i in enumerate(row):
            p=rows[j][h]
            mean=(rows[j-2][h]+rows[j-1][h]+rows[j+1][h]+rows[j+2][h])*.25
            ease=bell(p.z,1.036,.085)
            p=p.lerp(mean,ease*.79)
            a.verts[i]=tuple(p-a.origin3)
    # Keep the turnback tucked against the waistband. Allow more
    # clearance at the front where the shorts and cord run beneath it.
    for row in waist+hem:
        for i in row:
            p=point(i)
            t=max(0.,min(1.,(1.046-p.z)/.106))
            tuck=t*t*(3.-2.*t)
            p.x*=1.-.083*tuck
            p.y*=1.-tuck*(.145-.047*max(-1.,min(1.,p.y/.14)))
            p.z-=.003*tuck
            a.verts[i]=tuple(p-a.origin3)
    # Taper the perforated inserts into the waist. Dye has lifted over
    # the ridges and at the side seams where arms rub against the cloth.
    def width(z):return 4.+1.75*bell(z,1.074,.075)+.68*bell(z,.96,.05)
    original_dye=lin(a.shirt)[0]
    for row in waist+hem:
        for j,i in enumerate(row):
            p=point(i)
            d=width(p.z)-min(j%28,28-j%28)
            wear=.055*sin(69*p.z+31*p.x)*cos(18*p.y)+.038*sin(47*p.x+54*p.y)
            wash=.74+.26*a.cols[4*i]/original_dye+wear+.097*bell(d,0.,1.4)
            if p.z<.954:
                wash*=.96+.11*bell(p.z,.944,.005)
            if d>=0.:paint(i,tint(mesh,wash),.32)
            else:paint(i,tint(jersey,wash))
    gusset,body,waist,hem,rear,front,left,right=_retain(a,kept)
    # Carry a single rolled binding all the way around each arm opening.
    for panel,s in [(left,-1),(right,1)]:
        idx=0 if s<0 else -1
        side=[row[idx] for row in front]+[row[-1] for row in panel[1:-1]]+[row[idx] for row in reversed(rear)]
        side.extend(waist[-1][(14-14*s+s*n)%56] for n in range(-2,4))
        # Ease the narrow tape through each curve. Use a cyclic stencil
        # across the point where the two ends are sewn together.
        for _ in range(2):
            ring=side[:-1]
            side=[p.lerp((ring[j-1]+ring[(j+1)%len(ring)])*.5,.47)
                  for j,p in enumerate(ring)]
            side.append(side[0])
        _trim(a,a.orange,side,.005,8)
        # A continuous flatlock seam from the hem up over the strap and
        # down the oblique. Use one stitch path across every panel join.
        def seam(cut,d):
            path=[]
            for row in waist:
                p=_at(row,14-14*s+d*s*width(row[0].z))
                path.append(p+Vector((.0017*s,.0015*d,0.)))
            for j,row in enumerate(cut[1:-1],1):
                u=j/(len(cut)-1)
                base=math.sin(10*math.asin(.94)/11)/.94
                top=.65+.35*5/8 if d>0 else 3/7+4/7*5/8
                weight=bell(u,0.,.29)
                t=base*weight+(.81 if d>0 else .65)*(1.-weight)
                t+=(top-t)*bell(u,1.,.22)
                p=_at(row,(1+s*t)*(len(row)-1)*.5)
                path.append(p+Vector((.001*s,.0017*d,0.)))
            return path
        path=seam(front,1)+[row[5] for row in panel]+seam(rear,-1)[::-1]
        _trim(a,"252239",path,.0031)
        _trim(a,"a497a4",[p+Vector((.0035*s,0.,0.)) for p in path],.0011)
    neck=front[-1][7:33]+[row[0] for row in right[:-1]]+rear[-1][20:8:-1]+[row[0] for row in reversed(left)]
    for _ in range(2):
        neck=[p.lerp((neck[j-1]+neck[(j+1)%len(neck)])*.5,.43)
              for j,p in enumerate(neck)]
    _trim(a,a.orange,neck+[neck[0]],.0055,9)
    _trim(a,"827889",hem[3]+[hem[3][0]],.0013)
    # A second needle line secures the turned hem. The short stitches
    # sit on the roll, following its undulations around the back.
    for p,q in zip(hem[1],hem[1][1:]+hem[1][:1]):
        count=max(1,round((q-p).length/.008))
        for n in range(count):
            path=[p.lerp(q,(n+t)/count) for t in (.15,.85)]
            _trim(a,"b09e98",path,.00105,4)
    # Back spine mark repeated on the shorts and chest.
    for n,c in enumerate(["ff7e3a","de602b","b24424"]):
        start=len(rear)-5-2*n
        axis=rear[start-1][14]
        for s in (-1,1):
            line=[axis,_at(rear[start],14+s*3),_at(rear[start+1],14+s*6)]
            _trim(a,c,[p+Vector((0,-.002,0)) for p in line],[.003,.003,.00055])
    # Tiny woven race-team motif under the left strap.
    for j in range(3):
        line=[_at(front[-12+i],8+j*1.42+i*.42) for i in range(4)]
        _trim(a,["fa7e45","f9894f","f4b48d"][j],[p+Vector((0,.002,0)) for p in line],.0022)


def _cords(a):
    # Follow the waistband liner at the shared pelvis. A knee can now lift
    # underneath a cord without carrying its free end around the hip pivot.
    # The dark wrap and crimped aglet are woven into the same sweep.
    for s in (-1.,1.):
        length=.107+.006*s
        stations=[(0.,.0038,"bab3ad"),(.09,.005,"d5cbbe"),(.18,.0049,"ece3da"),
                  (.24,.0054,"d7d0bf"),(.31,.0044,"fff8ed"),(.43,.0042,"ede5d8"),
                  (.59,.0046,"fff9f0"),(.72,.0044,"e5dbd1"),(.84,.0044,"fcf9e9"),
                  (.85,.0049,"504551"),(.88,.0048,"4b4355"),(.89,.0046,"aeb2b6"),
                  (.97,.0046,"a5abb5"),(.99,.0045,"d6deee"),(1.,.003,"777784")]
        path=[]
        for t,_,_ in stations:
            x=s*(.016+.01*t+.005*sin(4.1*t+.83*s))
            y=.153+.036*sin(1.89*t)+.004*s*t
            path.append(Vector((x,y,.945-length*t)))
        rings=[]
        for j,(t,w,dye) in enumerate(stations):
            axis=(path[min(len(path)-1,j+1)]-path[max(0,j-1)]).normalized()
            up=axis.cross(Vector((1.,0.,0.))).normalized()
            side=up.cross(axis)
            ring=[]
            for n in range(8):
                angle=n*pi/4
                delta=side*cos(angle)+up*sin(angle)
                p=path[j]+delta*w
                ring.append(a.V(p,tint(dye,.96+.09*cos(4*angle+17*t)),.125 if t>=.89 else .25,(2.,t*t)))
            rings.append(ring)
        a.stitch(rings)


def _shorts(a,s):
    # Discard the rigid hip cords and separate side tape. Keep the base
    # leg, shorts and rolled binding across the split.
    kept=[rows for n,rows in _pieces(a) if n==34]
    leg,outer,edge=kept
    for row in outer:
        for j,i in enumerate(row):
            # Tuck the outer hip of the shorts beneath the fitted hem.
            # The outer stripe must follow the same narrowing in a lunge.
            p=Vector(a.verts[i])+a.origin3
            fit=max(0.,min(1.,(p.z-.819)/.105))
            p.x-=s*.028*fit*fit*(3.-2.*fit)*max(0.,min(1.,(s*p.x-.10)/.09))
            a.verts[i]=tuple(p-a.origin3)
            a.families[i]=.25
            if (min(j,34-j) if s>0 else abs(17-j))<=3:
                a.cols[4*i:4*i+4]=lin("b43621")
                a.families[i]=.32
    leg,outer,edge=_retain(a,kept)
    main=0 if s>0 else 17
    for j,c,r in [(-3,"ffad74",.0028),(-2.75,"b2301d",.0017),(0,"f9e7dc",.0056),
                   (2.75,"b2301d",.0017),(3,"ffad74",.0028)]:
        path=[_at(row,main+j)+Vector((.002*s,0.,0.)) for row in outer[2:]]
        path[-1]=path[-2].lerp(path[-1],.24)
        _trim(a,c,path,r,6)
    # Offset the angled tapes on the left leg to match the chest mark.
    # Interpolate along the original rings to keep them on the cloth.
    if s<0:
        for i in range(3):
            path=[]
            for j in range(5):
                t=j/4
                u=9.65+.56*i+.63*t
                p=_at(outer[3],u).lerp(_at(outer[4],u),t)
                path.append(p+Vector((-.0011,.0024,0.)))
            _trim(a,["ffdec5","ffede2","fff7ef"][i],path,.0037,6)
    for row,c in [(edge[-1],"e9b5a3"),(edge[1],"d4c6bc")]:
        _trim(a,c,row+[row[0]],.0017)


def _wristband(a):
    # The closed hand is a shape key with matching vertex indices. Fit
    # just the forearm and its tape islands, stopping before the palm.
    for piece,(width,rows) in enumerate(_pieces(a)):
        if width==48:break
        for row in rows:
            for i in row:
                p=Vector(a.verts[i])+a.origin3
                if piece==0:
                    blend=max(0.,min(1.,(.947-p.z)/.12))
                    mid=.031-.197*(p.z-.827)
                    p.x=a.origin3.x+(p.x-a.origin3.x)*(1.-.323*blend)
                    p.y=mid+(p.y-mid)*(1.-.184*blend)
                else:
                    t=(p.z-.812)/.095
                    mid=.032-.016*t
                    p.x=a.origin3.x+(p.x-a.origin3.x)*.697
                    p.y=.031-.005*t+(p.y-mid)*.785
                    p.z=.826+.032*t
                a.verts[i]=tuple(p-a.origin3)


def garment(a,part):
    if part=="Torso":
        _singlet(a)
        _cords(a)
    if part in ("ThighL","ThighR"):_shorts(a,1 if part.endswith("R") else -1)
    if part in ("ForeL","ForeR"):_wristband(a)
    if part in ("ArmL","ArmR"):
        # Let the top of the deltoid meet the slope of the collarbone.
        s=1 if part.endswith("R") else -1
        for i,(x,y,z) in enumerate(a.verts):
            drop=(.020*bell(x*s,-.068,.046)+.006*bell(x*s,-.018,.057))*bell(z,.09,.043)
            a.verts[i]=(x,y,z-drop)
