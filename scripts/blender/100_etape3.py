# etape 3, 2026-12-24T11:28:24.971Z
import bpy,bmesh
from mathutils import Vector
D=bpy.data;O=D.objects
bpy.context.view_layer.update()
def boucles(o):
    bm=bmesh.new();bm.from_mesh(o.data);M=o.matrix_world;E={e for e in bm.edges if e.is_boundary};vu=set();L=[]
    for e in E:
        if e in vu: continue
        I=[e];vu.add(e)
        for x in I:
            for v in x.verts:
                for y in v.link_edges:
                    if y in E and y not in vu: vu.add(y);I.append(y)
        p=[M@v.co for x in I for v in x.verts];L.append((len(I),[(round(min(q[i] for q in p),3),round(max(q[i] for q in p),3)) for i in range(3)]))
    bm.free();return L
for n in("CABINE_PILOTAGE","PAROI_POSTE"):
    print(n,[k.name for k in O[n].data.materials]);[print("  ",b) for b in boucles(O[n]) if b[1][2][1]>.3]
for c in("LOD_0_300","COCKPIT_0"):
    for o in D.collections[c].all_objects:
        if o.type!="MESH": continue
        w=[o.matrix_world@Vector(q) for q in o.bound_box];b=[(round(min(p[i] for p in w),2),round(max(p[i] for p in w),2)) for i in range(3)]
        if b[0][0]>10 and b[0][1]<13.2 and b[1][1]>.8 and b[2][1]>.35 and b[2][0]>-.2: print(o.name,b,[k.name for k in o.data.materials])
for n in("DETECTEUR_AR_G1","DETECTEUR_AR_G2"):
    o=O.get(n)
    if o: print(n,o.location[:],o.rotation_euler[:],o.dimensions[:],[k.name for k in o.data.materials],boucles(o),o.keys(),o.users_collection[0].name)
print([o.name for o in O if "DETECT" in o.name])
