"""Standing-space proportions for the four humans, shared by all garment layers.

Axes here are Blender XYZ. Preserve the contact sole, knee, hip, wrist target
and all props. Fit the hidden gusset and inner thigh as one continuous line.
"""
from math import exp

SHOULDER=(.233,.222,.222,.216)
REST=(.281,.249,.247,.247)
DROP=(.013,.009,.013,.012)
HEAD=(.863,.883,.828,.828)

def ease(a,b,v):
    t=max(0.,min(1.,(v-a)/(b-a)))
    return t*t*(3.-2.*t)

def bell(z,c,r):
    return exp(-((z-c)/r)**2)

def contour(k,name,p):
    x,y,z=p
    s=-1 if name.endswith("L") else 1
    if name=="Torso":
        h=z+.956
        # The high hip and natural waist sit above the centre of the
        # figure. A distinct lower ribcage tapers into the flank.
        taper=bell(h,1.119,.115)
        ribs=bell(h,1.333,.111)
        base=bell(h,.912,.126)
        shoulder=ease(1.31,1.49,h)*ease(.086,.245,abs(x))
        axis=ease(.011,.155,abs(x))
        width=(.873,.939,.956,.916)[k]
        width+=ribs*(.042,.035,.034,.046)[k]-taper*(.033,.061,.018,.055)[k]
        width-=shoulder*(.032,.023,.022,.035)[k]
        # Keep neck tucked into the occiput under the smaller head.
        width+=ease(1.483,1.565,h)*((.785,.799,.866,.822)[k]-width)
        y*=1.-(.10,.08,.064,.069)[k]*ease(1.51,1.572,h)
        x*=width
        y*=.934+.076*ribs-.035*taper+.038*base
        y+=.009*ribs-.012*base
        if k==0:
            y-=.024*ribs*ease(.041,.162,y)
            y*=1.-.115*ease(1.09,1.36,h)*(1.-ease(1.42,1.55,h))
        if k==2:x*=1.-.076*ease(1.49,1.56,h)*ease(.134,.069,abs(x))
        # Shorter rise, with the hem and pocket mouths moving together.
        lift=(.044,.036,.028,.035)[k]*(1.-ease(.942,1.32,h))
        z+=lift-.009*axis*ease(1.33,1.5,h)
    elif name.startswith("Arm"):
        # Keep much of the upper cap and let the short head of the biceps
        # fall away toward the inner elbow. Ease back to the new wrist.
        t=ease(-.042,.302,-z)
        centre=s*.04*t
        z*=1.105
        fullness=bell(z,-.165,.074)
        width=(.622,.811,.84,.802)[k]
        width+=.029*fullness+.047*bell(z,.003,.074)
        x=centre+(x-centre)*width
        y0=-.017*t
        y=y0+(y-y0)*(width+.021*fullness)
        if k==0:
            y+=.003*fullness
            y*=1.-.092*bell(z,-.15,.132)
            z-=.007*ease(.012,.112,s*x)*bell(z,.045,.064)
    elif name.startswith("Fore"):
        # Both targets of the hand morph have the same wrist. Preserve
        # palms, fingertips, mic and wristband edges exactly at the grip.
        taper=1.-ease(.195,.282,-z)
        w=(.622,.816,.849,.801)[k]+.017*bell(z,-.104,.063)
        x*=1.-(1.-w)*taper
        y0=.047*ease(.026,.24,-z)
        y=y0+(y-y0)*(1.-(1.-w)*taper)
    elif name.startswith(("Thigh","Shin")):
        thigh=name.startswith("Thigh")
        h=z+(.956 if thigh else .516)
        if thigh:
            # Bring the inner thigh into the pelvis. Preserve the original
            # hip and shin pivots for the grounded gait solver.
            z+=(.044,.036,.028,.035)[k]*ease(.68,.92,h)
        knee=bell(h,.508,.071)
        quad=bell(h,.727,.128)
        calf=bell(h,.351,.09)
        ankle=bell(h,.175,.107)
        width=(.785,.934,.996,.947)[k]
        width+=.068*quad+.012*calf-.069*knee-.065*ankle
        # Preserve the baggier break of the two denim cuffs.
        if k in (1,2):width+=.052*ankle
        if k==0:
            # Unify the knee profile and taper the two heads of the calf.
            # Preserve the trouser braid as the outer seam slopes to the hip.
            width-=.084*calf+.119*quad+.032*bell(h,.622,.069)
            width-=.086*bell(h,.821,.087)*ease(-.015,.099,s*x)
            y+=.011*calf
            y*=1.-.082*calf-.128*quad
        x=x*width-.014*s*bell(h,.577,.139)
        y=y*(width+.014)+.009*quad-.005*calf
        if thigh:
            if k!=0:
                x-=.011*s*ease(.61,.81,h)
                # A seat continues into the crotch without a triangular gap.
                x-=.018*s*ease(.676,.863,h)*ease(.012,.094,-s*x)
            else:
                x-=.004*s*bell(h,.765,.049)*ease(.022,.116,-s*x)
            y-=.015*ease(.78,.93,h)
    elif name.startswith("Foot"):
        x*=.857
        y*=.873
        z-=.011*ease(-.082,.021,z)
    return (x,y,z)

def set_pivots(k,parts):
    for i,side in enumerate("LR"):
        arm=parts["Arm"+side]
        arm.location.x=SHOULDER[k]*(2*i-1)
        arm.location.z-=DROP[k]
        parts["Fore"+side].location.z=-.3315

