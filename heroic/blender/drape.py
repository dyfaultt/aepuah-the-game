"""Tailored and graphic cuts. Keep embroidery, seams, zips and knit together
by working in the same continuous displacement field for every panel."""
from math import exp, cos, sin, atan2
from os import getenv
hero=getenv("CAST_DIRECTION")=="C"

def g(x,c,w):
    return exp(-((x-c)/w)**2)

def edge(a,b,x):
    u=max(0.,min(1.,(x-a)/(b-a)))
    return u*u*(3.-2.*u)

def pinch(d,w):
    t=d/w
    return g(t,.44,1.13)-.72*g(t,-.67,.53)

def chest(k,x,y,h,tag):
    a=abs(x)
    if tag==1.:
        if k==0:return x,y,h,1.
        # Paired muscles lifting from the sternum behind the ear.
        v=g(h,1.545,.064)*edge(.005,.051,y)
        ridge=g(a,.027+.41*(h-1.517),.012)
        hollow=g(a,.017+.41*(h-1.517),.009)
        x*=1.+(.095 if hero else .04)*g(h,1.52,.044)
        y+=v*(.0037*ridge-.0016*hollow+.0019*g(h,1.54,.02)*g(a,0.,.01))
        return x,y,h,1.+v*(.078*ridge-.074*hollow)
    if h<.86:return x,y,h,1.
    front=edge(.0,.11,y)
    back=edge(.0,-.11,y)
    side=edge(.03,.18,a)
    mid=g(h,1.145,.128)
    ribs=g(h,1.335,.123)
    base=g(h,1.020,.083)
    high=edge(1.49,1.365,h)
    if k:
        # Fitted blue zip-up, low boxy fly tee and cropped quarter zip.
        waist=([0,-.071,.06,-.072] if hero else [0,-.033,.041,-.047])[k]
        broad=([0,.04,.013,.018] if hero else [0,.004,.018,-.014])[k]
        lower=([0,-.055,.08,-.064] if hero else [0,-.021,.049,-.029])[k]
        x*=1.+high*(waist*mid+broad*ribs)+lower*base
        y*=1.+high*(.54*mid*waist+(.038 if hero else .016)*ribs)
        if k==2:
            drop=edge(1.132,.91,h)
            y*=1.+.051*drop
            h+=drop*(.098*x+.006*cos(41*x)+(.009 if hero else .004)*sin(75*x-5*y))
        elif k==1:
            h-=.019*back*g(h,.988,.11)
            # Curved neckline of the white tee inside the hoodie.
            h-=.018*front*g(h,1.497,.038)*g(x,-.007,.072)
            y-=.007*front*g(h,1.477,.038)*g(x,.0,.107)
            y-=.027*edge(.119,.194,y)*g(h,1.37,.16)
            y+=.021*edge(-.12,-.227,y)*g(h,1.42,.144)
        else:h+=.011*(x/.20)*g(h,.99,.072)
    # Diagonal rolling into the waist and pulls near the armholes.
    if k==0:
        # Smooth the lateral point at the bottom of the arm binding.
        x*=1.-.054*g(h,1.224,.033)*edge(.14,.209,a)
        if h>1.233:return x,y,h,1.
        # Pull the rear hem toward the natural waist, so it rounds
        # the pelvis instead of standing straight out over the shorts.
        hem=g(h,.988,.066)
        y*=1.-.075*back*hem
        x*=1.-.028*hem
        f=pinch(h-1.050-.37*x,.018)*(.32+side)
        f+=.75*pinch(h-1.122+.47*x,.021)*edge(.12,-.16,x)
        f+=.7*pinch(h-1.014+.15*x,.018)*back
        f*=g(h,1.073,.091)
        h+=g(h,.976,.061)*(.014*x/.165+.008*sin(12*x+6*y+.36))
    else:
        under=pinch(h-1.225-.76*a,.026)*side*g(h,1.331,.106)
        if k==1:
            f=pinch(h-1.088+.46*x,.024)*(.34+.65*side)
            f+=.74*pinch(h-1.031-.28*x,.023)*side
            f+=.71*pinch(a-.147+.14*(h-1.18),.021)*mid*front
        elif k==2:
            f=g(h,1.131,.198)*(.98*pinch(a-.137+.18*(h-1.08)-.014*(1 if x>0 else -1),.022)
                  +.47*pinch(a-.177-.06*(h-1.07),.02))
            f+=pinch(h-.993-.28*x,.023)*side+.66*pinch(h-.924+.13*x,.022)
        else:
            f=.76*pinch(h-1.106-.43*x,.024)+.8*pinch(h-1.033+.24*x,.023)
            f+=.64*pinch(a-.127-.33*(h-1.14),.02)*mid
        f+=.71*under+back*ribs*(g(a,.087,.043)-.52*g(a,.0,.037))
        f*=high
    strength=(.089 if hero else .054)*(.74 if k==0 else 1.)
    x*=1.+f*strength*(.44+.33*side)
    y*=1.+f*strength*(.67+.25*side)
    return x,y,h,1.+f*(.21 if hero else .135)

