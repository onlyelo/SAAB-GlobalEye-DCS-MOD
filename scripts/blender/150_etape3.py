# etape 3, 2026-12-24T12:38:59.013Z
import bpy,bmesh,math
from math import sin,cos,pi
from mathutils import Quaternion,Vector,Matrix
from mathutils.bvhtree import BVHTree
from mathutils.geometry import intersect_point_line
D=bpy.data;O=D.objects
def tube(bm,P,r,s,mi,bouts=True):
    an=[]
    for i,p in enumerate(P):
        if 0<i<len(P)-1: d=((P[i+1]-p).normalized()+(p-P[i-1]).normalized()).normalized()
        elif i==0: d=(P[1]-p).normalized()
        else: d=(p-P[i-1]).normalized()
        a=d.cross(Vector((1,0,0)))
        if a.length<.2: a=d.cross(Vector((0,0,1)))
        a.normalize();c=d.cross(a);an.append([bm.verts.new(p+(a*cos(2*pi*k/s)+c*sin(2*pi*k/s))*r) for k in range(s)])
    for i in range(len(P)-1):
        for k in range(s):
            f=bm.faces.new((an[i][k],an[i][(k+1)%s],an[i+1][(k+1)%s],an[i+1][k]));f.material_index=mi;f.smooth=True
    for q in(an[0],an[-1]):
        f=bm.faces.new(q);f.material_index=mi
        for e in f.edges: e.smooth=False
def lisse(C,n=6):
    R=[]
    for i in range(len(C)-1):
        p0=C[max(0,i-1)];p1=C[i];p2=C[i+1];p3=C[min(len(C)-1,i+2)]
        for k in range(n):
            t=k/n;R.append(.5*((2*p1)+(p2-p0)*t+(2*p0-5*p1+4*p2-p3)*t*t+(3*p1-p0-3*p2+p3)*t**3))
    return R+[C[-1]]
fin=Vector((0,.15,-1.736))
P=[Vector(p) for p in((0,-.004,0),(0,.012,-.30),(0,.032,-.60),(0,.052,-.95),(0,.070,-1.28))]+lisse([Vector((0,.080,-1.44)),Vector((0,.094,-1.56)),Vector((0,.118,-1.66)),fin],5)
e=Vector((0,.055,0))
L=lisse([P[0]+Vector((0,.010,-.02)),P[0]+Vector((0,.045,-.06)),P[0]+e+Vector((0,.003,-.12))],4)+[P[1]+e,P[2]+e,P[3]+e,P[4]+e]+lisse([Vector((0,.130,-1.40)),Vector((0,.132,-1.50)),Vector((0,.118,-1.60)),Vector((0,.112,-1.64))],4)
for s,sx in(("AR",-1),("AV",1)):
    me=O["MAIN_COURANTE_"+s].data;bm=bmesh.new()
    tube(bm,P,.0125,16,0);tube(bm,L,.0065,10,1)
    for i in(1,2,3,4): tube(bm,[P[i],P[i]+e],.0045,8,0)
    r=bmesh.ops.create_uvsphere(bm,u_segments=16,v_segments=10,radius=.0185)["verts"]
    tube(bm,[Vector((-.022,0,0)),Vector((.022,0,0))],.011,12,0)
    # embout d'accrochage au cadre : rotule et axe
    r=bmesh.ops.create_uvsphere(bm,u_segments=16,v_segments=10,radius=.017);bmesh.ops.translate(bm,verts=r["verts"],vec=fin)
    tube(bm,[fin,fin+Vector((sx*.052,0,0))],.0075,12,0)
    for f in bm.faces:
        if len(f.verts)<5: f.smooth=True
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);bm.to_mesh(me);bm.free();me.update()
def key(c,t):
    if t<=c[0]: return c[1]
    for i in range(0,len(c)-2,2):
        if t<=c[i+2]: return c[i+1]+(c[i+3]-c[i+1])*(t-c[i])/max(1e-9,c[i+2]-c[i])
    return c[-1]
PO=[o for o in D.objects if o.get("cmd")=="porte"]
def pose(t):
    for o in PO: o.rotation_quaternion=Quaternion(Vector(o["axe"]),math.radians(o["deg"]*(key(list(o["cles"]),t) if "cles" in o.keys() else t)))
    bpy.context.view_layer.update()
# --- fuselage : enlever la levre qui se confond avec le cadre
F=O["FUSELAGE_AV"];M=F.matrix_world;Mi=M.inverted();RL=O["REF_FUSELAGE_LISSE"];TR=BVHTree.FromPolygons([RL.matrix_world@v.co for v in RL.data.vertices],[p.vertices for p in RL.data.polygons])
b=bmesh.new();b.from_mesh(F.data)
cn=b.loops.layers.float_vector.get("custom_normal") if hasattr(b.loops.layers,"float_vector") else None
K=[]
for f in b.faces:
    c=M@f.calc_center_median()
    if 9.1<c.x<10.1 and c.y>.7 and -1<c.z<1.1:
        q,n,i,d=TR.find_nearest(c)
        if abs((M.to_3x3()@f.normal).dot(n))<.6 or d>.004: K.append(f)
