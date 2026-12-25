# consoles et train avant, 2026-12-24T15:52:51.850Z
import bpy,bmesh,math
from mathutils import Vector,Quaternion,Matrix
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects;Y=Vector((0,1,0));H=Vector((11.787,0,-1.347));o=O["TRAPPE_JAMBE_AV"];q=Quaternion(Y,math.radians(-104))
nap=D.meshes["TRAPPE_AV_NAPPE"];BV=BVHTree.FromPolygons([v.co for v in nap.vertices],[p.vertices for p in nap.polygons])
mauv={}
bm=bmesh.new();bm.from_mesh(o.data);bm.verts.index_update()
for v in bm.verts:
    p=H+q@v.co;h=BV.ray_cast(Vector((p.x,p.y,-4)),Vector((0,0,1)))
    if h[0] and p.x>11.83 and p.z<h[0].z-.001: mauv[v]=(round(p.x,3),round(p.y,3),round(p.z-h[0].z,4))
print(len(mauv),list(mauv.values())[:12])
# retirer les ilots fautifs, relever l'etiquette
S=set()
for v in mauv:
    pile=[v]
    while pile:
        a=pile.pop()
        if a in S: continue
        S.add(a);pile+=[e.other_vert(a) for e in a.link_edges]
print("ilot",len(S));
if len(S)<200: bmesh.ops.delete(bm,geom=list(S),context="VERTS")
up=q.inverted()@Vector((0,0,1));ir=[m.name for m in o.data.materials].index("GE_ROUGE")
for f in [f for f in bm.faces if f.material_index==ir or (f.material_index==2 and len(f.verts)==4 and .0019<f.calc_area()<.0022 and all(len(e.link_faces)==1 for e in f.edges))]:
    print("etiq",f.calc_area());
    for v in f.verts:
        p=H+q@v.co;h=BV.ray_cast(Vector((p.x,p.y,-4)),Vector((0,0,1)));p.z=h[0].z+.018+(.0016 if f.material_index==ir else .0009);v.co=q.inverted()@(p-H)
bm.to_mesh(o.data);bm.free();o.data.update()
# ---- rentree : poses et collisions
def suivre(c,t):
    for i in range(0,len(c)-2,2):
        if t<=c[i+2]: return c[i+1]+(c[i+3]-c[i+1])*(t-c[i])/max(1e-9,c[i+2]-c[i])
    return c[-1]
TR=[x for x in O if x.type=="MESH" and x.get("cmd")=="train" and ("AV" in x.name)]
base={x:x.matrix_basis.copy() for x in TR}
def pose(t):
    for x in TR:
        k=suivre(list(x["cles"]),t)
        if "axe" in x: x.matrix_basis=Matrix.Translation(base[x].translation)@Quaternion(Vector(x["axe"]),math.radians(x["deg"]*k)).to_matrix().to_4x4()
        elif "glisse" in x: x.matrix_basis=Matrix.Translation(base[x].translation+Vector(x["glisse"])*k)
    bpy.context.view_layer.update()
def arbre(n):
    x=O[n];M=x.matrix_world;return BVHTree.FromPolygons([M@v.co for v in x.data.vertices],[p.vertices for p in x.data.polygons])
print([x.name for x in TR])
mob=["JAMBE_AV","DIRECTION_AV","TIGE_AV","COMPAS_HAUT_AV","COMPAS_BAS_AV","CONTREFICHE_BAS_AV","CONTREFICHE_HAUT_AV","PHARE_TRAIN_G","PHARE_TRAIN_D","ROUE_AV_G","ROUE_AV_D","TRAPPE_JAMBE_AV","BIELLE_TRAPPE_AV"]
fix=["LOGEMENT_AV","JOUE_PUITS_AV_G","JOUE_PUITS_AV_D","CABINE_PILOTAGE","TRAPPE_AV_G","TRAPPE_AV_D","VERIN_AV_G","VERIN_AV_D","TIGE_VERIN_AV_G"]
fixn=[n for n in fix if n in O]
for t in(0,.1,.2,.3,.4,.5,.6,.7,.8,.9,1):
    pose(t);B={n:arbre(n) for n in mob+fixn};R=[]
    for i,a in enumerate(mob):
        for b in mob[i+1:]+fixn:
            k=len(B[a].overlap(B[b]))
            if k: R.append((a,b,k))
    print(t,R)
for x in TR: x.matrix_basis=base[x]
bpy.context.view_layer.update()