def sleeve(k,s,x,y,z,upper,skin):
    d=z+.3315 if upper else z
    pin=edge(.015,.074,abs(d))*edge(-.233,-.164,d)
    if d<-.142 and not skin and k in (1,3):
        cuff=g(d,-.196,.034)
        x*=1.-.095*cuff
        y=.041+(y-.041)*(1.-.095*cuff)
    if k==2 and skin and -.303<d<-.229:
        # Blend from the broad extensor ridge into the palm. The
        # overlapping last row of the forearm turns under the hand.
        w=edge(-.229,-.299,d)
        x*=1.-.093*w
        y=.047+(y-.047)*(1.-.046*w)
        return x,y,z,1.+.046*g(d,-.276,.022)
    if not pin:return x,y,z,1.
    if skin:
        if k!=2:return x,y,z,1.
        # Oblique extensor mass, tapered ulna edge.
        f=g(d,-.103,.067)*pin
        t=edge(-.013,.039,x*s)
        return x+s*f*(.0061*t-.0014),y+f*(.0042*edge(-.01,.053,y)-.0029),z,1.+f*(.08*t-.071*g(s*x,.014,.01))
    c=.040*s*edge(.318,.081,d) if upper else 0.
    r=(x-c)*s
    u=max(-1.,min(1.,r/.077))
    side=edge(-.065,.065,r)
    crown=g(d,.286,.067)
    if k==2:
        # Straight dropped sleeve with a slightly skewed, open hem.
        w=1.+(.225 if hero else .126)*g(d,.114,.095)+.018*crown
        f=pinch(u-.54+.8*(d-.19),.21)*g(d,.17,.085)
        f+=.69*pinch(d-.206-.041*u,.021)
        z-=g(d,.11,.056)*(.018+.012*side+.008*s)
    else:
        w=1.+(.147 if hero else .052)*crown
        w-= (.084 if k==3 else .034)*g(d,.154,.084)
        w+= (.041 if k==1 else .026)*g(d,-.128,.056)-.035*g(d,-.178,.043)
        f=pinch(d-.178-.059*u,.023)*(.52+.48*side)
        f+=.79*pinch(d-.237+.04*u,.021)*g(d,.244,.048)
        f+=.71*pinch(d+.083+.037*u+.011*s,.026)
        f+=.47*pinch(d+.151-.029*u,.025)
        f*=1.-.44*edge(-.013,-.081,d)
    w+=(.132 if hero else .076)*f-(.036 if hero else .012)*cos(4*atan2(y,r)+.39*s)
    return c+(x-c)*(1.+pin*(w-1.)),y*(1.+pin*(w-1.)*.84),z,1.+f*pin*(.21 if hero else .15)

