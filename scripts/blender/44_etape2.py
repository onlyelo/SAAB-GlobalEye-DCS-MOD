# etape 2, 2026-12-24T10:25:22.711Z

import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
def fini(name,bm,mats,col,org=(0,0,0),ang=35,parent=None):
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(ang)
    for f in bm.faces: f.smooth=True
    bmesh.ops.translate(bm,verts=bm.verts,vec=-Vector(org))
    m=D.meshes.new(name);bm.to_mesh(m);bm.free()
    for k in mats: m.materials.append(D.materials[k])
    o=O.get(name)
    if not o: o=D.objects.new(name,m);D.collections[col].objects.link(o)
    o.data=m;o.location=org;return o
def tree(n): o=O[n];return BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[p.vertices for p in o.data.polygons])
# contrefiches : lames profilees
for s,l in((1,'G'),(-1,'D')):
    o=O["CONTREFICHE_"+l];P=[o.matrix_world@v.co for v in o.data.vertices]
    lo=[p for p in P if p.z<1.33];hi=[p for p in P if p.z>2.25];a=sum(lo,Vector())/len(lo);b=sum(hi,Vector())/len(hi)
    d=(b-a).normalized();y=Vector((0,1,0));y=(y-d*y.dot(d)).normalized();c=d.cross(y).normalized()
    if c.x<0: c=-c
    bm=bmesh.new();R=[]
    for t in(-.06,.0,.25,.5,.75,1,1.05):
        p=a.lerp(b,t);k=1+.25*max(0,.12-t)/.12*(t<.12);r=[]
        for i in range(36):
            u=2*math.pi*i/36;x=.105*math.cos(u);th=.030*math.sin(u)*(1+.35*math.cos(u));r.append(bm.verts.new(p+c*x*k+y*th*k))
        R.append(r)
    for p,q in zip(R,R[1:]):
        for i in range(36): bm.faces.new((p[i],p[(i+1)%36],q[(i+1)%36],q[i]))
    bm.faces.new(R[0]);bm.faces.new(R[-1]);print(o.name,a,b);fini(o.name,bm,["GE_PEINTURE"],"RADAR")
# barrettes du radar
for i in range(1,9): 
    if "ERGOT_RADAR_%d"%i in O: D.objects.remove(O["ERGOT_RADAR_%d"%i])
for nom,x,T in(("AV",6.05,["RADAR_AV"]),("AR",-2.35,["RADAR_AR"])):
    tr=[tree(n) for n in T];bm=bmesh.new()
    def zt(x_,y_): return max([h[0].z for h in (t.ray_cast(Vector((x_,y_,6)),Vector((0,0,-1))) for t in tr) if h[0]]+[-9])
    for y0 in(-.075,0,.075):
        prof=[(x+.10,-.01),(x+.09,.016),(x+.03,.018),(x+.02,.040),(x-.085,.040),(x-.10,-.01)];A=[]
        for yy in(y0-.012,y0+.012): A.append([bm.verts.new((px,yy,zt(px,y0)+h)) for px,h in prof])
        n=len(prof)
        for i in range(n): bm.faces.new((A[0][i],A[0][(i+1)%n],A[1][(i+1)%n],A[1][i]))
        bm.faces.new(A[0]);bm.faces.new(A[1])
    bmesh.ops.bevel(bm,geom=bm.edges[:],offset=.003,segments=1,affect='EDGES')
    fini("BARRETTES_RADAR_"+nom,bm,["GE_RADOME"],"RADAR")
# sondes droites
for n in("PITOT_G1","PITOT_G2","GIROUETTE_AOA_G"):
    g=O[n];m=g.data.copy();q=n.replace("_G","_D")
    for v in m.vertices: v.co.y=-v.co.y
    m.flip_normals();m.name=q;o=O.get(q) or D.objects.new(q,m)
    if o.name not in D.collections["SONDES"].objects: D.collections["SONDES"].objects.link(o)
    o.data=m;o.location=(g.location.x,-g.location.y,g.location.z)
    for k in g.keys():
        if k=="axe": o["axe"]=(g["axe"][0],-g["axe"][1],g["axe"][2])
        elif k=="deg": o["deg"]=-g["deg"]
        else: o[k]=g[k]
    print(q,dict(o.items()))
# antenne lame derive gauche
tr=tree("DERIVE_BAS");h=tr.ray_cast(Vector((-8.85,3,2.30)),Vector((0,-1,0)));p,n=h[0],h[1];n=n if n.y>0 else -n
X=(Vector((1,0,0))-n*n.x).normalized();bm=bmesh.new();R=[]
for t,ch,of in((-.02,.21,0),(.006,.205,0),(.15,.135,-.055),(.158,.12,-.06)):
    r=[]
    for i in range(24):
        u=2*math.pi*i/24;x=ch/2*math.cos(u);th=ch*.055*math.sin(u)*(1+.5*math.cos(u));r.append(bm.verts.new(p+n*t+X*(x+of)+n.cross(X)*th))
    R.append(r)
