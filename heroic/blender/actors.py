"""Build the playable cast. Run with Blender 4.5 --background --factory-startup -P actors.py.
Blender X right, +Y forward, Z up. The vertices use metres. Each mesh origin is
a joint, so the procedural pose layer in Godot can blend with player input.
"""
import bpy, math, random, os, importlib.util
from pathlib import Path
from types import SimpleNamespace
from math import pi, sin, cos, sqrt
from mathutils import Vector, Euler

HERE = Path(__file__).resolve().parent
import sys
sys.path.insert(0,str(HERE))
import drape, athlete
DIRECTION=os.environ.get("CAST_DIRECTION","C")
assert DIRECTION in ("A","B","C")
route="ABC".index(DIRECTION)
OUT=HERE.parent/"variants"/DIRECTION
OUT.mkdir(exist_ok=True, parents=True)
if __name__=="__main__":
    spec=importlib.util.spec_from_file_location("proportions",HERE/"proportions.py")
    proportions=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(proportions)
    spec=importlib.util.spec_from_file_location("anatomy",HERE/"anatomy.py")
    anatomy=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(anatomy)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.engine = 'BLENDER_EEVEE_NEXT'
scene.render.resolution_x,scene.render.resolution_y=1440,820
scene.render.resolution_percentage=100
scene.view_settings.view_transform='Standard'
scene.world = bpy.data.worlds.new("Ambient")
scene.world.color=(.32,.34,.45)

def lin(c):
    if isinstance(c,str):
        vals=[int(c[i:i+2],16)/255 for i in (0,2,4)]
        return tuple(x/12.92 if x<.04045 else ((x+.055)/1.055)**2.4 for x in vals)+(1.,)
    return c
def tint(c,k):
    return tuple(min(v*k,1) for v in lin(c)[:3])+(1.,)
mat=bpy.data.materials.new("Palette")
mat.use_nodes=True
nodes=mat.node_tree.nodes
vcol=nodes.new("ShaderNodeVertexColor")
vcol.layer_name="Tint"
pbr=nodes.get("Principled BSDF")
pbr.inputs["Roughness"].default_value=.76
pbr.inputs["Specular IOR Level"].default_value=.25
mat.node_tree.links.new(vcol.outputs[0], pbr.inputs["Base Color"])

def wardrobe_material(slot,head=False):
    name=("face" if head else DIRECTION)+str(slot)
    image=bpy.data.images.load(str(HERE.parent/'runtime'/'fibres'/(name+'.png')))
    image.pack()
    material=mat.copy()
    material.name=('Complexion_' if head else 'Shirt_')+DIRECTION+str(slot)
    nodes=material.node_tree.nodes
    link=material.node_tree.links.new
    base=nodes.get('Principled BSDF')
    uv=nodes.new('ShaderNodeUVMap')
    uv.uv_map='Complexion' if head else 'Comb'
    uv.location=(-1050,275)
    tex=nodes.new('ShaderNodeTexImage')
    tex.image=image
    tex.location=(-800,300)
    link(uv.outputs['UV'],tex.inputs['Vector'])
    tex.extension='EXTEND'
    multiply=nodes.new('ShaderNodeMixRGB')
    multiply.blend_type='MULTIPLY'
    multiply.inputs[0].default_value=1.
    multiply.location=(-350,300)
    pigment=next(n for n in nodes if n.type=='VERTEX_COLOR')
    pigment.location=(-770,-25)
    link(tex.outputs['Color'],multiply.inputs[1])
    link(pigment.outputs[0],multiply.inputs[2])
    link(multiply.outputs[0],base.inputs['Base Color'])
    return material

def begin(name,origin=(0,0,0),parent=None):
    global origin3, part_name, parent_name, verts, faces, cols, families, flow_coords
    part_name=name
    parent_name=parent
    origin3=Vector(origin)
    verts=[]; faces=[]; cols=[]; families=[]; flow_coords=[]
# Curvature shadows baked per joint keep the faces, cable knits and locks
# readable, even with the mobile camera several metres from the player.
def bake_surface(mesh,matched):
    from mathutils.bvhtree import BVHTree
    tree=BVHTree.FromPolygons(verts,faces)
    samples=[]
    for i in range(32):
        z=1.-(i+.5)/16
        phi=i*2.39996323
        r=sqrt(1-z*z)
        samples.append(Vector((r*cos(phi),r*sin(phi),z)))
    shades=[]; channels=[]
    # Store the material family in UV.x so a single Godot surface handles
    # skin, cotton, denim, hair and the remaining highlights and accessories.
    def chroma(col):
        rgb=lin(col)[:3]
        return Vector(rgb).normalized()
    palette_tags=[(chroma(c),i) for c,i in [(skin,1.),(hair,.75),(pants,.5 if k in [1,2] else .25),(shirt,.25),(chrome,.125)]]
    for v in mesh.vertices:
        n=v.normal
        p=v.co+n*.0013
        occluded=0.
        radius=.046 if part_name=='Head' else .088
        for d in samples:
            facing=n.dot(d)
            if facing<.05:continue
            distance=tree.ray_cast(p,d,radius)[3]
            if distance is not None:occluded+=facing*(1.-distance/radius)**.7
        tag=families[v.index]
        if tag is None:
            col=Vector(cols[v.index*4:v.index*4+3]).normalized()
            tag=next((f for key,f in palette_tags if col.dot(key)>.99995),0.)
        if k<4 and __name__=="__main__":
            i=v.index*4
            cols[i:i+3]=proportions.dye(k,part_name,cols[i:i+3],tag,v.co.z+origin3.z)
            if hasattr(drape,"dye"):drape.dye(k,part_name,cols,i,tag,v.co.z+origin3.z)
        channels.append(tag)
        shades.append(1.-min(.54,occluded*.088)*(.23 if tag==.0625 else 1.))
    # Smooth the sampling over connected triangles only.
    adj=[[] for v in mesh.vertices]
    for edge in mesh.edges:
        a,b=edge.vertices
        adj[a].append(b);adj[b].append(a)
    for i in range(2):
        shades=[.48*shade+.52*sum(shades[j] for j in nb)/len(nb) if nb else shade for shade,nb in zip(shades,adj)]
    for i,shade in enumerate(shades):
        # The hidden skirt inside a joint must not darken its visible rim.
        if i in matched:shade+=(1.-shade)*matched[i][1]
        for j,power in enumerate((1.,1.13,.85)):cols[4*i+j]*=shade**power
    uv=mesh.uv_layers.new(name="Weave")
    # UV.y is the joint space of this section. The renderer uses this label
    # to share the hinge rotation across overlapping cloth and skin panels.
    section={"ArmL":1.,"ArmR":2.,"ThighL":3.,"ThighR":3.,"ForeL":4.,
             "ForeR":4.,"ShinL":5.,"ShinR":5.,"Torso":6.}.get(part_name,0.)
    # glTF flips V on export. Pre-flip these numeric tags so the garment
    # shader receives the authored joint IDs, including zero on the head.
    for loop in mesh.loops:uv.data[loop.index].uv=(channels[loop.vertex_index],1.-section)
    if any(flow_coords):
        # Each cloth panel has its own art in UV2. Split the left and
        # right boundaries by loop so the back never bleeds into the front.
        flow=mesh.uv_layers.new(name="Comb")
        for loop in mesh.loops:
            strand,azimuth=flow_coords[loop.vertex_index] or (0.,0.)
            flow.data[loop.index].uv=(strand,1.-azimuth)
        if part_name=='Torso':
            for face in mesh.polygons:
                if channels[face.vertices[0]]!=.28:continue
                if face.center.y<0.:
                    for idx in face.loop_indices:
                        flow.data[idx].uv.x+=.5
        if part_name=='Head':
            # The shader reads the third glTF UV set from CUSTOM0.xy.
            # Preserve the section in Weave and the expression deltas in Comb.
            portrait=mesh.uv_layers.new(name='Complexion')
            for loop in mesh.loops:
                u,v=face_uv.get(loop.vertex_index,(0.,0.))
                portrait.data[loop.index].uv=(u,1.-v)
        mesh.uv_layers.active_index=0

def fit_hinge():
    """Match the adjoining loops after each character has tailored the garment."""
    kind=part_name[:-1]
    if kind not in ("Thigh","Shin","Arm","Fore"):return {}
    upper=kind in ("Thigh","Arm")
    leg=kind in ("Thigh","Shin")
    side=1 if part_name.endswith("R") else -1
    bare=k==0 or (k==2 and not leg)
    n=(34 if k==0 else 36) if leg else (40,36,24,36)[k]
    center=Vector((0.,.015,-.44) if leg else (.04*side,-.017,-.3315)) if upper else Vector()
    # The first pair of n-sided caps bounds the main limb. All later
    # embroidery, cuffs, socks and fingers keep their topology and indices.
    caps=[f for f in faces if len(f)==n]
    # Follow the stitched surface in order. A knit stripe or rolled
    # shoulder can add full courses after the piping was already built.
    first=faces.index(caps[0])
    last=faces.index(caps[1],first+1)
    panels=faces[first+1:last]
    assert len(panels)%n==0
    rings=[min(caps[0])]+[panels[i][2] for i in range(0,len(panels),n)]
    assert rings[-1]==min(caps[1])
    shell={base+j for base in rings for j in range(n)}
    if not upper:rings.reverse()
    reach=(.176 if leg else .149) if bare else (.158 if leg else .108)
    if not leg and k==2 and upper:reach=.112
    border=[]
    def height(base):
        return sum(verts[i][2] for i in range(base,base+n))/n-center.z
    # The old rounded end caps overlapped by several centimetres.
    # Redistribute those samples along the bend instead.
    for base in rings:
        border.append(base)
        if abs(height(base))>=reach and len(border)>1:break
    span=height(border[-1])
    assert (1 if upper else -1)*span>.08,(part_name,span)
    if not bare:
        from mathutils.bvhtree import BVHTree
        original=BVHTree.FromPolygons(verts,panels)
    # Sample the fabric away from the end-cap shadow.
    sample=min(border,key=lambda base:abs(abs(height(base))-.075))
    palette=[sum(cols[4*i+j] for i in range(sample,sample+n))/n for j in range(3)]
    if bare:palette=lin(skin)[:3]
    # Save the tint at one side so lighting stays continuous at the hinge.
    key=(k,leg,side)
    if upper:hinge_colors[key]=palette
    palette=hinge_colors[key]
    for row,base in enumerate(border):
        h=span*row/(len(border)-1)
        weight=1.-proportions.ease(.034 if not bare else .068,abs(span),abs(h))
        height_orig=height(base)
        for j in range(n):
            i=base+j
            angle=2*pi*j/n
            dx,dy,tone=proportions.joint_surface(k,leg,side,cos(angle),sin(angle),h)
            target=center+Vector((dx,dy,h))
            p=Vector(verts[i])
            # Keep vertical sampling monotonic even across the old end cap.
            p.z=center.z+h+(p.z-center.z-height_orig)*(1.-weight)
            verts[i]=tuple(p.lerp(target,weight))
            if bare and row<=2:families[i]=1.
            for q in range(3):
                cols[4*i+q]+=weight*(palette[q]*tone-cols[4*i+q])
    if k==0:
        athlete.build(leg,upper,side,verts,cols,rings,n,center,lin(skin))
    elif bare:
        # Fair the transition into the artist's original biceps, calves
        # and wrists. Weight by row spacing to preserve each taper.
        for _ in range(8):
            new={}
            for a,b,c in zip(rings,rings[1:],rings[2:]):
                h=abs(height(b))
                if not .042<h<.208:continue
                weight=.73*proportions.ease(.042,.082,h)*proportions.ease(.208,.169,h)
                for j in range(n):
                    left,mid,right=(Vector(verts[base+j]) for base in (a,b,c))
                    if abs(right.z-left.z)<.0001:continue
                    t=(mid.z-left.z)/(right.z-left.z)
                    if 0.<t<1.:new[b+j]=tuple(mid.lerp(left.lerp(right,t),weight))
            for i,p in new.items():verts[i]=p
        anatomy.limb(k,kind,side,verts,cols,rings,n)
    if not bare:
        # Re-seat the felled seam and sleeve piping on the resized panels.
        # Use the radial clearance from the original shell, including the
        # thread thickness. Bury each end just under the adjoining panel.
        cloth=BVHTree.FromPolygons(verts,panels)
        for i in range(min(shell),len(verts)):
            if i in shell:continue
            p=Vector(verts[i])-center
            if abs(p.z)>abs(span)+.018:continue
            distance=p.z if upper else -p.z
            if distance<.001:
                # Limit the loose end to the inside of its own panel.
                p.z=.001 if upper else -.001
            axis=Vector((p.x,p.y,0.)).normalized()
            anchor=center+Vector((0.,0.,p.z))
            point=cloth.ray_cast(anchor,axis,.24)[0]
            if point is None:continue
            before=original.ray_cast(anchor,axis,.24)[0]
            gap=.0016 if before is None else (Vector(verts[i])-before).dot(axis)
            gap=max(-.005,min(.0034,gap))
            gap-=.010*(1.-proportions.ease(.0,.024,distance))
            verts[i]=tuple(point+axis*gap)

    # A short internal facing hides subpixel cracks between independently
    # simplified LODs. The facing lies under the outer skin at every angle.
    rim=rings[0]
    endcap=caps[0] if upper else caps[1]
    faces.remove(endcap)
    inner=[]
    for j in range(n):
        v=Vector(verts[rim+j])-center
        p=center+Vector((v.x*.91,v.y*.91,-.009 if upper else .009))
        inner.append(V(origin3+p,tint(tuple(palette)+(1.,),.82),1. if bare else (.5 if leg and k<3 else .25)))
    for j,i in enumerate(inner):
        q=(inner[j-1],i,rim+j,rim+(j-1)%n)
        faces.append(q if upper else q[::-1])
    faces.append(tuple(reversed(inner)) if upper else tuple(inner))

    # Sample a tangent plane across BOTH sides of the joint. Blender sees
    # the two meshes independently, with an inward-facing skirt on each.
    # The skirt should contribute neither a shadow nor a specular ring.
    def point(a,h):
        if k==0:x,y,_=athlete.surface(leg,side,cos(a),sin(a),h)
        else:x,y,_=proportions.joint_surface(k,leg,side,cos(a),sin(a),h)
        return Vector((x,y,h))
    matched={}
    for base in border:
        h=height(base)
        if abs(h)>.032:break
        for j in range(n):
            a=2*pi*j/n
            around=point(a+.025,h)-point(a-.025,h)
            along=point(a,h+.004)-point(a,h-.004)
            normal=around.cross(along).normalized()
            matched[base+j]=(normal,proportions.ease(.032,.006,abs(h)))
    return matched

