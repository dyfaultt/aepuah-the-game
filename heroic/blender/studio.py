"""Pose and light the editable cast in Blender. Run on a generated Cast.blend.
blender -b Cast.blend -P studio.py -- poses.json Studio.blend [preview_directory]
The pose data is captured after GLB export by tools/sculpt_pose.gd. The original
sculpt, animation targets and all four rigid hierarchies remain editable.
"""
import bpy, json, sys, math
from pathlib import Path
from mathutils import Vector, Quaternion
from math import exp

def smooth(a,b,x):
    w=min(1.,max(0.,(x-a)/(b-a)))
    return w*w*(3.-2.*w)

def unit(q):
    q=Quaternion(q).normalized()
    if q.w<0.:q.negate()
    return q

def mix(q,t):
    return Quaternion((1.-t+t*q.w,t*q.x,t*q.y,t*q.z)).normalized()

down=Vector((0.,0.,-1.))
def finish_joint(actor,slot,key):
    """A posed corrective shape mirrors the game's bending and flexion
    without changing the actual bind mesh or losing the grip shape key."""
    obj=actor[key]
    arm=key.startswith(('Arm','Fore'))
    leg=key.startswith(('Thigh','Shin'))
    lower=key.startswith(('Fore','Shin'))
    if not (arm or leg or key=='Torso'):return
    if not obj.data.shape_keys:obj.shape_key_add(name="Basis",from_mix=False)
    pose=obj.shape_key_add(name="Studio pose",from_mix=False)
    if not lower:mount=unit(obj.rotation_quaternion).inverted()
    if key!='Torso':
        child=actor[('Fore' if arm else 'Shin')+key[-1]]
        pivot=Vector() if lower else child.location.copy()
        q=unit(child.rotation_quaternion)
        twist=Quaternion((q.w,0.,0.,q.z)).normalized()
        swing=q@twist.inverted()
        axis=Vector((swing.y,-swing.x,0.))
        strength=axis.length
        outer=axis.normalized()
        side=Vector((outer.y,-outer.x,0.))
        if lower:swing.invert()
        limb=q@down
        effort=smooth(-.94,.47,limb.z)
        direction=Vector((limb.x,limb.y,0.)).normalized()
    for i,v in enumerate(obj.data.vertices):
        p=v.co.copy()
        if not lower:
            if key=='Torso':
                keep=1.-smooth(-.048,.211,p.z)
            elif arm:
                h=p.z+.3315
                if .042<h<.279:
                    center=Vector((pivot.x,pivot.y,0.))*(1.-smooth(.02,.35,h))
                    radial=(Vector((p.x,p.y,0.))-center).normalized()
                    lobe=smooth(-.31,.95,direction.dot(radial))
                    belly=exp(-((h-.168-.014*effort)/.055)**2)*smooth(.042,.093,h)*smooth(.279,.232,h)
                    rise=(.025,.002,.003,.002)[slot]*effort*belly
                    p+=rise*(radial*(.12+.51*lobe)+direction*.47*lobe)
                    if slot==0:
                        p.z+=.012*belly*lobe*effort
                        t=(h-.104)/.043
                        p-=.012*effort*exp(-t*t)*smooth(.042,.076,h)*radial*smooth(-.49,.85,direction.dot(radial))
                keep=.50*smooth(-.058,.124,p.z) if slot==0 else .48*smooth(-.098,.086,p.z)
            else:keep=.91*smooth(-.173,.003,p.z)
            if keep>.001:p=mix(mount,keep)@p
        if key!='Torso' and q.w<.99998:
            local=p-pivot
            h=-local.z if lower else local.z
            radius=.159 if leg else .133
            reach=.241 if slot==0 and arm else .193
            if h<radius or (lower and arm and h<reach):
                across=outer.dot(local)/(.073 if leg else .053)
                bone=smooth(-.73,.82,across)
                width=radius+((.087 if leg else .071)-radius)*bone
                extent=1.-smooth(-width,width,h)
                edge=1.-smooth(0.,.062 if leg else .043,abs(h))
                contact=1.-smooth(-.76,-.15,across)
                local+=outer*(strength*edge*(.002*bone-.006*contact))
                local+=side*(side.dot(local)*edge*strength*.032)
                if lower:
                    drift=.143*max(0.,h) if slot==0 else .047*smooth(.01,.24,h)
                    center=Vector((0.,0. if leg else drift,0.))
                    u=smooth(.009,reach,h)
                    if arm and slot==0:
                        u=.43*u+.57*min(1.,max(0.,h/reach))
                        half=mix(twist,.5)
                        roll=mix(half,2.*u) if u<.5 else half@mix(half,2.*u-1.)
                    else:roll=mix(twist,u)
                    local=roll@(local-center)+twist@center
                local=mix(swing,extent)@local
                if lower:local=twist.inverted()@local
                p=pivot+local
        pose.data[i].co=p
    pose.value=1.

