# etape 3, 2026-12-24T11:32:43.674Z
import bpy,bmesh
from mathutils import Vector
D=bpy.data;O=D.objects
o=O["PLANCHE_BORD"];bm=bmesh.new();bm.from_mesh(o.data);k=0;vu=set()
for v in bm.verts:
    if v in vu: continue
    L=[v];vu.add(v)
    for w in L:
        for e in w.link_edges:
            x=e.other_vert(w)
            if x not in vu: vu.add(x);L.append(x)
    P=[w.co for w in L]
    if len(L)==56 and max(abs(p.y) for p in P)>.95 and max(p.z for p in P)-min(p.z for p in P)>.3:
        s=1 if P[0].y>0 else -1;n=Vector((-.7865,-.5927*s,.1736)).normalized()
        for w in L:
            d=n.dot(w.co)
            if abs(w.co.y)>.93 and w.co.z>.25: w.co+=n*((-9.7785+(d+9.7551)*(.022/.0124))-d);k+=1
bm.to_mesh(o.data);bm.free();o.data.update();print("coin redresse",k)
for l,s in(("G",1),("D",-1)):
    n=Vector((-.7865,-.5927*s,.1736)).normalized();u=(Vector((0,0,1))-n*n.z).normalized()
    for i in range(1,5): q=O["CK_LAT_%s_%d"%(l,i)];q.location-=u*.175
print(O["CK_LAT_D_1"].location[:])
vl=bpy.context.view_layer;bpy.ops.wm.save_mainfile()
for o in vl.objects: o.select_set(False)
for c in("LOD_0_300","COCKPIT_0","CABINE_0"):
    for o in D.collections[c].all_objects:
        if o.name in vl.objects: o.select_set(True)
