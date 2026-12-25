# Refait export/globaleye.glb a partir de blender/globaleye.blend
import bpy,os
def tous(c):
    r=list(c.objects)
    for k in c.children: r+=tous(k)
    return r
vl=bpy.context.view_layer
for o in vl.objects: o.select_set(False)
for c in("COCKPIT_0","CABINE_0","LOD_0_300","LUMIERES_EXT","LUMIERES_INT"):
    for o in tous(bpy.data.collections[c]):
        if o.name in vl.objects: o.hide_set(False);o.select_set(True)
f="D:\\DEVELOPPEMENT\\GLOBALEYE-DCS\\export\\globaleye"
bpy.ops.export_scene.gltf(filepath=f+"_neuf.glb",export_format='GLB',use_selection=True,export_extras=True,export_animations=False,export_texcoords=True,export_image_format='NONE',export_lights=True)
os.replace(f+"_neuf.glb",f+".glb");print("GLB",os.path.getsize(f+".glb"))
