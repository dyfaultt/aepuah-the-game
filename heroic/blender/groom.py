"""Surface sweeps for the portrait study. The fronts are combed in each
person's local guide coordinates, then the entire coiffure is fit to head size.
The crown is opaque. Smaller blades split from its larger, asymmetrical planes.
"""
from math import sin,cos,pi,atan2
from mathutils import Vector

def install(a):
    hero=a.DIRECTION=='C'
    k=a.k
    blade_id=0

    def lock(path,radius,pigment,seed,normal,depth=.56,steps=2,flutes=3):
        nonlocal blade_id
        blade_id+=1
        span=max(radius)
        salt=seed*1.39+blade_id*.847
        front=max(p[1] for p in path)>.093
        fine=span<.009
        steps=1 if fine and not front else 3 if front or k<2 else 2
        p=a.spline_samples([Vector(v) for v in path],steps)
        sizes=a.spline_samples(radius,steps)
        # A broken bevel at the far edge and a broad raked plane on the
        # visible side. Avoid circular cross-sections even on the small tips.
        if fine:
            section=[(1,0,.81),(.11,1,1.18),(-1,0,.93),(.12,-.65,.68)]
        elif hero:
            section=[(1,0,.71),(.89,.45,.91),(.18,1.04,1.37),(-.56,.86,1.01),
                     (-.74,.59,.74),(-.83,.63,1.02),(-1,.07,.73),(-.35,-.69,.67),(.61,-.52,.74)]
        else:
            section=[(1,0,.83),(.88,.46,1.),(.57,.72,1.31),(.34,.69,.85),(.21,.84,1.08),
                     (-.21,1,1.27),(-.51,.83,1.),(-.92,.36,.89),(-1,.04,.77),
                     (-.4,-.72,.69),(.57,-.66,.71)]
        # Orthogonalize the frame to the curve at every station. The outward
        # vector may become parallel to a curl near its tip. Transport the old
        # frame through that pole rather than letting the bevel flip.
        rings=[]
        split=[]
        u=None
        d=Vector((0,0,1))
        width=(.98 if hero else .84) if k<2 else (.82 if hero else .92)
        depth*=.65 if hero else .72
        for i,q in enumerate(p):
            t=i/(len(p)-1)
            tangent=p[min(i+1,len(p)-1)]-p[max(0,i-1)]
            if tangent.length>.00001:d=tangent.normalized()
            n=Vector(normal) if i==0 else (q-Vector((0,-.016,1.764))).normalized()
            aim=n.cross(d)
            if u is None:
                u=aim.normalized() if aim.length>.06 else d.orthogonal().normalized()
            else:
                if abs(d.dot(u))>.975:u=d.orthogonal().normalized() if aim.length<.01 else aim.normalized()
                if aim.dot(u)>.09:u=u.lerp(aim.normalized(),.32)
            v=d.cross(u).normalized()
            u=v.cross(d).normalized()
            twist=.24*sin(t*4+salt)+.18*sin(t*8+seed)
            w=u*cos(twist)+v*sin(twist)
            b=v*cos(twist)-u*sin(twist)
            taper=1.-.21*max(0.,(t-.61)/.39)
            size=max(.00011,sizes[i]*width*taper*(1+.069*sin(t*6+salt)))
            if not fine:
                # Small change in direction as the outside edge breaks loose.
                q=q+w*(.0019*sin(t*6+salt)+.0021*sin(t*8.1+seed))*sin(pi*t)
            az=.5+.4*atan2(d.y,d.x)/pi
            sheen=.93+.14*cos(3.9*t+salt*.1)+.21*sin(pi*t)**2
            sheen*=.65+.35*min(1.,t*5.2)
            ring=[]
            for x,y,luma in section:
                # Move the highlights with the local pinch and flare of this fan.
                cross=x+.113*(1-x*x)*sin(4.65*t+salt)
                groove=(1.+cross)*max(1,flutes)*1.85+.12*sin(t*4.9+salt)
                r=q+size*(cross*w+depth*y*b)
                ring.append(a.V(r,a.tint(pigment,luma*sheen),.75+.10*d.z,(groove,az)))
            rings.append(ring)
            split.append((q,w,b,size,az,d.z))
        a.stitch(rings)

        # One secondary blade may separate at a different point along the
        # arc. A second, finer one lays against a primary face near the root.
        if fine or span<.015 or (not front and blade_id%3):return
        count=1 if hero or not front or blade_id%2 else 2
        for branch in range(count):
            sign=1 if (blade_id+branch)%2 else -1
            bands=[]
            begin=int((.12+.11*sin(salt))*len(split))
            end=len(split)-(1+int((1.+sin(seed))*.07*len(split)))
            for i in range(begin,end):
                q,w,b,size,az,dz=split[i]
                t=(i-begin)/(end-begin-1)
                arc=sin(t*pi)
                out=.52+.35*arc+.19*sin(t*4+salt+branch)
                gap=(.005+.002*cos(seed))*t**2
                p0=q+sign*w*(size*out+gap)+b*(size*depth*(.24+.62*arc)+.0011*arc)
                reach=.00012+(.24 if branch==0 else .12)*size*arc
                bands.append([a.V(p0+reach*(w*x+b*y),a.tint(pigment,val),.75+.10*dz,(3.25+x,az))
                              for x,y,val in [(1,0,.85),(.21,.37,1.53),(-1,0,1.04),(.13,-.47,.88)]])
            a.stitch(bands)
    a.design.lock=lock
