"""Fitted, continuous hm08 head. Measurements in the head source's 10 cm units.
The original X axis points to viewer right. Y is vertical. Z is towards the lens.
"""
from pathlib import Path
from types import SimpleNamespace
import json, math, importlib.util
from math import exp, sin, cos, pi, sqrt
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
ROOT=Path(__file__).resolve().parent

def module(name):
    spec=importlib.util.spec_from_file_location(name,ROOT/(name+'.py'))
    mod=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod

def smooth(a,b,x):
    t=min(1.,max(0.,(x-a)/(b-a)))
    return t*t*(3.-2.*t)

def bell(x,c,r):
    return exp(-((x-c)/r)**2)

def subdivide(data,faces):
    """One Catmull-Clark pass with identical weights for colour and poses."""
    count=len(data)
    nf=len(faces)
    centers=data[faces].mean(axis=1)
    edges=np.stack((faces,np.roll(faces,-1,axis=1)),axis=-1).reshape(-1,2)
    pair,ids=np.unique(np.sort(edges,axis=1),axis=0,return_inverse=True)
    ids=ids.ravel()
    mid=data[pair].mean(axis=1)
    e_sum=np.zeros_like(mid)
    np.add.at(e_sum,ids,centers.repeat(4,axis=0))
    w=np.bincount(ids)
    edge=np.where((w==2)[:,None],.5*mid+.25*e_sum,mid)
    f_sum=np.zeros_like(data)
    r_sum=np.zeros_like(data)
    np.add.at(f_sum,faces.ravel(),centers.repeat(4,axis=0))
    np.add.at(r_sum,faces.ravel(),mid[ids])
    n=np.maximum(1,np.bincount(faces.ravel(),minlength=count))[:,None]
    result=(f_sum+2.*r_sum)/n**2+(1.-3./n)*data
    result[n[:,0]<3]=data[n[:,0]<3]
    rings=ids.reshape(-1,4)+count+nf
    cell=np.stack((faces,rings,(count+np.arange(nf))[:,None].repeat(4,axis=1),np.roll(rings,1,axis=1)),axis=-1)
    return np.concatenate((result,centers,edge)),cell.reshape(-1,4)