def shoulders(actor):
    """Blend the normal field on the two sides of the deltoid insertion,
    evaluated on the posed surface as in the real-time material."""
    deps=bpy.context.evaluated_depsgraph_get()
    for key in ('Torso','ArmL','ArmR'):
        obj=actor[key]
        target=obj.evaluated_get(deps).data
        mesh=obj.data
        xform=actor['Torso'].matrix_world.inverted()@obj.matrix_world
        rotation=xform.to_quaternion().inverted()
        tags=mesh.uv_layers['Weave']
        normals=[]
        for loop in mesh.loops:
            v=target.vertices[loop.vertex_index]
            n=target.corner_normals[loop.index].vector.copy()
            if tags.data[loop.index].uv.x>.875:
                p=xform@v.co
                a=abs(p.x)
                f=smooth(.133,.182,a)*smooth(.302,.242,a)*smooth(.361,.424,p.z)*smooth(.595,.55,p.z)
                if f>.00001:
                    field=Vector(((p.x-math.copysign(.192,p.x))*.54,p.y-.004,(p.z-.426)*1.07))
                    n=n.lerp(rotation@field.normalized(),.86*f).normalized()
            normals.append(n)
        mesh.normals_split_custom_set(normals)

def expression(obj,slot):
    """Make the runtime facial targets available as native sliders. The
    exported game mesh keeps its packed UV animation data untouched."""
    uv=obj.data.uv_layers.get("Comb")
    if not uv:return
    obj.shape_key_add(name='Basis',from_mix=False)
    lips=obj.shape_key_add(name='Relax smile',from_mix=False)
    blink=obj.shape_key_add(name='Blink',from_mix=False)
    cheeks=obj.shape_key_add(name='Raise cheeks',from_mix=False)
    visited=set()
    for loop in obj.data.loops:
        i=loop.vertex_index
        if i in visited:continue
        visited.add(i)
        u,v=uv.data[loop.index].uv
        tag=obj.data.uv_layers["Weave"].data[loop.index].uv.x
        if 8.<u<12. and (tag>.875 or tag<.031 or (.73<tag<.77 and obj.data.vertices[i].co.z<.099 and obj.data.vertices[i].co.y>.041)):
            lips.data[i].co+=Vector((0.,10.-u,1.-v))/64.
        elif u<-.0004 and (tag>.875 or tag<.031):
            blink.data[i].co+=Vector((0.,v-1.,u))/64.
        elif abs(u-4.)<.01 and .031<tag<.095:
            blink.data[i].co.y-=.012
        x,y,z=obj.data.vertices[i].co
        if .024<z<.135 and y>.026:
            a=abs(x)
            pad=smooth(.011,.041,a)*smooth(.089,.057,a)*smooth(.026,.067,y)
            low=smooth(.026,.071,z)*smooth(.131,.088,z)
            corner=smooth(.024,.05,z)*smooth(.092,.062,z)
            eye=smooth(.086,.105,z)*smooth(.123,.106,z)
            apple=.0011*smooth(.064,.085,z)*smooth(.107,.092,z) if slot==0 else 0.
            lift=(.95,.63,.70,.39)[slot]*pad
            cheeks.data[i].co+=lift*Vector((math.copysign(.0021*corner+.00074*low,x),
                                .0027*low+.63*apple,.0029*low+.0013*corner+.00075*eye+apple))
    lips.value=(.18,.05,.06,.37)[slot]
    cheeks.value=smooth(.83,.12,lips.value)