def leg(k,s,x,y,h):
    r=x*s
    u=max(-1.,min(1.,r/.097))
    a=atan2(y,r)
    face=edge(-.04,.079,y)
    if k==0:
        # Athletic split rises over the outer quad.
        h+=g(h,.78,.066)*edge(-.048,.108,r)*(.008 if hero else .006)
        f=(pinch(h-.835+.071*u,.018)*face+.66*pinch(h-.801-.051*u,.024))*g(h,.84,.065)
        return x*(1.+.063*f),y*(1.+.063*f),h,1.+.21*f
    pin=edge(.018,.085,abs(h-.516))*edge(.964,.804,h)
    if not pin:return x,y,h,1.
    if k==3:
        # Pressed wool. Deep front knife crease and sharp diagonal break.
        w=1.-.084*g(h,.306,.128)+.024*g(h,.727,.133)+.072*g(h,.171,.063)
        f=1.02*pinch(h-.227-.075*u,.026)*face+.8*pinch(h-.359+.051*u,.034)*(1.-face)
        f+=.77*pinch(h-.749+.055*u,.026)+.58*g(u-.48*(h-.45),0.,.171)*face
        f+=.71*pinch(h-.156+.053*u-.009*s,.022)
        h-=.006*g(h,.166,.062)
    elif k==1:
        # Longer jean, flatter through the thigh and leg. A single
        # diagonal break over the shoe instead of a bootcut stack.
        w=1.+(.092 if hero else .031)*g(h,.370,.19)
        w-=.056*g(h,.702,.103)
        f=pinch(h-.703+.091*u-.03*s,.029)*face
        f+=.85*pinch(h-.434-.06*u+.027*s,.025)*(1.-face)
        f+=1.02*pinch(h-.179-.092*u-.011*s,.026)
        f+=.65*pinch(h-.278+.039*u,.025)*face
        f+=.58*pinch(u-.189-.938*(h-.45),.23)*face*g(h,.359,.136)
        h-=.014*g(h,.167,.115)
    else:
        stack=g(h,.206,.10)
        w=1.+.075*stack+.05*g(h,.592,.082)
        w+=(.11 if hero else .041)*g(h,.355,.185)
        f=pinch(h-.638-.065*u+.019*s,.029)*(.46+.54*face)
        f+=.96*pinch(h-.410+.063*u,.030)*(.46+.54*face)
        f+=.66*pinch(h-.796+.087*u+.011*s,.021)
        f+=.91*pinch(h-.209-.057*u-.015*s,.027)
        f+=.85*pinch(h-.264+.072*u,.026)*(.59+.41*face)
        f+=.78*pinch(h-.158+.026*u,.015)
        h+=.005*stack*sin(3*a+s)-.014*g(h,.147,.07)
    w+=(.114 if hero else .073)*f-(.031 if hero else .013)*cos(4*a+.37*s)
    r*=1.+pin*(w-1.)*edge(-.164,-.042,r)
    y*=1.+pin*(w-1.)*.88
    tone=1.+f*pin*(.28 if hero else .17)
    return r*s,y,h,tone*(1.-.115*pin*g(u,.884,.075))

def seat_jersey(verts,families):
    # Project the racerback and chest panel onto the finished body
    # sections. Fit after silhouette shaping. Keep some clearance at
    # the piping so the edge casts a slim shadow on the shoulder.
    from mathutils.bvhtree import BVHTree
    skin=[v for i,v in enumerate(verts) if families[i]==1.]
    n=44
    if len(skin)<n*2 or len(skin)%n:return
    panels=[]
    for r in range(0,len(skin)-n,n):
        for j in range(n):
            i=r+j
            q=r+(j+1)%n
            panels.append((i,q,q+n,i+n))
    body=BVHTree.FromPolygons(skin,panels)
    for i,(x,y,z) in enumerate(verts):
        h=z+.956
        if families[i]==1. or abs(y)<.044 or h<1.18:continue
        back=y<0.
        sign=-1. if back else 1.
        p=body.ray_cast((x,.36*sign,z),(0.,-sign,0.),.36)[0]
        if p is None:continue
        weight=edge(1.18,1.277,h)*edge(1.522,1.467,h)
        weight*=edge(.042,.092,abs(y))
        slack=.006 if back else .014
        gap=(y-p.y)*sign
        overlap=max(0.,gap-slack)
        correction=overlap*(.87 if back else .43)
        verts[i]=(x,y-sign*weight*correction,z)