def build(a):
    k=a.k
    r=a.route
    contour=module("portrait_planes").contour
    heroic=r==2
    tone=a.lin(a.skin)
    shade=a.tint
    V=a.V
    faces=a.faces
    coords=a.flow_coords
    origin=a.origin3
    raw=np.load(ROOT/'neutral'/'face.npz')
    idlist=raw['ids']
    q=raw['quads']
    mirror=dict(zip(idlist,raw['mirror']))
    lookup=np.zeros(max(idlist)+1,dtype=np.int32)
    lookup[idlist]=np.arange(len(idlist))
    loops=json.loads((ROOT/'neutral'/'loops.json').read_text())
    neutral=np.zeros((len(lookup),3))
    neutral[idlist]=raw['points']
    v=neutral.copy()
    teeth=[]
    if k in (0,1):
        v,teeth=module("human_smile").smile(v,q.tolist(),loops,k,heroic)
    else:
        # Move the outer commissure and the adjacent cheek as a single arc.
        x,y,z=neutral[idlist].T
        corner=np.exp(-((abs(x)-.245)/.169)**2-((y-6.615)/.157)**2)
        front=np.clip((z-1.14)/.24,0.,1.)
        lift=(.044,.0,.065,.051)[k]+(.005,-.004,.008)[r]
        v[idlist,1]+=front*corner*(lift+np.tanh(x/.123)*(.022,.0,.009,-.008)[k])
        v[idlist,0]+=front*corner*x*lift*1.61
        # The lip corners sit on the same contracting cheek pad as the
        # moustache. Lift this entire zone, then fit the beard in both poses.
        pad=np.exp(-((abs(x)-.31)/.156)**2-((y-6.81)/.181)**2)
        v[idlist,1]+=pad*front*(.034 if k==2 else .027)
        middle=np.exp(-(x/.165)**2-((y-6.619)/.086)**2)
        v[idlist,1]+=middle*front*(.012 if k==2 else .015)
        v[idlist,2]+=front*(.021*pad-.023*corner)
        # Keep a small asymmetric resting expression during idle.
        neutral[idlist,1]+=front*corner*((.018,0.,.014,.007)[k]+.007*np.tanh(x/.11))
    # Seat the two lip rims along a shared line. Keep the middle soft
    # and nearly level. The lift starts at the lateral thirds of the mouth.
    for points in ([neutral] if k in (0,1) else [v,neutral]):
        for key,amount in [('509',.12),('468',.41),('474',.87),('520',.45)]:
            ids=np.array(loops[key])
            p=points[ids].copy()
            ax=np.abs(p[:,0])
            u=np.minimum(1.,ax/.246)
            lift=(.013 if points is neutral else (.021,.0,.038,.023)[k])
            tilt=(.011,.0,.006,-.008)[k]
            mid=6.613+lift*u**2+tilt*p[:,0]/.25+.004*np.cos(9.*ax)
            if points is v and k>=2:mid+=.012*(1.-u*u)
            # Preserve asymmetry and lip thickness through the Cupid's bow.
            p[:,1]+=(mid-p[:,1])*amount*(1.-.79*u**7)
            points[ids]=p
    if k<2:
        # Let the closed expression settle into an easy half smile. Dylan J
        # leads on the viewer's right. Iggy has a softer arc on the left,
        # lifting the cheek with it. Keep the inner rims sealed together.
        a0,h0,z0=neutral[idlist].T
        front=np.clip((z0-1.15)/.23,0.,1.)
        outer=front*np.exp(-((abs(a0)-.269)/.139)**2-((h0-6.626)/.135)**2)
        center=front*np.exp(-(a0/.166)**2-((h0-6.611)/.121)**2)
        tilt=np.tanh(a0/.111)
        lead=(.027+.014*tilt if k==0 else .042-.019*tilt)
        if heroic:lead*=1.13
        neutral[idlist,1]+=outer*lead-center*(.007 if k==0 else .004)
        neutral[idlist,2]+=center*(.012 if k==0 else .003)-outer*(.017 if k==0 else .028)
        cheek=front*np.exp(-((abs(a0)-.399)/.161)**2-((h0-6.909)/.16)**2)
        neutral[idlist,1]+=cheek*lead*.46
        neutral[idlist,2]+=cheek*.01
    # The original inner mouth extends to the throat. It is occluded
    # except for a narrow seam when the lips part. Finish it in shadow
    # a few mm behind the last rings, and omit the redundant lining.
    inner=set(loops['537'])
    border=set(loops['520'])
    while True:
        new={int(t) for cell in q if any(i in inner for i in cell) for t in cell}-border-inner
        if not new:break
        inner.update(new)
    ring=loops['537']
    keep=set(ring)
    for step in range(2):
        keep.update({int(t) for cell in q if any(i in keep for i in cell) for t in cell if t in inner})
    interior=inner-keep
    assert len(interior)==304
    q=q[~np.isin(q,list(interior)).any(axis=1)]
    idlist=np.setdiff1d(idlist,list(interior))
    lookup[idlist]=np.arange(len(idlist))
    # Measurements from several views, normalized at 0.62 pupil spacing.
    # Use widths independent of smile height and head pitch.
    temple=(.724,.682,.743,.711)[k]
    chin=(1.129,1.184,1.101,1.213)[k]
    alar=(.158,.168,.186,.170)[k]
    lip_y=(.690,.652,.664,.689)[k]
    half_mouth=(.224,.299,.272,.259)[k]
    iris_scale=(1.137 if heroic else 1.076)
    scale=(.948,.932,.969)[r]
    sx=.177*(.97,.985,1.,.96)[k]
    sz=.145*(.99,1.,.994,1.)[k]
    sy=.151
    eyeline=1.719+(.003,.001,.0,.002)[k]
    def position(p):
        x,h,d=p
        ax=abs(x)
        front=smooth(.76,1.27,d)
        width=1.+(temple/.737-1.)*smooth(.32,.72,ax)*bell(h,7.24,.72)
        width+=(.021,.036,-.031,.057)[k]*bell(h,6.52,.29)
        width+=(.032,.043,-.019,.031)[k]*bell(h,6.32,.19)
        if heroic:width-=.018*bell(h,6.45,.34)
        # Rescale landmarks in a broad, smooth neighbourhood. The nose and
        # mouth keep their original quad loops and the eyelids share scale.
        nose=bell(h,6.91,.172)*bell(ax,0.,.225)*front
        lip=bell(h,6.59,.187)*bell(ax,0.,.432)*front
        eye=bell(h,7.29,.164)*bell(ax,.31,.275)*front*smooth(.018,.172,ax)
        xc=x*(width+nose*(alar/.174-1.)+lip*(half_mouth/.25-1.)*.79)
        xc+=math.copysign(1.,x)*(ax-.31)*(iris_scale-1.)*eye
        y=h-7.284
        y*=1.+(chin/1.127-1.)*smooth(-.22,-1.05,y)*.55
        y+=(.675-lip_y)*lip*.71+(h-7.284)*((iris_scale-1.)*1.47+(.051,.011,-.020,-.027)[k])*eye
        y-=(h-6.61)*(.089,.119,.093,.093)[k]*lip
        y+=eye*(h-7.284)*(-.041,.011,-.108,.023)[k]
        y+=(.007*x,.012,.025,.004)[k]*bell(h,6.956,.183)*bell(ax,.39,.22)*front
        y+=(.021,.001,-.022,-.017)[k]*bell(h,7.246,.218)*front
        y+=((.014,.021,.007,.015)[k])*(ax-.31)*eye*4.
        y+=(-.009,.002,-.013,-.022)[k]*nose
        d0=(d-.612)*sy
        d0+=(.0027,.001,.0004,.003)[k]*nose+.006*bell(h,6.32,.16)*front
        d0-=.010*bell(h,6.58,.241)*front
        d0+=(.001,.003,.005,.002)[k]*bell(h,7.04,.21)*bell(ax,.40,.26)*front
        d0+=(-.003,.005,.001,.003)[k]*bell(h,7.147,.204)*bell(ax,.0,.116)*front
        d0-=.003*bell(h,6.53,.16)*bell(ax,.42,.152)*front
        xc+=x*(.001,.013,.028,.007)[k]*bell(h,6.814,.24)*front
        xc+=x*(.003,.012,.031,.036)[k]*bell(h,6.32,.191)*front
        ear=smooth(.638,.768,ax)*(1.-smooth(.54,.78,d))*bell(h,7.12,.45)
        xc+=math.copysign(.054*ear,x)
        d0+=.018*ear
        # Taper only the small neck stump of the source surface inside the
        # existing neckline, retaining the lower jaw and cartilage.
        neck=smooth(6.91,6.14,h)*(1.-smooth(.70,1.16,d))
        d0+=neck*(-.011-d0)*.68
        back=smooth(.51,-.11,d)*smooth(6.99,6.39,h)
        d0+=back*(-.046-d0)*.84
        xc*=1.-.235*back
        xc*=1.-.394*neck
        dx,dy,dz=contour(k,heroic,x,h,d)
        xc+=dx
        d0+=dy*sy
        zz=eyeline+(y+dz)*sz
        return Vector((-xc*sx*.823*scale,(d0-.010)*.803*scale+.003,(zz-1.566)*.799*scale+.006))+origin
    def point(p,col,tag=None,flow=0.):
        return V(position(p),col,tag,flow)
    def tube(c,path,radius,n=7):
        path=[position(p) for p in path]
        rad=[s*.12 for s in radius] if isinstance(radius,(list,tuple)) else radius*.12
        a.tube(c,path,rad,n)
    def ball(c,p,size,n=10,m=6):
        a.ball(c,position(p),tuple(s*.122 for s in size),n=n,m=m)
    def guide(p,target,kind):
        delta=position(target)-position(p)
        if kind=='blink':return (min(-.001,64.*delta.z),-64.*delta.y)
        return (10.-64.*delta.y,64.*delta.z)
    lips={}
    for key,factor in [('455',.01),('466',.22),('467',.41),('509',.67),('468',.88),('474',1.27),('520',1.3),('537',1.45)]:
        for i in loops[key]:lips[i]=factor
    # A soft lid margin and the sclera intersect along the inner eye rim.
    lash={}
    for key,val in [('1',.19),('6756',.124),('1056',.09),('1082',.27)]:
        for j,i in enumerate(loops[key]):
            lash[i]=lash[mirror[i]]=val if j<8 or j>=22 else min(.84,val+.41)
    lining=keep-set(ring)
    pigment=np.empty((len(idlist),3))
    rest=np.zeros_like(pigment)
    shut=np.zeros_like(pigment)
    for t,i in enumerate(idlist):
        x,h,d=v[i]
        ax=abs(x)
        cheek=bell(ax,.401,.193)*bell(h,7.032,.151)
        warm=.109*cheek+.085*bell(h,6.92,.12)*bell(ax,0.,.15)
        socket=bell(ax,.307,.164)*bell(h,7.298,.103)
        beard=bell(h,6.49,.208)*(.041,.042,.091,.097)[k]
        front=smooth(.89,1.32,d)
        value=1.-.25*socket*front-.13*front*bell(h,6.19,.164)-beard*front
        rgb=np.asarray(tone[:3])*value*np.array((1.-.35*beard,1.-warm*front,1.-.6*warm*front))
        if i in lips:
            power=lips[i]
            if i in loops['474']:power=1.165
            lower=any(i in loops[key][13:26] for key in ['455','466','467','509','468'])
            target=a.lin('ce8575' if lower else 'b06b5c')
            rgb=rgb*(1.-min(1.,power))+np.array(target[:3])*min(1.,power)
            rgb*=max(.081,1.-max(0,power-1.)*3.66)
        if i in lash:rgb*=lash[i]
        if 6.78<h<6.93 and d>1.48:
            hole=bell(ax,.088,.047)*bell(h,6.849,.028)*bell(d,1.542,.049)
            rgb*=1.-.65*hole
        # Under-brow warmth and a graduated lower eyelid crease.
        rgb*=1.-front*bell(ax,.326,.171)*(.15*bell(h,7.36,.048)+.085*bell(h,7.194,.029))
        if i in lining:rgb=np.array((.0112,.0016,.0023))
        pigment[t]=rgb
        rest[t]=neutral[i]-v[i]
        if d>1.28 and .149<ax<.47 and 7.26<h<7.46:
            top=7.274+.058*max(0,1.-((ax-.315)/.132)**2)
            bottom=7.269-.031*max(0,1.-((ax-.309)/.123)**2)
            u=smooth(7.273,7.30,h)*smooth(7.452,7.339,h)*smooth(.135,.208,ax)*smooth(.467,.41,ax)
            shut[t]=(0.,-(top-bottom+.016)*u,.029*u)
    # Keep the eyes, nostrils, lips and ears continuous on the same surface.
    data,quads=subdivide(np.concatenate((v[idlist],pigment,rest,shut),axis=1),lookup[q])
    first=len(a.verts)
    for row in data:
        p=row[:3]
        flow=0.
        if row[10]<-.0001:flow=guide(p,p+row[9:12],'blink')
        elif abs(row[7])>.00035 and p[1]<7.185:flow=guide(p,p+row[6:9],'smile')
        pv=p+row[6:9]
        front=smooth(.61,1.03,pv[2])
        u=.5+pv[0]/1.84
        w=(8.025-pv[1])/2.04
        idx=point(p,tuple(row[3:6]*1.22)+(1.,),1.,flow)
        # Fade each temple toward its own neutral margin. Wrapping both
        # through the left edge dragged the mouth texture across one cheek.
        margin=.955 if pv[0]>=0. else .045
        a.face_uv[idx]=(margin+front*(u-margin),min(.981,max(.015,w)))
    faces.extend(map(tuple,(quads+first).tolist()))
    tree=BVHTree.FromPolygons(data[:,:3].tolist(),quads.tolist())
    def at(x,h,d=0.):
        hit=tree.ray_cast(Vector((x,h,2.5)),Vector((0,0,-1)),2.)[0]
        return (x,h,(hit.z if hit else 1.19)+d)
    def patch(rows,reverse=False):
        for top,bot in zip(rows,rows[1:]):
            for j in range(1,len(top)):
                face=(top[j-1],top[j],bot[j],bot[j-1])
                faces.append(face[::-1] if reverse else face)
    # A dark recessed wall closes the opening between the two rows.
    # The same landmarks animate the wall, incisor roots and lip edges.
    lip_rows=[]
    for step in (0.,1.):
        row=[]
        for u in np.linspace(-1.,1.,25):
            x=.283*u
            z=1.387-.151*u*u
            h=6.609+(.106 if step else -.143)+.046*u*u
            row.append(point((x,h,z),'2d1015',0.))
        lip_rows.append(row)
    patch(lip_rows)
    if teeth:
        crowns=[]
        for j,row in enumerate(teeth):
            line=[]
            for i,p in enumerate(row):
                x,h,d=p
                u=x/.248
                val=(.85-.41*u*u-(.086 if i%8==0 else .022 if i%8 in (1,7) else 0.))*(.74 if j==len(teeth)-1 else .92 if j==0 else 1.)
                line.append(point(p,shade('fff4e8',val),0.,guide(p,(x,6.605,1.38),'smile')))
            crowns.append(line)
        patch(crowns)
    for side in (-1,1):
        # A fitted corneal dome uses the real eye socket as its perimeter.
        ring=v[loops['1056']].copy()
        ring[:,0]=np.abs(ring[:,0])
        bottom=ring[7:23][::-1]
        top=np.vstack([ring[22:],ring[:8]])
        def bound(x,arc):
            return np.interp(x,arc[:,0],arc[:,1]),np.interp(x,arc[:,0],arc[:,2])
        def lens(x,h,offset=0.):
            u=(x-.315)/.123
            d=1.408-.059*u*u-.017*u-.021*((h-7.286)/.061)**2
            return (x*side,h,d+offset)
        rows=[]
        for j in range(25):
            x=.196+j/24*.248
            lo,_=bound(x,bottom)
            hi,_=bound(x,top)
            col=[]
            for g in range(10):
                u=g/9.
                h=lo-.007+u*(hi-lo+.014)
                val=(.66-.48*u**2.2-.18*(1-u)**3)*(1.-.43*((x-.317)/.129)**4)
                col.append(point(lens(x,h),shade('f5e7dc',val),.0625))
            rows.append(col)
        patch(rows,side==1)
        cx=(.313,.312,.314,.315)[k]
        cz=(7.284,7.285,7.282,7.286)[k]
        pal=('81674d','667573','696052','6d7466')[k]
        radius=(.065 if heroic else .062)
        for span,offset,c in [(radius,.004,'38262a'),(radius*.872,.0065,pal),(radius*.593,.008,'15131c')]:
            disk=[]
            for j in range(25):
                u=-cos(pi*(.006+.988*j/24))
                x=cx+u*span
                lo,_=bound(x,bottom)
                hi,_=bound(x,top)
                dy=span*sqrt(1.-u*u)
                lo=max(cz-dy,lo-.002)
                hi=min(cz+dy,hi+.003)
                col=[]
                for q0 in range(9):
                    h=lo+(hi-lo)*q0/8
                    amt=(.99-1.08*(h-cz)/span)*(1.+.132*sin(24*math.atan2(x-cx,h-cz)))
                    col.append(point(lens(x,h,offset),shade(c,amt),.0625,(3.,side*(.96*u+.13))))
                disk.append(col)
            patch(disk,side==1)
        for dx,dy,w in [(-.021*side,.014,.0124),(.021*side,-.016,.0049)]:
            start=len(a.verts)
            ball('ffffff',lens(cx+dx,cz+dy,.011),(w,w,w*.55),8,4)
            for i in range(start,len(a.verts)):
                a.families[i]=.0625
                coords[i]=(4.,0.)
        # Tapered brows conform to the smoothed supraorbital ridge.
        def ridge(u,t,side):
            x=(.126,.143,.132,.124)[k]+u*(.445,.395,.416,.426)[k]
            arch=(.038,.031,.034,.039)[k]*sin(u*pi*.78)
            base=(7.424,7.396,7.397,7.406)[k]+arch-(.062,.051,.062,.052)[k]*u**4
            base+=side*(.015,-.013,.009,.017)[k]*(.4+.6*u)
            base+=(-.009,.016,.002,-.002)[k]*cos(u*pi)
            width=(.037,.029,.036,.041)[k]*(1.12 if heroic else 1.)*(.14+.86*(1.-u**2.75))*smooth(-.074,.121,u)
            if heroic:
                base+=.022*(u-.45)+side*.017*u-.007
            return x*side,base+t*width
        def fibre(u,t,depth,col):
            x,y=ridge(u,t,side)
            p=at(x,y,depth)
            # glTF maps the face's positive depth axis to negative Z.
            # Follow the actual sculpt in that frame, including the brow
            # ridge and the local vertical stretch on the animated lids.
            lo=position(at(x,y-.014))
            hi=position(at(x,y+.014))
            slope=max(-1.3,min(1.3,(lo.y-hi.y)/max(.0001,hi.z-lo.z)))
            return point(p,col,.75,(2.,-3.+slope))
        brow=[]
        for j in range(35):
            u=j/34.
            col=[]
            for h,val in [(-1.,1.22),(-.25,.9),(.52,1.16),(1.,2.41)]:
                c=shade(a.hair,val*(1.56+.37*sin(8*j)))
                col.append(fibre(u,h,.013-.006*h*h,c))
            brow.append(col)
        patch(brow,side==1)
        for j in range(42):
            u=(j+.15)/44.
            y=.81+.36*sin(j*13.12)
            end=min(1.,u+.026+.09*u+.021*sin(j*.56))
            c=shade(a.hair,1.07+.86*sin(j*2.37)**2+.64*cos(j*.43))
            strip=[]
            for t,w in ((0.,.0004),(.46,.005),(1.,.00015)):
                a0=u+(end-u)*t
                h0=(-1.-.18*sin(j*2.8))*(1.-t)+y*t
                strip.append([fibre(a0+e*w,h0,.0148,c) for e in (-1,1)])
            patch(strip,side<0)
    if k>=2:
        def whisker(p,col,tag):
            # Sample the adjacent skin's expression vector for each root and
            # tip. A weighted average avoids abrupt jumps between vertices.
            _,_,idx,_=tree.find_nearest(Vector(p))
            cell=data[quads[idx]]
            w=1./(np.sum((cell[:,:3]-np.asarray(p))**2,axis=1)+.000021)
            rest=(cell[:,6:9]*w[:,None]).sum(axis=0)/w.sum()
            # Keep the tips above the commissures as the cheeks settle.
            # The shadow beneath the nose pins the inner roots.
            rest[1]*=.68 if k==2 else .71
            rest[2]+=.008*smooth(.10,.24,abs(p[0]))
            return point(p,col,tag,guide(p,np.asarray(p)+rest,'smile'))
        extras=SimpleNamespace(tube=tube,ball=ball,V=whisker,faces=faces,tint=shade,chrome=a.chrome,
                               DIRECTION=a.DIRECTION,hair=a.hair)
        module('beard_b' if k==2 else 'beard_m').draw(extras,at)
    a.design.verts,a.design.faces=a.verts,a.faces
    a.design.cols,a.design.families=a.cols,a.families
    start=len(a.verts)
    module("groom").install(a)
    a.design.haircut()
    for i in range(start,len(a.verts)):
        x,y,z=Vector(a.design.shape(*(Vector(a.verts[i])+origin)))-origin
        if k==0:
            z+=.007*bell(x,.0,.027)*smooth(.09,.135,y)*bell(z,.227,.045)
        a.verts[i]=(x*.823*scale,y*.803*scale+.003,z*.799*scale+.006)
