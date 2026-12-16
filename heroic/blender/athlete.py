"""Dylan J. Section lofts in the elbow/knee frames, dimensions in millimetres.
The two ends evaluate an identical open section normal, even in the posed rig.
B uses rounded fades, C uses wider sections, oblique planar cuts and inset tendons.
"""
from math import cos,sin,pi,exp,sqrt
import os
H=os.getenv('CAST_DIRECTION')=='C'
def f(x,m,w):return exp(-((x-m)/w)**2)
def step(a,b,x):
    x=max(0,min(1,(x-a)/(b-a)))
    return x*x*(3.-2.*x)

# elevation, lateral radius, sagittal radius, lateral drift, forward drift
ARM=[(-305,31,32,0,48),(-256,34,36,0,43),(-202,37,41,0,34),
 (-149,46,48,2,25),(-99,54,54,4,16),(-65,57,55,5,12),(-27,52,50,2,5),
 (0,48,46,0,0),(29,49,47,0,1),(66,52,51,-3,6),(117,62,65,-10,11),
 (156,68,73,-15,15),(187,72,74,-19,15),(224,76,76,-22,17),
 (269,85,84,-24,16),(311,92,97,-37,16),(347,93,98,-50,15),
 (380,84,82,-65,14),(399,61,58,-80,13),(411,34,33,-92,13),(421,4,5,-99,13)]
LEG=[(-380,28,31,0,-19),(-300,31,36,0,-18),(-256,42,50,0,-19),
 (-208,63,67,0,-25),(-161,72,74,1,-29),(-117,77,78,2,-23),(-74,70,70,1,-12),
 (-42,59,61,-1,-6),(-19,58,57,-3,-4),(0,61,60,-4,-3),(21,64,62,-4,-1),
 (49,67,66,-5,1),(89,79,80,-5,2),(139,90,92,-4,2),(184,99,103,-2,0),
 (226,101,108,-2,-2),(252,98,101,-1,-5),(310,80,85,0,-8)]
def curve(rows,t):
    i=0
    while i<len(rows)-2 and t>rows[i+1][0]:i+=1
    a,b=rows[i],rows[i+1]
    dt=b[0]-a[0]
    x=max(0,min(1,(t-a[0])/dt))
    l,r=rows[max(0,i-1)],rows[min(len(rows)-1,i+2)]
    m=x*x*(3-2*x)
    return [a[j]*(1-m)+b[j]*m+x*(1-x)*dt*((1-x)*(b[j]-l[j])/(b[0]-l[0])-x*(r[j]-a[j])/(r[0]-a[0])) for j in range(1,5)]

def surface(leg,side,x,v,h):
    t=h*1000; u=x*side
    w,d,c,b=curve(LEG if leg else ARM,t)
    if not leg:
        # Curl the head under the tank binding. Let its front plane carry
        # across the crease so the transition follows the pec insertion.
        transition=f(t,341,73)
        c-=11*transition
        b+=9*transition
        d+=5*transition
    F=max(v,0); R=max(-v,0); O=max(u,0); I=max(-u,0)
    # Start with the major gesture. Silhouette sweeps around the limb
    # rather than stacking hemispheres on either side of a joint.
    if leg:
        size=(1. if not H else 1+.119*f(t,159,120)+.097*f(t,-132,99))
        size=1+(size-1)*step(263,198,t)
        cap=F**3*f(t,4,29)
        tendon=F**5*f(t,-36,22)
        quad=f(t+31*u,153,87)*F**5
        outer=f(t,147+30*v,71)*O**2*f(v,.24,.72)
        inner=f(t,81-20*v,42)*I*f(v,.69,.46)
        channel=f(t,118,78)*F*f(u,.55+.0014*(t-112),.15)
        medial=f(t,87,48)*F*f(u,-.34+.003*(t-87),.14)
        tendon_gap=f(t,37+18*u,18)*F**4
        ham=f(t,145,91)*R**2
        knee=f(t,3,32)*R
        tibia=f(t,-134,108)*F*f(u,-.13-.001*t,.29)
        calfs=f(t,-147+24*u,72)*R*(.9+.16*u-.61*f(u,.05,.23))
        soleus=f(t,-138+21*u,74)*O**3
        hollow=f(t,-89,70)*O*f(v,.53-.0024*(t+89),.23)
        fall=step(243,188,t)*step(-296,-218,t)
        r=fall*(11*cap+5*tendon-2.8*f(t,-24,14)*F**4+11*quad+11*outer+14*inner
                -3.9*channel-3.6*medial-2*tendon_gap+7*ham-5*knee+3*tibia+12*calfs+5*soleus-4*hollow)
        tone=.106*cap+.103*quad+.087*inner-.25*(channel+medial)-.115*tendon_gap-.12*knee-.09*hollow
        tone-=.156*f(t,6,32)*f(abs(u),.67,.18)*F+.135*f(t,-176-38*u,24)*R
        tone+=.087*f(t,-113+32*u,54)*R*f(abs(u),.57,.36)
        tone-=.153*f(t,-27,12)*F**4+.1*f(t,227,25)
    else:
        size=(1. if not H else 1+.113*f(t,161,107)+.101*f(t,306,96)+.107*f(t,-101,82))
        size=1.+(size-1.)*step(-220,-163,t)
        # Leaner resting set, longer brachialis and slightly higher,
        # squarer clavicular attachment in the heavier set.
        if not H:
            size-=.044*f(t,144,101)+.033*f(t,298,82)
        else:
            c-=5*f(t,334,57)
            w+=4*f(t,365,50)
        # Point of shoulder. Separate anterior and posterior fibres pass
        # over the arm and converge at a low lateral insertion.
        seam=201+56*abs(v)**1.7+14*v
        cap=step(seam-51,seam+69,t)*f(t,314-14*v,85)*(.66*O+.69*v*v)
        deltoid_line=f(t,seam,20)*(.66*O+.34*v*v)
        pec=f(v,.55,.24)*O*f(t,324,52)
        biceps=f(t+14*u,173,59)*F**2.9
        triceps=f(t+31*u,167,83)*R**2
        lat=f(t,154,63)*O*f(v,-.43,.33)
        braid=f(t,118,48)*O*f(v,.11,.47)
        cut=f(t,146,80)*f(v,.40-.0021*(t-149),.16)*O
        split=f(t,134,61)*f(v,-.10+.0027*(t-113),.15)*O
        notch=f(t,133,73)*I*f(v,.19,.26)
        point=f(t,-1,21)*R**5
        fold=f(t,4+9*u,13)*F**3
        ridge=f(t,-66+21*u,65)*O*f(v,.27-.003*(t+61),.57)
        ulna=f(t,-102,89)*R*f(u,-.32,.29)
        pronator=f(t,-78-29*u,54)*F**2
        valley=f(t,-94,74)*O*f(v,.68-.004*(t+94),.16)
        fall=step(421,368,t)*step(-236,-174,t)
        r=fall*(9*cap-0.7*deltoid_line-1.6*pec+11*biceps+8*triceps+5*lat+6*braid-4*cut
                -3*split-3.4*notch+5*point-3.4*fold+7*ridge+4*ulna+6*pronator-3*valley)
        # Painted half tones sit in the underside of each form, including
        # the plane between the triceps and the outer head of the biceps.
        tone=-.092*f(t,102+19*u,33)*F-.09*f(t,127,50)*R*f(u,.39,.19)
        tone-=.087*f(t,196-36*u,26)*R*f(u,.31,.41)+.126*f(t,-83+40*u,31)*R
        # Keep the biceps and long head of the triceps distinct in the
        # rotated presentation pose, even when the light faces the elbow.
        tone-=.095*f(t,148+39*v,57)*I*f(v,-.12,.3)
        tone-=.086*f(t,160,74)*f(v,.16,.23)*I+.084*f(t,-91,60)*O*f(v,.62+.001*t,.19)
        tone+=.126*biceps+.052*cap+.037*ridge-.11*fold-.09*valley-.187*deltoid_line-.089*pec-.149*(cut+notch+split)
    if H:
        # Flatter lit surfaces across quadriceps, biceps and calves; a
        # brief break at each turning plane, with rounded bony joints.
        square=(abs(u)**2.42+abs(v)**2.42)**(-1/2.42)
        size+=fall*(square-1.)*(.15+.05*F)
        r*=1.08
    return (x*(size*w+r)+side*c)*.001,(v*(size*d+r)+b)*.001,1+tone*fall*(1.42 if H else 1.04)