def shape(k,part_name,verts,cols,families):
    if k==0 and part_name=='Torso':seat_jersey(verts,families)
    s=1 if part_name.endswith('R') else -1
    for i,(x,y,z) in enumerate(verts):
        tag=families[i]
        if part_name=='Torso':
            x,y,h,t=chest(k,x,y,z+.956,tag)
            z=h-.956
        elif part_name.startswith(('Arm','Fore')) and k:
            x,y,z,t=sleeve(k,s,x,y,z,part_name.startswith('Arm'),tag==1.)
        elif part_name.startswith(('Thigh','Shin')) and tag!=1.:
            base=.956 if part_name.startswith('Thigh') else .516
            if not k and base<.9:continue
            # The original crease correction hid the side seam for
            # several centimetres on either side of each knee.
            if k and i in _seam and s*x>.048:
                distance=abs(z+base-.516)
                x+=s*.0104*edge(.025,0.,distance)*edge(.0001,.001,distance)
            x,y,h,t=leg(k,s,x,y,z+base)
            z=h-base
        elif part_name.startswith('Foot'):
            x*=1.+g(y,.137,.091)*([.092,.069,.047,.034][k] if hero else .018)
            # Shadow the recessed edge between the foam and the suede.
            # Place fine textile grain on the laces and upper, keeping
            # the rubber soles clean under raking light.
            t=1.-.19*g(z,-.031,.013)-.094*g(z,.031,.047)
            if z>-.017 and y>.005 and tag!=.125:
                families[i]=.25 if k!=2 else .5
        else:continue
        verts[i]=(x,y,z)
        if t!=1.:
            for c in (0,1,2):cols[4*i+c]*=t

def hand(k,s,closed,verts,cols,hstart):
    # Both keyed surfaces. Keep the mic and laptop contacts stable.
    mic=k==1 and s>0
    for i in range(hstart,len(verts)):
        x,y,z=verts[i]
        d=z+.335
        v=y-.050
        u=x*s
        pad=g(d,-.009,.037)
        ridge=sum(g(v,p,.006) for p in (.040,.014,-.012,-.036))
        back=edge(.003,.031,u)
        knuckle=g(d,-.026 if not closed else -.009,.010)*ridge*back
        u+=.0028*knuckle+.0016*back*ridge*pad
        if not mic:
            scale=([.084,.032,.022,.017][k] if hero else .009)
            w=edge(.053,.011,d)
            u*=1.+scale*w
            v*=1.+scale*w
            if k==3 and not closed:
                # Settle fingertips into the carrying pose. Keep the
                # thumb pad and the hand target fixed during the handoff.
                u-=.006*edge(-.037,-.099,d)
                v+=.004*edge(-.053,-.108,d)
            if not closed and k!=3:
                relax=edge(-.043,-.112,d)
                u-=relax*(.008-.084*v)
                v+=.004*relax
        if k==2 and i-hstart<308:
            # Turn the top two palm rows into a narrow return. The
            # lower forearm overlaps it by 22 mm instead of ending
            # as a sudden bulge behind the wrist.
            w=edge(.823,.862,z+1.117)
            u*=1.-.22*w
            v*=1.-.14*w
            v-=.002*w
        verts[i]=(u*s,v+.050,z)
        flush=pad*(.018+.075*knuckle)
        cols[i*4]*=1.+.038*knuckle
        cols[i*4+1]*=1.-flush
        cols[i*4+2]*=1.-.63*flush

