"""Build four numbered campus rookies with the playable cast's articulated hierarchy."""
from pathlib import Path
import bpy, importlib.util, os

here=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('aepuah_cast',here/'actors.py')
a=importlib.util.module_from_spec(spec)
spec.loader.exec_module(a)
loft,ball,band,tube,cube=a.loft,a.ball,a.band,a.tube,a.cube
ink,white,chrome=a.ink,a.white,a.chrome
spec=importlib.util.spec_from_file_location("rookie_kit",here/"rookie_kit.py")
kit=importlib.util.module_from_spec(spec)
spec.loader.exec_module(kit)
def helmet(c,n):
    a.begin("Head",(0,.01,1.566),"Torso")
    loft(ink,[(1.541,.083,.079),(1.57,.118,.125),(1.71,.168,.158),(1.819,.168,.151),(1.943,.071,.061)],16,.75)
    loft(c,[(1.564,.119,.128),(1.612,.149,.147),(1.709,.174,.17),(1.828,.174,.165),(1.901,.136,.132),(1.948,.061,.074),(1.954,.018,.026)],20,.78)
    loft(ink,[(1.65,.152,.119,0,.046),(1.686,.169,.137,0,.042),(1.798,.176,.138,0,.041),(1.824,.166,.143,0,.027)],24,.65)
    for s in [-1,1]:
        ball(white,(s*.062,.178,1.73),(.016,.007,.035),(0,0,s*.34))
        ball(ink,(s*.169,.0,1.724),(.025,.087,.083))
        ball(c,(s*.188,.0,1.724),(.019,.062,.058))
        # Follow each crown ring directly so that the stripes emerge
        # cleanly from beneath the brim, including on the rear panel.
        crest=[]
        for d in (1,-1):
            rows=[(1.823,.174,.165),(1.841,.167,.159),(1.87,.152,.146),
                  (1.901,.136,.132),(1.923,.105,.105),(1.942,.069,.081),
                  (1.948,.061,.074),(1.951,.039,.050)]
            for z,w,r in rows[::d]:
                dx=.033-.016*(z-1.821)/.13
                depth=r*max(0.,1.-(dx/w)**(2./.78))**.39
                crest.append((s*dx,d*(depth+.003),z+.003))
            if d==1:crest.append((s*.016,0.,1.958))
        if n in [5,6]:tube(white,crest,.0072,6)
    design.headwear(a,c)
    a.end()
for i,c in enumerate(['c51f49','159792','ecb629','7c4dd8']):
    idx=i+4
    if os.environ.get("CAST_ONLY") and int(os.environ["CAST_ONLY"])!=idx:continue
    style=["brim","ears","pom","crest"][i]
    info=importlib.util.spec_from_file_location(style,here/(style+".py"))
    design=importlib.util.module_from_spec(info)
    info.loader.exec_module(design)
    a.kit_detail=getattr(design,"detail",None)
    a.k=3
    a.shirt=c
    a.skin=ink
    a.pants=['362d4b','193449','29335c','24233e'][i]
    a.collection=bpy.data.collections.new("Rookie 0%d"%(i+5))
    a.scene.collection.children.link(a.collection)
    rig=bpy.data.objects.new("Rookie"+str(idx),None)
    a.collection.objects.link(rig)
    a.parts={"Root":rig};a.pivots={"Root":a.Vector((0,0,0))}
    kit.jersey(a,c,i+5);helmet(c,i+5)
    for side,key in [(-1,'L'),(1,'R')]:
        kit.limbs(a,side,key,c,a.pants)
    rig.scale=([.98,.9,.95,1.04][i],.97,1)
    bpy.ops.object.select_all(action="DESELECT")
    for key,obj in a.parts.items():
        obj.name='Rig%d%s'%(idx,key)
        obj.select_set(True)
    bpy.context.view_layer.objects.active=rig
    bpy.ops.export_scene.gltf(filepath=str(a.OUT/('actor%d.glb'%idx)),export_format='GLB',use_selection=True,export_animations=False,export_yup=True,export_vertex_color='ACTIVE')
    rig.location.x=1.95-1.3*i
bpy.context.preferences.filepaths.save_version=0
if not os.environ.get("CAST_ONLY"):bpy.ops.wm.save_as_mainfile(filepath=str(here/"Rookies.blend"))
