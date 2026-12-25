# consoles et train avant, 2026-12-24T15:58:11.122Z
import bpy
from mathutils import Vector,kdtree
D=bpy.data;O=D.objects
ref=D.meshes["CONSOLE_AVANT"];k=kdtree.KDTree(len(ref.polygons))
for p in ref.polygons: k.insert(p.center,p.index)
k.balance();X=O["CONSOLE_1"].location
MN=[m.name for m in ref.materials];st={};pire=0
def pose(m,noms):
    us=[]
    for n in noms:
        if n not in us: us.append(n)
    m.materials.clear()
    for n in us: m.materials.append(D.materials[n])
    for p,n in zip(m.polygons,noms): p.material_index=us.index(n)
    m.update()
for o in list(O):
    if not o.name.startswith(("CB_OP1_","AFF_OP_")) or (o.name.startswith("AFF") and not o.name.endswith("_1")): continue
    m=o.data;s=m.name[3:]
    if s in("LUM_ECRAN","ALIM") or m.name in st: continue
    n=len(m.polygons)
    if n in(13,18): noms=["INT_BOUTON"]*12+["INT_TOUCHES"]+["INT_GRAVURE"]*(n-13)
    else:
        noms=[]
        for p in m.polygons:
            c,i,d=k.find(p.center+o.location-X)
            if d>1e-4: noms.append("INT_GRAVURE")
            else: noms.append(MN[ref.polygons[i].material_index])
    pose(m,noms);st[m.name]=sorted(set(noms))
print(st)
m=D.meshes["OP_ALIM"]
for l in m.loops:
    c=m.vertices[l.vertex_index].co;m.uv_layers[0].data[l.index].uv=(c.x/.2,c.z/.2)
print([p.name for p in O["CB_OP1_ALIM"].data.materials])
bpy.ops.wm.save_mainfile()