def dye(k,part,color,tag,h):
    """Retain the baked shading and original high-contrast outfit accents."""
    r,g,b=color
    if part in ('Head','Mic','Laptop','Flies') or tag>=.875:return color
    if k==0:
        # Charcoal track shorts with oxblood piping. Keep the three white
        # diagonal bars, contrast soles and original wrist-wrap graphic.
        if part.startswith("Thigh") or (part=="Torso" and h<.976):
            if r>g*2.3 and r>b*2.8:
                if tag==.32:return (.15*r,.029*r,.036*r)
                return (.052*r,.057*r,.074*r)
        if part=='Torso' and r>g*2.0 and r>b*2.4:
            return (.086*r,.021*r,.031*r)
        if part=="ForeL" and h<.95 and max(r,g,b)<.078:
            return (.221+.35*r,.012+.55*g,.025+.57*b)
        if part=='Torso' and b>r and h>.935:
            return (.64*r,.72*g,.62*b)
    if k==1:
        # Dusty cornflower canvas over ice-wash denim, retaining a red
        # rubber heel and a narrow red line at the foxing.
        if part.startswith(("Thigh","Shin")) or (part=='Torso' and h<.97):
            if b>r*1.42 and b>g*1.28:
                return (r*1.7+b*.205,1.51*g+b*.20,1.18*b)
        if part.startswith(("Torso","Fore","Arm")) and b>g*1.48 and b>r*1.8:
            return (r*.72+.205*b,g*.74+.23*b,b*.651)
        if part.startswith("Foot") and r>g*2.8 and r>b*2.2 and h>.054:
            return (.94*r,.795*r,.62*r)
    if k==2 and part.startswith(("Thigh","Shin")) and b>r*1.47:
        return (r*1.28,g*1.25,b*1.15)
    if k==3 and part.startswith("Foot") and h<.049 and b>.23:
        return (r*.97,g*.675,b*.38)
    return color


def joint_surface(k,leg,side,u,v,h):
    """Cross section around a knee or elbow, in its own pivot coordinates.
    h is signed height, positive above the joint. u and v sweep the ring.
    Both meshes evaluate the very same perimeter at zero.
    """
    lateral=u*side
    if leg:
        if k==0:
            # Quadriceps tendon, medial teardrop above the knee, flattened
            # patellar face, and the tibial tuberosity below it.
            w=.058+.004*bell(h,.007,.036)+.024*ease(.005,.161,h)+.007*ease(-.029,-.120,h)
            d=.060+.004*bell(h,.008,.044)+.029*ease(.009,.165,h)+.007*ease(-.026,-.131,h)
            medial=bell(lateral,-.73,.35)*bell(h,.056,.034)
            cap=bell(u,0.,.50)*max(0.,v)
            front=(.008*bell(h,.006,.032)+.004*bell(h,-.042,.018))*cap
            groove=bell(h,-.025,.012)*cap
            back=bell(v,-1.,.38)*bell(h,.014,.035)
            x=u*(w+.006*medial)-side*(.005+.005*ease(0.,.11,h))
            y=v*d+front+.004*back-.002*groove+.004*medial-.017*ease(-.018,-.137,h)
            tone=1.+.078*cap-.142*groove-.09*back+.057*medial
        else:
            # A broad flat front on the jeans, with room for the kneecap.
            # Only the fabric behind the leg gathers on a straight knee.
            w=(0.,.079,.092,.074)[k]
            d=(0.,.083,.094,.082)[k]
            rear=max(-v,0.)
            bias=h+.027*lateral*side+.008*v
            crease=bell(bias,-.048,.016)-.53*bell(bias,-.025,.011)
            sweep=.085*ease(.0,.11,h)+.051*ease(-.025,-.11,h)
            volume=1.+sweep+.046*crease*(.37+rear)+.014*bell(h,.01,.037)
            x=u*w*volume-.007*side
            y=v*d*volume-.006+.007*bell(h,.005,.041)*max(v,0.)**3
            y-=.012*ease(-.026,-.104,h)
            tone=1.+.09*crease-.04*rear
    else:
        bare=k in (0,2)
        if bare:
            # The outside elbow has a firm bony point. The inside dips
            # into the flexion crease, between the biceps and radius.
            w=(.048 if k==0 else .043)+.0033*bell(h,0.,.022)
            d=(.050 if k==0 else .045)+.003*bell(h,-.016,.028)
            top=ease(.009,.132,h)
            bottom=ease(.002,-.078,h)
            point=bell(h,.004,.018)*bell(v,-1.,.29)
            fold=bell(h,.003,.012)*max(v,0.)**3
            ridge=bell(h,-.042,.047)*bell(lateral,.82,.32)
            x=u*(w+.012*top+.007*bottom+.0035*ridge)+side*(.003*bottom-.006*top)
            y=v*(d+.014*top+.008*bottom)-.0073*point-.0025*fold+.010*top+.009*bottom+.010*ease(-.06,-.14,h)
            tone=.993+.068*point-.22*fold-.061*bell(h,.001,.021)*max(v,0.)+.046*ridge
        else:
            w=.066 if k==1 else .064
            bias=h-.019*lateral+.008*v
            seam=bell(bias,.037,.015)-.64*bell(bias,.055,.012)
            volume=1.+.081*ease(.005,.092,h)+.091*ease(-.012,-.092,h)+.036*seam
            x=u*w*volume
            y=v*(w+.003)*volume+.009*ease(0.,.095,h)+.014*ease(0.,-.094,h)
            tone=1.+.10*seam
    return x,y,tone
