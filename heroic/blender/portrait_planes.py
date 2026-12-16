"""Per-person proportions and plane changes in the original neutral head space.
Apply the same continuous mapping to skin, eyes, facial hair and expression endpoints.
"""
import math
from math import exp, sin, cos, pi


def contour(k,hero,x,h,d):
    a=abs(x)
    def g(c,r,y=0.):return exp(-((c-y)/r)**2)
    def across(c,r):return g(a-c,r)
    def level(c,r):return g(h-c,r)
    def fade(t):
        t=max(0.,min(1.,t))
        return t*t*(3-2*t)
    # Turn of the mandible under the ear and break where the cheek meets the
    # side plane. Keep the change out of the neck and lower ear cartilage.
    sign=math.tanh(25*x)
    face=fade((d-.75)/.53)
    side=fade((d-.37)/.69)
    jaw=level(6.49,.236)*fade((a-.15)/.27)
    pad=level(6.277,.16)
    cheek=level(7.04,.225)*across(.477,.219)
    temple=level(7.41,.191)*across(.604,.211)
    orbit=level(7.287,.139)*across(.311,.189)
    arch=level(7.427+.036*sin(a*5),.097)*across(.306,.251)
    hollow=across(.489,.14)*level(6.749+.34*(a-.49),.178)
    lip=level(6.61,.172)*across(0,.36)
    nose=level(6.926,.115)*across(0,.162)
    wing=across(.121,.063)*level(6.88,.073)
    bridge=across(0,.087)*level(7.138,.214)
    chin=across(0,.208)*level(6.32,.12)
    inner=across(.141,.055)*level(7.082,.14)
    corner=level(6.636,.104)*across(.253,.097)
    # The offsets here are in the source's decimetres, before head scaling.
    if k==0:
        # Straight cheeks, low lateral jaw, pronounced bridge, narrow alae.
        dx=x*(-.014*jaw-.014*pad-.011*cheek-.022*temple)
        relief=.026*arch-.023*orbit+.028*bridge+.035*nose-.012*wing+.039*chin-.024*hollow+.019*cheek
        dz=-.018*nose+.003*pad+.003*corner+.009*sign*corner
        tilt=-.054
    elif k==1:
        # Long oblique cheek and wide laugh lines, slightly offset chin.
        dx=x*(-.044*jaw-.061*pad+.031*cheek-.012*temple)-.012*pad
        relief=.024*arch-.018*orbit+.022*bridge+.037*nose+.018*wing+.026*chin-.034*hollow+.035*cheek
        dz=-.024*nose-.013*pad+.007*corner-.007*sign*corner+.006*cheek
        tilt=-.036
    elif k==2:
        # Broad high cheek pads and lower, more hooded eyes. Fuller lower lip.
        dx=x*(.051*jaw+.027*pad+.012*cheek+.003*hollow)
        relief=.032*arch-.022*orbit-.016*bridge+.019*nose+.027*wing+.026*chin+.013*hollow+.037*cheek
        dz=.018*nose+.022*pad+.016*corner-.008*sign*corner+.011*cheek
        tilt=-.045
    else:
        # Long chin and narrow diagonal planes from each temple, straight nose.
        dx=x*(-.067*jaw-.064*pad-.021*cheek-.022*temple)+.009*nose
        relief=.042*arch-.031*orbit+.031*bridge+.024*nose+.017*wing+.044*chin-.032*hollow+.011*cheek
        dz=-.03*nose-.027*pad-.008*lip+.024*corner+.017*sign*corner
        tilt=-.044
    # Strengthen the outside edge of the orbit and bridge, roll the top lip
    # in slightly, shape the philtrum and separate the chin from the mouth.
    relief+=.012*across(.54,.134)*level(7.19,.12)-.016*inner
    relief-=.013*across(0,.113)*level(6.436,.043)
    relief+=.01*(across(.042,.019)-across(0,.025))*level(6.763,.048)
    relief-=.013*corner+.009*lip
    dz+=orbit*((a-.307)*tilt+.005*sign)
    if hero:
        # Planar variant. Widen the jaw behind the front chin plane. A narrow
        # descending malar edge turns into the hollow above the masseter.
        dx+=x*((.031,.014,.017,.013)[k]*jaw+.019*cheek-.028*temple+.046*pad)
        relief*=1.18
        relief+=.011*across(.449,.181)*level(7.039+.39*(a-.435),.092)
        relief-=.013*across(.425,.117)*level(6.866+.52*(a-.435),.094)
        relief+=.019*arch-.015*inner+.013*chin
        dz+=.009*arch*sign+.004*corner*sign
    # Correct the high angular upper outer corner of the source eye.
    dz+=orbit*((h-7.284)*.21+.004*sign*(k==2))+.015*arch
    relief-=cheek*(.012,.016,.021,.003)[k]
    # Nose tip and upper lip in profile. Broaden the base of Braeden's
    # nose, retain the bridge on J and lengthen Iggy's upper lip.
    dx+=x*face*((-.053,.028,.065,-.036)[k]*nose+(.055,.037,-.005,.018)[k]*lip)
    dz+=(-.005,.011,.002,-.012)[k]*nose+(.001,-.013,.004,.0)[k]*lip
    relief-=(.018,.029,.046,.042)[k]*nose
    relief-=chin*(.024,.021,.013,.036)[k]
    relief+=lip*(.018,.024,.026,.034)[k]
    # Ease the lower cheek into the jaw and soften the long face at rest.
    dx+=x*(hollow*(.022,.016,.012,.018)[k]+.012*level(6.522,.24))
    dz+=pad*(.018,.033,.006,.031)[k]-.006*level(6.444,.149)
    relief+=hollow*.018
    dz+=orbit*((.014,-.013,-.018,-.029)[k]*(a-.315)*2.0-.004)
    if k==2:
        dz-=orbit*(h-7.284)*.055
        dz+=orbit*(.006*sign-.003)
    if k<2:
        # Slightly softer arc to the lower lid, with the same lead side
        # as the mouth. Keep the iris and edge of the socket registered.
        lead=sign if k==0 else -sign
        dz+=orbit*(.004*lead-.035*(h-7.284)*lead)
        dz+=arch*(.007*lead)
    return dx*side,relief*face,dz*face
