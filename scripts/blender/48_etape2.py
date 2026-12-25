# etape 2, 2026-12-24T10:29:07.876Z

import bpy,bmesh,collections
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
k=O["KARMAN"];src=D.meshes["KARMAN_FIN"];M=k.matrix_world
t=BVHTree.FromPolygons([v.co for v in k.data.vertices],[p.vertices for p in k.data.polygons])
bm=bmesh.new();bm.from_mesh(k.data);n0=len(bm.faces);vm={}
for p in src.polygons:
    if p.normal.z<.2 or t.find_nearest(p.center)[3]<=.003: continue
    vs=[]
    for i in p.vertices:
        if i not in vm: vm[i]=bm.verts.new(src.vertices[i].co)
        vs.append(vm[i])
    f=bm.faces.new(vs);f.smooth=True;f.material_index=p.material_index
bmesh.ops.remove_doubles(bm,verts=[v for v in bm.verts if any(True for f in v.link_faces) and v.is_boundary],dist=.0008)
print("ajout",len(bm.faces)-n0)
bm.to_mesh(k.data);bm.free();k.data.update();bpy.context.view_layer.update()
dg=bpy.context.evaluated_depsgraph_get();sc=bpy.context.scene
for s,l in((1,"G"),(-1,"D")):
    c=collections.Counter();ex=[]
    for i in range(80):
        for j in range(80):
            x=-1.75+i*.0163;y=.12+j*.0232
            r=sc.ray_cast(dg,Vector((x,s*y,-.2)),Vector((0,0,-1)))
            if r[0]:
                c[r[4].name]+=1
                if "LOGEMENT" in r[4].name: ex.append((round(x,2),round(y,2),round(r[1].z,3)))
    print(l,c,ex[::8])

