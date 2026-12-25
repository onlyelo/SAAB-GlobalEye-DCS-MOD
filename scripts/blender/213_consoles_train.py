# consoles et train avant, 2026-12-24T16:01:52.061Z
import bpy
D=bpy.data;O=D.objects;n=0
for me in D.meshes:
    if me.name.startswith("OP_") and len(me.polygons)==18:
        i=me.materials.find("INT_GRAVURE")
        if i>=0: me.materials[i]=D.materials["INT_JAUNE" if me.name in("OP_APPEL","OP_AUD_ALERTE") else "INT_VERT"];n+=1
for i in range(1,6): O["LUM_CONSOLE_%d"%i]["arg_lum"]=7013+100*i
print("temoins",n)
vl=bpy.context.view_layer
for o in O: o.select_set(False)
for c in("COCKPIT_0","CABINE_0","LOD_0_300","LUMIERES_EXT","LUMIERES_INT"):
    for o in D.collections[c].all_objects:
        o.hide_set(False);o.select_set(True)
bpy.ops.export_scene.gltf(filepath="D:\\DEVELOPPEMENT\\GLOBALEYE-DCS\\export\\globaleye.glb",export_format='GLB',use_selection=True,export_extras=True,export_animations=False,export_texcoords=True,export_image_format='NONE',export_lights=True)
for o in O: o.select_set(False)
bpy.ops.wm.save_mainfile()