hinge_colors={}

def joint_normals(mesh,matched):
    if not matched:return
    normals=[v.normal.copy() for v in mesh.vertices]
    for i,(normal,weight) in matched.items():
        normals[i]=normals[i].lerp(normal,weight).normalized()
    mesh.normals_split_custom_set([normals[loop.vertex_index] for loop in mesh.loops])

kit_detail=None
def end():
    if kit_detail:kit_detail(SimpleNamespace(**globals()),part_name,shirt)
    if __name__ == "__main__" and hasattr(design,"garment"):
        design.garment(SimpleNamespace(**globals()),part_name)
    matched={}
    if hasattr(drape,"details"):drape.details(SimpleNamespace(**globals()))
    if __name__=="__main__" and part_name not in ("Head","Laptop","Mic","Flies"):
        verts[:]=[proportions.contour(k,part_name,p) for p in verts]
        if part_name=="Torso":
            for i,p in enumerate(verts):
                surface,shade=anatomy.torso(k,p)
                verts[i]=tuple(Vector(p).lerp(Vector(surface),.74 if k==0 and p[2]>.424 else .35))
                shade=.50+.50*shade
                for j in range(3):cols[4*i+j]*=shade
        matched=fit_hinge()
        if k==0:athlete.garment(part_name,verts,families)
        if hasattr(drape,'shape'):drape.shape(k,part_name,verts,cols,families)
    mesh=bpy.data.meshes.new(part_name)
    mesh.from_pydata(verts,[],faces)
    mesh.polygons.foreach_set("use_smooth",[True]*len(mesh.polygons))
    mesh.update()
    if __name__ == '__main__':
        bake_surface(mesh,matched)
        joint_normals(mesh,matched)
    elif part_name.startswith("Fore") and any(flow_coords):
        # The merged crowd surface reads local fingertip deltas before
        # skinning. Only the two glove meshes need the extra coordinates.
        xy=mesh.uv_layers.new(name="ReleaseXY")
        z=mesh.uv_layers.new(name="ReleaseZ")
        for loop in mesh.loops:
            motion=flow_coords[loop.vertex_index]
            if not motion:continue
            xy.data[loop.index].uv=(motion.x,1.-motion.z)
            z.data[loop.index].uv=(-motion.y+2.,1.)
    palette=mesh.color_attributes.new(name="Tint",type="FLOAT_COLOR",domain="POINT")
    palette.data.foreach_set("color",cols)
    mesh.materials.append(wardrobe if part_name=="Torso" else complexion if part_name=="Head" else mat)
    mesh.update()
    obj=bpy.data.objects.new(part_name,mesh)
    collection.objects.link(obj)
    parts[part_name]=obj
    pivots[part_name]=origin3
    if parent_name:
        obj.parent=parts[parent_name]
        obj.location=origin3-pivots[parent_name]
    else:
        obj.location=origin3
    # Protect contact rims and animation deltas. Simplify the interiors,
    # soles and hard-surface accessories while keeping one material per part.
    if part_name not in ("Head","Flies") and not part_name.startswith("Fore"):
        dec=obj.modifiers.new("Game silhouette","DECIMATE")
        dec.ratio=(.55 if k in (0,2) else .45) if part_name=="Torso" else .42 if part_name.startswith(("Foot","Thigh","Shin")) else .56
        if k==0 and matched:dec.ratio=.89
        if matched:
            group=obj.vertex_groups.new(name="Interior")
            group.add(list(set(range(len(verts)))-set(matched)),1.,'REPLACE')
            dec.vertex_group=group.name
            dec.vertex_group_factor=100.
        with bpy.context.temp_override(object=obj,active_object=obj):
            bpy.ops.object.modifier_apply(modifier=dec.name)
        obj.vertex_groups.clear()
        # Rebuild loop normals from the exact original hinge guides after
        # Blender has merged the neighbouring faces and renumbered vertices.
        reduced=obj.data
        reduced.validate(clean_customdata=False)
        reduced.update()
        if matched:
            def key(p):return tuple(round(c,5) for c in p)
            guides={key(verts[i]):value for i,value in matched.items()}
            joint_normals(reduced,{v.index:guides[key(v.co)] for v in reduced.vertices if key(v.co) in guides})
    return obj

def V(v,c,family=None,flow=0.):
    verts.append(tuple(Vector(v)-origin3)); cols.extend(lin(c))
    families.append(family)
    flow_coords.append(flow)
    return len(verts)-1
def stitch(rings):
    n=len(rings[0])
    faces.append(tuple(reversed(rings[0])))
    for lo,hi in zip(rings,rings[1:]):
        for i in range(n):
            faces.append((lo[i-1],lo[i],hi[i],hi[i-1]))
    faces.append(tuple(rings[-1]))
def loft(c,profile,n=16,curve=1):
    # Rings are bottom to top. [height, radiusX, radiusY, centreX, centreY, tint]
    rings=[]
    for row in profile:
        z,rx,ry=row[:3]
        x,y=row[3:5] if len(row)>3 else (0,0)
        col=tint(c,row[5]) if len(row)>5 else c
        ring=[]
        for j in range(n):
            t=2*pi*j/n
            def bend(u):return math.copysign(abs(u)**curve,u)
            ring.append(V((x+rx*bend(cos(t)),y+ry*bend(sin(t)),z),col))
        rings.append(ring)
    stitch(rings)

def ball(c,center,size,tilt=(0,0,0),n=12,m=7):
    A=Euler(tilt).to_matrix();base=Vector(center)
    rx,ry,rz=size
    rings=[]
    for i in range(m+1):
        p=(i/m-.5)*3.12
        rings.append([V(base+A@Vector((rx*cos(p)*cos(j*2*pi/n),ry*cos(p)*sin(j*2*pi/n),rz*sin(p))),c) for j in range(n)])
    stitch(rings)
def tube(c,path,r,n=7):
    # Tapered sweep with a parallel transported frame.
    pts=[Vector(p) for p in path]; rings=[];u=None
    if part_name=='Head' and len(pts)>=4 and isinstance(r,list) and max(r)>.009:
        # A second station between control points softens the swept locks.
        def spline(a):
            out=[]
            for i in range(len(a)-1):
                out.extend((a[i],(a[i]+a[i+1])*.5625-(a[max(0,i-1)]+a[min(len(a)-1,i+2)])*.0625))
            return out+[a[-1]]
        pts=spline(pts)
        r=[max(.0002,v) for v in spline(r)]
    for i,pt in enumerate(pts):
        tangent=(pts[min(i+1,len(pts)-1)]-pts[max(0,i-1)]).normalized()
        if u is None:u=Vector((1,0,0)) if abs(tangent.x)<.9 else Vector((0,1,0))
        b=tangent.cross(u).normalized()
        u=b.cross(tangent).normalized()
        rad=r[i] if isinstance(r,list) else r
        rings.append([V(pt+rad*(cos(2*pi*j/n)*u+sin(2*pi*j/n)*b),c) for j in range(n)])
    stitch(rings)
def band(c,x,y,z,rx,ry,width):
    loft(c,[(z-width*.5,rx,ry,x,y),(z+width*.5,rx,ry,x,y)],20)

def cube(c,C,S,ang=0):
    A=Euler((ang,0,0)).to_matrix(); rings=[]
    for s in [-1,1]:
        rings.append([V(Vector(C)+A@Vector((S[0]*i,S[1]*j,s*S[2])),c) for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]])
    k=len(faces); stitch(rings)
    # separate faces for hard edges
    for j in range(k,len(faces)):
        faces[j]=tuple(V(Vector(verts[idx])+origin3,c) for idx in faces[j])

ink="17152b"; charcoal="362e42";white="fff7ee";orange="ff6119";yellow="ffb526"
blue="1947d1";red="ed1f43";lime="c6fe32";chrome="a8bed4"
def spline_samples(path,steps=3):
    out=[]
    for j in range(len(path)-1):
        a,b,c,d=path[max(0,j-1)],path[j],path[j+1],path[min(len(path)-1,j+2)]
        for k0 in range(steps):
            s=k0/steps
            out.append(b+((c-a)+(2*a-5*b+4*c-d+(3*(b-c)+d-a)*s)*s)*(.5*s))
    return out+[path[-1]]

def lock(path,radius,pigment,seed,normal,depth=.56,steps=2,flutes=3):
    """A tapered, fluted section. Transport the broad plane around the bend
    while easing the show side back toward the surface of the head."""
    # Reserve extra sections for the broad bends. Flyaways need no flutes.
    span=max(radius)
    # Refine only the silhouette and the broad locks over the forehead.
    front=max(p[1] for p in path)>.083
    if span>.015:steps=(4 if k==0 else 3) if front else 2
    elif span>.005:steps=2 if front or span>.011 else 1
    else:steps=1
    axis=spline_samples([Vector(p) for p in path],steps)
    sizes=spline_samples(radius,steps)
    u=None
    rings=[]
    # More samples over the bevelled, visible face than the tucked underside.
    count=7 if span>.015 and front else 5 if span>.009 and front else 4 if span>.012 else 3
    if len(axis)>4:
        # A single pass over the secondary strands rounds angular guides.
        axis=[axis[0]]+[b.lerp((a+c)*.5,.38 if span<.004 else .23) for a,b,c in zip(axis,axis[1:],axis[2:])]+[axis[-1]]
    for i,p in enumerate(axis):
        t=i/(len(axis)-1)
        d=(axis[min(len(axis)-1,i+1)]-axis[max(0,i-1)]).normalized()
        n=Vector(normal) if i==0 else (p-Vector((0,-.012,1.766))).normalized()
        right=n.cross(d)
        if u is None:u=right.normalized()
        elif right.dot(u)>.14:u=u.lerp(right.normalized(),.28)
        v=d.cross(u).normalized()
        u=v.cross(d).normalized()
        size=max(.00018,sizes[i])
        # The tangent's vertical component fits inside the hair tag. Store
        # azimuth away from zero so we can distinguish locks from brows.
        azimuth=.5+.4*math.atan2(d.y,d.x)/pi
        ring=[]
        for j in range(count+3):
            a=pi*(j/count if j<count else 1+(j-count)/3.)
            x=cos(a)
            y=sin(a)
            groove=(x+1)*flutes*.5+.095*sin(t*pi*1.4+seed)+.054*x
            ridge=cos(2*pi*groove)
            if y>0:
                y=y**.79*(1+.047*ridge+.076*x*sin(seed))
            tone=(.82+.23*sin(pi*t)+.09*sin(a+seed))*(.92+.062*ridge+.095*y)
            tone*=.72+.28*min(1,t*5)
            ring.append(V(p+size*(u*x+v*(y*depth)),tint(pigment,tone),.75+.10*d.z,(groove*3.5,azimuth)))
        rings.append(ring)
    stitch(rings)

def portrait_module(k):
    # Load each sculpt with the same drawing primitives and palette. Each
    # character owns a separate namespace for the face, accents and haircut.
    name=["dylan_j","iggy","braeden","dylan_m"][k]
    path=HERE/(name+".py")
    spec=importlib.util.spec_from_file_location(name,path)
    design=importlib.util.module_from_spec(spec)
    api=("k ink charcoal white chrome bell sin cos pi sqrt math random Vector Euler "
         "V stitch lock spline_samples tube loft ball oval_mesh panel tint hardware lin "
         "cube band interleave").split()
    for key in api:setattr(design,key,globals()[key])
    spec.loader.exec_module(design)
    design.DIRECTION=DIRECTION
    return design

face_uv={}
def face():
    face_uv.clear()
    begin("Head",(0,.01,1.566),"Torso")
    spec=importlib.util.spec_from_file_location("human",HERE/"human.py")
    human=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(human)
    human.build(SimpleNamespace(**globals()))
    end()

"""Articulated cloth panels and anatomical sections in standing space."""
def bell(t,mu,sigma):
    return math.exp(-((t-mu)/sigma)**2)

def garment_point(point,z,value):
    # Light/AO tint modulates the shirt image. The imprint remains in the
    # same place when the animated hem stretches or the wearer turns.
    return V(point,(value,value,value,1.),.28,(.25+point[0]/1.12,(1.56-z)/.74))

def oval_mesh(c,profile,n=32,shape=None):
    """A section is z, half-width, depth, X and Y center and optional shade.
    Shape functions return radius, vertical movement and vertex tint."""
    rings=[]
    if __name__=="__main__" and c==skin and part_name.startswith(("Arm","Fore","Thigh","Shin")):
        profile=interleave(profile,.017)
    for row in profile:
        z,rx,ry,x,y=row[:5]
        fixed_shade=row[5] if len(row)>5 else 1.
        ring=[]
        for j in range(n):
            a=2*pi*j/n
            r,h,t=shape(a,z) if shape else (1.,0.,1.)
            p=(x+r*rx*cos(a),y+r*ry*sin(a),z+h)
            printed=part_name=="Torso" and c==shirt
            ring.append(garment_point(p,z,t*fixed_shade) if printed else V(p,tint(c,t*fixed_shade),1. if c==skin else None))
        rings.append(ring)
    stitch(rings)

def panel(c,rows,pattern=None,reverse=False,steps=28):
    """Fitted panel in horizontal sections. Lateral edge follows the cut."""
    left,right=[],[]
    previous=[]
    for z,w,y,fall,shade in rows:
        line=[]
        for j in range(steps+1):
            t=j*2/steps-1
            dy,h,tone=pattern(z,t) if pattern else (0.,0.,1.)
            pt=(t*w,y+fall*t*t+dy,z+h)
            if j==0:left.append(pt)
            if j==steps:right.append(pt)
            line.append(garment_point(pt,z,shade*tone) if c==shirt else V(pt,tint(c,shade*tone)))
        if previous:
            for j in range(steps):
                face=[previous[j],line[j],line[j+1],previous[j+1]]
                faces.append(tuple(face if reverse else reversed(face)))
        previous=line
    return (left,right)

