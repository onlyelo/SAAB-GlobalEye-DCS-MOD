# consoles et train avant, 2026-12-24T15:50:27.752Z
import bpy,bmesh,math
from mathutils import Vector
O=bpy.data.objects
for n in("JAMBE_AV","CONTREFICHE_HAUT_AV","CONTREFICHE_BAS_AV","TRAPPE_AV_G","TRAPPE_PIVOT_AV_G","TRAPPE_PIVOT_AV_D"):
    o=O[n];print(n,[round(x,4) for x in o["axe"]],o["deg"],[round(x,3) for x in o["cles"]],[round(x,4) for x in o.matrix_world.translation],o.parent)
def ilots(n):
    o=O[n];M=o.matrix_world;bm=bmesh.new();bm.from_mesh(o.data);vu=set();print("==",n)
    for f in bm.faces:
        if f.index in vu: continue
        pile=[f];vu.add(f.index);il=[]
        while pile:
            a=pile.pop();il.append(a)
            for e in a.edges:
                for g in e.link_faces:
                    if g.index not in vu: vu.add(g.index);pile.append(g)
        vs=[M@v.co for q in il for v in q.verts];print(" ",len(il),[round(min(v[k] for v in vs),3) for k in range(3)],[round(max(v[k] for v in vs),3) for k in range(3)],sorted({o.data.materials[q.material_index].name for q in il}))
    bm.free()
ilots("TRAPPE_PIVOT_AV_G");ilots("LOGEMENT_AV")
for o in O:
    if o.type=="MESH":
        m=[x.name for x in o.data.materials if x]
        if "PEAU_FUS_AV" in m or "PEAU_NEZ" in m: print(o.name,len(o.data.polygons),m)
