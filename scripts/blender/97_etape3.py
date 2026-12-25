# etape 3, 2026-12-24T11:25:16.625Z
import bpy,bmesh,math,random
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
def ajoute(m,t):
    bmesh.ops.recalc_face_normals(t,faces=t.faces)
    for e in t.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<.6
    for f in t.faces: f.smooth=True
    q=D.meshes.new("_t");t.to_mesh(q);t.free();bm=bmesh.new();bm.from_mesh(m);bm.from_mesh(q);D.meshes.remove(q);bm.to_mesh(m);bm.free();m.update()
def boite(t,c,d,mi,b=.002):
    n=set(t.verts);nf=set(t.faces);bmesh.ops.create_cube(t,size=1,matrix=Matrix.Translation(c)@Matrix.Diagonal((*d,1)));E={e for v in t.verts if v not in n for e in v.link_edges}
    if b: bmesh.ops.bevel(t,geom=list(E),offset=b,segments=2,affect='EDGES',profile=.5)
    for f in t.faces:
        if f not in nf: f.material_index=mi
def tour(t,c,prof,mi,n=36):
    R=[[t.verts.new(c+Vector((r*math.cos(2*math.pi*i/n),r*math.sin(2*math.pi*i/n),h))) for i in range(n)] for h,r in prof]
    for a,b in zip(R,R[1:]):
        for i in range(n): t.faces.new((a[i],a[(i+1)%n],b[(i+1)%n],b[i])).material_index=mi
    t.faces.new(R[0]).material_index=mi;t.faces.new(R[-1]).material_index=mi
# operateurs : pivot descendu jusqu'au chariot du socle
o=O["CB_FAUTEUIL_1"];w=o.matrix_world.translation;t=bmesh.new()
tour(t,Vector((4.22-w.x,.03-w.y,-w.z)),[(-.7985,.112),(-.790,.112),(-.786,.108),(-.784,.092),(-.735,.088)],1)
for i in range(8): a=i*math.pi/4+.2;tour(t,Vector((4.22-w.x+.101*math.cos(a),.03-w.y+.101*math.sin(a),-w.z)),[(-.788,.0055),(-.781,.0055),(-.780,.0045)],3,6)
ajoute(o.data,t)
# pilotes : rails fixes au plancher
for l,s in(("G",1),("D",-1)):
    o=O["SIEGE_PILOTE_"+l];w=o.matrix_world.translation;t=bmesh.new()
    for y in(.398,.698):
        c=Vector((11.12,y*s,0))-w;boite(t,c+Vector((0,0,-.6955)),(.80,.056,.011),3);boite(t,c+Vector((0,0,-.683)),(.79,.022,.020),3,.0015)
        for x in(-.36,-.12,.12,.36):
            for q in(-1,1): tour(t,c+Vector((x,q*.020,0)),[(-.692,.005),(-.687,.005),(-.686,.004)],1,6)
        for x in(-.40,.40): boite(t,c+Vector((x,0,-.680)),(.016,.046,.040),1,.003)
    ajoute(o.data,t)
bpy.context.view_layer.update()
for n in("CB_FAUTEUIL_1","CB_FAUTEUIL_5","SIEGE_PILOTE_G","SIEGE_PILOTE_D"): print(n,round(min((O[n].matrix_world@v.co).z for v in O[n].data.vertices),4))
# plus rien d'exterieur visible depuis les places assises
V=[];F=[];own=[];names=[]
for c in("LOD_0_300","COCKPIT_0","CABINE_0"):
    for o in D.collections[c].all_objects:
        if o.type!="MESH" or not len(o.data.polygons): continue
        if any("VERRE" in m.name or "VITR" in m.name for m in o.data.materials if m) and (c=="LOD_0_300" or len(o.data.materials)==1): continue
        k=len(names);names.append((o.name,c));b=len(V);M=o.matrix_world;V+=[M@v.co for v in o.data.vertices]
        for p in o.data.polygons: F.append([b+i for i in p.vertices]);own.append(k)
T=BVHTree.FromPolygons(V,F);random.seed(5);R={};vide=[]
for y in [(11.12,.53,.62),(10.5,0,.6),(9.6,0,.5),(8.2,0,.5),(6,0,.5),(4.5,-.4,.5),(3,-.4,.45),(1.5,-.3,.45),(0.2,0,.45),(-1.5,0,.4),(-3.2,0,.3)]:
    for _ in range(9000):
        u=random.uniform(-1,1);f=random.uniform(0,2*math.pi);r=math.sqrt(1-u*u);d=Vector((r*math.cos(f),r*math.sin(f),u));h=T.ray_cast(Vector(y),d)
        if h[0] is None:
            if u<-.75 or u>.75: vide.append((y[0],tuple(round(k,2) for k in d)))
            continue
        nm,c=names[own[h[2]]]
        if h[1].dot(d)>.05 or c=="LOD_0_300": R.setdefault((nm,"dos" if h[1].dot(d)>.05 else "face"),[]).append((y[0],h[0]))
print("vide",len(vide),vide[:3])
for k in sorted(R):
    v=R[k]
    if len(v)>2: print(k,len(v),sorted({a for a,p in v})[:6],[(round(min(p[i] for a,p in v),2),round(max(p[i] for a,p in v),2)) for i in range(3)])
bpy.ops.wm.save_mainfile()