def dye(k,part_name,cols,i,tag,z):
    if tag>=.625 or tag==.125:return
    r,gc,b=cols[i:i+3]
    if k==0 and part_name=='Torso' and tag==.28:
        # Avoid a bright horizontal band across the two fabric cuts.
        gain=.45 if hero else .59
        cols[i:i+3]=[v*(1.-gain)+.99*gain for v in (r,gc,b)]
        return
    if part_name=='Torso' and z<1.008 and tag==.5:
        # Colour the small pelvis bridge as denim, matching both legs.
        if k==1:cols[i:i+3]=[1.28*r,1.45*gc,.81*b] if hero else [.82*r,.884*gc,.89*b]
        if k==2:cols[i:i+3]=[.69*r,.704*gc,.671*b]
        return
    if k==0 and part_name.startswith('Thigh') and r>1.6*b and r>.2:
        # Tame the red-channel clipping at the fold crest. Let the
        # white binding remain the brightest feature of the shorts.
        cols[i:i+3]=[.89*r,.97*gc,b]
    elif hero and part_name.startswith(('Torso','Arm','Fore')) and tag!=.28 and b>1.36*r:
        # Colour-match the constructed sleeve, piping and hood to the
        # printed pieces. Preserve metal, cloth tape, skin and eyes.
        if k==1 and b>1.9*gc:
            cols[i:i+3]=[.292*r,2.06*gc,.567*b]
        elif k==1 and tag==0. and b>gc*1.32:
            cols[i:i+3]=[.55*r,.39*gc,.746*b]
        elif k==3:
            cols[i:i+3]=[.86*r,.77*gc,.45*b]
    elif k==1 and part_name.startswith(('Thigh','Shin')) and tag==.5:
        cols[i:i+3]=[1.28*r,1.45*gc,.81*b] if hero else [.82*r,.884*gc,.89*b]
    elif k==2 and part_name.startswith(('Thigh','Shin')) and tag==.5:
        cols[i:i+3]=[.69*r,.704*gc,.671*b]
    elif k==2 and part_name=='Torso' and gc>.23 and gc>r*1.13 and gc>b*2.:
        # Desaturate the monitor rings and keep the enamel glint.
        cols[i:i+3]=[.79*r,.655*gc,.88*b]
    elif part_name.startswith("Foot"):
        grey=(r+gc+b)/3.
        cols[i:i+3]=[.862*r+.095*grey,.845*gc+.094*grey,.82*b+.087*grey]

_seam=range(0)
def details(a):
    """Fit the tapes to the true garment grid, before the garment contracts.
    Each trim follows the same deformation field as the underlying cloth.
    """
    global _seam
    _seam=range(0)
    k=a.k
    name=a.part_name
    if not k and name=='Torso':stitch_jersey(a)
    if not k or not name.startswith(('Arm','Thigh','Shin')):return
    shell=[f for f in a.faces if len(f)==36]
    if len(shell)<2:return
    n0,n1=min(shell[0]), min(shell[1])
    s=1 if name.endswith('R') else -1
    if (n1-n0)%36:return
    rows=list(range(n0,n1+1,36))
    if name.startswith(('Shin','Thigh')):
        # Felled seam and two rows of stitching, six points per curve.
        _seam=range(n1+36,n1+36+len(rows)*6*3)
    centers=[sum((a.Vector(a.verts[i+j]) for j in range(36)),a.Vector((0,0,0)))/36 for i in rows]
    def panel(t,u,lift):
        # t spans longitudinal rows, u follows the sleeve circumference.
        row=min(int(t),len(rows)-2)
        dt=t-row
        j=(u if s>0 else 18-u)%36
        def grab(r):
            n=rows[r]
            q=a.Vector(a.verts[n+int(j)]).lerp(a.Vector(a.verts[n+(int(j)+1)%36]),j%1.)
            p=centers[r]
            d=q-p
            d.z=0.
            return q+d.normalized()*lift
        return a.origin3+grab(row).lerp(grab(row+1),dt)
    def rowat(h):
        for r,(lo,hi) in enumerate(zip(centers,centers[1:])):
            if hi.z+a.origin3.z>h:
                return r+max(0.,min(1.,(h-a.origin3.z-lo.z)/max(.001,hi.z-lo.z)))
        return len(rows)-1
    def tape(us,low,hi,clr,tilt=0.,lift=.0025):
        previous=None
        for amount,off,shade in ((0.,-.0008,.63),(.09,lift,1.03),(.87,lift,1.),(1.,-.0006,.78)):
            ribbon=[]
            for u in us:
                z=low+tilt*u+amount*(hi-low)
                p=panel(rowat(z),u,off)
                ribbon.append(a.V(p,a.tint(clr,shade),.25))
            if previous:
                for j in range(1,len(ribbon)):
                    q=(previous[j-1],previous[j],ribbon[j],ribbon[j-1])
                    a.faces.append(q if s>0 else q[::-1])
            previous=ribbon
    if name.startswith('Arm'):
        if k==1:
            # Raglan stripe reverses at the rear sleeve seam.
            tone='87b5cd' if hero else '7798b9'
            tape(range(-5,7),1.315,1.337,tone,.005)
            tape(range(-5,7),1.295,1.303,'152b63',.005)
        elif k==3:
            if hero:
                tape(range(-6,7),1.327,1.342,'293340',-.005)
                tape(range(-6,7),1.319,1.324,'5a6e77',-.005)
            else:
                # Match the two dark bars on the reference sweater.
                for z in (1.184,1.253):
                    tape(range(-18,19),z,z+.041,'171c25',0.,.003)
        elif k==2 and s<0:
            tape(range(1,4),1.213,1.242,'b84329',-.002)
            tape(range(1,4),1.229,1.234,'eecc92',-.002,.004)
    elif name.startswith('Thigh'):
        # Reinforced coin pocket above the diagonally cut jeans pocket.
        if k in (1,2) and s>0:
            tape(range(1,5),.798,.836,a.tint(a.pants,.75),.0015,.0055)
            seam=[panel(rowat(.829+.0015*u),u,.007) for u in range(1,5)]
            a.tube('bc9273',seam,.00145,5)
            for p in (seam[0],seam[-1]):
                a.ball('c58655',p,(.004,.004,.004),n=6,m=3)
    elif name.startswith('Shin'):
        # Cuff facing follows the raised vamp, with a dark inset on
        # the underside above the sneaker. Avoid the shared knee loop.
        for j in range(36):
            q=a.Vector(a.verts[n0+j])
            q.z-=.010+.012*edge(.011,.11,q.y)
            a.verts[n0+j]=tuple(q)
        trim='a78f77' if k!=3 else '63677b'
        path=[panel(.84,u,.0034) for u in range(37)]
        a.tube(trim,path,.00145,5)

