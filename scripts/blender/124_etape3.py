# etape 3, 2026-12-24T11:59:09.285Z
import bpy,bmesh
from math import pi
from mathutils import Vector,Matrix
O=bpy.data.objects
o=O["CB_CASQUE_1"];me=o.data;bm=bmesh.new();bm.from_mesh(me)
# separer le crochet et l'ancien cable : garder arceau, coussins, micro (ilots), puis coucher le casque sur la table
T=(Matrix.Translation(Vector((4.62,.8615-.04,.02-.082)))@Matrix.Rotation(pi,4,'Z')).inverted()
seen=set();sup=[]
for v in bm.verts:
    if v.index in seen: continue
    pile=[v];il=[]
    seen.add(v.index)
    while pile:
        a=pile.pop();il.append(a)
        for e in a.link_edges:
            b=e.other_vert(a)
            if b.index not in seen: seen.add(b.index);pile.append(b)
    w=[T@q.co for q in il];y0=min([q.y for q in w]);x0=min([q.x for q in w]);x1=max([q.x for q in w]);z0=min([q.z for q in w]);z1=max([q.z for q in w])
    print(len(il),"x",round(x0,3),round(x1,3),"y",round(y0,3),"z",round(z0,3),round(z1,3))
    if (abs((x0+x1)/2)<.012 and x1-x0<.05 and z0>.03): sup+=il
print("retire",len(sup));bmesh.ops.delete(bm,geom=sup,context='VERTS')
N=Matrix.Translation(Vector((3.90,.455,-.131+.038)))@Matrix.Rotation(pi/2,4,'X')
bmesh.ops.transform(bm,matrix=N@T,verts=bm.verts);bm.to_mesh(me);bm.free()
print("z",min([q.co.z for q in me.vertices]),"y",max([q.co.y for q in me.vertices]))
sc=bpy.context.scene;n=0
for q in bpy.context.selected_objects: q.select_set(False)
vl=bpy.context.view_layer
for c in("COCKPIT_0","CABINE_0","LOD_0_300"):
    for q in bpy.data.collections[c].all_objects:
        if q.type=="MESH" and q.name in vl.objects: q.select_set(True);n+=1
print("selection",n)
bpy.ops.wm.save_mainfile()
bpy.ops.export_scene.gltf(filepath="D:\\DEVELOPPEMENT\\GLOBALEYE-DCS\\export\\globaleye.glb",export_format='GLB',use_selection=True,use_active_scene=True,export_extras=True,export_animations=False,export_texcoords=False)