def jersey_fold(a,z):
    # Diagonal tension from the waist toward the armholes.
    dr=.013*sin(6*a+18*z)+.009*sin(9*a-2*z)
    low=bell(z,1.036,.108)
    u=(z-.974)*82 + 1.8*cos(3*a+1.15)+.49*sin(8*a+z*13.)
    dr+=low*(.072*cos(u)+.031*sin(2*u)+.026*sin(5*a+z))
    dr+=.036*bell(z,1.107,.11)*sin(39*z-8*a)
    return 1.+.28*dr,.003*cos(a*4+2*z)*low,1.+dr*.85

def racerback():
    # The exposed shoulder blades and trapezius sit under separate fabric
    # panels. A central strip continues up between the scapulae.
    profile=[(1.14,.161,.129,0,.0),(1.205,.18,.133,0,0),
     (1.254,.209,.137,0,.004),(1.303,.228,.147,0,.005),
     (1.356,.254,.153,0,.007),(1.39,.268,.155,0,.009),
     (1.43,.267,.144,0,.008),(1.462,.251,.129,0,.008),
     (1.482,.258,.119,0,.006),(1.496,.235,.111,0,.006),(1.511,.203,.101,0,.007),
     (1.522,.148,.093,0,.007),(1.534,.112,.083,0,.007),
     (1.55,.088,.074,0,.009),(1.567,.074,.067,0,.009),(1.605,.068,.066,0,.009),(1.639,.067,.062,0,.010),(1.664,.057,.054,0,.018),(1.68,.044,.039,0,.022)]
    def scap(a,z):
        t=abs(cos(a))
        front=sin(a)>0.
        p=bell(z,1.374,.079)*(1. if front else 1.15)
        ridges=.18*bell(t,.46,.23)+.142*bell(t,.75,.141)-.08*bell(t,.625,.058)
        r=p*ridges+bell(z,1.481,.088)*(.117*bell(t,.34,.22)-.055*bell(t,.761,.088))
        if not front:
            # Latissimus, rhomboid and teres major fan toward the armpit.
            oblique=.614+(z-1.346)*2.2
            valley=bell(t,oblique,.077)*bell(z,1.365,.089)
            lat=bell(z,1.317,.105)*bell(t,.852,.184)
            r+=.132*lat-.073*valley+.073*bell(t,.52,.18)*bell(z,1.404,.071)
        else:
            r+=.055*bell(z,1.363,.091)*bell(t,.94,.10)
            # Hollow of the throat, the clavicles, and the tendon rising to the ear.
            r+=.017*bell(z,1.435+.063*t,.025)-.021*bell(z,1.454+.064*t,.019)
            r+=.041*bell(t,.184+5.9*(z-1.49),.137)*bell(z,1.52,.061)
            r-=.064*bell(t,.0,.08)*bell(z,1.462,.019)
        shade=1.+r*.72-.115*bell(z,1.31,.035)
        if z>1.48:shade*=1.-.29*proportions.ease(1.49,1.574,z)*max(.3,sin(a))
        return 1.+r*.41,.0,.29+.71*shade
    oval_mesh(skin,interleave(profile,.011),44,scap)
    body=[(.935,.231,.179),(.947,.241,.184),(.958,.238,.174),(.973,.229,.169),
          (.995,.215,.172),(1.014,.216,.156),(1.031,.197,.151),(1.051,.202,.148),
          (1.069,.198,.148),(1.085,.191,.144),(1.108,.190,.145),(1.135,.193,.146),
          (1.162,.192,.149),(1.188,.20,.157),(1.203,.203,.154),(1.221,.211,.151)]
    # Sample the actual ridges of rolled fabric between profile sections.
    sections=[]
    for a,b in zip(body,body[1:]):
        sections.extend([a,tuple((m+n)*.5 for m,n in zip(a,b))])
    sections.append(body[-1])
    oval_mesh(shirt,[(z,x,y,0,.004) for z,x,y in sections],56,jersey_fold)
    # A doubled hem floats above the waistband.
    oval_mesh(tint(shirt,.91),[(.922,.227,.18,0,.002,.47),(.931,.245,.188,0,.002,1.17),
        (.939,.244,.187,0,.002,.72),(.946,.243,.188,0,.002,1.14),
        (.951,.239,.181,0,.002,.97)],56,jersey_fold)
    for s in [-1,1]:
        tube(tint(shirt,1.54),[(s*x,-y,z) for x,y,z in [(.236,.018,.944),(.211,.016,1.01),(.20,.014,1.071),(.193,.019,1.153),(.202,.02,1.196)]],.0032)
    def ripples(z,t):
        u=bell(z,1.172,.107)
        f=sin(9*t-28*z)*.003+.005*cos(4*t+8.*z)
        return f,.005*cos(t*8.)*u,1.+f*19-.17*bell(abs(t),.85,.04)
    # The center back scoops toward two narrow straps.
    back=[(1.185,.188,-.14,.103,.95),(1.22,.215,-.157,.124,1.),
          (1.247,.178,-.163,.063,1.),(1.282,.131,-.162,.019,1.03),
          (1.32,.091,-.17,.001,1.),(1.356,.070,-.174,.0,.94),
          (1.396,.057,-.169,.002,.94),(1.434,.062,-.158,.004,1.),
          (1.469,.084,-.142,.008,1.1),(1.489,.112,-.129,.017,1.)]
    for edge in panel(shirt,interleave(back,.012),ripples):
        tube(orange,edge,[.004]+[.008]*(len(edge)-2)+[.009],10)
        tube(tint(orange,1.41),[(x,y-.010,z) for x,y,z in edge],[.0001]+[.0018]*(len(edge)-2)+[.0003],5)
    front=[(1.201,.199,.158,-.097,.9),(1.221,.22,.164,-.134,.94),
           (1.265,.208,.169,-.088,1.),(1.305,.201,.183,-.057,1.),
           (1.347,.19,.199,-.042,1.08),(1.381,.179,.201,-.041,1.16),
           (1.41,.176,.196,-.049,1.12),(1.445,.17,.199,-.061,1.)]
    def scoop(z,t):
        v=max(0.,(z-1.374)/.071)
        tension=bell(z,1.295+.086*abs(t),.012)*abs(t)
        pocket=bell(z,1.309+.086*abs(t),.011)*abs(t)
        fold=.006*tension-.004*pocket+.004*sin(12*t+42*z)*bell(z,1.234,.046)
        return (bell(z,1.398,.055)*(.009+.013*sin(t*5.4)**2)+fold,v*.074*(t*t-.78),1.-.093*bell(t,0,.09)+.17*tension-.29*pocket)
    for edge in panel(shirt,interleave(front,.009),scoop,True,40):
        tube(orange,edge,[.004]+[.008]*(len(edge)-2)+[.007],9)
        tube(tint(orange,1.45),[(x,y+.007,z) for x,y,z in edge],.0016,5)
    for s in [-1,1]:
        # A continuous strap bridges matching samples of both panels.
        # Each rail has its own shoulder height, so it lies flat on the traps.
        def chest(t):
            dy,h,_=scoop(1.445,t)
            return (s*.17*t,.199-.061*t*t+dy,1.445+h)
        def rear(t):
            dy,h,_=ripples(1.489,s*t)
            return (s*.112*t,-.129+.017*t*t+dy,1.489+h)
        inside=[chest(.64),(.119*s,.162,1.464),(.117*s,.121,1.497),
            (.116*s,.069,1.532),(.116*s,.006,1.536),(.111*s,-.046,1.53),
            (.09*s,-.093,1.514),rear(.47)]
        outside=[chest(1.),(.174*s,.121,1.477),(.176*s,.092,1.498),
            (.18*s,.057,1.515),(.18*s,.003,1.518),(.17*s,-.056,1.512),
            (.149*s,-.092,1.506),rear(1.)]
        shoulders=[]
        for path in (inside,outside):
            shoulders.append(spline_samples([Vector(pt) for pt in path],3))
        for idx,(inside_pt,outside_pt) in enumerate(zip(*shoulders)):
            row=[]
            for n in range(9):
                f=n/8
                p=inside_pt.lerp(outside_pt,f)
                angle=pi*idx/(len(shoulders[0])-1)
                p+=Vector((0,cos(angle),sin(angle)))*.004*sin(f*pi)
                if idx==0:p=Vector(chest(.64+.36*f))
                if idx==len(shoulders[0])-1:p=Vector(rear(.47+.53*f))
                row.append(V(p,tint(shirt,.86+.36*sin(pi*f))))
            if idx:
                for n in range(8):
                    face=(last[n],row[n],row[n+1],last[n+1])
                    faces.append(face if s>0 else tuple(reversed(face)))
            last=row
        inner=[chest(.64*j/16) for j in range(16)]+shoulders[0]+[rear(.47*j/12) for j in reversed(range(12))]
        tube(orange,inner,.0058,9)
        tube(orange,shoulders[1],.0058,9)
        tube(tint(shirt,1.77),[l.lerp(r,.76) for l,r in zip(*shoulders)],.00135,5)
        # Side binding between front and back halves.
        tube(orange,[(s*.191,.060,1.248),(s*.205,.043,1.222),(s*.209,.004,1.216),(s*.208,-.036,1.222),(s*.176,-.081,1.238)],[.002,.006,.007,.006,.002],8)
        # Side panel spans the lower lats.
        for sign in [-1,1]:
            tube(shirt,[(s*x,y*sign,z) for x,y,z in [(.181,.034,1.17),(.19,.026,1.189),(.20,.018,1.207)]],[.008,.016,.012],8)

def deltoid(x,b,s):
    # The biceps sweeps across the front, the triceps peaks higher behind
    # it, and the shoulder inserts between them toward the outer elbow.
    def cut(a,z):
        t=s*cos(a)
        f=sin(a)
        front=bell(z,1.247+.022*t,.08)*max(0.,f)
        back=bell(z,1.291-.023*t,.10)*max(0.,-f)
        shoulder=bell(z,1.415,.089)
        split=bell(f,.31-1.86*(z-1.26),.16)*max(0.,t)*bell(z,1.267,.104)
        elbow=bell(z,1.16+.022*f,.019)*max(f,0.)
        insert=bell(z,1.30+.065*abs(f)+.021*f,.018)*max(0.,t)
        r=front*(.104+.064*bell(t,.24,.42))
        r+=back*(.134+.065*bell(t,.62,.2)-.072*bell(t,.25+1.79*(z-1.27),.15))
        r+=shoulder*(.066*bell(t,.86,.42)+.039*bell(f,.78,.26))
        r-=.063*split+.028*insert+.056*elbow
        r+=.048*bell(z,1.217,.067)*bell(t,.92,.26)
        slope=bell(z,1.475,.067)
        return 1.+r*.43,-.006*t*slope,1.+r*.41-.055*split-.043*elbow-.061*insert
    shape=[(1.039,.009,.009,1.,-.017),(1.054,.046,.046,1.,-.017),
        (1.077,.067,.068,1.,-.017),(1.097,.075,.076,1.,-.017),
        (1.117,.079,.08,1.,-.017),(1.145,.079,.081,1.,-.014),
        (1.174,.081,.085,.99,-.008),(1.205,.09,.097,.94,-.005),
        (1.246,.099,.110,.84,-.001),(1.274,.102,.115,.74,.001),
        (1.307,.106,.114,.64,.001),(1.334,.111,.115,.56,0),
        (1.36,.12,.119,.44,.0),(1.383,.124,.122,.29,0),
        (1.403,.126,.122,.11,0),(1.427,.124,.119,-.07,-.001),
        (1.452,.116,.108,-.31,-.002),(1.471,.102,.095,-.56,-.002),
        (1.484,.079,.075,-.94,-.002),(1.492,.052,.056,-1.27,0),
        (1.495,.021,.022,-1.58,.001)]
    oval_mesh(skin,[(z,w*.95,d*.91,x+b*m,y) for z,w,d,m,y in interleave(shape,.013)],40,cut)

def forearm(x,s):
    def planes(a,z):
        r=bell(z,1.006,.07)*(.048*cos(a*4+s*z*3)+.021*sin(a*7-s*4*z))
        # Radial ridge on the thumb side, with a swept tendon hollow.
        t=cos(a)*s
        valley=bell(sin(a),.36+3.2*(z-1.01),.16)*max(0.,t)*bell(z,1.007,.106)
        r+=.076*bell(z,1.017,.084)-.057*valley+.046*bell(t,.63,.21)*bell(z,1.012,.077)
        return 1.+.56*r,0,1.+r*.49-.063*valley
    oval_mesh(skin,interleave([(z,w,d,x+s*dr,y) for z,w,d,dr,y in [
        (.827,.051,.052,0,.031),(.877,.057,.058,.0,.023),(.912,.059,.064,.003,.013),(.965,.069,.078,.006,.006),(1.016,.084,.089,.006,.0),(1.054,.09,.092,.007,-.007),(1.083,.083,.083,.002,-.017),(1.118,.079,.079,0,-.017),(1.141,.075,.075,.0,-.017),(1.164,.062,.063,.0,-.017),(1.181,.046,.046,.0,-.017),(1.194,.012,.012,0,-.017)]],.010),40,planes)
    # Bias-cut athletic tape. The trailing edge of each turn sits proud
    # of the next, with narrow contrast stitching across the fastening tab.
    def tape(a,z,lift=0.):
        t=(z-.812)/.095
        return (x+(.059+.008*t+lift)*cos(a),.032-.016*t+(.064+.009*t+lift)*sin(a),
                z+.01*cos(a)*s+.004*sin(2*a))
    for j in range(4):
        z=.812+j*.023
        rings=[]
        for h,lift,tone in [(0.,0.,.55),(.004,.002,1.05),(.021,.003,.94),(.026,.001,1.2)]:
            rings.append([V(tape(i*pi/14,z+h,lift),tint('302837',tone),.25) for i in range(28)])
        stitch(rings)
    for z in (.84,.877):
        tube(orange,[tape(pi/2+i*.08,z,.005) for i in range(-6,7)],.0024)
    for j in (-1,0,1):
        tube(white,[tape(pi/2+j*.166+i*.097,.848+i*.006,.005) for i in range(4)],.0028)

