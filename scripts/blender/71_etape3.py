# etape 3, 2026-12-24T10:52:47.716Z

import bpy,math
from mathutils import Quaternion,Vector
D=bpy.data;O=D.objects
O["CK_VISEUR_BRAS"]["deg"]=64.
for o in O:
    if "cmd" in o and "axe" in o: o.rotation_mode='QUATERNION';o.rotation_quaternion=(1,0,0,0)
bpy.context.view_layer.update()
# noms de maillages en double / verification
bpy.ops.object.select_all(action='DESELECT');n=0;t=0
for c in("LOD_0_300","COCKPIT_0","CABINE_0"):
    for o in D.collections[c].all_objects:
        o.hide_set(False);o.select_set(True);n+=1
        if o.type=='MESH': t+=sum(len(p.vertices)-2 for p in o.data.polygons)
bpy.ops.wm.save_mainfile()
r=bpy.ops.export_scene.gltf(filepath="D:\\DEVELOPPEMENT\\GLOBALEYE-DCS\\export\\globaleye.glb",export_format='GLB',use_selection=True,export_extras=True,export_animations=False,export_texcoords=False)
print("BILAN",n,t,r)

