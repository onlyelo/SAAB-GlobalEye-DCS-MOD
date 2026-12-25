# etape 3, 2026-12-24T10:53:18.007Z

import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
q=O["REF_FUSELAGE_LISSE"];T=BVHTree.FromPolygons([q.matrix_world@v.co for v in q.data.vertices],[p.vertices for p in q.data.polygons])
m=O["DESSOUS_PLANCHE"].data;bm=bmesh.new();bm.from_mesh(m);vu=set();dl=[]
for v0 in list(bm.verts):
    if v0 in vu: continue
    L=[v0];vu.add(v0);C=[]
    while L:
        v=L.pop();C.append(v)
        for e in v.link_edges:
            w=e.other_vert(v)
            if w not in vu: vu.add(w);L.append(w)
    if min(v.co.x for v in C)>12.8: dl+=C
print("retire",len(dl));bmesh.ops.delete(bm,geom=dl,context='VERTS')
c=Vector((12.86,0,-.1));P=[]
for i in range(48):
    a=2*math.pi*i/48;d=Vector((0,math.cos(a),math.sin(a)));h=T.ray_cast(c,d);P.append(bm.verts.new(c+d*(h[3]-.035)))
f=bm.faces.new(P);f.material_index=1
if f.normal.x>0: f.normal_flip()
bm.normal_update()
if f.normal.x>0: f.normal_flip()
bm.to_mesh(m);bm.free();m.update()
def ctrl(rentre):
    for col in("COCKPIT_0","CABINE_0"):
        for o in D.collections[col].all_objects:
            k=0;mx=-9;W=o.matrix_world;Wi=W.inverted()
            for v in o.data.vertices:
                p=W@v.co;c,n,i,d=T.find_nearest(p);u=c-Vector((c.x,0,0));u=n if n.dot(u)>0 else -n;s=(p-c).dot(u)
                if s>-.006:
                    k+=1;mx=max(mx,s)
                    if rentre and s<.05: v.co=Wi@(p-u*(s+.014))
            if k: print(o.name,k,"/",len(o.data.vertices),"max",round(mx,3))
ctrl(False)