def material(name,roughness,specular,subsurface=0.,sheen=0.,bump=0.):
    shader=bpy.data.materials.new(name)
    shader.use_nodes=True
    nodes=shader.node_tree.nodes
    link=shader.node_tree.links.new
    pbr=nodes.get("Principled BSDF")
    tint=nodes.new('ShaderNodeVertexColor')
    tint.layer_name="Tint"
    tint.location=(-435,340)
    link(tint.outputs['Color'],pbr.inputs["Base Color"])
    pbr.inputs["Roughness"].default_value=roughness
    pbr.inputs["Specular IOR Level"].default_value=specular
    pbr.inputs["Sheen Weight"].default_value=sheen
    pbr.inputs["Subsurface Weight"].default_value=subsurface
    pbr.inputs["Subsurface Scale"].default_value=.0036
    if name=='Iris and tear film':
        pbr.inputs["Coat Weight"].default_value= .056
        pbr.inputs["Coat Roughness"].default_value=.21
    if name=='Brushed hardware':pbr.inputs["Metallic"].default_value=.68
    if name=='Hair':
        pbr.inputs['Anisotropic'].default_value=.39
    if bump:
        # Object-space image projection also works on the palm and head meshes
        # where the two game UV sets carry pose targets and material IDs.
        coords=nodes.new('ShaderNodeTexCoord')
        coords.location=(-1360,-40)
        size=nodes.new('ShaderNodeVectorMath')
        size.operation='SCALE'
        size.location=(-1160,-40)
        size.inputs['Scale'].default_value=10.2 if name=='Skin' else 6.55
        link(coords.outputs['Object'],size.inputs[0])
        def tile(image,row):
            tex=nodes.new("ShaderNodeTexImage")
            tex.location=(-940,row)
            tex.image=image
            tex.projection='BOX'
            tex.projection_blend=.4
            link(size.outputs[0],tex.inputs['Vector'])
            split=nodes.new("ShaderNodeSeparateXYZ")
            split.location=(-580,row)
            link(tex.outputs[0],split.inputs[0])
            return split.outputs[{'Skin':2,'Denim':1}.get(name,0)]
        surface=nodes.new("ShaderNodeBump")
        surface.location=(-230,0)
        surface.inputs['Strength'].default_value=bump
        surface.inputs['Distance'].default_value=.00047
        link(tile(height,0),surface.inputs['Height'])
        link(surface.outputs['Normal'],pbr.inputs['Normal'])
        if name!='Hair':
            rough=nodes.new("ShaderNodeMapRange")
            rough.location=(-270,-240)
            rough.inputs[3].default_value=roughness-.048
            rough.inputs[4].default_value=roughness+.048
            link(tile(dye,-395),rough.inputs[0])
            link(rough.outputs[0],pbr.inputs['Roughness'])
    return shader

def materials():
    global height,dye
    def load_map(key):
        folder=Path(__file__).resolve().parents[1]/"runtime"/"fibres"
        img=bpy.data.images.load(str(folder/(key+'.png')))
        img.colorspace_settings.name='Non-Color'
        img.alpha_mode='CHANNEL_PACKED'
        img.pack()
        return img
    height,dye=load_map('height'),load_map('pigment')
    import numpy as np
    slots=[material("Trim",.53,.24),material("Iris and tear film",.29,.20),
           material("Brushed hardware",.274,.46),material("Cotton and canvas",.78,.19,sheen=.022,bump=.52),
           material("Denim",.84,.17,sheen=.051,bump=.42),material("Hair",.545,.26,sheen=.008,bump=.108),
           material("Skin",.64,.17,subsurface=.042,bump=.094)]
    for obj in bpy.data.objects:
        if obj.type!='MESH':continue
        mesh=obj.data
        tags=mesh.uv_layers.get('Weave')
        if tags is None:continue
        uv=np.empty(len(mesh.loops)*2,dtype=np.float32)
        tags.data.foreach_get('uv',uv)
        indices=np.empty(len(mesh.polygons),dtype=np.int32)
        mesh.polygons.foreach_get('loop_start',indices)
        code=np.digitize(uv[indices*2],[.031,.095,.18,.375,.625,.875]).astype(np.int32)
        shirt=mesh.materials[0] if mesh.materials[0].name.startswith('Shirt_') else None
        head=mesh.materials[0] if mesh.materials[0].name.startswith('Complexion_') else None
        mesh.materials.clear()
        for m in slots:mesh.materials.append(m)
        if head:
            mesh.materials.append(head)
            code[uv[indices*2]>.875]=len(slots)
            pbr=head.node_tree.nodes.get('Principled BSDF')
            pbr.inputs["Roughness"].default_value=.64
            pbr.inputs["Subsurface Weight"].default_value=.04
            pbr.inputs["Subsurface Scale"].default_value=.0036
        if shirt:
            mesh.materials.append(shirt)
            code[np.abs(uv[indices*2]-.28)<.01]=len(slots)
            nodes=shirt.node_tree.nodes
            base=nodes.get('Principled BSDF')
            tex=next(n for n in nodes if n.type=='TEX_IMAGE')
            nodes.active=tex
            bump=nodes.new('ShaderNodeBump')
            bump.location=(-275,-40)
            bump.inputs['Strength'].default_value=.24
            bump.inputs['Distance'].default_value=.00058
            shirt.node_tree.links.new(tex.outputs[0],bump.inputs['Height'])
            shirt.node_tree.links.new(bump.outputs[0],base.inputs['Normal'])
            base.inputs['Roughness'].default_value=.81
        mesh.polygons.foreach_set('material_index',code)