def build(leg,upper,side,vertices,colors,rings,count,center,skin):
    for idx,base in enumerate(rings):
        # Equal increments give the kneecap, elbow and insertion lines
        # sufficient topology, including when the bend reaches 120 degrees.
        length=(.301 if upper else .349) if leg else (.421 if upper else .29)
        h=length*idx/(len(rings)-1)*(1 if upper else -1)
        for j in range(count):
            a=2*pi*j/count
            x,y,tone=surface(leg,side,cos(a),sin(a),h)
            vertices[base+j]=(center.x+x,center.y+y,center.z+h)
            i=4*(base+j)
            colors[i:i+3]=[tone*c for c in skin[:3]]

def garment(name,vs,tags):
    if name=="Torso":
        for i,(x,y,z) in enumerate(vs):
            h=z+.956; a=abs(x)
            chest=f(h,1.36,.145)
            x*=1.+(.043 if H else .037)*chest-.041*f(h,1.127,.107)
            # The trapezius descends from the nape behind the clavicle.
            slope=f(h,1.515,.069)*f(a,.116,.067)
            z+=.006*slope
            # Eliminate the corner where the outer edge turns into the deltoid.
            if tags[i]==1.:
                x*=1.-.034*step(.13,.23,a)*f(h,1.432,.104)
                x*=1.-.095*step(.11,.201,a)*f(h,1.296,.067)
                z-=.017*step(.126,.210,a)*f(h,1.483,.057)
                y+=step(.035,.115,y)*(.007*f(h,1.439+.32*a,.012)-.004*f(h,1.457+.32*a,.012))
                y+=.0065*step(.013,.068,y)*f(a,.023+.32*(h-1.48),.011)*f(h,1.535,.069)
            y*=1.+(.124 if H else .079)*chest
            y+=step(.045,.12,y)*(.012*f(a,.088,.062)*f(h,1.36,.071)-.006*f(a,0,.025)*f(h,1.36,.082))
            if h>1.45 and tags[i]==1.:
                # Shallow supraclavicular recess behind the two collar ridges.
                clav=1.431+.355*a
                y+=step(.036,.09,y)*(.004*f(h,clav,.012)-.005*f(h,clav+.022,.018))
            if h>1.452:
                x*=1.+.073*step(1.45,1.548,h)*step(1.643,1.567,h)
            vs[i]=(x,y,z)
    elif name.startswith('Thigh'):
        s=1 if name[-1]=='R' else -1
        for i,(x,y,z) in enumerate(vs):
            if tags[i]==1. or z<-.26:continue
            amount=step(-.035,-.18,z)
            w=1.+amount*(.228 if H else .133)
            vs[i]=(x*w+.008*s*amount,y*(1.+.14*amount),z+.011*amount)
