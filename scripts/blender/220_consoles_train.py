# consoles et train avant, 2026-12-24T16:47:02.022Z
import bpy
def tous(c):
    r=list(c.objects)
    for k in c.children: r+=tous(k)
    return r
for c in "GD":
    p=bpy.data.objects["PHARE_TRAIN_"+c];me=p.data;M=p.matrix_world;N=[m.name for m in me.materials];a,b=N.index("GE_PHARE"),N.index("GE_REFLECTEUR");cy=.0835 if c=="G" else -.0835;n=0
    for f in me.polygons:
        if f.material_index!=a: continue
        V=[M@me.vertices[i].co for i in f.vertices]
        if max(((v.y-cy)**2+(v.z+1.942)**2)**.5 for v in V)>.0112 or max(v.x for v in V)<12.0525:
            f.material_index=b;n+=1
    me.update();print(c,n,"reste ampoule",sum(1 for f in me.polygons if f.material_index==a))
vl=bpy.context.view_layer;act=vl.objects.active;sel=[o.name for o in vl.objects if o.select_get()]
for i in bpy.data.images:
    if i.name.startswith("GE_PHARE_col"): i.reload()
for o in vl.objects: o.select_set(False)
for c in("COCKPIT_0","CABINE_0","LOD_0_300","LUMIERES_EXT","LUMIERES_INT"):
    for o in tous(bpy.data.collections[c]):
        if o.name in vl.objects: o.select_set(True)
bpy.ops.export_scene.gltf(filepath="D:\\DEVELOPPEMENT\\GLOBALEYE-DCS\\export\\globaleye.glb",export_format='GLB',use_selection=True,export_extras=True,export_animations=False,export_texcoords=True,export_image_format='NONE',export_lights=True)
for o in vl.objects: o.select_set(o.name in sel)
vl.objects.active=act
bpy.ops.wm.save_mainfile()
