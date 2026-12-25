# etape 3, 2026-12-24T12:41:15.907Z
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
def fin(bm,nom,mats,col,rec=True):
    o=O.get(nom);ex={}
    if o is not None: ex={k:o[k] for k in o.keys()};O.remove(o,do_unlink=True)
    if rec: bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<.6
    me=D.meshes.new(nom);bm.to_mesh(me);bm.free()
    for m in mats: me.materials.append(MT[m])
    o=O.new(nom,me);D.collections[col].objects.link(o)
    for k,v in ex.items(): o[k]=v
    return o
# ---- arriere du carenage ventral
K=O["KARMAN"];TR=bv(O["REF_FUSELAGE_LISSE"]);b=bmesh.new();b.from_mesh(K.data);x0=-5.9
bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],dist=1e-5,plane_co=(x0,0,0),plane_no=(1,0,0),clear_inner=True)
def rayon(x,a):
    d=Vector((0,sin(a),-cos(a)));h=TR.ray_cast(Vector((x,0,-.2))+d*3,-d);return (h[0]-Vector((x,0,-.2))).length,d
B=[]
for v in b.verts:
    if abs(v.co.x-x0)<1e-4 and v.is_boundary:
        q=v.co-Vector((x0,0,-.2));a=math.atan2(q.y,-q.z)
        if abs(a)<1.5: r,d=rayon(x0,a);B.append((a,q.length-r,v))
B.sort(key=lambda_ if False else None) if False else None
B=sorted([(a,i,e) for i,(a,e,v) in enumerate(B)]);src=[v for v in b.verts if abs(v.co.x-x0)<1e-4 and v.is_boundary and abs(math.atan2(v.co.y,-(v.co.z+.2)))<1.5]
G=[]
for a,i,e in B:
    if e<-.02: continue
    if G and a-G[-1][0]<.004:
        if e>G[-1][2]: G[-1]=(a,i,e)
        continue
    G.append((a,i,e))
print("rangee",len(B),len(G),"angles",round(G[0][0],2),round(G[-1][0],2),"saillie max",round(max(g[2] for g in G),3),[round(g[2],3) for g in G][::4])
P=[src[i] for a,i,e in G];L=1.15;N=22;prev=P;nf=[]
for k in range(1,N+1):
    t=k/N;x=x0-L*t;q=[]
    for a,i,e in G:
        r,d=rayon(x,a);dd=e*(.5+.5*cos(pi*t))-.012*t**6;q.append(b.verts.new(Vector((x,0,-.2))+d*(r+dd)))
    for i in range(len(q)-1): nf.append(b.faces.new((prev[i],prev[i+1],q[i+1],q[i])))
    prev=q
for f in nf:
    f.smooth=True;f.material_index=0;f.normal_update()
    if f.normal.z>0: f.normal_flip()
b.to_mesh(K.data);b.free();K.data.update()
# ---- detecteur et lance-leurres
TK=bv(K)
def pose_plate(x,z,g,r):
    # normale moyenne sur l'emprise
    c=TK.ray_cast(Vector((x,3*g,z)),Vector((0,-g,0)));n=c[1]
    for it in range(3):
        M=rep(c[0],n,(1,0,0));s=Vector();H=[]
        for i in range(24):
            for rr in(.4,.8,1):
                p=M@Vector((r*rr*cos(2*pi*i/24),r*rr*sin(2*pi*i/24),.2));h=TK.ray_cast(p,-n,.5)
                if h[0]: s+=h[1];H.append(.2-h[3])
        n=s.normalized()
    return M,min(H),max(H)
for l,g in(("G",1),("D",-1)):
    M,lo,hi=pose_plate(-3.90,-1.405,g,.105);print(l,"leurres",[round(k,3) for k in M.translation],"n",[round(k,2) for k in M.col[2][:3]],"relief",round(lo,4),round(hi,4))
    bm=bmesh.new();h=hi+.004;w=.088;c=.016
    def cadre(w,h,c,n=5):
        o=[]
        for sx,sy,a0 in((1,1,0),(-1,1,90),(-1,-1,180),(1,-1,270)):
            for i in range(n+1): a=math.radians(a0+90*i/n);o.append(bm.verts.new(M@Vector((sx*(w-c)+c*cos(a),sy*(w-c)+c*sin(a),h))))
        return o
    R=[cadre(w,lo-.03,c),cadre(w,h-.004,c),cadre(w-.004,h,c-.003),cadre(w-.013,h,c-.006),cadre(w-.015,h-.005,c-.007)]
    for A,Z in zip(R,R[1:]):
        for i in range(len(A)): f=bm.faces.new((A[i],A[(i+1)%len(A)],Z[(i+1)%len(A)],Z[i]));f.material_index=0
    bm.faces.new(R[-1]).material_index=0
    for i in range(4):
        for s in(-1,1): tour(bm,M@Matrix.Translation(Vector((-.0525+.035*i,s*.034,h-.0048))),[(.0155,0),(.0150,.0035),(.0125,.0035),(.0120,-.018),(0,-.018)],20,[0,0,1,1])
    for sx in(-1,1):
        for sy in(-1,1): tour(bm,M@Matrix.Translation(Vector((sx*.066,sy*.066,h-.0049))),[(.004,0),(.0035,.0015),(0,.0015)],10,1)
    fin(bm,"LANCE_LEURRES_"+l,["GE_BLANC","GE_NOIR"],"CAPTEURS",True)
    M,lo,hi=pose_plate(-4.165,-1.33,g,.085);print(l,"detecteur",[round(k,3) for k in M.translation],"relief",round(lo,4),round(hi,4))
    bm=bmesh.new();h=hi+.004
    tour(bm,M,[(.086,lo-.03),(.086,h),(.080,h+.006),(.060,h+.006)],8,1,False)
    tour(bm,M,[(.060,h+.006),(.056,h+.016),(.040,h+.018),(.037,h+.010),(.033,h+.008)],36,[1,1,2,2])
    tour(bm,M,[(.0335,h+.008),(.029,h+.014),(.018,h+.019),(.008,h+.021),(0,h+.0215)],36,3)
    for i in range(8): tour(bm,M@Matrix.Rotation(2*pi*i/8,4,'Z')@Matrix.Translation(Vector((.069,0,h+.0055))),[(.0042,0),(.0036,.002),(0,.002)],10,2)
    fin(bm,"DETECTEUR_BAS_"+l,["GE_PEINTURE","GE_BLANC","GE_NOIR","GE_VERRE_OPTIQUE"],"CAPTEURS",True)
# ---- APU
S=O["SAUV_APU"];A=O["APU"];TS=bv(S)
for y in(1,-1):
    for x in(-11.25,-11.3,-11.4,-11.45): h=TS.ray_cast(Vector((x,1.5*y,.24)),Vector((0,-y,0)));print("sauv",y,x,h[0] and round(h[0].y,3))
