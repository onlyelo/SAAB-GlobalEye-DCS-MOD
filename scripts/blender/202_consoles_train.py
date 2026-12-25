# consoles et train avant, 2026-12-24T15:51:42.079Z
import bpy,bmesh,math
from mathutils import Vector,Quaternion,Matrix
D=bpy.data;O=D.objects;Y=Vector((0,1,0));W=.152
# ---- nappes de peau reprises des anciennes trappes (UV conserves)
def nappe(l):
    o=O["TRAPPE_PIVOT_AV_"+l];bm=bmesh.new();bm.from_mesh(o.data);q=Quaternion(Vector(o["axe"]),math.radians(o["deg"]));org=o.matrix_world.translation.copy()
    ip=[i for i,m in enumerate(o.data.materials) if m.name=="PEAU_FUS_AV"][0]
    for v in bm.verts: v.co=org+q@v.co
    bm.normal_update()
    bmesh.ops.delete(bm,geom=[f for f in bm.faces if f.material_index!=ip or abs(f.normal.z)<.6],context="FACES")
    bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context="VERTS")
    s=1 if l=="G" else -1
    bmesh.ops.bisect_plane(bm,geom=list(bm.verts)+list(bm.edges)+list(bm.faces),plane_co=(0,W*s,0),plane_no=(0,1,0),dist=.0002)
    for f in bm.faces: f.material_index=0
    return bm
def info(bm,n): print(n,len(bm.faces),[round(min(v.co[k] for v in bm.verts),4) for k in range(3)],[round(max(v.co[k] for v in bm.verts),4) for k in range(3)])
def epaissir(bm,ep,miR,miI):
    # bm : nappe exterieure, normales vers le bas ; ajoute la face interieure et la tranche
    bm.normal_update()
    if sum(f.normal.z for f in bm.faces)>0: bmesh.ops.reverse_faces(bm,faces=list(bm.faces));bm.normal_update()
    uv=bm.loops.layers.uv.active;F=list(bm.faces);bords=[e for e in bm.edges if len(e.link_faces)==1];h={v:bm.verts.new(v.co-v.normal*ep) for v in list(bm.verts)}
    for f in F:
        g=bm.faces.new([h[v] for v in reversed(f.verts)]);g.material_index=miI
        for l in g.loops: l[uv].uv=(l.vert.co.x/1.2,l.vert.co.y/1.2)
    for e in bords:
        f=e.link_faces[0];l=[l for l in f.loops if l.edge==e][0];a,b=l.vert,l.link_loop_next.vert;ua,ub=l[uv].uv.copy(),l.link_loop_next[uv].uv.copy();g=bm.faces.new((b,a,h[a],h[b]));g.material_index=miR
        for k,u in zip(g.loops,(ub,ua,ua,ub)): k[uv].uv=u
    return h
def cree(n,bm,mats,org,col,parent=None):
    for v in bm.verts: v.co-=org
    me=D.meshes.new(n)
    for m in mats: me.materials.append(D.materials[m])
    for f in bm.faces: f.smooth=True
    bm.to_mesh(me);bm.free();o=O.new(n,me);D.collections[col].objects.link(o);o.location=org
    if parent: o.parent=O[parent];o.location=O[parent].matrix_world.inverted()@org
    me.set_sharp_from_angle(angle=math.radians(35));return o
# ---- joues fixes
for l,s in(("G",1),("D",-1)):
    bm=nappe(l);info(bm,"nappe "+l)
    bmesh.ops.delete(bm,geom=[f for f in bm.faces if abs(f.calc_center_median().y)<W],context="FACES");bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context="VERTS")
    for v in bm.verts:
        if v.co.x<11.7845: v.co.x=11.78
        if v.co.x>12.7155: v.co.x=12.72
        if abs(v.co.y)>.2455: v.co.y=.25*s
    info(bm,"joue "+l);epaissir(bm,.018,0,1)
    n="JOUE_PUITS_AV_"+l
    if n in O: D.objects.remove(O[n])
    cree(n,bm,["PEAU_FUS_AV","GE_PUITS"],Vector((0,0,0)),"FUSELAGE")
# ---- trappe unique
T=bmesh.new()
for l,s in(("G",1),("D",-1)):
    bm=nappe(l);bmesh.ops.delete(bm,geom=[f for f in bm.faces if abs(f.calc_center_median().y)>W],context="FACES");bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context="VERTS")
    for v in bm.verts:
        if abs(v.co.y)<.004: v.co.y=0
        if abs(v.co.y)>W-.0005: v.co.y=(W-.003)*s
    t=D.meshes.new("t");bm.to_mesh(t);bm.free();T.from_mesh(t);D.meshes.remove(t)
bmesh.ops.remove_doubles(T,verts=[v for v in T.verts if v.co.y==0],dist=.002);info(T,"trappe")
xs=sorted({round(v.co.x,3) for v in T.verts if v.co.y==0});print("bords",len([e for e in T.edges if len(e.link_faces)==1]),len(xs))
Z={}
for v in T.verts: Z[(round(v.co.x,3),round(v.co.y,3))]=v.co.z
print(sorted(k for k in Z if k[0]==xs[0]),[round(Z[k],4) for k in sorted(Z) if k[0]==xs[0]],[round(Z[k],4) for k in sorted(Z) if k[0]==xs[-1]])
t=D.meshes.get("TRAPPE_AV_NAPPE") or D.meshes.new("TRAPPE_AV_NAPPE");T.to_mesh(t);T.free();t.use_fake_user=True
print([round(x,3) for x in xs])
o=O["LUM_TRAIN"];print(dict((k,str(o[k])[:60]) for k in o.keys()),o.data.energy,o.data.spot_size,o.data.spot_blend,list(o.data.color),o.data.shadow_soft_size,[round(x,3) for x in o.rotation_euler],o.rotation_mode,[c.name for c in o.users_collection],[round(x,3) for x in o.location],o.data.name,dict(o.data))