print("levre",len(K),"coins personnalises",F.data.has_custom_normals)
N0=[Vector(q.vector) for q in F.data.corner_normals];gard=[]
KS={f.index for f in K}
for p in F.data.polygons:
    if p.index not in KS: gard.extend(N0[i] for i in p.loop_indices)
bmesh.ops.delete(b,geom=K,context='FACES')
E=[(M@e.verts[0].co,M@e.verts[1].co) for e in b.edges if e.is_boundary and all(9.1<(M@v.co).x<10.1 and (M@v.co).y>.7 for v in e.verts)]
b.to_mesh(F.data);b.free()
if len(gard)==len(F.data.loops): F.data.normals_split_custom_set(gard)
print("nouveau bord",len(E),[round(min(p[i] for e in E for p in e),3) for i in range(3)],[round(max(p[i] for e in E for p in e),3) for i in range(3)])
# --- cadre : premier anneau pose sur le bord de peau
C=O["CADRE_PORTE"];W=C.matrix_world;b=bmesh.new();b.from_mesh(C.data);b.verts.ensure_lookup_table();n=len(b.verts)//4;mx=0
for v in b.verts[:n]:
    p=W@v.co;best=None
    for a,c in E:
        q,t=intersect_point_line(p,a,c);q=a if t<0 else c if t>1 else q
        if best is None or (q-p).length<(best-p).length: best=q
    mx=max(mx,(best-p).length);v.co=W.inverted()@best
print("anneau",n,"deplacement max",round(mx,4))
def boite(bm,c,d,mi=0):
    r=bmesh.ops.create_cube(bm,size=1)["verts"]
    for v in r: v.co=Vector((v.co.x*d[0],v.co.y*d[1],v.co.z*d[2]))+Vector(c)
    fs={f for v in r for f in v.link_faces}
    for f in fs: f.material_index=mi
    ed=list({e for f in fs for e in f.edges});bmesh.ops.bevel(b,geom=ed,offset=min(d)*.2,segments=2,affect='EDGES',profile=.5)
pose(1);T=BVHTree.FromPolygons([W@v.co for v in C.data.vertices],[p.vertices for p in C.data.polygons])
mats=[m.name for m in C.data.materials]
if "GE_METAL_BRUT" not in mats: C.data.materials.append(D.materials["GE_METAL_BRUT"])
for s,sx in(("AR",-1),("AV",1)):
    q=O["MAIN_COURANTE_"+s].matrix_world@fin;h=T.ray_cast(q,Vector((sx,0,0)),.3);print(s,"rotule ouverte",[round(k,3) for k in q],"montant x",h[0] and round(h[0].x,3))
    if h[0]:
        boite(b,(h[0].x-sx*.003,q.y,q.z),(.006,.05,.075),1);tube(b,[Vector((h[0].x-sx*.004,q.y,q.z)),Vector((h[0].x-sx*.022,q.y,q.z))],.0125,18,1)
        for dz in(-.027,.027): tube(b,[Vector((h[0].x-sx*.005,q.y,q.z+dz)),Vector((h[0].x-sx*.0085,q.y,q.z+dz))],.005,6,1)
# charnieres sur l'axe de la porte
for x in(9.33,9.593,9.86):
    for k in range(5): tube(b,[Vector((x-.05+.0205*k,1.02,-.868)),Vector((x-.05+.0205*k+.019,1.02,-.868))],.0085,14,1)
bmesh.ops.recalc_face_normals(b,faces=b.faces);b.to_mesh(C.data);b.free();C.data.update()
# --- pointes des limons de l'escalier
S=O["ESCALIER_HAUT"];pose(1);Mw=S.matrix_world.copy();c=0
for v in S.data.vertices:
    p=Mw@v.co
    if p.z>-.79 and p.y<1.12: v.co=Mw.inverted()@Vector((p.x,p.y+.022,p.z-.055));c+=1
S.data.update();print("pointes",c)
def tree(n): o=O[n];return BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[p.vertices for p in o.data.polygons])
for t in(0,.1,.2,.3,.4,.5,.6,.7,.8,.85,.9,.95,1):
    pose(t);r=[]
    for a in("MAIN_COURANTE_AR","MAIN_COURANTE_AV","ESCALIER_HAUT"):
        for q in("FUSELAGE_AV","CADRE_PORTE","PORTE_PRINCIPALE","PLANCHER_CABINE","PAROI_CABINE","ESCALIER_BAS"):
            k=len(tree(a).overlap(tree(q)))
            if k: r.append((a,q,k))
    print(t,r)