def quad(x,s):
    def legs(a,z):
        u=bell(z,.657,.092)
        v=bell(z,.562,.056)
        f=sin(a)
        r=u*(.105*bell(f,.915,.22)+.096*bell(f,-.8,.24)-.069*bell(f,-.25,.24)+.042*cos(a*5.))
        r+=v*(.095*bell(cos(a)*s,-.56,.26)-.053*bell(f,.95,.25))
        t=cos(a)*s
        crest=.631-2.33*(z-.653)
        groove=bell(t,crest,.11)*u
        # Quadriceps sweep around both sides of the patella. The lateral
        # head projects further toward the outside seam of the shorts.
        r+=u*(.074+.052*bell(t,.84,.19)-.086*bell(t,-.976,.32))-.084*groove
        r+=.055*bell(t,-.60,.247)*v
        patella=bell(z,.517,.033)*bell(t,.0,.54)*max(f,0.)
        r+=.057*patella
        return 1.+.58*r,0.,1.+r*.6-.08*groove+.044*patella-.055*bell(z,.479,.025)
    oval_mesh(skin,interleave([(z,w,d,x,y) for z,w,d,y in [(.427,.009,.009,.015),(.439,.043,.047,.015),(.453,.061,.064,.015),(.475,.079,.082,.015),(.494,.086,.088,.015),(.516,.09,.092,.015),(.537,.092,.094,.018),(.55,.096,.098,.023),(.579,.108,.106,.024),(.605,.116,.114,.021),(.64,.12,.116,.017),(.691,.126,.120,.017),(.725,.126,.127,.016),(.779,.122,.125,.016),(.817,.111,.112,.013)]],.010),34,legs)
    def wrinkle(a,z):
        r=(.087*sin(7*a+z*27.)+.053*sin(4*a-z*44.)+.057*cos(6*a+z*19.))*bell(z,.847,.085)
        r+=.055*bell(z,.772,.08)-.108*bell(z,.936,.032)
        r-=.198*bell(cos(a)*s,-.99,.123)+.074*bell(z,.91,.049)
        return 1.+r,.023*abs(cos(a))**6*bell(z,.745,.046),1.+r*2.2
    oval_mesh(pants,[(z,w,d,x*scale,.004,t) for z,w,d,scale,t in [(.732,.14,.163,1.,.89),(.741,.142,.164,1.,1.),(.755,.143,.163,1.,1.),(.776,.14,.162,1.,1.),(.806,.14,.162,1.,1.),(.835,.137,.158,1.,1.),(.868,.134,.158,1.,1.),(.903,.13,.152,.95,1.),(.943,.126,.146,.88,.88),(.97,.108,.13,.82,.76)]],34,wrinkle)
    oval_mesh(white,[(.734,.144,.165,x,.004),(.739,.145,.166,x,.004),(.749,.145,.167,x,.004),(.752,.144,.165,x,.004)],34,wrinkle)
    # Side slit and contrast piped tape.
    side=[]
    for z,w in [(.762,.142),(.784,.141),(.806,.140),(.835,.137),(.868,.134),(.903,.125),(.928,.119)]:
        r,h,_=wrinkle(0 if s>0 else pi,z)
        side.append((x+s*(w*r+.003),.006,z+h))
    tube(white,side,.006)
    tube(tint(pants,.62),[(a,b-.009,c) for a,b,c in side],.003)
    tube(white,[(s*.016,.177,.934),(s*.031,.167,.924),(s*.025,.16,.852)],[.004,.005,.004])
    tube("a99ea3",[(s*.025,.16,.852),(s*.025,.16,.838)],.004)


def sweater(wd,hem):
    # A bias cut, asymmetric tension radiating out from each side of waist.
    # Preserve the printable tee panel and buckle the lower seam.
    def waves(a,z):
        power=bell(z,1.062,.085 if k==2 else .108)
        side=abs(cos(a))
        w=sin(a*8.+3.*z)*.021+cos(a*5.-z*8.)*.014
        u=80*z+2.24*cos(a*3.+8*z)+.71*cos(a*7.)
        strong=.037*cos(u)+.028*sin(1.72*u)+.016*cos(u*2.+.27)
        r=(w+power*strong)*(.21+.79*side if k==1 else 1.)
        # Shoulder yoke and bias folds from the axillae.
        strain=1.418-.127*(1.-side)+.027*sin(a*3.1)
        under=bell(z,strain,.019)*side
        r+=.069*bell(z,strain+.019,.033)*side-.058*under
        r+=.046*bell(z,1.077,.152)*sin(31*z-4*a)
        # Long back folds trace the shoulder blades down either side of
        # the spine. A longer bias fold pulls toward the left jacket pocket.
        if sin(a)<0.:
            r+=bell(z,1.346,.122)*(.086*bell(side,.48,.24)-.065*bell(side,.08,.13))
            r-=.062*bell(side,.56+1.61*(z-1.31),.067)*bell(z,1.323,.13)
        else:
            r+=.048*bell(z,1.359,.07)*bell(side,.46,.37)
        r+=.054*bell(z,1.153+.14*cos(a),.029)-.049*bell(z,1.119+.14*cos(a),.019)
        if k==2:
            r*=1.-.87*bell(z,1.228,.179)
            r+=.041*side**4*sin(11.*a+z*4.)*bell(z,1.142,.18)
        r+=.024*bell(z,.941,.033)
        if k==1 and sin(a)>.45:r*=.35
        drop=.049*max(0.,sin(a))**2*bell(z,1.522,.083) if k in (1,3) else 0.
        return 1.+r*(.47,.36,.54)[route],.004*sin(4.*a-z*10.)+.007*sin(7.*a)*power-drop,1.+r*1.48
    secs=[(hem,.013,.168,.74),(hem+.015,.019,.175,1.16)]
    if k==2:secs+=[(.904,.015,.169,.97),(.929,.011,.167,.95)]
    for i in range(13):
        z=.985+i*.017
        secs.append((z,-.011+.034*bell(z,1.015,.048),.141+.032*bell(z,.990,.058),1.))
    secs += [(1.28,-.008,.148,1.),(1.346,.012,.149,1.11),(1.394,.031,.146,1.),
             (1.439,.04,.135,1.),(1.468,.034,.125,1.06),(1.486,.009,.117,1.),
             (1.496,.184-wd,.114,.98),(1.508,.148-wd,.105,.89),(1.522,.102-wd,.096,.6)]
    # Interpolate the long chest panels before buckling them so the fabric
    # follows tension lines under the arm in both directions.
    secs=interleave(secs,.013)
    oval_mesh(shirt,[(z,wd+offset,ry,0,0,t) for z,offset,ry,t in secs],52,waves)
    # Sample the same waist, shoulder and fold profile to place trims
    # against the cloth on both sides, including the walking camera side.
    def on_cloth(x,z,side=1,d=.002):
        for l,u in zip(secs,secs[1:]):
            if z<=u[0]:break
        f=max(0,min(1,(z-l[0])/(u[0]-l[0])))
        width=wd+l[1]+f*(u[1]-l[1])
        depth=l[2]+f*(u[2]-l[2])
        r=1.
        for _ in range(3):
            a=side*math.acos(max(-.998,min(.998,x/(width*r))))
            r,h,_=waves(a,z)
        return (x,side*d+r*depth*sin(a),z+h)
    # Raglan seams, pocket welts, needle tracks, hem wear and the
    # printed graphics now live in one panel texture per character.
    if k!=2:
        def rib(a,z):
            r,h,t=waves(a,z)
            return r*(1.+.008*cos(78*a)),h,t*(.94+.23*cos(78*a))
        oval_mesh(tint(shirt,.89),[(hem-.005,wd+.012,.169,0,0,.81),
            (hem,wd+.019,.178,0,0,1.15),(hem+.026,wd+.022,.178,0,0,.81),
            (hem+.032,wd+.023,.181,0,0,1.13),(hem+.036,wd+.015,.171,0,0,.78)],156,rib)
    return on_cloth

def sleeve(a,z):
    flex=bell(z,1.12,.108)+.52*bell(z,.943,.034)
    phase=91.*z+2.3*sin(2*a+z*15.)+.55*cos(6.*a)
    r=.021*cos(5*a-7*z)+flex*(.062*cos(phase)+.025*sin(1.93*phase))
    r+=.071*bell(z,1.212,.087)+.093*bell(z,.981,.056)
    # The short diagonal pinch runs from the armpit into the sleeve.
    bias=1.358+.049*cos(a*2.)+.013*sin(3*a)
    groove=bell(z,bias,.012)
    r+=.047*bell(z,bias-.025,.024)-.053*groove
    hem=bell(z,1.205,.037) if k==2 else 0.
    h=.006*sin(a*3.+z*8.)*(1.-bell(z,1.49,.062))
    h+=hem*(.009*sin(a*5+2)+.004*sin(a*11))
    return 1.+r*.48,h*.57,1.+r*1.38-.05*groove

def interleave(sections,spacing):
    out=[]
    for start,end in zip(sections,sections[1:]):
        n=max(1,math.ceil((end[0]-start[0])/spacing))
        for j in range(n):
            out.append(tuple(a+(b-a)*j/n for a,b in zip(start,end)))
    return out+[sections[-1]]

def trouser(x,s,hip,upper):
    # Bootcut denim with tension at the cuff, twisting knee and indigo wash.
    def creases(a,z):
        power=.114+.74*bell(z,.198,.069)+.47*bell(z,.503,.12)+.36*bell(z,.808,.057)
        u=101*z+2.1*sin(a*2.+z*12.*s)+.75*sin(6.*a+z*12)
        u+=s*.76+.7*k
        fold=cos(u)*.075+sin(u*2.+.7)*.031
        grain=.026*cos(a*7.-z*3.)+.016*cos(a*5.+z*9.)
        r=grain+power*fold
        # Three tension folds on the thigh. The fabric is compressed near
        # the pockets and seam, with a soft loose facing over the quads.
        t=cos(a)*s
        diagonal=.701-.078*t-.024*sin(a*2.1)+.024*s
        r+=.071*bell(z,diagonal,.024)-.033*bell(z,diagonal+.023,.013)
        r+=.042*bell(z,.828+.037*t,.021)-.036*bell(z,.816+.038*t,.016)
        r+=.036*bell(z,.273-.059*t,.021)-.044*bell(z,.291-.059*t,.013)
        r+=.023*cos(4*a+.32*sin(z*24))
        r-=.17*bell(t,-.98,.139)*bell(z,.86,.18)
        # Long front crease in Dylan M's pressed trousers.
        if k==3:r=.54*r+.092*bell(cos(a),.0,.156)
        # Radial tension under the kneecap, compressed folds behind it.
        r+=.059*bell(z,.458+.049*t,.022)-.041*bell(z,.438+.052*t,.016)
        r+=.082*bell(z,.36-.082*t,.029)*max(0.,-sin(a))
        wash=1.+(.15+.27*bell(z,.666,.111))*abs(sin(a))**5 if k!=3 else 1.
        wash*=1.-.48*bell(z,.535,.014)*abs(sin(a))**4
        if k!=3:wash*=1.+.136*sin(z*197.+1.27*sin(a*4.)+t*3.)*bell(z,.786,.094)
        hem=bell(z,.1,.098)
        lift=hem*((.021 if k==3 else .009)+.051*max(0.,sin(a))**2)
        return 1.+.52*r,lift+.004*sin(a*3+z*9.),max(.58,(.34+.66*wash)*(1.+r*1.72))
    if upper:
        shape=[(.46,.73,.09,.014,.69),(.479,.84,.098,.012,.91),(.5,.93,.11,.011,1.),(.522,.915,.11,.009,.94),(.545,.94,.114,.008,1.),(.565,.92,.117,.004,1.),(.591,.89,.111,.002,1.),(.618,.87,.107,0,1.),(.643,.875,.11,0,1.),(.721,.923,.124,0,1.),(.788,1.,.136,0,.95),(.817,1.,.138,0,.88),(.851,.98,.137,0,1.),(.893,.971,.131,0,.86),(.956,.84,.119,0,.88)]
    else:
        shape=[(.092,.981,.124,.027,.52),(.11,1.027,.13,.03,1.14),(.127,1.014,.132,.03,.91),(.15,.964,.129,.022,.83),(.17,1.032,.125,.017,1.07),(.189,1.,.125,.019,1.02),(.208,.92,.114,.002,.92),(.224,.92,.116,.002,1.03),(.248,.904,.106,-.009,.89),(.271,.871,.105,-.014,1.),(.34,.849,.106,-.02,1.),(.38,.835,.103,-.017,1.),(.416,.837,.102,-.006,.98),(.436,.859,.101,.005,.94),(.461,.885,.103,.012,.86),(.482,.884,.105,.012,.91),(.51,.893,.105,.015,1.),(.54,.838,.093,.01,.78),(.573,.697,.081,.005,.68)]
    # Iggy has relaxed jeans, Braeden's bunch at the ankle and Dylan M
    # wears pressed trousers with a much closer taper and higher hem.
    def taper(z,w,d,y,v):
        shin=max(0.,min(1.,(.5-z)/.33))
        fit=1.-[0.,.103,-.042,.233][k]*shin
        return z,w*fit,d*fit,y*fit,v
    shape=[taper(*row) for row in interleave(shape,.014)]
    oval_mesh(pants,[(z,w*hip,d,x,y,v) for z,w,d,y,v in shape],36,creases)
    tan="c59972" if k<3 else "848093"
    def fabric(a,z,lift=.002):
        for lo,hi in zip(shape,shape[1:]):
            if lo[0]<=z<=hi[0]:break
        dt=(z-lo[0])/(hi[0]-lo[0])
        w,d,y=[lo[i]+dt*(hi[i]-lo[i]) for i in (1,2,3)]
        r,h,_=creases(a,z)
        return (x+(hip*w*r+lift)*cos(a),y+(d*r+lift)*sin(a),z+h)
    # Felled outer seam, two stitch lines, darker welt between.
    alpha=0. if s>0 else pi
    for delta,width,color in [(0.,.006,tint(pants,.52)),(.062,.0023,tint(pants,2.3)),(-.053,.0018,tan)]:
        tube(color,[fabric(alpha+delta,z) for z,*_ in shape],width,6)
    if k==3 and hasattr(design,"garment"):return
    if not upper:
        for z,c,rd in [(.112,tint(pants,.45),.005),(.122,tan,.0022),(.138,tint(pants,1.97),.003)]:
            tube(c,[fabric(j*pi/18.,z,.003) for j in range(37)],rd,6)
    if upper:
        # Separate curved pocket patches with inward-turned edges. Sample
        # the actual drape rather than floating a flat panel over denim.
        def pocket(u,v,h=.006):
            a=-pi*.5+s*(.017+.58*u)
            z=.737+.137*v+(.011+.022*(1.-v))*abs(u)+.007*u
            return fabric(a,z,h)
        for j in range(12):
            row=[]
            for i in range(15):
                u=i/7.-1.
                v=j/11.
                row.append(V(pocket(u,v),tint(pants,1.08+.24*math.sin(v*7.-.3*u))))
            if j:
                for i in range(14):
                    segment=(prev[i],prev[i+1],row[i+1],row[i])
                    faces.append(segment if s>0 else segment[::-1])
            prev=row
        for inset,thread in [(0.,tint(pants,.51)),(.084,tan)]:
            U=1.-inset
            outline=[pocket(-U,v/10.,.009) for v in range(10,0,-1)]
            outline+=[pocket(U*(j/7.-1.),inset*.63,.009) for j in range(15)]
            outline+=[pocket(U,v/10.,.009) for v in range(1,11)]
            tube(thread,outline,.0042 if not inset else .0017,6)
        tube(tint(pants,2.1),[pocket(i/7.-1.,1.,.008) for i in range(15)],.0042)
        if k!=3:
            curve=[pocket(i/7.-1.,.59-.159*math.cos(i*pi/7.),.01) for i in range(15)]
            tube(tint(tan,.78),curve,.00165,5)
            cube("9e3928",pocket(.97,.79,.009),(.008,.004,.012))
            for u in [-.948,.948]:
                ball("cb8756",pocket(u,.94,.012),(.0049,.005,.0047),n=6,m=4)
        for dz,shade,width in [(.0,tint(pants,.62),.0065),(-.012,tan,.002)]:
            tube(shade,[fabric(pi/2.-s*(.23+.08*i),.907-.075*math.sin(.151*i)+dz,.005) for i in range(15)],width,6)
        if k==1:
            tube(tint(pants,.78),[fabric(pi/2.-s*.026,.816+j*.012,.002) for j in range(10)],.005,5)
        if k==2 and s==1 and not hasattr(design,"garment"):
            ball("211d33",(x,.122,.54),(.076,.013,.029),(.1,.08,.14),10,5)
            for j in range(7):
                z=.515+.0078*j
                w=.054+.022*sin(j*.99)**2
                tube("b0a9a2",[(x-w,.116,z-.006),(x-.028,.135,z-.007*sin(j*3.)),(x+.03,.137,z+.004*sin(j*2.)),(x+w,.119,z+.005)],[.001,.002,.002,.001],5)

