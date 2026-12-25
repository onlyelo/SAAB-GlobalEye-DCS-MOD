# etape 3, 2026-12-24T10:51:35.934Z

import bpy,bmesh,math
from mathutils import Vector,Quaternion
from mathutils.bvhtree import BVHTree
O=bpy.data.objects
o=O["ESCALIER_HAUT"];W=o.matrix_world.copy();Wi=W.inverted();bm=bmesh.new();bm.from_mesh(o.data);bm.verts.ensure_lookup_table();vu=set();S6=[];S5=[]
for v0 in bm.verts:
    if v0 in vu: continue
    L=[v0];vu.add(v0);C=[]
    while L:
        v=L.pop();C.append(v)
        for e in v.link_edges:
            w=e.other_vert(v)
            if w not in vu: vu.add(w);L.append(w)
    P=[W@v.co for v in C];xs=[p.x for p in P]
    if len(C)>16 or max(xs)-min(xs)<.5: continue
    z=max(p.z for p in P)
    if z<-2.05: S6+=C
    elif z<-1.85: S5+=C
print(len(S5),len(S6))
fs=set()
for v in S5: fs.update(v.link_faces)
r=bmesh.ops.duplicate(bm,geom=list(fs));bmesh.ops.delete(bm,geom=S6,context='VERTS')
for g in r["geom"]:
    if isinstance(g,bmesh.types.BMVert): p=W@g.co;g.co=Wi@(p+Vector((0,.179,-.2077)))
bm.to_mesh(o.data);bm.free();o.data.update()
def key(c,t):
    if t<=c[0]: return c[1]
    for i in range(0,len(c)-2,2):
        if t<=c[i+2]: return c[i+1]+(c[i+3]-c[i+1])*(t-c[i])/max(1e-9,c[i+2]-c[i])
    return c[-1]
L=[q for q in bpy.data.collections["LOD_0_300"].all_objects if q.get("cmd")=="porte"]
def pose(t):
    for q in L: q.rotation_quaternion=Quaternion(Vector(q["axe"]),math.radians(q["deg"]*(key(list(q["cles"]),t) if "cles" in q else t)))
    bpy.context.view_layer.update()
pose(0)
q=O["REF_FUSELAGE_LISSE"];T=BVHTree.FromPolygons([q.matrix_world@v.co for v in q.data.vertices],[p.vertices for p in q.data.polygons])
for n in("ESCALIER_HAUT","ESCALIER_BAS"):
    r=[]
    for v in O[n].data.vertices:
        p=O[n].matrix_world@v.co;c,nn,i,d=T.find_nearest(p);r.append((d if (p-c).dot(c-Vector((p.x,0,0)))>0 else -d,round(p.y,2),round(p.z,2)))
    print(n,"peau",max(r))
# plancher : encoche au droit de l'escalier replie
m=O["PLANCHER_CABINE"].data;bm=bmesh.new();bm.from_mesh(m)
for co,no in(((9.22,0,0),(1,0,0)),((9.96,0,0),(1,0,0)),((0,.87,0),(0,1,0))): bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=co,plane_no=no)
bmesh.ops.delete(bm,geom=[f for f in bm.faces if 9.22<f.calc_center_median().x<9.96 and f.calc_center_median().y>.87],context='FACES');bm.to_mesh(m);bm.free();m.update()
c=O["I_poste"];n=O.get("I_entree")
if not n: n=c.copy();n.data=c.data.copy();n.name="I_entree";bpy.context.scene.collection.objects.link(n)
n.location=(9.62,-.36,.55);n.data.lens=14;n.rotation_quaternion=(Vector((9.6,1,-.25))-n.location).to_track_quat('-Z','Y');pose(1);bpy.context.scene.camera=O["R_escalier"]

