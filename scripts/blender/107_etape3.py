# etape 3, 2026-12-24T11:31:31.214Z
import bpy
D=bpy.data
D.objects.remove(D.objects["CONTREMARCHE"])
o=D.objects["MARCHE_ARRIERE"]
for v in o.data.vertices:
    if (o.matrix_world@v.co).z<-.83: v.co.z-=.024
o.data.update()
bpy.ops.wm.save_mainfile()