def hardware(center,axis,sections,n=20):
    """Turned hardware. Each ring specifies depth, radius, color and metal."""
    normal=Vector(axis).normalized()
    across=Vector((0,0,1)).cross(normal).normalized()
    up=normal.cross(across)
    rings=[]
    for z,w,c,metal in sections:
        base=Vector(center)+normal*z
        rings.append([V(base+w*(across*cos(2*pi*i/n)+up*sin(2*pi*i/n)),c,.125 if metal else 0.) for i in range(n)])
    stitch(rings)

def stage_jacket():
    # Fitted white undershirt and gathered waist, tucked below a rolled neck.
    def tension(z,t):
        pull=bell(z,1.15+.089*t,.021)-.76*bell(z,1.117+.089*t,.018)
        tuck=bell(z,.991,.047)*sin(z*116.-2.16*t+.62*sin(t*6))
        shade=1.-.27*abs(t)**4+.13*pull+.11*tuck
        return .006*pull+.007*tuck,.004*t+.024*t*t*bell(z,1.489,.034),shade
    rows=interleave([(.921,.129,.181,-.031,.85),(.93,.128,.191,-.029,1.),
        (.981,.119,.198,-.02,1.),(1.032,.105,.181,-.022,1.),(1.147,.098,.167,-.017,.92),
        (1.259,.091,.161,-.013,.97),(1.366,.121,.168,-.016,1.),(1.411,.141,.166,-.029,1.),
        (1.449,.128,.148,-.021,.94),(1.486,.126,.127,-.016,.85)],.012)
    panel("f5f1e7",rows,tension,True)
    # Finish the tee under the hood, so the binding returns around the
    # neck and has no exposed cut ends in a three-quarter view.
    neckline=[]
    # Wrap the last open row onto an elliptical neck hole. The first
    # row follows the actual front panel cut, including the seam rise.
    for u,raise_z,gain in [(0.,0.,.91),(.26,.004,1.),(.56,.005,1.04),
                          (.77,.003,.83),(.8,.005,1.04),(.94,.004,1.),
                          (1.,.0,.81),(1.,-.014,.61)]:
        row=[]
        for j in range(56):
            t=(j-14)/14. if j<=28 else (42-j)/14.
            dy,h,shade=tension(1.486,t)
            start=Vector((.126*t,.127-.016*t*t+dy,1.486+h))
            if j>28:start.y-=.222*sin(pi*(j-28)/28)**.66
            a=(j-14)*pi/28.
            end=Vector((.082*sin(a),.076*cos(a)+.004,1.519-.012*cos(a)))
            pos=start.lerp(end,u)
            pos.z+=raise_z
            row.append(V(pos,tint("fff8ee",gain*(1.-.13*abs(t))),.25))
        neckline.append(row)
    for lo,hi in zip(neckline,neckline[1:]):
        for j in range(len(lo)):faces.append((lo[j-1],hi[j-1],hi[j],lo[j]))
    for s in (-1,1):
        zipline=[]
        for z,w,y,fall,_ in rows:
            if z<.95:continue
            zipline.append((s*(w-.014),y+.68*fall+.006,z))
        tube("274ac5",zipline,.022,10)
        tube("122767",[(x-s*.012,y+.015,z) for x,y,z in zipline],.010,8)
        tube("547dea",[(x+s*.01,y+.019,z) for x,y,z in zipline],.002,6)
        for j,(x,y,z) in enumerate(zipline):
            cube("d6deed",(x-s*.014,y+.024,z+.0018*s),(.006,.003,.0023))
        x,y,z=zipline[-3]
        x+=s*.008
        hardware((x,y+.023,z),(0,1,.18),[(-.007,.012,ink,0),(.0,.013,chrome,1),(.003,.009,white,1),(.0034,.006,ink,0)],16)
        cord=[(x,y+.027,z),(x-.003*s,y+.037,z-.02),(x-.014*s,.202,z-.081),
              (x-.005*s,.192,z-.132),(x+.004*s,.182,z-.182-.024*s)]
        cord_start=len(verts)
        tube("faf2dc",cord,.0045,8)
        x,y,z=cord[-1]
        tube(chrome,[(x,y,z+.005),(x+.002*s,y,z-.014)],.0055,8)
        band(ink,x,y,z,.0059,.006,.002)
        for index in range(cord_start,len(verts)):
            t=max(0.,min(1.,(cord[0][2]-origin3.z-verts[index][2])/.186))
            flow_coords[index]=(2.,t*t)
    x,y,z=zipline[1]
    cube(chrome,(x-.014,y+.026,z),(.012,.005,.016))
    tube(chrome,[(x-.02,y+.03,z),(x-.023,y+.038,z-.036),(x-.009,y+.038,z-.036),(x-.008,y+.03,z)],.0038,6)
    # Fold the hood asymmetrically over the back, with a thick rolled lip.
    def folds(a,z):
        u=cos(a)
        w=bell(z,1.339+.102*abs(u),.066)
        t=.138*w*sin(100*(z-.077*u*u)+1.8*u)+.06*sin(5*a+z*9.)
        return 1.+t*.44,.006*u,1.+t*1.22
    rows=interleave([(1.21,.021,.023,0,-.141,.68),(1.248,.108,.062,0,-.137,.94),
        (1.331,.157,.083,0,-.138,1.),(1.409,.182,.10,0,-.118,.95),(1.476,.178,.098,0,-.115,1.),
        (1.533,.163,.082,0,-.085,.94),(1.563,.117,.051,0,-.063,.68)],.011)
    oval_mesh(tint(blue,.91),rows,42,folds)
    seam=[]
    for z,w,d,x,y,shade in rows:
        radius,_,_=folds(-pi/2,z)
        seam.append((0,y-radius*d-.002,z))
    tube("122986",seam,.0037,7)
    for s in (-1,1):
        tube("6192ea",[(s*.005,y,z) for x,y,z in seam],.00135,5)
        rim=[(s*x,y,z) for x,y,z in [(.11,.118,1.442),(.137,.083,1.498),
             (.145,.027,1.523),(.149,-.053,1.548),(.123,-.126,1.529),
             (.093,-.176,1.493),(.034,-.209,1.457),(0,-.217,1.454)]]
        rim=spline_samples([Vector(p) for p in rim],2)
        tube("193082",rim,.026,9)
        tube(blue,[(x+s*.012,y,z+.005) for x,y,z in rim],.023,10)
        tube("436aed",[(x+s*.014,y-.006,z+.026) for x,y,z in rim],.0036,6)

def headphones():
    # Spring-steel bridges, padded ear shells, segmented knobs and driver grilles.
    for s in (-1,1):
        points=[(s*x,y,z) for x,y,z in [(0,-.136,1.543),(.066,-.13,1.544),
            (.145,-.084,1.522),(.17,-.016,1.514),(.159,.061,1.474),(.133,.118,1.454)]]
        tube("171626",points,[.024,.025,.023,.021,.014,.012],10)
        tube("57596c",[(x,y,z+.018) for x,y,z in points],.005,6)
        tube("83a730",[(x,y-.019,z+.011) for x,y,z in points[:4]],.0026,6)
        axis=Vector((s*.46,1,.24)).normalized()
        base=Vector((s*.121,.126,1.463))
        hardware(base,axis,[(-.045,.058,"151224",0),(-.036,.073,"292433",0),
            (-.015,.077,"363443",0),(-.010,.069,"100f19",0),(.006,.069,"535164",1),
            (.012,.070,"232032",0),(.028,.069,"242336",0),(.03,.067,"110f20",0),
            (.032,.066,lime,0),(.036,.064,lime,0),(.037,.059,"688d1b",0),
            (.041,.058,"242336",0),(.047,.049,"474857",1),(.048,.045,"1a1923",0),
            (.049,.016,"171525",0),(.052,.013,"6b8541",1),(.054,.008,"adf535",0)],32)
        right=axis.cross(Vector((0,0,1))).normalized()
        up=right.cross(axis)
        for j in range(24):
            a=2*pi*j/24
            tip=base+.069*(cos(a)*right+sin(a)*up)
            tube("575767",[tip+axis*.012,tip+axis*.026],.0017,4)
        for j in range(16):
            a=j*pi/8
            tip=base+.049*axis+.031*(cos(a)*right+sin(a)*up)
            ball("41404c",tip,(.002,.002,.002),n=5,m=3)

def quarter_zip(cloth):
    loft(white,[(.929,.219,.165),(.935,.223,.17),(.965,.222,.161)],28,.77)
    # The V insert is fitted to the hidden edges of the zipper tape.
    panel("f4ecde",[(1.394,.001,.165,0.,.70),(1.418,.021,.165,-.006,.81),
        (1.449,.041,.152,-.004,.94),(1.483,.062,.139,-.01,1.),
        (1.509,.079,.126,-.011,1.)],lambda z,t:(0.,.01*t*t,1.-.14*t*t),True,18)
    tube("fff8ee",[(.08*t,.126-.011*t*t,1.51+.01*t*t) for t in [j/10 for j in range(-10,11)]],.006,8)
    # Collar stands high at the neck and opens at the two folded lapels.
    paths=[]
    for j in range(6):
        w,d,z,opening,shade=[(.129,.122,1.458,.08,.85),(.14,.117,1.483,.32,1.),
            (.126,.106,1.524,.54,.93),(.141,.117,1.568,.68,1.37),
            (.131,.109,1.569,.69,.60),(.102,.083,1.51,.42,.54)][j]
        row=[]
        for i in range(45):
            a=opening+(2*pi-2*opening)*i/44
            corner=abs(i/22-1.)**9
            row.append((sin(a)*w,cos(a)*d+.042*corner,z-.035*corner+.008*sin(3*a)))
        paths.append(row)
        line=[V(pt,tint(shirt,shade)) for pt in row]
        if j:
            for n in range(44):faces.append((last[n],line[n],line[n+1],last[n+1]))
        last=line
    tube("64657b",paths[3],.0035,6)
    tube("121325",paths[4],.0032,6)
    pull=Vector(cloth(0,1.401,1,.017))
    for s in (-1,1):
        front=[cloth(s*.003,1.302+.0125*i,1,.005) for i in range(9)]
        edge=[tuple(pull)]+[paths[i][0 if s>0 else -1] for i in range(4)]
        tube("171528",front+edge[1:],.009,7)
        tube("848297",[(x,y+.007,z) for x,y,z in front+edge[1:]],.003,5)
        for x,y,z in front:cube(chrome,(x,y+.012,z),(.003,.002,.003))
    x,y,z=pull
    cube(chrome,(x,y,z),(.011,.006,.013))
    tube(chrome,[(x-.006,y,z),(x-.014,y+.018,z-.035),(x+.002,y+.018,z-.035),(x+.006,y,z)],.0035,6)
    # Alternating oval silver links drape over the white crew neck.
    for i in range(31):
        t=i/15.-1.
        pt=Vector((.078*t,.145-.018*t*t,1.481+.035*t*t))
        tangent=Vector((.078,-.036*t,.07*t)).normalized()
        across=tangent.cross(Vector((0,1,0))).normalized()
        tilt=.36 if i%2 else -.94
        across=cos(tilt)*across+sin(tilt)*tangent.cross(across)
        tube(chrome,[pt+.0048*tangent*cos(j*pi/5)+.0032*across*sin(j*pi/5)
                     for j in range(11)],.00127,5)

