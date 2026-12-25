# consoles et train avant, 2026-12-24T15:54:26.876Z
import bpy,bmesh
O=bpy.data.objects;o=O["JAMBE_AV"];M=o.matrix_world;I=M.inverted();im=[m.name for m in o.data.materials];bm=bmesh.new();bm.from_mesh(o.data)
for f in list(bm.faces):
    c=M@f.calc_center_median();n=M.to_3x3()@f.normal
    if len(f.verts)==4 and abs(c.y)>.122 and c.x>12.05 and all(len(e.link_faces)==1 for e in f.edges) and c.y*n.y<0:
        d=(.1251 if im[f.material_index]=="GE_ROUGE" else .1245)*(1 if c.y>0 else -1)
        for v in f.verts:
            p=M@v.co;p.y=d;v.co=I@p
        f.normal_flip()
bm.to_mesh(o.data);bm.free()
for i in range(1,6):
    c=O["CONSOLE_%d"%i];print(c.name,[round(x,3) for x in c.matrix_world.translation],[round(x,3) for x in c.rotation_euler],c.data.name,c.data.users,c.parent,[k.name for k in c.users_collection],[k.name for k in c.children])
c=O["CONSOLE_1"];me=c.data;print([m.name for m in me.materials],[u.name for u in me.uv_layers])
bm=bmesh.new();bm.from_mesh(me);vu=set();L=[]
for f in bm.faces:
    if f.index in vu: continue
    pile=[f];vu.add(f.index);il=[]
    while pile:
        a=pile.pop();il.append(a)
        for e in a.edges:
            for g in e.link_faces:
                if g.index not in vu: vu.add(g.index);pile.append(g)
    vs=[v.co for q in il for v in q.verts];lo=[min(v[k] for v in vs) for k in range(3)];hi=[max(v[k] for v in vs) for k in range(3)]
    L.append((len(il),[round((a+b)/2,3) for a,b in zip(lo,hi)],[round((b-a)*1000) for a,b in zip(lo,hi)],"/".join(sorted({me.materials[q.material_index].name.replace("INT_","") for q in il}))))
for x in sorted(L,key=lambda x:(-x[1][2]>.1,x[1][0])): print(*x)
bm.free()
print([(x.name,[round(v,3) for v in x.matrix_world.translation]) for x in O if x.name.startswith(("ECRAN_OP","CLAVIER_OP","CONSOLE","TRACKBALL","SOURIS","CB_LAMPE"))])
print([m.name for m in bpy.data.materials if m.name.startswith(("INT_","PL_CONS"))])
