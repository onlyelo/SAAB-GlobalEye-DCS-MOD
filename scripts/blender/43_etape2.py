# etape 2, 2026-12-24T10:23:28.775Z

import bpy
from mathutils import Quaternion,Vector
D=bpy.data
for o in D.objects:
    if "_z" in o:
        o.location=Vector(o["_z"]);o.rotation_quaternion=Quaternion();del o["_z"]
bpy.context.view_layer.update();bpy.ops.wm.save_mainfile()
L=D.collections["LOD_0_300"].all_objects
bad=[o.name for o in L if o.rotation_quaternion.angle>1e-6 or (Vector(o.scale)-Vector((1,1,1))).length>1e-6];print("transf.",bad)
tri=0
for o in L:
    if o.type=='MESH': o.data.calc_loop_triangles();tri+=len(o.data.loop_triangles)
print(len(L),"objets",tri,"triangles")
bpy.ops.object.select_all(action='DESELECT')
for o in L:
    o.hide_set(False);o.select_set(True)
bpy.ops.export_scene.gltf(filepath="D:\\DEVELOPPEMENT\\GLOBALEYE-DCS\\export\\globaleye.glb",export_format='GLB',use_selection=True,export_extras=True,export_animations=False,export_texcoords=False)
bpy.ops.object.select_all(action='DESELECT')

