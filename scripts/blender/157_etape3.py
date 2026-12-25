# etape 3, 2026-12-24T12:42:51.467Z
import bpy,bmesh,math
from math import sin,cos,pi
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
from mathutils.interpolate import poly_3d_calc
D=bpy.data;O=D.objects;MT=D.materials
def bv(o): return BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[p.vertices for p in o.data.polygons])
def rep(p,n,av):
    n=Vector(n).normalized();a=Vector(av);a=(a-n*a.dot(n)).normalized();b=n.cross(a);M=Matrix((a,b,n)).transposed().to_4x4();M.translation=p;return M
def tour(bm,M,pr,s,mi,lis=True):
    an=[]
    for r,h in pr: an.append([bm.verts.new(M@Vector((r*cos(2*pi*(i+.5)/s),r*sin(2*pi*(i+.5)/s),h))) for i in range(s)] if r>1e-6 else [bm.verts.new(M@Vector((0,0,h)))])
    for k in range(len(an)-1):
        A,B=an[k],an[k+1]
        for i in range(s):
            j=(i+1)%s
            f=bm.faces.new((A[0],B[i],B[j])) if len(A)==1 else bm.faces.new((A[i],A[j],B[0])) if len(B)==1 else bm.faces.new((A[i],A[j],B[j],B[i]))
            f.material_index=mi[k] if isinstance(mi,list) else mi;f.smooth=lis
def fin(bm,nom,mats,col):
    o=O.get(nom);ex={}
    if o is not None: ex={k:o[k] for k in o.keys()};O.remove(o,do_unlink=True)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<.6
    me=D.meshes.new(nom);bm.to_mesh(me);bm.free()
    for m in mats: me.materials.append(MT[m])
    o=O.new(nom,me);D.collections[col].objects.link(o)
    for k,v in ex.items(): o[k]=v
    return o
K=O["KARMAN"];TR=bv(O["REF_FUSELAGE_LISSE"]);b=bmesh.new();b.from_mesh(K.data);x0=-5.9
bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],dist=1e-5,plane_co=(x0,0,0),plane_no=(1,0,0),clear_inner=True)
ES={e for e in b.edges if e.is_boundary and all(abs(v.co.x-x0)<1e-4 for v in e.verts)}
V={v for q in ES for v in q.verts};L=[[v for v in V if sum(1 for w in v.link_edges if w in ES)==1][0]]
while True:
    nx=[w.other_vert(L[-1]) for w in L[-1].link_edges if w in ES and w.other_vert(L[-1]) not in L]
    if not nx: break
    L.append(nx[0])
def ray(x,a):
    c=Vector((x,0,-.2));d=Vector((0,sin(a),-cos(a)));h=TR.ray_cast(c+d*3,-d);return (h[0]-c).length,d
G=[]
for v in L:
    q=v.co-Vector((x0,0,-.2));a=math.atan2(q.y,-q.z);G.append((a,q.length-ray(x0,a)[0]))
Lg=1.35;N=26;prev=L;nf=[]
for k in range(1,N+1):
    t=k/N;x=x0-Lg*t;q=[]
    for a,e in G:
        a2=a*(1-.30*t-.18*t*t);r,d=ray(x,a2);q.append(b.verts.new(Vector((x,0,-.2))+d*(r+e*(.5+.5*cos(pi*t))-.010*t**5)))
    for i in range(len(q)-1): nf.append(b.faces.new((prev[i],prev[i+1],q[i+1],q[i])))
    prev=q
for f in nf: f.smooth=True;f.material_index=0;f.normal_update()
s=sum(f.normal.z*f.calc_area() for f in nf if abs(f.calc_center_median().y)<.3)
if s>0:
    for f in nf: f.normal_flip()
b.to_mesh(K.data);b.free();K.data.update()
for l,g in(("G",1),("D",-1)):
    Rl=O["RADOME_LATERAL_"+l];TK=bv(Rl);n0=Vector((-.22,.52*g,-.83)).normalized();Mw=Rl.matrix_world
    F=[p for p in Rl.data.polygons if (Mw.to_3x3()@p.normal).dot(n0)>.985];A=sum(p.area for p in F);ce=sum(((Mw@p.center)*p.area for p in F),Vector())/A;M0=rep(ce,n0,(1,0,0));I=M0.inverted()
    q=[I@(Mw@Rl.data.vertices[i].co) for p in F for i in p.vertices];print(l,"face",round(A,4),[round(k,3) for k in ce],[(round(min(k[i] for k in q),3),round(max(k[i] for k in q),3)) for i in range(2)])
    def plate(u,v,r):
        M=M0@Matrix.Translation(Vector((u,v,0)));H=[]
        for i in range(24):
            for rr in(0,.5,1):
                h=TK.ray_cast(M@Vector((r*rr*cos(2*pi*i/24),r*rr*sin(2*pi*i/24),.3)),-n0,.6)
                if h[0]: H.append(.3-h[3])
        return M,min(H),max(H)
    M,lo,hi=plate(.135,0,.10);print(l,"leurres relief",round(lo,4),round(hi,4))
    bm=bmesh.new();h=hi+.004;w=.080;c=.016
    def cadre(w,h,c,n=5):
        o=[]
        for sx,sy,a0 in((1,1,0),(-1,1,90),(-1,-1,180),(1,-1,270)):
            for i in range(n+1): a=math.radians(a0+90*i/n);o.append(bm.verts.new(M@Vector((sx*(w-c)+c*cos(a),sy*(w-c)+c*sin(a),h))))
        return o
    R=[cadre(w,lo-.03,c),cadre(w,h-.004,c),cadre(w-.004,h,c-.003),cadre(w-.011,h,c-.006),cadre(w-.013,h-.005,c-.007)]
    for A_,Z in zip(R,R[1:]):
        for i in range(len(A_)): f=bm.faces.new((A_[i],A_[(i+1)%len(A_)],Z[(i+1)%len(A_)],Z[i]));f.material_index=0
    bm.faces.new(R[-1]).material_index=0
    for i in range(4):
        for s in(-1,1): tour(bm,M@Matrix.Translation(Vector((-.048+.032*i,s*.030,h-.0048))),[(.0145,0),(.0140,.0035),(.0117,.0035),(.0110,.0004),(0,.0004)],20,[0,0,1,1])
    for sx in(-1,1):
        for sy in(-1,1): tour(bm,M@Matrix.Translation(Vector((sx*.060,sy*.060,h-.0049))),[(.004,0),(.0035,.0015),(0,.0015)],10,1)
    fin(bm,"LANCE_LEURRES_"+l,["GE_BLANC","GE_NOIR"],"CAPTEURS")
    M,lo,hi=plate(-.115,0,.085);print(l,"detecteur relief",round(lo,4),round(hi,4))
    bm=bmesh.new();h=hi+.003
    tour(bm,M,[(.082,lo-.03),(.082,h),(.077,h+.005),(.058,h+.005)],8,1,False)
    tour(bm,M,[(.058,h+.004),(.054,h+.015),(.040,h+.017),(.037,h+.009),(.033,h+.007)],36,[1,1,2,2])
    tour(bm,M,[(.0335,h+.007),(.029,h+.013),(.018,h+.018),(.008,h+.020),(0,h+.0205)],36,3)
    for i in range(8): tour(bm,M@Matrix.Rotation(2*pi*(i+.5)/8,4,'Z')@Matrix.Translation(Vector((.067,0,h+.0045))),[(.004,0),(.0034,.002),(0,.002)],10,2)
    fin(bm,"DETECTEUR_BAS_"+l,["GE_PEINTURE","GE_BLANC","GE_NOIR","GE_VERRE_OPTIQUE"],"CAPTEURS")
