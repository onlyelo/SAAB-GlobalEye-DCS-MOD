# etape 3, 2026-12-24T12:34:11.038Z
import bpy,bmesh,math
from mathutils import Vector,Quaternion
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
def suivre(c,t):
    for i in range(0,len(c)-2,2):
        if t<=c[i+2]: return c[i+1]+(c[i+3]-c[i+1])*(t-c[i])/max(1e-9,c[i+2]-c[i])
    return c[-1]
def poser(t):
    for o in D.objects:
        if o.get("cmd")!="train" or o.type!="MESH": continue
        k=suivre(list(o["cles"]),t) if "cles" in o else t
        if "axe" in o: o.rotation_mode="QUATERNION";o.rotation_quaternion=Quaternion(Vector(o["axe"]).normalized(),math.radians(o["deg"]*k))
        if "glisse" in o:
            if "p0" not in o: o["p0"]=list(o.location)
            o.location=Vector(o["p0"])+Vector(o["glisse"])*k
    bpy.context.view_layer.update()
poser(0)
def cyl(bm,a,b,r,mi=0,n=16):
    d=(b-a).normalized();L=(b-a).length;c=min(.0025,r*.3);u=d.orthogonal().normalized();v=d.cross(u);F=[]
    R=[[bm.verts.new(a+d*h+u*(q*math.cos(2*math.pi*i/n))+v*(q*math.sin(2*math.pi*i/n))) for i in range(n)] for h,q in((0,r-c),(c,r),(L-c,r),(L,r-c))]
    for p,q in zip(R,R[1:]):
        for i in range(n): F.append(bm.faces.new((p[i],p[(i+1)%n],q[(i+1)%n],q[i])))
    F+=[bm.faces.new(R[0][::-1]),bm.faces.new(R[-1])]
    for f in F: f.material_index=mi;f.smooth=True
def tube(bm,P,r,mi,n=8,pas=6):
    Q=[]
    for i in range(len(P)-1):
        a,b,c,d=P[max(i-1,0)],P[i],P[i+1],P[min(i+2,len(P)-1)]
        for k in range(pas):
            t=k/pas;Q.append(((b*2)+(c-a)*t+(a*2-b*5+c*4-d)*t*t+(b*3-a-c*3+d)*t*t*t)*.5)
    Q.append(P[-1]);R=[];u=None
    for i,p in enumerate(Q):
        t=(Q[min(i+1,len(Q)-1)]-Q[max(i-1,0)]).normalized();u=t.orthogonal() if u is None else u-t*u.dot(t);u.normalize();v=t.cross(u);R.append([bm.verts.new(p+u*r*math.cos(2*math.pi*k/n)+v*r*math.sin(2*math.pi*k/n)) for k in range(n)])
    F=[bm.faces.new((a[k],a[(k+1)%n],b[(k+1)%n],b[k])) for a,b in zip(R,R[1:]) for k in range(n)]+[bm.faces.new(R[0][::-1]),bm.faces.new(R[-1])]
    for f in F: f.material_index=mi;f.smooth=True
for n,rb in(("VERIN_PRINC_G",.027),("VERIN_PRINC_D",.027),("VERIN_JAMBE_G",.013),("VERIN_JAMBE_D",.013)):
    o=O[n];e0=Vector(O["TIGE_"+n]["glisse"]);ax=Vector(o["axe"]).normalized();sd=ax.cross(e0).normalized();bm=bmesh.new();bm.from_mesh(o.data);nb=len(bm.faces)
    bmesh.ops.delete(bm,geom=[f for f in bm.faces if f.material_index in(1,2)],context='FACES');bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS')
    Lb=max(v.co.dot(e0) for v in bm.verts)-rb*0;Z=Vector()
    for q,h in((1,.2),(-1,.82)):
        p=e0*Lb*h+ax*rb;cyl(bm,p-ax*rb*.3,p+ax*rb*.45,rb*.34,1,6);cyl(bm,p+ax*rb*.45,p+ax*rb*.75,rb*.24,1,12)
        dep=p+ax*rb*.7;lat=sd*q*rb*.55;fin=-e0*rb*.2+ax*rb*1.75+sd*q*rb*.55;P=[dep,dep+ax*rb*.35-e0*rb*.25,e0*(Lb*.12)+ax*rb*1.55+lat*(.6 if q>0 else 1),fin,fin-e0*rb*1.6+ax*rb*.25]
        if q<0: P.insert(2,e0*Lb*.45+ax*rb*1.5+lat)
        tube(bm,P,rb*.17,2,8)
    bm.to_mesh(o.data);bm.free();o.data.update();print(n,nb,len(o.data.polygons),[m.name for m in o.data.materials],round(Lb,3))
N=[O[n] for n in("KARMAN","AILE_G_INT","LOGEMENT_PRINC_G","TRAPPE_JAMBE_G","TRAPPE_PRINC_G","VERIN_JAMBE_G","VERIN_PRINC_G","TIGE_VERIN_JAMBE_G","TIGE_VERIN_PRINC_G","JAMBE_PRINC_G")]
prev={}
for i in range(0,21):
    t=i/20;poser(t);T={o.name:BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[p.vertices for p in o.data.polygons]) for o in N}
    K=list(T)
    for a in range(len(K)):
        for b in range(a+1,len(K)):
            q=len(T[K[a]].overlap(T[K[b]]))
            if q: prev.setdefault((K[a],K[b]),[]).append((round(t,2),q))
for k,v in prev.items(): print(k,v[:3],"...",v[-1],len(v))
poser(1)
