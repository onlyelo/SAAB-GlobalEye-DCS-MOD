# consoles et train avant, 2026-12-24T15:45:25.021Z
import bpy,bmesh,math
from mathutils import Vector
D=bpy.data
def ilots(n,mini=0):
    o=D.objects[n];M=o.matrix_world;bm=bmesh.new();bm.from_mesh(o.data);bm.faces.ensure_lookup_table();vu=set();print("==",n,[round(x,3) for x in M.translation])
    R={}
    for f in bm.faces:
        if f.index in vu: continue
        pile=[f];vu.add(f.index);il=[]
        while pile:
            a=pile.pop();il.append(a)
            for e in a.edges:
                for g in e.link_faces:
                    if g.index not in vu: vu.add(g.index);pile.append(g)
        vs=[M@v.co for q in il for v in q.verts];lo=[round(min(v[k] for v in vs),3) for k in range(3)];hi=[round(max(v[k] for v in vs),3) for k in range(3)]
        print(" ",len(il),lo,hi,sorted({o.data.materials[q.material_index].name for q in il}))
    bm.free()
for n in("JAMBE_AV","DIRECTION_AV","TIGE_AV","COMPAS_HAUT_AV","COMPAS_BAS_AV","CONTREFICHE_BAS_AV","CONTREFICHE_HAUT_AV","PHARE_TRAIN_G","ROUE_AV_G"): ilots(n)
for o in D.objects:
    if o.type=="LIGHT" and "TRAIN" in o.name: print(o.name,o.parent.name if o.parent else None,[round(x,3) for x in o.matrix_world.translation],o.data.type)
o=D.objects["ROUE_AV_G"];c=o.matrix_world.translation
S={}
for p in o.data.polygons:
    m=o.data.materials[p.material_index].name
    for i in p.vertices:
        v=o.data.vertices[i].co;S.setdefault(m,set()).add((round(math.hypot(v.x,v.z),3),round(v.y,3)))
for m in S: print(m,len(S[m]),sorted(S[m])[:40],sorted(S[m])[-6:])
for n in("TRAPPE_PIVOT_AV_G","LOGEMENT_AV"):
    o=D.objects[n];print(n,[m.name for m in o.data.materials],[round(x,3) for x in o.matrix_world.translation])
print([(o.name,o.parent.name if o.parent else None) for o in D.objects if "PIVOT_AV" in o.name or (o.parent and o.parent.name in("JAMBE_AV","DIRECTION_AV","TIGE_AV"))])
