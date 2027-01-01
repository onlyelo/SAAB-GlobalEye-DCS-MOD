# Silhouette du GlobalEye vu de dessus, pour le symbole de notre avion sur la carte des postes arrière.
# logiciels/blender-4.5.18-windows-x64/blender.exe -b blender/globaleye.blend --python outils/silhouette/rendre.py   (n'enregistre rien dans le .blend)
import bpy, mathutils
s = bpy.context.scene
for c in bpy.context.view_layer.layer_collection.children:
    print("COL", c.name, c.exclude, c.hide_viewport, c.collection.hide_render, len(c.collection.all_objects))
lo, hi = [1e9]*3, [-1e9]*3
for o in s.objects:
    if o.type != "MESH" or o.hide_render or not o.visible_get(): continue
    b = [o.matrix_world @ mathutils.Vector(p) for p in o.bound_box]
    m = [max(abs(p[i]) for p in b) for i in range(3)]
    if max(m) > 22: print("GRAND", o.name, [round(x, 1) for x in m]); o.hide_render = True; continue
    for p in b:
        for i in range(3): lo[i], hi[i] = min(lo[i], p[i]), max(hi[i], p[i])
print("BOITE", lo, hi)
cam = bpy.data.objects.new("CAM_SIL", bpy.data.cameras.new("CAM_SIL")); s.collection.objects.link(cam)
cam.data.type, cam.data.ortho_scale = "ORTHO", 36
cam.data.clip_end = 500
cam.location = ((lo[0]+hi[0])/2, 0, 100)
s.camera = cam
s.render.engine = "BLENDER_WORKBENCH"
s.render.film_transparent = True
s.render.resolution_x = s.render.resolution_y = 1024; s.render.resolution_percentage = 100
s.render.image_settings.file_format = "PNG"; s.render.image_settings.color_mode = "RGBA"
import os
s.render.filepath = os.path.abspath("export/arriere/silhouette/dessus.png")
bpy.ops.render.render(write_still=True)