def point(ob,target):
    ob.rotation_euler=(Vector(target)-ob.location).to_track_quat('-Z','Y').to_euler()

def camera(name,where,target,focal):
    data=bpy.data.cameras.new(name)
    data.lens=focal
    data.clip_start=.015
    ob=bpy.data.objects.new(name,data)
    studio.objects.link(ob)
    ob.location=where
    point(ob,target)
    return ob

def softbox(name,xyz,focus,color,power,size):
    data=bpy.data.lights.new(name,type='AREA')
    data.energy=power
    data.color=color
    data.shape='DISK'
    data.size=size
    ob=bpy.data.objects.new(name,data)
    studio.objects.link(ob)
    ob.location=xyz
    point(ob,focus)
    return ob

def turntable(rigs,names):
    """Use native keyframes so the file plays with Python disabled.
    Keep the product pose for the still cameras on the first frame."""
    scene.frame_start=1
    scene.frame_end=192
    scene.render.fps=24
    for label,frame in (('Front',1),('Left',49),('Back',97),('Right',145)):
        scene.timeline_markers.new(label,frame=frame)
    for slot,(actor,name) in enumerate(zip(rigs,names)):
        root=actor['Root']
        axis=bpy.data.objects.new(name+' • turntable',None)
        studio.objects.link(axis)
        axis.empty_display_type='CIRCLE'
        axis.empty_display_size=.27
        axis.location=(root.location.x,root.location.y,-.012)
        root.parent=axis
        root.location-=axis.location
        for frame,angle in ((1,0.),(193,2.*math.pi)):
            axis.rotation_euler.z=angle
            axis.keyframe_insert(data_path="rotation_euler",index=2,frame=frame)
        for curve in axis.animation_data.action.fcurves:
            for pt in curve.keyframe_points:pt.interpolation='LINEAR'
        keys=actor['Head'].data.shape_keys.key_blocks
        grin=.042 if slot==0 else .035
        for frame in (1,193):
            keys["Blink"].value=grin
            keys["Blink"].keyframe_insert(data_path="value",frame=frame)
        for center in (16+slot*7,124+slot*8):
            for offset,value in ((-3,0.),(0,1.),(1,.98),(4,0.)):
                keys["Blink"].value=value if value or center>65 else .32*grin
                keys["Blink"].keyframe_insert(data_path="value",frame=center+offset)
        smile=keys["Relax smile"]
        start=smile.value
        for frame,value in ((1,start),(44,1.),(107,.86),(152,.3),(174,1.),(193,start)):
            smile.value=value
            smile.keyframe_insert(data_path="value",frame=frame)
            keys["Raise cheeks"].value=smooth(.83,.12,value)
            keys["Raise cheeks"].keyframe_insert(data_path="value",frame=frame)
    scene.frame_set(1)