def torso():
    begin("Torso",(0,0,.956),"Root")
    # Waist cap trails the upper torso to prevent light leaking between leg joints
    # Tailored gusset stays under the jeans during kicks and lunges.
    loft(tint(pants,.84 if k==3 else 1.19),[(.781,.074,.071),(.811,.156,.094),(.847,.183,.114),(.931,.212,.136),(.967,.184,.117)],24,.84)
    # Tapered neck and visible collarbones
    def neck(a,z):
        tendon=bell(abs(cos(a)),.48+3.6*(z-1.50),.115)*max(0.,sin(a))
        larynx=bell(z,1.54,.013)*bell(sin(a),1.,.027)
        return 1.+.023*tendon+.019*larynx,0.,1.+.049*tendon-.035*larynx
    if k!=0:
        oval_mesh(skin,interleave([(1.397,.166,.09,0,0,1.),(1.468,.117,.082,0,0,1.),
            (1.502,.086,.074,0,.002,1.),(1.541,.073,.070,0,.004,.99),
            (1.571,.067,.065,0,.008,.79),(1.611,.067,.067,0,.008,.81),(1.642,.066,.062,0,.012,.72),(1.669,.055,.054,0,.019,.69),(1.68,.042,.037,0,.022,.6)],.006),36,neck)
    if k==0:racerback()
    else:
        wd=[0,.209,.225,.22][k]; hem=.864 if k==2 else .953
        cloth=sweater(wd,hem)
        if k==1:stage_jacket()
        elif k==2:
            # The doubled neckline turns up and in at the back. Both
            # rows of stitching follow the low front of the collar.
            rim=[]
            for z,rx,ry,gain in [(1.487,.152,.118,.68),(1.508,.14,.115,.98),
                    (1.524,.12,.107,.91),(1.525,.117,.104,.59),
                    (1.528,.118,.106,1.56),(1.529,.117,.105,1.04),
                    (1.536,.107,.099,1.21),(1.541,.099,.093,1.6),
                    (1.542,.094,.089,1.17),(1.539,.091,.085,.83),
                    (1.526,.087,.079,.53)]:
                ring=[]
                for j in range(80):
                    a=2*pi*j/80
                    fall=.013*max(0.,sin(a))**1.5
                    edge=1.+(.003 if j%2 else -.003)
                    ring.append(V((rx*cos(a)*edge,ry*sin(a)*edge,z-fall),
                                  tint(shirt,gain*(1.+.088*cos(40*a))),.25))
                rim.append(ring)
            for lo,hi in zip(rim,rim[1:]):
                for j in range(80):faces.append((lo[j-1],lo[j],hi[j],hi[j-1]))
            # The graphic and the hem distressing share the shirt texture.
            bridge=len(verts)
            headphones()
            for index in range(bridge,len(verts)):flow_coords[index]=(2.,0.)
        elif k==3:quarter_zip(cloth)
    end()

def sculpt_hand(x,s,closed,peace=False):
    hstart=len(verts)
    # Keep the middle of the grip at the existing animation target. In this
    # frame lateral distance is positive toward the back of either hand.
    open_hand=not closed
    mic=k==1 and s>0
    scale=[1.04,1.,.985,.992][k]
    def pt(u,y,z):
        return Vector((x+s*u*scale,.033+(y-.033)*scale,.782+(z-.782)*scale))
    def pigment(gain,flush):
        r,g,b,_=tint(skin,gain)
        return r,g*(1.-.12*flush),b*(1.-.08*flush),1.

    # Broad metacarpal arch thinning toward the little finger. Four low
    # tendon ridges converge at the wrist, continuous with the dorsal skin.
    spread=[.073,.047,.021,-.003]
    palm=[]
    for z,rx,ry,u0,y0,value in [
            (.738,.010,.029,.009,.04,.78),(.745,.017,.043,.009,.039,.89),
            (.756,.023,.049,.007,.037,1.),(.771,.026,.052,.006,.036,1.04),
            (.785,.029,.052,.004,.035,1.),(.797,.03,.05,.001,.034,1.),
            (.811,.029,.044,0.,.033,.98),(.819,.028,.041,0.,.032,.93),
            (.829,.03,.04,0.,.031,.95),(.845,.038,.045,0.,.029,.95),
            (.859,.033,.038,0.,.026,.88)]:
        ring=[]
        for i in range(28):
            a=i*2*pi/28
            outer=s*cos(a)
            y=y0+ry*math.copysign(abs(sin(a))**.83,sin(a))
            t=max(0.,min(1.,(z-.766)/.075))
            ridge=sum(bell(y,.032+(v-.032)*(1.-.43*t),.006)*bell(z,.784,.033) for v in spread)
            pad=bell(y,.060,.023)*bell(z,.798,.022)
            hollow=bell(z,.772,.020)*bell(y,.037,.027)
            u=u0+rx*math.copysign(abs(outer)**.81,outer)
            u+=max(0.,outer)*ridge*.003+min(0.,outer)*(.013*pad-.006*hollow)
            arch=.012*bell(y,-.018,.029)*bell(z,.746,.035)
            # A thumb mound, hollow palm and two oblique flexion creases.
            front=max(0.,-outer)
            lines=front*(bell(z,.772-.16*(y-.03),.0019)+.65*bell(z,.781+.21*y,.0018))
            u+=.0018*lines+.0029*ridge*max(0.,outer)
            if closed:
                across=bell(z,.767,.036)*max(0.,outer)
                u+=across*(.0099+.0049*ridge)
            dz=(.013+.03*(y-.033))*bell(z,.745,.029) if closed else 0.
            ring.append(V(pt(u,y,z+arch+dz),pigment(value+.093*ridge-.145*hollow-.24*lines,.64*pad),1.))
        palm.append(ring)
    stitch(palm)

    def digit(path,width,across):
        # Flattened finger sections widen over each bending joint and taper
        # to an oval pad. Transport the nail-facing direction around the curl.
        # Use the same spline parameter in both poses. Subdivide the
        # bend along its arc instead of faceting it across a single ring.
        centers=spline_samples([pt(*row[:3]) for row in path],2)
        widths=spline_samples([row[3] for row in path],2)
        gains=spline_samples([row[4] for row in path],2)
        last=len(path)-1
        rings=[]
        nails=[]
        for index,center in enumerate(centers):
            i=index/2.
            tangent=(centers[min(index+1,len(centers)-1)]-centers[max(index-1,0)]).normalized()
            dorsal=tangent.cross(across).normalized()
            across=dorsal.cross(tangent).normalized()
            radius=scale*width*max(.142,widths[index])
            # Distinct proximal and distal joints, with a narrower shaft
            # between the knuckles and a slightly longer middle finger.
            radius*=1.-.079*bell(i,3.54,.78)-.069*bell(i,6.86,.81)
            knuckle=bell(i,1.96,.64)+.9*bell(i,5.08,.61)+.51*bell(i,8.,.57)
            flexion=bell(i,4.65,.25)+.73*bell(i,7.63,.21)
            pleats=.62*bell(i,4.67,.16)+.78*bell(i,5.33,.18)+.51*bell(i,8.33,.16)
            ring=[]
            for j in range(10):
                a=j*pi/5
                side=math.copysign(abs(cos(a))**.9,cos(a))
                bend=math.copysign(abs(sin(a))**.84,sin(a))
                # Joint folds on the underside of the finger, a flatter
                # dorsal plane over the knuckle and a fuller fingertip.
                upper=max(0.,bend)
                pad=max(0.,-bend)
                joint=knuckle
                fold=flexion
                skin_fold=pleats*upper**3
                # The knuckles project on the thumb side of each ridge.
                # An occlusion gradient separates adjacent curled fingers.
                ridge=joint*upper**2*bell(side,.104,.54)
                fold*=pad**1.32
                height=.94-.038*skin_fold if bend>0. else 1.01-.114*fold
                v=center+radius*(side*across+dorsal*(bend*height+.132*ridge))
                contact=abs(side)**5*(.82 if i<9 else .38)
                shade=gains[index]*(.954+.086*bend-.27*fold+.104*ridge-.32*contact-.265*skin_fold)
                ring.append(V(v,pigment(shade,.34+.52*joint+.25*pad),1.))
            rings.append(ring)
            if last-4<=i<last and index%2==0:
                i=int(i)
                # A thin curved nail bed has a warm cuticle and pale free edge.
                fraction=[.32,.644,.667,.52][i-last+4]
                col=["bb7366","e69788","eeb19c","f0d5c2"][i-last+4]
                arc=[]
                for j in range(-3,4):
                    u=fraction*j/3
                    n=.93*(1.-abs(u)**(2/.84))**.42
                    p=center+radius*across*u+dorsal*(n*radius+.00055)
                    arc.append(V(p,tint(col,1.035-.42*u*u),1.))
                nails.append(arc)
        stitch(rings)
        for lo,hi in zip(nails,nails[1:]):
            for j in range(6):faces.append((lo[j],hi[j],hi[j+1],lo[j+1]))

    for j,y in enumerate(spread):
        # The little finger sits higher, the middle knuckle projects the most.
        base=[.755,.751,.754,.763][j]
        r=[.012,.0123,.0116,.0104][j]
        if open_hand or (peace and j<2):
            # A loose cascade of bent fingers. The proximal phalanx of the
            # index leads, while the last two curl back beneath the palm.
            out=[.014,.003,-.008,-.021][j]
            ends=[.676,.665,.674,.696]
            curl=[.013,.023,.031,.037][j]
            reach=ends[j]
            if peace:
                # Fan the first two fingers from the knuckles. The other
                # digits and thumb keep their curled grip, including nails.
                out=(.047,-.045)[j]
                reach=(.652,.642)[j]
                curl=.002
                r*=1.16
            path=[(.004,y*.76+.008,.781,1.45,.94),(.012,y*.91+.003,base+.008,1.31,1.04),
                  (.013,y,base,1.21,1.15),(.011,y+.11*out,base-.011,.98,1.),
                  (.009,y+.33*out,reach+.049,.90,.95),(.008,y+.42*out,reach+.042,1.01,1.09),
                  (.006,y+.53*out,reach+.035,.92,.99),(.004-.24*curl,y+.65*out,reach+.025,.84,.94),
                  (.002-.43*curl,y+.76*out,reach+.018,.90,1.06),(-.58*curl,y+.84*out,reach+.012,.78,.98),
                  (-.69*curl,y+.90*out,reach+.007,.78,1.01),(-.81*curl,y+.96*out,reach+.003,.75,1.02),
                  (-.95*curl,y+out,reach,.56,1.),(-curl,y+out,reach-.002,.18,.91)]
        else:
            # Knuckles stand proud of the dorsal plane around a cylindrical
            # grip. Their secondary joints turn under individually.
            z=.771+.245*y+(.0007,-.0041,-.002,.0032)[j] if mic else base+.028
            path=[(.007,y*.79+.007,z+.024,1.29,.95),(.020,y*.94+.002,z+.005,1.38,1.03),
                  (.029,y,z-.006,1.16,1.11),(.030,y,z-.018,.99,.98),
                  (.027,y,z-.030,.97,.94),(.021,y,z-.039,1.045,1.12),
                  (.012,y,z-.044,.94,1.),(-.001,y,z-.044,.91,.97),
                  (-.013,y,z-.041,.94,1.08),(-.021,y,z-.036,.85,.99),
                  (-.026,y,z-.028,.85,.99),(-.028,y,z-.019,.8,1.03),
                  (-.029,y,z-.012,.66,.95),(-.028,y,z-.008,.20,.90)]
        if closed and not mic and not (peace and j<2):
            # Pull the finger pads against the heel of the hand. The thumb
            # crosses the curled index and middle fingers in a closed grip.
            # The last phalanx folds into the palm. Equal spacing along its
            # upper surface keeps the nail the same length as on an open hand.
            path[7:]=[(-.004,y,z-.042,.98,.95),(-.016,y,z-.033,.96,1.07),
                      (-.020,y,z-.025,.89,.99),(-.020,y,z-.020,.87,1.01),
                      (-.019,y,z-.016,.82,1.02),(-.0175,y,z-.013,.61,.99),
                      (-.016,y,z-.011,.21,.92)]
            path=[(u,.034+.948*(y0-.034),z0,w*1.065,c) for u,y0,z0,w,c in path]
        elif mic:
            path[8:]=[(-.018,y,z-.038,.95,1.04),(-.026,y,z-.026,.85,.98),
                      (-.028,y,z-.021,.84,.99),(-.029,y,z-.016,.8,1.03),
                      (-.029,y,z-.012,.66,.95),(-.028,y,z-.008,.2,.9)]
        if closed:
            # Let the middle knuckle lead. Stack the little finger closer
            # to the palm, preserving the cylinder touched by the fingertips.
            stagger=(.0009,.0044,.001,-.0042)[j]
            path=[(u+stagger*bell(m,3.,2.6),a,z1-.66*stagger*bell(m,5.,2.9),w,c)
                  for m,(u,a,z1,w,c) in enumerate(path)]
        digit(path,r,Vector((0,s,0)))

    if open_hand:
        thumb=[(-.010,.052,.812,1.63,.95),(-.023,.065,.805,1.5,.96),
               (-.033,.079,.795,1.31,1.),(-.040,.087,.786,1.24,1.05),
               (-.047,.095,.777,1.04,.96),(-.053,.099,.772,1.07,1.08),
               (-.059,.102,.767,.91,.95),(-.065,.104,.764,.94,1.),
               (-.071,.105,.762,.89,1.04),(-.076,.105,.761,.68,1.),
               (-.080,.105,.761,.18,.92)]
        cross=Vector((-.25*s,0.,s))
    else:
        thumb=[(-.008,.055,.818,1.45,.96),(-.017,.069,.806,1.52,.95),
               (-.024,.081,.796,1.39,1.),(-.034,.085,.785,1.18,1.05),
               (-.040,.082,.775,1.08,.99),(-.044,.074,.764,1.04,1.08),
               (-.046,.066,.756,.95,.96),(-.046,.059,.751,.93,1.),
               (-.045,.052,.747,.91,1.02),(-.044,.046,.745,.65,1.),
               (-.042,.042,.744,.18,.96)]
        cross=Vector((0.,-s,-s*.5))
    if not open_hand:
        thumb=[(u*(.91 if mic else .8),v,z,w,c) for u,v,z,w,c in thumb]
    digit(thumb,.0135,cross)
    if hasattr(drape,"hand"):drape.hand(k,s,closed,verts,cols,hstart)