for a,b in zip(R,R[1:]):
    for i in range(24): bm.faces.new((a[i],a[(i+1)%24],b[(i+1)%24],b[i]))
bm.faces.new(R[0]);bm.faces.new(R[-1]);fini("ANTENNE_DERIVE_G",bm,["GE_BLANC"],"ANTENNES",p)
# feu encastre du bulbe
tr=tree("BULBE_EMPENNAGE");h=tr.ray_cast(Vector((-11.7,0,7)),Vector((0,0,-1)));p,n=h[0],h[1];n=n if n.z>0 else -n;X=(Vector((1,0,0))-n*n.x).normalized();Y=n.cross(X)
bm=bmesh.new();R=[];N=48
for k,hh in((1.0,-.02),(1.0,.004),(.97,.008),(.86,.008),(.84,.002)): R.append(([bm.verts.new(p+X*(.125*k*math.cos(2*math.pi*i/N))+Y*(.068*k*math.sin(2*math.pi*i/N))+n*hh) for i in range(N)],1))
for j in range(8):
    a=math.pi/2*j/8;R.append(([bm.verts.new(p+X*(.105*math.cos(a)*math.cos(2*math.pi*i/N))+Y*(.057*math.cos(a)*math.sin(2*math.pi*i/N))+n*(.002+.036*math.sin(a))) for i in range(N)],0))
for (a,_),(b,mi) in zip(R,R[1:]):
    for i in range(N): bm.faces.new((a[i],a[(i+1)%N],b[(i+1)%N],b[i])).material_index=mi
c=bm.verts.new(p+n*.038);a=R[-1][0]
for i in range(N): bm.faces.new((a[i],a[(i+1)%N],c))
o=O["FEU_ANTICOLLISION_HAUT"];o.parent=None;fini("FEU_ANTICOLLISION_HAUT",bm,["GE_FEU_ROUGE","GE_METAL_BRUT"],"FEUX",p)
# ecope ronde du dos, a gauche de la prise dorsale
F=[tree("FUSELAGE_AR"),tree("FUSELAGE_CENTRE")]
def zf(x,y): return max([q[0].z for q in (t.ray_cast(Vector((x,y,4)),Vector((0,0,-1))) for t in F) if q[0]]+[-9])
print("dos",[round(zf(x,.30),3) for x in(-5.4,-5.6,-6,-6.4,-6.8)])
z0=zf(-5.5,.30)
PT=[(-5.50,.30,z0+.115,.118),(-5.62,.302,z0+.112,.132),(-5.85,.315,z0+.095,.140),(-6.10,.355,z0+.045,.146),(-6.32,.42,z0-.045,.150),(-6.50,.50,z0-.17,.150),(-6.62,.56,z0-.30,.145)]
bm=bmesh.new();R=[];N=40
def anneau(p,d,r):
    Y=Vector((0,0,1)).cross(d).normalized();Z=d.cross(Y);return [bm.verts.new(p+Y*r*math.cos(2*math.pi*i/N)+Z*r*math.sin(2*math.pi*i/N)) for i in range(N)]
C=[Vector(q[:3]) for q in PT];ext=[]
for i in range(len(PT)-1):
    for k in range(4):
        t=k/4;a=C[max(0,i-1)] if i else C[0]*2-C[1];b,c,e=C[i],C[i+1],C[min(len(C)-1,i+2)]
        q=.5*(2*b+(c-a)*t+(2*a-5*b+4*c-e)*t*t+(3*b-a-3*c+e)*t**3);dq=.5*((c-a)+2*(2*a-5*b+4*c-e)*t+3*(3*b-a-3*c+e)*t*t)
        ext.append((q,dq.normalized(),PT[i][3]+(PT[i+1][3]-PT[i][3])*t))
d0=ext[0][1]
seq=[(C[0]+d0*.42,d0,.095,1),(C[0]+d0*.10,d0,.100,1),(C[0]+d0*.015,d0,.104,1),(C[0]+d0*.003,d0,.108,0),(C[0]-d0*.001,d0,.112,0),(C[0]+d0*.004,d0,.1165,0)]+[(q,d,r,0) for q,d,r in ext[1:]]
R=[(anneau(q,d,r),mi) for q,d,r,mi in seq]
bm.faces.new(R[0][0]).material_index=1
for (a,ma),(b,mb) in zip(R,R[1:]):
    for i in range(N): bm.faces.new((a[i],a[(i+1)%N],b[(i+1)%N],b[i])).material_index=ma
fini("ECOPE_DOS_G",bm,["GE_PEINTURE","GE_NOIR"],"CARENAGES")
bpy.context.view_layer.update();bpy.ops.wm.save_mainfile()