def staging():
    for ob in list(scene.objects):
        if ob.type in ('LIGHT','CAMERA'):bpy.data.objects.remove(ob,do_unlink=True)
    rigs=[]
    names=('Dylan J','Iggy','Braeden','Dylan M')
    for slot,pose in enumerate(poses):
        prefix='Rig%d'%slot
        actor={obj.name[len(prefix):]:obj for obj in scene.objects if obj.name.startswith(prefix)}
        for key,obj in actor.items():
            if key=="Mic":continue  # local prop, attached directly to the hand
            data=pose[key]
            obj.rotation_mode='QUATERNION'
            obj.rotation_quaternion=data['rot']
            obj.location=data['pos']
            if key!='Root':obj.scale=data['scale']
            if 'grip' in data:obj.data.shape_keys.key_blocks['Grip'].value=data['grip']
        root=actor['Root']
        frame=Quaternion((0,0,1),[.18,.09,-.14,-.28][slot])
        root.location=Vector((1.374-.916*slot,[0.,.047,.048,.0][slot],0.))+frame@Vector(pose['Body']['pos'])
        root.rotation_quaternion=frame@Quaternion(pose['Body']['rot'])@root.rotation_quaternion
        for key in actor:finish_joint(actor,slot,key)
        expression(actor['Head'],slot)
        rigs.append(actor)
    bpy.context.view_layer.update()
    # Fit the plinth to the load-bearing shoe. The toe of the other
    # foot can lift naturally without the figure hovering over its shadow.
    for actor in rigs:
        floor=min((ob.matrix_world@v.co).z for name,ob in actor.items()
                  if name.startswith("Foot") for v in ob.data.vertices)
        actor["Root"].location.z-=floor+.012
    bpy.context.view_layer.update()
    shoulders(rigs[0])
    # Tracked head cameras are easy to use from Blender's Outliner. They
    # share the same lens, preserving differences between the silhouettes.
    for slot,actor in enumerate(rigs):
        target=actor['Head'].matrix_world@Vector((0.,.01,.084))
        camera(names[slot]+" • portrait",target+Vector((-.035,1.19,.016)),target,76.)
    turntable(rigs,names)
    softbox("Key • high right",(3.45,2.93,4.92),(0.,0.,1.27),(1.,.827,.685),555.,2.55)
    softbox("Fill • cool",(-3.4,2.96,2.80),(0.,0.,1.3),(.60,.725,1.),152.,3.25)
    softbox("Rim • left",(-3.15,-1.80,3.64),(0.,0.,1.29),(.464,.709,1.),465.,1.6)
    softbox("Rim • shoulder",(2.47,-1.92,3.0),(0.,0.,1.33),(1.,.65,.42),284.,1.85)
    softbox("Catchlight",(0,3.97,2.31),(0.,0.,1.66),(.87,.912,1.),47.,.68)
    # Smooth sweep behind the feet for contact shadows.
    path=[(8.,-.012),(-1.5,-.012)]
    for i in range(1,25):
        a=i*math.pi/48
        path.append((-1.5-1.4*math.sin(a),1.388-1.4*math.cos(a)))
    path.append((-2.9,9.))
    mesh=bpy.data.meshes.new('Sweep')
    mesh.from_pydata([(x,y,z) for y,z in path for x in (-16.,16.)],[],
                     [(j,j+2,j+3,j+1) for j in range(0,len(path)*2-2,2)])
    mesh.polygons.foreach_set('use_smooth',[True]*len(mesh.polygons))
    studio.objects.link(bpy.data.objects.new('Cyclorama',mesh))
    paint=bpy.data.materials.new('Ultramarine slate')
    paint.use_nodes=True
    pbr=paint.node_tree.nodes.get('Principled BSDF')
    pbr.inputs["Base Color"].default_value=(.012,.035,.096,1.)
    pbr.inputs["Roughness"].default_value=.87
    mesh.materials.append(paint)
    scene.world.color=(.046,.062,.106)
    scene.camera=camera('Cast • full length',(0.,7.17,1.28),(0.,0.,.994),55.)
    camera('Cast • waist up',(.04,6.8,1.56),(0.,0.,1.396),54.)
    scene.render.engine='CYCLES'
    scene.cycles.samples=40
    scene.cycles.use_denoising=True
    scene.cycles.max_bounces=4
    scene.cycles.diffuse_bounces=2
    scene.render.resolution_x,scene.render.resolution_y=2304,1296
    scene.render.resolution_percentage=100
    scene.render.image_settings.file_format='JPEG'
    scene.render.image_settings.quality=98
    scene.view_settings.view_transform='AgX'
    scene.view_settings.look='AgX - Medium High Contrast'
    scene.view_settings.exposure=-.89
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type=='VIEW_3D':
                area.spaces.active.region_3d.view_perspective='CAMERA'
                area.spaces.active.overlay.show_overlays=False
                area.spaces.active.shading.type='MATERIAL'
                area.spaces.active.shading.show_cavity=True
    scene.render.filepath="//frames/Cast-"
    bpy.ops.object.select_all(action='DESELECT')

def render(path):
    scene.render.filepath=str(path)
    bpy.ops.render.render(write_still=True)

if __name__=='__main__':
    args=sys.argv[sys.argv.index('--')+1:]
    poses=json.loads(Path(args[0]).read_text())
    scene=bpy.context.scene
    studio=bpy.data.collections.new('Portrait studio')
    scene.collection.children.link(studio)
    materials()
    staging()
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(args[1]).resolve()))
    if len(args)>2:
        folder=Path(args[2])
        folder.mkdir(exist_ok=True,parents=True)
        scene.cycles.samples=int(args[3]) if len(args)>3 else 6
        scene.render.resolution_percentage=int(args[4]) if len(args)>4 else 62
        render(folder/'Cast.jpg')
        scene.camera=bpy.data.objects['Cast • waist up']
        scene.render.resolution_x,scene.render.resolution_y=3168,990
        render(folder/'Waist.jpg')

        scene.render.resolution_x,scene.render.resolution_y=1280,1280
        for i,camera_name in enumerate(() if len(args)>5 and args[5]=='wide' else ('Dylan J','Iggy','Braeden','Dylan M')):
            scene.camera=bpy.data.objects[camera_name+' • portrait']
            render(folder/(str(i)+'-portrait.jpg'))