def forearm_end(x,s):
    # Both poses use the same topology, including each nail and thumb joint.
    # Keep the wrist fixed so the motion layer still owns the grip position.
    if __name__!="__main__" or (k==1 and s==1):
        sculpt_hand(x,s,True)
        end()
        return
    v0,f0=len(verts),len(faces)
    sculpt_hand(x,s,True)
    grip=verts[v0:]
    del verts[v0:],families[v0:],flow_coords[v0:],cols[v0*4:],faces[f0:]
    if k==0 and s>0:
        sculpt_hand(x,s,True,peace=True)
        peace=verts[v0:]
        del verts[v0:],families[v0:],flow_coords[v0:],cols[v0*4:],faces[f0:]
    sculpt_hand(x,s,False)
    assert len(verts)-v0==len(grip)
    obj=end()
    obj.shape_key_add(name="Basis",from_mix=False)
    key=obj.shape_key_add(name="Grip",from_mix=False)
    for i,point in enumerate(grip):key.data[v0+i].co=proportions.contour(k,part_name,point)
    if k==0 and s>0:
        assert len(peace)==len(grip)
        key=obj.shape_key_add(name="Peace",from_mix=False)
        for i,point in enumerate(peace):key.data[v0+i].co=proportions.contour(k,part_name,point)

def limbs(s,key):
    x=s*[.281,.249,.247,.247][k];b=s*.04
    start=(x,0,1.417)
    elbow=(x+b,-.017,1.117)
    begin("Arm"+key,start,"Torso")
    if k==0:deltoid(x,b,s)
    else:
        arm=skin if k==2 else shirt
        if k==2:
            oval_mesh(skin,interleave([(z,r,r*1.044,x+b*offset,y) for z,r,offset,y in [
                (1.055,.009,1.,-.017),(1.076,.041,1.,-.017),(1.096,.055,1.,-.017),
                (1.117,.059,1.,-.017),(1.155,.061,.95,-.01),(1.186,.069,.90,.002),
                (1.221,.074,.84,.007),(1.253,.07,.72,.002)]],.010),24,
                lambda a,z:(1.+.073*bell(z,1.196,.04)*sin(4*a),0.,1.+.061*cos(4*a)))

        y=1.205 if k==2 else 1.106
        profile=[(y,.096,.096,x+b,-.006,.69),(y+.015,.102,.099,x+b,-.006,1.07),(y+.033,.096,.094,x+b,-.009)]
        if k!=2:profile+=[(z,.093,.094,x+b,-.009) for z in [1.163,1.182,1.201,1.225,1.244]]
        profile+=[(1.263,.097,.106,x+.67*b,0),(1.292,.095,.103,x+.55*b,0),
                  (1.323,.096,.099,x+.46*b,0),(1.354,.098,.098,x+.37*b,0),
                  (1.388,.104,.106,x+.09*b,0),(1.422,.101,.104,x-.18*b,0),
                  (1.45,.094,.096,x-.46*b,0),(1.47,.083,.087,x-.83*b,0),
                  (1.487,.061,.067,x-1.16*b,0),(1.498,.032,.039,x-1.51*b,0)]
        profile=interleave(profile,.011)
        oval_mesh(shirt,profile,36,sleeve)
        def cloth_point(row,a,lift):
            z,w,d,x0,y0=row[:5]
            r,h,_=sleeve(a,z)
            return (x0+(w*r+lift)*cos(a),y0+(d*r+lift)*sin(a),z+h)
        # A folded welt and topstitch follow the grain over the shoulder.
        for angle in [-pi/2+s*.25,pi/2-s*.49]:
            seam=[]
            for row in profile:
                theta=angle+(-1 if angle>0 else 1)*s*.36*bell(row[0],1.489,.084)
                if row[0]<1.248 and angle>0:continue
                seam.append(cloth_point(row,theta,.0014))
            tube(tint(shirt,.52),seam,.0031,5)
            tube(tint(shirt,2.12),[(u+.003*s,v,h) for u,v,h in seam],.0016,5)
        if k==2:
            # The torn hem has a loose thread and broken stitching above it.
            for index,shade in [(1,.55),(2,2.4),(4,1.7)]:
                row=profile[index]
                curve=[cloth_point(row,j*pi/18,.002) for j in range(37)]
                tube(tint(shirt,shade),curve,.004 if index==1 else .0018,6)
            for j in [1,4,6,7,11,13,19,26,28,30,32]:
                px,py,pz=cloth_point(profile[0],j*pi/18,.0015)
                tube(tint(shirt,1.92),[(px,py,pz+.004),(px+s*.002,py+.002,pz-.007),
                    (px-.004*s,py-.003,pz-.011-.009*sin(3*j)**2)],[.0025,.0014,.0003],5)
    end()
    x+=b
    begin("Fore"+key,elbow,"Arm"+key)
    # Forearm and wrist meet the articulated hand below the cuff.
    c=skin if k in [0,2] else shirt
    r=[.085,.081,.057,.077][k]
    if k==0:forearm(x,s)
    else:

        if k==2:
            oval_mesh(c,interleave([(z,w,d,x,y) for z,w,d,y in [(.819,.022,.03,.032),(.837,.033,.041,.030),(.86,.04,.046,.026),(.929,.046,.05,.012),(.979,.057,.059,.002),(1.024,.064,.065,-.004),(1.053,.061,.063,-.009),(1.098,.056,.058,-.015),(1.132,.055,.057,-.017),(1.149,.045,.046,-.017),(1.172,.012,.01,-.017)]],.010),24,lambda a,z:(1.+.05*bell(z,1.02,.064)*cos(4*a),0.,1.+.046*cos(4*a)))
        else:
            oval_mesh(c,[(z,r*w,r*w*1.03,x,.19*(1.02-z)) for z,w in [(.872,.73),(.891,.85),(.91,1.07),(.927,1.13),(.944,1.1),(.961,1.02),(.978,1.05),(.995,1.13),(1.012,1.12),(1.029,1.11),(1.046,1.09),(1.063,1.12),(1.08,1.11),(1.097,1.14),(1.114,1.06),(1.14,.91)]],36,sleeve)
            band(tint(shirt,.73),x,.026,.865,.061,.067,.08)
            for j in range(26):
                a=j*pi/13
                u,v=x+.061*cos(a),.026+.067*sin(a)
                tube(tint(shirt,1.65),[(u,v,.83),(u,v,.897)],.0022,5)
            for z in [.833,.891]:band(tint(shirt,1.46),x,.026,z,.063,.069,.004)
    forearm_end(x,s)
    if k==1 and s==1:
        begin("Mic",(x,.03,.78),"Fore"+key)
        tube(ink,[(x,-.064,.751),(x,.172,.809)],[.014,.022],14)
        center=Vector((x,.187,.813))
        axis=Vector((0,1,.246)).normalized()
        hardware(center,axis,[(-.071,.019,ink,0),(-.068,.023,chrome,1),(-.061,.023,blue,0),
            (-.057,.024,white,1),(-.054,.026,ink,0),(-.048,.026,"393d59",1),
            (-.037,.037,ink,0),(-.035,.037,chrome,1)],24)
        ball("363e56",center,(.043,.054,.043),(.241,0,0),n=24,m=14)
        # A pair of wire spirals across the grille meet under the centre band.
        up=Vector((0,-axis.z,axis.y))
        for i in range(14):
            for sign in [-1,1]:
                path=[]
                for j in range(17):
                    theta=(j-8)*.173
                    a=i*pi/7+sign*theta
                    radial=cos(a)*Vector((1,0,0))+sin(a)*up
                    path.append(center+axis*(.0545*sin(theta))+radial*(.0434*cos(theta)))
                tube("99a7c0",path,.00093,4)
        hardware(center,axis,[(-.006,.043,ink,0),(-.005,.046,chrome,1),
                (.003,.046,"3e4667",1),(.006,.044,ink,0)],24)
        end()

def legs(s,key):
    x=s*(.114 if k==0 else .103)
    begin("Thigh"+key,(x,0,.956),"Root")
    hip=[.141,.115,.125,.109][k]
    if k==0:quad(x,s)
    else:
        trouser(x,s,hip,True)
    end()
    begin("Shin"+key,(x,.015,.516),"Thigh"+key)
    if k==0:
        def gastrocnemius(a,z):
            # Heel tendon splits into two heads as it rises through the calf.
            f=sin(a)
            t=cos(a)*s
            ridge=bell(z,.37,.061)
            r=ridge*(.116*bell(t,.47,.33)+.106*bell(t,-.53,.28)-.044*bell(t,.0,.135))*max(0.,-f)
            r+=.047*bell(z,.31,.115)*bell(f,.98,.22)
            outer=bell(t,.878,.147)*bell(z,.352,.079)
            shin=bell(t,.013,.167)*max(0.,f)*bell(z,.385,.109)
            r+=.087*outer+.044*shin+.035*ridge
            patella=bell(z,.517,.033)*bell(t,.0,.54)*max(f,0.)
            r+=.075*patella
            return 1.+.6*r,.0,1.+.7*r-.071*bell(z,.463,.019)+.09*patella
        oval_mesh(skin,interleave([(z,w,d,x,y) for z,w,d,y in [
            (.149,.049,.063,-.009),(.238,.06,.07,-.019),(.273,.065,.075,-.018),(.305,.076,.083,-.019),
            (.338,.085,.092,-.018),(.36,.091,.095,-.018),(.381,.093,.096,-.013),(.394,.092,.095,-.009),
            (.414,.086,.091,-.004),(.433,.081,.088,.005),(.462,.081,.086,.011),(.485,.086,.087,.015),
            (.516,.09,.09,.015),(.539,.086,.087,.015),(.559,.079,.078,.015),(.582,.058,.06,.015),
            (.596,.041,.041,.015),(.605,.01,.01,.015)]],.010),34,gastrocnemius)
        oval_mesh(white,[(z,w,d,x,-.012) for z,w,d in [(.117,.063,.073),(.168,.064,.076),(.187,.068,.081),(.202,.065,.079),(.215,.071,.084),(.23,.066,.081),(.262,.071,.084),(.271,.07,.084)]],52,lambda a,z:(1.+.017*cos(24*a),.003*sin(3*a),1.+.16*cos(24*a)))
        band(white,x,-.012,.265,.072,.085,.011)
        band(ink,x,-.012,.252,.072,.086,.006)
        band(orange,x,-.012,.241,.072,.084,.01)
    else:
        trouser(x,s,hip,False)
    end()
    begin("Foot"+key,(x,0,.096),"Shin"+key)
    sneaker(x,s)
    end()

