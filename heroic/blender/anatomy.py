"""Surface sculpt for the four leads. Distances here are metres in joint space."""
from math import sin, cos, pi, exp, sqrt

def fall(x,center,width):
    return exp(-((x-center)/width)**2)

def ramp(start,end,x):
    t=max(0.,min(1.,(x-start)/(end-start)))
    return t*t*(3.-2.*t)

def limb(slot,kind,side,vertices,colors,rings,count):
    """Sculpt along the original radial samples. Fade before meeting the next
    mesh so the two rings at an elbow or knee keep their shared tangent."""
    arm=kind in ('Arm','Fore')
    upper=kind in ('Arm','Thigh')
    offset=(.3315 if arm else .44) if upper else 0.
    for base in rings:
        for j in range(count):
            i=base+j
            x,y,z=vertices[i]
            h=abs(z+offset)
            if h<.024:continue
            if slot==0 and kind=='Thigh' and h>.154:
                # The hidden end of the thigh must fit inside the short
                # even when the leg lifts and the hem lags behind it.
                fit=1.-.245*ramp(.205,.272,h)
                x*=fit
                y*=.24+.76*fit
            a=2*pi*j/count
            u,v=cos(a)*side,sin(a)
            front,back=max(0.,v),max(0.,-v)
            outside,inside=max(0.,u),max(0.,-u)
            f=fall
            if kind=='Arm':
                # The two heads join at the radial tendon below the belly.
                # A separate brachialis emerges laterally below the deltoid.
                t=h+.019*u
                biceps=f(t,.16,.089)*front**1.85
                brachialis=f(h,.101,.062)*outside**2*f(v,.10,.46)
                insertion=f(h,.066-.023*u,.029)*front**2
                groove=f(v,.48-.88*(h-.14),.154)*outside*f(h,.156,.073)
                inner=f(v,.27,.17)*inside*f(h,.136,.086)
                triceps=f(h,.162-.038*u,.088)*back**1.35
                split=back*f(u,.28+1.34*(h-.13),.19)*f(h,.137,.064)
                # The deltoid wraps around the upper arm and comes to a V
                # on the humerus, above the outer head of the triceps.
                line=.215+.086*abs(v)**1.42+.012*v
                cap=f(h,.303-.012*v,.088)*ramp(line-.018,line+.064,h)
                cap*=outside**.68+.6*abs(v)**2
                border=f(h,line,.026)*(.42+.58*outside)
                furrow=f(v,.62-.75*(h-.29),.18)*outside*f(h,.305,.056)
                tendon=f(h,.068,.047)*back*f(u,-.09,.37)
                # The long and short heads travel on a diagonal and
                # meet at a small tendon where the lower arm begins.
                cleft=f(u,.18+1.68*(h-.16),.182)*front*f(h,.152,.069)
                brachial_line=f(v,.12+1.51*(h-.15),.19)*inside*f(h,.154,.094)
                d=.0091*biceps+.0042*brachialis-.0025*groove-.0031*inner
                d+=.007*triceps-.004*split+.009*cap-.0036*border-.0022*furrow
                d+=.0029*tendon-.0023*insertion
                d-=.00142*cleft+.0025*brachial_line+.00195*border
                tone=1.+.087*biceps+.06*triceps+.13*cap-.114*border-.11*groove
                tone-=.119*inner+.148*split+.155*insertion+.11*furrow
                tone-=.068*cleft+.08*brachial_line+.089*border
                weight=ramp(.027,.062,h)*ramp(.416,.355,h)*(1. if slot==0 else .55)
            elif kind=='Fore':
                # Pronator teres crosses under the long radial flexor. The
                # ulna shows just below the skin along the back of the arm.
                axis=.52-2.91*(h-.046)
                radial=f(v,axis,.39)*outside*f(h,.081,.087)
                crease=f(v,axis-.47,.145)*outside*f(h,.115,.072)
                flexors=f(h,.088+.024*u,.067)*front**2
                ulna=f(u,-.25+1.2*h,.21)*back*f(h,.13,.103)
                hollow=f(u,.13+.95*h,.18)*back*f(h,.14,.098)
                sinew=f(u,.39-1.7*h,.20)*front*f(h,.198,.06)
                d=.0041*radial-.00141*crease+.0034*flexors+.0024*ulna-.0018*hollow+.0019*sinew
                tone=1.+.087*radial-.106*crease+.067*flexors+.08*ulna-.092*hollow+.093*sinew
                weight=ramp(.024,.048,h)*ramp(.239,.167,h)
            elif kind=='Thigh':
                # The inner teardrop ends below the long lateral head.
                teardrop=f(u,-.66,.30)*front*f(h,.078,.061)
                outside_quad=f(v,.23,.59)*outside*f(h,.147,.075)
                rectus=f(u,.065,.43)*front*f(h,.165,.102)
                channels=f(abs(u-.038),.48,.147)*front*f(h,.115,.073)
                hollow=f(v,-.39,.24)*outside*f(h,.13,.10)
                d=.009*teardrop+.0057*outside_quad+.007*rectus-.004*channels-.0036*hollow
                tone=1.+.12*teardrop+.07*outside_quad+.06*rectus-.137*channels-.15*hollow
                weight=ramp(.024,.051,h)*ramp(.243,.172,h)
            else:
                calf=f(h,.137+.024*u,.079)*back*(1.-.63*f(u,.01,.19))
                line=f(v,.45-.97*h,.18)*outside*f(h,.154,.081)
                tibia=f(u,.03-.28*h,.23)*front*f(h,.14,.113)
                tendon=f(h,.256,.057)*back*f(u,0.,.36)
                d=.0058*calf-.0035*line+.003*tibia+.003*tendon
                tone=1.+.069*calf-.145*line+.088*tibia+.09*tendon
                weight=ramp(.024,.056,h)*ramp(.304,.235,h)
            weight*=.26
            vertices[i]=(x+side*u*d*weight,y+v*d*weight,z)
            for channel in range(3):
                colors[4*i+channel]*=1.+(tone-1.)*weight