# ---- APU : un seul echappement, a droite
S=O["SAUV_APU"];A=O["APU"];h=bv(S).ray_cast(Vector((-11.33,-1.5,.245)),Vector((0,1,0)));p=h[0];n=(h[1]+Vector((-.25,0,0))).normalized();M=rep(p,n,(1,0,0))
cu=bmesh.new();bmesh.ops.create_cone(cu,segments=64,radius1=.104,radius2=.104,depth=.30,cap_ends=True,matrix=M);mc=D.meshes.new("TMP_C");cu.to_mesh(mc);cu.free();oc=O.new("TMP_C",mc);D.collections["FUSELAGE"].objects.link(oc)
ob=O.new("TMP_A",S.data.copy());D.collections["FUSELAGE"].objects.link(ob);ob.matrix_world=S.matrix_world
md=ob.modifiers.new("b","BOOLEAN");md.object=oc;md.operation="DIFFERENCE";md.solver="EXACT"
bpy.context.view_layer.update();ev=ob.evaluated_get(bpy.context.evaluated_depsgraph_get());me=D.meshes.new_from_object(ev);O.remove(ob);O.remove(oc);D.meshes.remove(mc)
b=bmesh.new();b.from_mesh(me);Mi=M.inverted()
K2=[f for f in b.faces for q in[Mi@f.calc_center_median()] if math.hypot(q.x,q.y)<.1045 and -.149<=q.z<.149 and (abs(math.hypot(q.x,q.y)-.104)<.0015 or q.z<-.10)]
bmesh.ops.delete(b,geom=K2,context='FACES')
print("APU faces",len(b.faces),"retirees",len(K2),"bords au trou",sum(1 for e in b.edges if e.is_boundary and all(math.hypot((Mi@v.co).x,(Mi@v.co).y)<.106 for v in e.verts)))
b.transform(A.matrix_world.inverted()@S.matrix_world) if False else None
b.to_mesh(me);b.free();me.materials.clear();me.materials.append(MT["GE_PEINTURE"])
for q in me.polygons: q.use_smooth=True;q.material_index=0
src=S.data;t=BVHTree.FromPolygons([v.co for v in src.vertices],[q.vertices for q in src.polygons]);cn=[Vector(q.vector) for q in src.corner_normals];NN=[]
for q in me.polygons:
    for li in q.loop_indices:
        c=me.vertices[me.loops[li].vertex_index].co.lerp(q.center,.02);h=t.find_nearest(c);Q=src.polygons[h[2]];w=poly_3d_calc([src.vertices[i].co for i in Q.vertices],h[0]);z=Vector()
        for k,x in zip(Q.loop_indices,w): z+=cn[k]*x
        NN.append(z.normalized())
me.normals_split_custom_set(NN);old=A.data;A.matrix_world=S.matrix_world;A.data=me;me.name="APU"
bm=bmesh.new()
tour(bm,M,[(.1055,-.012),(.1055,.0045),(.1005,.0055),(.0965,.0015),(.095,-.02)],64,2)
tour(bm,M,[(.095,-.02),(.093,-.10),(.088,-.20)],64,1)
tour(bm,M,[(.088,-.20),(.060,-.205),(.055,-.19),(.03,-.17),(0,-.155)],40,1)
for i in range(6):
    R=M@Matrix.Rotation(2*pi*i/6,4,'Z')@Matrix.Translation(Vector((.07,0,-.185)));r=bmesh.ops.create_cube(bm,size=1)["verts"]
    for v in r: v.co=R@Vector((v.co.x*.05,v.co.y*.006,v.co.z*.05))
    for f in {f for v in r for f in v.link_faces}: f.material_index=1
fin(bm,"ECHAPPEMENT_APU",["GE_PEINTURE","GE_TUYERE","GE_METAL_BRUT"],"FUSELAGE")
