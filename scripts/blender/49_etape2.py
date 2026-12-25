# etape 2, 2026-12-24T10:29:21.626Z

import bpy,bmesh
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
k=O["KARMAN"];src=D.meshes["KARMAN_FIN"]
S={p.index for p in src.polygons if p.normal.z>.2 and -1.85<p.center.x+k.location.x<-.4 and .8<abs(p.center.y+k.location.y)<1.95}
t=BVHTree.FromPolygons([v.co for v in src.vertices],[p.vertices for p in src.polygons])
bm=bmesh.new();bm.from_mesh(k.data);n0=len(bm.faces)
dl=[f for f in bm.faces if f.normal.z>.1 and t.find_nearest(f.calc_center_median())[2] in S]
bmesh.ops.delete(bm,geom=dl,context='FACES');vm={}
for i in S:
    p=src.polygons[i];vs=[]
    for j in p.vertices:
        if j not in vm: vm[j]=bm.verts.new(src.vertices[j].co)
        vs.append(vm[j])
    f=bm.faces.new(vs);f.smooth=True;f.material_index=p.material_index
bmesh.ops.remove_doubles(bm,verts=[v for v in bm.verts if v.is_boundary],dist=.0008)
print(k.location,len(S),"retire",len(dl),n0,len(bm.faces))
bm.to_mesh(k.data);bm.free();k.data.update()
a=O["AILE_G_INT"];bm=bmesh.new();bm.from_mesh(a.data);M=a.matrix_world
for e in bm.edges:
    if e.is_boundary:
        p,q=[M@v.co for v in e.verts]
        if max(p.z,q.z)>-1.12 and -1.4<min(p.x,q.x) and max(p.x,q.x)<-.8 and 1.0<p.y<2.2: print([round(c,3) for c in p],[round(c,3) for c in q],[round(c,2) for c in e.link_faces[0].normal])
bm.free()