def torso(slot,p):
    """Carry the base layer, trim, stitching and prints together. The fabric
    bridges concavities more on a jacket than on a close-fit tank top."""
    x,y,z=p
    h=z+.956
    if h<.997 or h>1.618:return p,1.
    a=abs(x)
    front=ramp(.016,.104,y)
    rear=ramp(.021,.119,-y)
    f=fall
    side=1. if x>=0. else -1.
    if slot:
        drape=(0.,.63,.44,.78)[slot]
        tension=f(h,1.237+.57*a,.033)*ramp(.018,.15,a)
        fold=f(h,1.18+.58*a,.018)*ramp(.051,.145,a)
        breast=f(h,1.334,.107)*f(a,.101,.096)
        y+=front*drape*(.012*breast+.008*tension-.004*fold)
        y-=rear*.008*f(h,1.37,.11)*f(a,.112,.081)
        x+=side*(.008*f(h,1.344,.122)-.007*f(h,1.109,.093))*ramp(.08,.18,a)
        return (x,y,z),1.+front*drape*(.052*breast+.106*tension-.10*fold)
    # The ridge of the clavicle runs from a low sternal notch out toward
    # the acromion. A narrow hollow above it separates it from the traps.
    collar=1.423+.34*a+.009*f(a,.077,.049)
    length=ramp(.004,.031,a)*ramp(.193,.14,a)
    clavicle=length*f(h,collar,.012)
    hollow=length*f(h,collar+.021,.018)
    throat=f(h,1.474,.034)*f(a,.002,.018)
    cord=f(a,.028+.36*(h-1.483),.012)*f(h,1.523,.062)
    notch=f(a,0.,.020)*f(h,1.437,.018)
    # Pec major turns up at the armhole. The top follows the clavicle,
    # the lower border curves around the ribs under the shirt.
    line=1.284+.036*f(a,.172,.049)+.018*f(a,0.,.044)
    breast=f(h,line+.071,.072)*f(a,.088,.076)
    under=f(h,line-.002,.021)*f(a,.093,.079)
    sternum=f(a,0.,.019)*f(h,1.369,.108)
    fold=f(a,.147+.46*(h-1.352),.021)*f(h,1.386,.064)
    upper=clavicle*.008-hollow*.005-throat*.0037+cord*.0055-notch*.0048
    upper+=.011*breast-.005*under-.004*sternum-.005*fold
    tone=1.+front*(.13*clavicle-.14*hollow-.16*notch+.073*cord-.10*throat)
    tone+=front*(.112*breast-.18*under-.102*sternum-.125*fold)
    # The oblique line terminates in the flank, away from the centre.
    flank=f(a,.128+.245*(h-1.156),.027)*f(h,1.169,.106)
    mid=f(h,1.183,.109)*f(a,.059,.055)
    rib=f(a,.141,.05)*f(h,1.216+.27*a,.053)
    serratus=rib*sin(138.*h-51.*a+.15*side)
    upper+=.006*mid-.004*flank+.003*serratus
    blade=f(a,.090+.43*(h-1.39),.055)*f(h,1.395,.070)
    lat=f(a,.17,.047)*f(h,1.304,.092)
    channel=f(a,.13+.70*(h-1.37),.023)*f(h,1.364,.079)
    y+=front*upper-rear*(.009*blade+.009*lat-.005*channel)
    # Hollow at the axilla. Pull a high outer lat into the ribs,
    # leaving the lower border of the armhole flush with the chest.
    tuck=f(h,1.312,.088)*ramp(.148,.219,a)
    x-=side*(.029*tuck+.017*f(h,1.39,.060)*ramp(.162,.245,a))
    y*=1.-.09*tuck
    tone-=.24*tuck
    tone+=front*(.06*mid-.14*flank+.078*serratus)+rear*(.11*blade+.07*lat-.128*channel)
    return (x,y,z),tone