def sneaker(x,s):
    # Stations along the last, from heel to toe. Width, sweep and vamp
    # height are shared by the upper, stitched overlays, laces and sole.
    shell=[white,"e91b3a","272330","f5ede9"][k]
    guard=["dfdbe2","c41332","3c333e","d7d2d1"][k]
    trim=["272433","86132c","151622","96959f"][k]
    accent=[orange,"fff1de","ded0b9","fffaf7"][k]
    lace=[white,white,"d6b589",white][k]
    tread=["282336","9d132d","362a31","958e91"][k]
    foam=["fff8ed","fff4de","c19569","fdf4e6"][k]
    last=[(-.11,.012,.089),(-.104,.037,.128),(-.088,.061,.141),(-.063,.073,.146),
          (-.032,.075,.144),(.001,.072,.14),(.034,.069,.144),(.059,.07,.146),
          (.082,.074,.139),(.105,.078,.119),(.128,.081,.104),(.153,.083,.092),
          (.177,.081,.088),(.198,.072,.086),(.215,.057,.081),(.226,.036,.074),(.231,.01,.066)]
    def station(y):
        for (a,w,h),(b,v,g) in zip(last,last[1:]):
            if y<=b:
                f=(y-a)/(b-a)
                return w+(v-w)*f,h+(g-h)*f
        return last[-1][1:]
    def roll(y):
        # Heel bevel, arch relief, and the upsweep of the forefoot.
        return .011*max(0,(-y-.067)/.043)**2+.007*bell(y,.04,.039)+.023*max(0,(y-.154)/.077)**2
    def centre(y):return x+s*(.004*bell(y,.049,.055)-.009*bell(y,.227,.051))
    def welt(y):
        return .041+.009*bell(y,-.067,.077)+.77*roll(y)+[.002,0,.002,-.003][k]
    def upper(d,y,t,lift=0):
        w,h=station(y)
        z=welt(y)-.005
        return (centre(y)+d*(w+lift)*sin(t*pi*.5)**.79,y,z+(h-z+lift)*cos(t*pi*.5)**.76)
    def fabric(rows,colour,reverse=False,tag=0.):
        previous=None
        for row in rows:
            ids=[V(p,colour,tag) for p in row]
            if previous:
                for j in range(1,len(ids)):
                    face=(previous[j-1],previous[j],ids[j],ids[j-1])
                    faces.append(face[::-1] if reverse else face)
            previous=ids
    # A layered rocker sole. Colour changes at the groove above the rubber.
    rings=[]
    for f,b,c in [(.94,0,tread),(1.026,.10,tread),(1.044,.215,tread),
                  (1.023,.25,tint(foam,.55)),(1.052,.31,foam),(1.069,.52,foam),
                  (1.042,.91,foam),(1.014,1.,tint(foam,.89)),(.928,1.04,foam)]:
        ring=[]
        for d in (1,-1):
            for y,w,h in last[::d]:
                z=.007+roll(y)
                ring.append(V((centre(y)+d*w*f,.05+(y-.05)*(1.+(f-1.)*.28),z+b*(welt(y)-z)),c,0.))
        rings.append(ring)
    stitch(rings)
    for d in (-1,1):
        for i,y in enumerate([-.08,-.045,-.01,.028,.066,.104,.142,.175,.202]):
            w,h=station(y)
            t=.41*w
            z=0 if i in (1,2,5,6) else roll(y)
            rub=orange if k==0 and ((d==s and i in (1,4,5)) or i==8) else tread
            loft(rub,[(z,t*.92,.012,centre(y)+d*w*.49,y),
                      (z+.012,t,.016,centre(y)+d*w*.49,y)],7,.46)
    rings=[]
    for y,w,h in last:
        ring=[V(upper(1 if j>0 else -1,y,abs(j)/8),shell,.25 if k in (0,2) else 0.) for j in range(-8,9)]
        rings.append(ring)
    stitch(rings)
    # Suede toe and heel counters, contrasting quarter panels and eyestays.
    for d in (-1,1):
        edge=[]
        rows=[]
        for y,w,h in last:
            t=.89-.42*bell(y,-.092,.063)-.41*bell(y,.223,.04)
            if y>=.215 or y<-.104:t=0
            edge.append(upper(d,y,t,.003))
            rows.append([upper(d,y,t+(1-t)*f,.0035) for f in (1.,.75,.5,.25,0.)])
        fabric(rows,guard,d>0)
        tube(tint(guard,.52),edge,.0018,5)
        def applique(table,dye,height):
            rows=[[upper(d,y,a+(b-a)*j/4,height) for j in range(5)] for y,a,b in table]
            fabric(rows,dye,d<0)
        # Each shoe has a different cut and colour break on its side.
        applique([(-.087,.32,.65),(-.054,.54,.84),(-.016,.64,.91),
                  (.029,.45,.86),(.062,.25,.73),(.09,.23,.54),(.127,.33,.42)],trim,.005)
        cuts=[
            [(-.094,.49,.56),(-.06,.64,.8),(-.014,.73,.9),(.024,.65,.75),(.071,.38,.4)],
            [(-.064,.63,.66),(-.025,.65,.82),(.004,.56,.86),(.041,.41,.72),(.071,.4,.43)],
            [(-.073,.58,.64),(-.045,.68,.76),(.002,.72,.86),(.027,.65,.81),(.061,.38,.61),(.08,.35,.4)],
            [(-.081,.58,.62),(-.058,.64,.76),(-.011,.7,.84),(.047,.45,.55),(.075,.35,.39)]]
        applique(cuts[k],accent,.008)
        applique([(.051,.17,.48),(.073,.18,.49),(.105,.17,.45),
                  (.13,.17,.43),(.159,.194,.46),(.178,.29,.37)],trim if k in (0,2) else guard,.007)
        tube(accent,[upper(d,y,t,.008) for y,t in [(.061,.46),(.106,.45),(.13,.43),(.158,.46),(.178,.37)]],.002,5)
        # Inset heel cushioning.
        path=[(centre(y)+d*station(y)[0]*1.066,y,welt(y)-.013) for y in (-.086,-.066,-.036,-.008,.013)]
        tube(trim if k==0 else tint(foam,.62),path,[.001,.005,.006,.004,.001],6)
    # Padded topline dips beneath the ankle bones.
    rim=[]
    for j in range(23):
        a=2*pi*j/22
        rim.append((x+.068*cos(a),-.013+.086*sin(a),.144-.016*cos(a)**2+.004*sin(a)))
    tube(trim,rim,.011,7)
    tube(guard,[(u,v,z+.008) for u,v,z in rim],.006,5)
    # Heel pull loop with bar tacks, visible from the chase camera.
    pull=[(-.102,.065),(-.114,.086),(-.111,.122),(-.118,.16),(-.113,.169),(-.101,.17),(-.094,.143)]
    for d in (-1,1):
        fabric([[(x+j*.014,y+d*.003,z) for j in (-1,1)] for y,z in pull],accent if k in (0,1) else trim,d>0)
        tube(trim,[(x+d*.014,y,z) for y,z in pull],.0035,5)
    for z in (.087,.098):
        tube(guard,[(x-.014,-.117,z),(x+.014,-.117,z)],.002,5)
    # Puffed tongue. Anchor eyelets and crossed cords to the same surface
    # to keep them above the leather through the steep curve of the instep.
    def tongue(y,t):
        w,h=station(y)
        extra=bell(y,.07,.021)*(.031 if k==0 else .022)
        return (centre(y)+t*.043,y,h+.008+extra-.014*t*t)
    rows=[[tongue(y,j/4) for j in range(-4,5)] for y in (.059,.068,.078,.092,.105,.119,.132,.149,.162,.172)]
    fabric(rows,["4c4755","a21b34","211e26","b0a9aa"][k],tag=.25)
    tube(trim,rows[0],.005,5)
    for d in (-1,1):tube(trim,[r[0 if d<0 else -1] for r in rows],.004,5)
    tube(accent,[tongue(.073,j*.23) for j in range(-2,3)],.007,6)
    ys=[.084,.103,.124,.143,.162]
    for d in (-1,1):
        for i,y in enumerate(ys):
            u,v,z=tongue(y,d*.97)
            loft(trim,[(z-.011,.009,.009,u,v),(z+.002,.009,.009,u,v),
                       (z+.003,.006,.006,u,v)],7)
            if i==4:continue
            path=[]
            for j in range(7):
                f=j/6
                u,v,z=tongue(y+f*(ys[i+1]-y),d*(1.-2*f))
                path.append((u,v,z+.003+(.013 if d>0 else .004)*sin(pi*f)))
            tube(lace,path,.0051,6)
    tube(lace,[tongue(.164,j*.25) for j in range(-4,5)],.005,6)

def laptop():
    begin("Laptop",(0,.361,1.152),"Torso")
    def plate(center,rotation,w,d,r,levels):
        # Thin radiused aluminium shells. The bevel catches a line of light
        # on the edge nearest the camera as the character turns.
        rings=[]
        for z,inset,color in levels:
            ring=[]
            for i,(sx,sy) in enumerate([(1,1),(-1,1),(-1,-1),(1,-1)]):
                for n in range(6):
                    a=(i+n/5)*pi/2
                    x=(w-r)*sx+(r-inset)*cos(a)
                    y=(d-r)*sy+(r-inset)*sin(a)
                    ring.append(V(center+rotation@Vector((x,y,z)),color,.125))
            rings.append(ring)
        stitch(rings)
    flat=Euler((0,0,0)).to_matrix()
    deck=Vector((0,.347,1.125))
    plate(deck,flat,.222,.134,.021,[(-.012,.007,"464864"),(-.01,.002,"696e8d"),
        (-.006,0,chrome),(.006,0,"747e97"),(.011,.005,"9eabbe"),(.011,.018,"687897")])
    cube("24283b",(0,.357,1.138),(.202,.071,.004))
    plate(deck+Vector((0,-.092,.012)),flat,.062,.032,.006,[(0,0,"394560"),(.0015,.002,"8894a7")])
    for j in range(4):
        for i in range(12):
            cube("455372",((i-5.5)*.032,.314+j*.03,1.144),(.014,.012,.003))
    for s in (-1,1):
        tube("3e4c68",[(s*.119,.477,1.129),(s*.19,.477,1.129)],.013,14)
        for j in range(6):
            cube(ink,(s*.221,.32+.016*j,1.125),(.0016,.004,.003))
    hinge_start=len(verts)
    center=Vector((0,.523,1.257))
    lid=Euler((pi/2-.31,0,0)).to_matrix()
    def screen(x,y,z):return center+lid@Vector((x,y,z))
    plate(center,lid,.221,.141,.019,[(-.012,.009,"303958"),(-.012,.006,"434d71"),
        (-.01,.001,"8998b2"),(-.006,0,chrome),(.007,0,"404865"),(.01,.003,"141933")])
    plate(screen(0,0,.0103),lid,.205,.126,.008,[(0,0,"28e7dd"),(.001,.003,"112844")])
    for j in range(8):
        w=.056+.076*(.5+.5*cos(12*j+2))
        cube(["0dd5db","6096c3","fbda93"][j%3],screen(w-.185+.013*(j%3),.09-.024*j,.012),(w,.001,.004),-.31)
    # Inset terminal badge on the back, matched to his helper's cyan lights.
    hardware(center,lid@Vector((0,0,-1)),[(.011,.046,"192643",0),(.013,.045,chrome,1),
        (.014,.042,"0c142e",0),(.014,.039,"27dcdb",1),(.014,.036,"132135",0)],32)
    tube("73fff3",[screen(.021,v,-.015) if v else screen(.005,0,-.015)
                    for v in [.014,0.,-.014]],.004,8)
    tube("73fff3",[screen(-.001,-.012,-.015),screen(-.022,-.012,-.015)],.0037,8)
    for s in (-1,1):
        tube("61748d",[screen(s*.164,-.121,-.012),screen(s*.198,-.121,-.012)],.002)
        ball("4dffdf",screen(s*.153,-.121,-.012),(.003,.002,.003))
    for i in range(hinge_start,len(verts)):flow_coords[i]=(6.,0.)
    end()

def bugs():
    begin("Flies",(0,1e-4,1.562),"Root")
    for j in range(5):
        t=2*pi*j/5
        x=.434*cos(t);y=.434*sin(t);z=1.536+.238*sin(j*4)
        ball(ink,(x,y,z),(.011,.021,.012),n=7,m=5)
        for s in [-1,1]:
            ball("cefaee",(x+s*.015,y-.011,z+.012),(.011,.018,.004),(.18,s*-.45,s*.3),8,5)
            ball("cafa25",(x+s*.006,y+.013,z),(.005,.006,.005),n=7,m=4)
    end()

if __name__ == "__main__":
    for k in range(4):
        if os.environ.get("CAST_ONLY") and int(os.environ["CAST_ONLY"])!=k:continue
        random.seed(250+k)

        # Classic palette, photo wardrobe and graphic varsity colourways.
        orange=("ff6119","554b52","ff4a17")[route]
        blue=("1947d1","47658b","4131be")[route]
        shirt=[("362e42","272732","182441")[route],blue,
               ("2e2a3b","353437","232337")[route],("24253e","243b33","22243b")[route]][k]
        pants=[("ff6119","373941","253256")[route],
               ("436095","7590ae","334272")[route],("495868","526276","374159")[route],
               ("30324b","33363c","222638")[route]][k]
        if k==0:
            orange="ff621e" if route==1 else "ff5414"
            pants="ed5218" if route==1 else "ff5414"
        wardrobe=wardrobe_material(k)
        complexion=wardrobe_material(k,True)
        design=portrait_module(k)
        design.skin=skin=design.SKIN
        design.hair=hair=design.HAIR
        collection=bpy.data.collections.new(["Dylan J","Iggy","Braeden","Dylan M"][k])
        scene.collection.children.link(collection)
        rig=bpy.data.objects.new("Body"+str(k),None)
        collection.objects.link(rig)
        rig.empty_display_size=.08
        parts={"Root":rig};pivots={"Root":Vector((0,0,0))}
        torso();face()
        for s,key in [(-1,"L"),(1,"R")]:
            legs(s,key)
            limbs(s,key)
        if k==2:bugs()
        if k==3:laptop()
        proportions.set_pivots(k,parts)
        stiffness=[1.015,1.084,.998,.992][k]
        rig.scale=([.927 if route==1 else .972,.874,.888,.849][k],stiffness,stiffness)
        bpy.ops.object.select_all(action='DESELECT')
        for name,obj in parts.items():
            obj.name="Rig%d%s"%(k,name)
            obj.select_set(True)
        bpy.context.view_layer.objects.active=rig
        bpy.ops.export_scene.gltf(filepath=str(OUT/f"actor{k}.glb"),export_format='GLB',use_selection=True,export_animations=False,export_yup=True,export_vertex_color='ACTIVE',export_texcoords=True)
        # Stage non-exported lineup in the editable Blender file.
        rig.location.x=1.95-1.30*k
        rig.rotation_euler[2]=[.09,.07,-.07,-.13][k]
        parts["ArmL"].rotation_euler[1]=.155
        parts["ArmR"].rotation_euler[1]=-.155
        if k==3:
            for side in ("R","L"):
                parts["Arm"+side].rotation_euler[1]=.055 if side=="R" else -.055
                parts["Arm"+side].rotation_euler[0]=.15
                parts["Fore"+side].rotation_euler[0]=1.50
        if k==1:
            parts["ForeR"].rotation_euler[0]=1.84
            parts["ForeL"].rotation_euler[0]=.24
        if k==0:
            parts["ArmR"].rotation_euler[1]=-.26
            parts["ArmL"].rotation_euler[1]=.25
            parts["ForeR"].rotation_euler[0]=.24
            parts["ForeL"].rotation_euler[0]=.4
        if k==2:
            parts["ForeL"].rotation_euler[0]=.11
            parts["ForeR"].rotation_euler[0]=.18
    def look(obj,p):
        obj.rotation_euler=(Vector(p)-obj.location).to_track_quat('-Z','Y').to_euler()
    def lighting(position,power,tone):
        bpy.ops.object.light_add(type='AREA',location=position)
        light=bpy.context.object
        light.data.energy=power
        light.data.color=tone
        light.data.shape='DISK'
        light.data.size=4
        look(light,(0,0,1))
    lighting((3,4,5),490,(1.0,.92,.80))
    lighting((-4,2,4),285,(.65,.82,1))
    lighting((0,-2,4),590,(1,.67,.35))
    bpy.ops.object.camera_add(location=(0,9,1.75))
    scene.camera=bpy.context.object
    look(scene.camera,(0,0,1.16))
    scene.camera.data.type='ORTHO'
    scene.camera.data.ortho_scale=5.3
    bpy.context.preferences.filepaths.save_version=0
    if not os.environ.get("CAST_ONLY"):
        bpy.ops.wm.save_as_mainfile(filepath=str(OUT/"Cast.blend"))
    if os.getenv("CAST_CHECK"):
        scene.render.engine="CYCLES"
        scene.cycles.samples=3
        scene.cycles.use_denoising=True
        scene.render.filepath="/private/tmp/aepuah-cast-inspection.png"
        bpy.ops.render.render(write_still=True)
        scene.camera.location=(1.85,-9,2.8)
        look(scene.camera,(0,0,1.16))
        scene.render.filepath="/private/tmp/aepuah-cast-back.png"
        bpy.ops.render.render(write_still=True)