def stitch_jersey(a):
    """Uncap the waist tube and stitch to the chest and racerback panels.
    The shirt now has one connected fabric surface across the ribs, with
    separate arm openings to retain the low sporty cut.
    """
    cuts=[]
    for i,tag in enumerate(a.families):
        if tag!=.28:continue
        if not cuts or i!=cuts[-1][-1]+1:cuts.append([])
        cuts[-1].append(i)
    # The 56-point waist, 29-point back and 41-point chest each use
    # different row counts. Only join the actual singlet pattern.
    if len(cuts)!=3:return
    waist,back,front=cuts
    if len(waist)%56 or len(back)%29 or len(front)%41:return
    rim=waist[-56:]
    a.faces.remove(tuple(rim))
    # Redistribute the final rows into the gap under the arm binding.
    # Carry the original UV charts so the print and stitching stay still.
    # The double-needle track follows five 56-point rows of ribbing.
    # Ease both curved threads down with the reassigned fabric rows.
    thread0=waist[-1]+1+5*56
    thread_end=thread0+2*5*7
    thread=list(range(thread0,thread_end)) if thread_end==back[0] else []
    for i in waist+thread:
        x,y,z=a.verts[i]
        h=z+a.origin3.z
        w=edge(1.091,1.221,h)
        drop=.056*w
        if i>=thread0:
            a.verts[i]=(x*(.978-.043*w),y,z-drop)
            continue
        a.verts[i]=(x*(1.-.043*w),y,z-drop)
        u,v=a.flow_coords[i]
        a.flow_coords[i]=(u,v+drop/.74)
    def bridge(lo,hi):
        # March along the perimeter of both rows. Share a quad where
        # two samples coincide, subdivide only on the denser row.
        m,n=len(lo)-1,len(hi)-1
        p=q=0
        while p<m or q<n:
            dp=(p+1)*n if p<m else 10**6
            dq=(q+1)*m if q<n else 10**6
            if dp==dq:
                a.faces.append((lo[p],lo[p+1],hi[q+1],hi[q]))
                p+=1
                q+=1
            elif dp<dq:
                a.faces.append((lo[p],lo[p+1],hi[q]))
                p+=1
            else:
                a.faces.append((lo[p],hi[q+1],hi[q]))
                q+=1
    f=front[:41][::-1]
    b=back[:29]
    bridge(rim[:29],f)
    bridge(rim[28:]+rim[:1],b)
    # Close the gap between the front and back edges at each side.
    a.faces.extend([(rim[28],b[0],f[-1]),(rim[0],f[0],b[-1])])
