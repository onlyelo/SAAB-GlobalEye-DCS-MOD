# consoles et train avant, 2026-12-24T15:53:59.269Z
import bpy,bmesh,math
from mathutils import Vector,Quaternion,Matrix
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
for x in O:
    if "tmp_base" in x:
        b=list(x["tmp_base"]);x.matrix_basis=Matrix([b[i*4:i*4+4] for i in range(4)]);del x["tmp_base"]
bpy.context.view_layer.update()
Y=Vector((0,1,0));X=Vector((1,0,0));Zv=Vector((0,0,1));H=Vector((11.787,0,-1.347));P=Vector((11.9,0,-1.2));TH=.018
A=Vector((.0833,0,-.99652)).normalized();F=Vector((.99652,0,.0833)).normalized()
MT=["PEAU_FUS_AV","GE_PEINTURE","GE_BLANC","GE_METAL_BRUT","GE_NOIR","GE_ROUGE"]
ech={1:1.2,2:.6,3:.5,4:.5,5:.04}
nap=D.meshes["TRAPPE_AV_NAPPE"];BV=BVHTree.FromPolygons([v.co for v in nap.vertices],[p.vertices for p in nap.polygons])
def zi(x,y):
    h=BV.ray_cast(Vector((x,max(-.147,min(.147,y)),-4)),Zv);return h[0].z+TH
Q=P+A*.72-F*.095;Q1=P+Quaternion(Y,math.radians(-105.2))@(Q-P);sol=[]
for k in range(500,820):
    S=k/1000;R=Vector((H.x+S,0,zi(H.x+S,0)+.032));L=(Q1-R).length
    for d in range(990,1080):
        e=abs((Q-(H+Quaternion(Y,math.radians(d/10))@(R-H))).length-L)
        if e<.00025: sol.append((abs(d/10-104),S,d/10,round(L,3),e))
sol.sort();print(sol[:4]);S=sol[0][1];DO=sol[0][2];R=Vector((H.x+S,0,zi(H.x+S,0)+.032));Lr=(Q1-R).length
bm=bmesh.new();bm.from_mesh(nap);bm.normal_update()
if sum(f.normal.z for f in bm.faces)>0: bmesh.ops.reverse_faces(bm,faces=list(bm.faces));bm.normal_update()
uv=bm.loops.layers.uv.active;F0=list(bm.faces);bords=[e for e in bm.edges if len(e.link_faces)==1];h={v:bm.verts.new(v.co-v.normal*TH) for v in list(bm.verts)}
for f in F0:
    f.material_index=0;g=bm.faces.new([h[v] for v in reversed(f.verts)]);g.material_index=2
    for l in g.loops: l[uv].uv=(l.vert.co.x/.6,l.vert.co.y/.6)
for e in bords:
    f=e.link_faces[0];l=[l for l in f.loops if l.edge==e][0];a,b=l.vert,l.link_loop_next.vert;ua,ub=l[uv].uv.copy(),l.link_loop_next[uv].uv.copy();g=bm.faces.new((b,a,h[a],h[b]));g.material_index=0
    for k,u in zip(g.loops,(ub,ua,ua,ub)): k[uv].uv=u
fait=set(bm.faces)
def base(ax):
    t=Y if abs(ax.y)<.9 else X;x=t.cross(ax).normalized();return x,ax.cross(x)
def tour(o,ax,prof,m,n=16):
    ax=ax.normalized();x,y=base(ax);Rg=[[bm.verts.new(o+ax*t+(x*math.cos(2*math.pi*i/n)+y*math.sin(2*math.pi*i/n))*r) for i in range(n)] for t,r in prof]
    for a,b in zip(Rg,Rg[1:]):
        for i in range(n):
            f=bm.faces.new((a[i],a[(i+1)%n],b[(i+1)%n],b[i]));f.material_index=m
    f=bm.faces.new(Rg[0][::-1]);f.material_index=m;f=bm.faces.new(Rg[-1]);f.material_index=m
def cyl(a,b,r,m=2,n=16):
    l=(b-a).length;c=min(.002,r*.3);tour(a,b-a,[(0,r-c),(c,r),(l-c,r),(l,r-c)],m,n)
def boite(c,dx,dy,dz,m=2,ch=.002):
    g=bmesh.ops.create_cube(bm,size=1)["verts"]
    for q in g: q.co=c+Vector((q.co.x*dx,q.co.y*dy,q.co.z*dz))
    fs={f for q in g for f in q.link_faces}
    for f in fs: f.material_index=m
    r=bmesh.ops.bevel(bm,geom=list({e for f in fs for e in f.edges}),offset=min(ch,.3*min(dx,dy,dz)),segments=1,affect="EDGES",profile=.5)
    for f in r["faces"]: f.material_index=m
def nerf(pts,cote,w,ht,m=2):
    Rg=[]
    for p in pts: Rg.append([bm.verts.new(p+cote*a*w+Zv*b) for a,b in((-1,-.003),(1,-.003),(1,ht*.25),(.45,ht),(-.45,ht),(-1,ht*.25))])
    for a,b in zip(Rg,Rg[1:]):
        for k in range(6):
            f=bm.faces.new((a[k],b[k],b[(k+1)%6],a[(k+1)%6]));f.material_index=m
    f=bm.faces.new(Rg[0]);f.material_index=m;f=bm.faces.new(Rg[-1][::-1]);f.material_index=m
for y in(-.118,.118): nerf([Vector((x,y,zi(x,y))) for x in[11.83+.85*i/24 for i in range(25)]],Y,.010,.016)
for y in(-.045,.045): nerf([Vector((x,y,zi(x,y))) for x in[11.83+.85*i/24 for i in range(25)]],Y,.007,.013)
for x in(11.84,11.98,12.12,12.26,12.40,12.62,12.675): nerf([Vector((x,y,zi(x,y))) for y in[-.128+.256*i/12 for i in range(13)]],X,.008,.013)
for i in range(22):
    for s in(1,-1):
        x=11.82+.87*i/21;p=Vector((x,.136*s,zi(x,.136*s)));tour(p-Zv*.0005,Zv,[(0,.0038),(.0014,.0032),(.0020,.0016)],3,8)
for s in(1,-1): nerf([Vector((x,.1455*s,zi(x,.1455*s))) for x in[11.80+.90*i/24 for i in range(25)]],Y,.003,.004,4)
xc=R.x+.06 if R.x<12.50 else 12.62-.025
nerf([Vector((xc,y,zi(xc,y))) for y in[-.143+.286*i/14 for i in range(15)]],X,.0035,.002,4)
for i in range(14):
    y=-.134+.268*i/13;cyl(Vector((xc,y-.0085,zi(xc,y)+.003)),Vector((xc,y+.0085,zi(xc,y)+.003)),.0042,3,8)
for y in(-.105,0,.105):
    cyl(H+Y*(y-.022),H+Y*(y+.022),.0065,1,16);cyl(H+Y*(y-.026),H+Y*(y+.026),.0035,3,8);boite(Vector((11.815,y,zi(11.815,y)+.002)),.052,.040,.006);boite(Vector((11.7935,y,(H.z+zi(11.8,y))/2)),.010,.036,abs(zi(11.8,y)-H.z)+.004,1)
    for a in(-.012,.012): tour(Vector((11.825,y+a,zi(11.825,y)+.004)),Zv,[(0,.0045),(.0035,.0045),(.0045,.003)],3,6)
zb=zi(R.x,0);boite(Vector((R.x,0,zb+.004)),.080,.074,.010)
for s in(1,-1):
    pr=[(-.026,zb+.004),(.026,zb+.004),(.013,R.z+.006),(.006,R.z+.013),(-.006,R.z+.013),(-.013,R.z+.006)];q=[[bm.verts.new(Vector((R.x+a,s*.0185+e*.0035,b))) for a,b in pr] for e in(-1,1)]
    for k in range(6):
        f=bm.faces.new((q[0][k],q[0][(k+1)%6],q[1][(k+1)%6],q[1][k]));f.material_index=2
    f=bm.faces.new(q[0][::-1]);f.material_index=2;f=bm.faces.new(q[1]);f.material_index=2
    for a in(-.030,.030): tour(Vector((R.x+a,s*.028,zb+.009)),Zv,[(0,.005),(.004,.005),(.005,.0035)],3,6)
cyl(R-Y*.027,R+Y*.027,.0065,3,12)
for m,a,b,dz in((2,.030,.017,.0009),(5,.026,.014,.0016)):
    f=bm.faces.new([bm.verts.new(Vector((12.19+i*a,.080+j*b,zi(12.19+i*a,.080+j*b)+dz))) for i,j in((-1,-1),(1,-1),(1,1),(-1,1))]);f.material_index=m
new=[f for f in bm.faces if f not in fait];bmesh.ops.recalc_face_normals(bm,faces=[f for f in new if len(f.verts)!=4 or any(len(e.link_faces)>1 for e in f.edges)]);bm.normal_update()
for f in new:
    e=ech[f.material_index];a=[abs(z) for z in f.normal];ax=a.index(max(a))
    for l in f.loops:
        q=l.vert.co;l[uv].uv=(q.y/e,q.z/e) if ax==0 else (q.x/e,q.z/e) if ax==1 else (q.x/e,q.y/e)
ang=DO;an=[];bi=[]
for k in range(25):
    t=k/24;Qt=P+Quaternion(Y,math.radians(-105.2*t))@(Q-P);b=(9,ang)
    for pas in(.5,.02,.001):
        c0=b[1];b=min((abs((Qt-(H+Quaternion(Y,math.radians(c0+x*pas))@(R-H))).length-Lr),c0+x*pas) for x in range(-30,31) if c0+x*pas<=DO+.05)
    ang=b[1];d=Qt-(H+Quaternion(Y,math.radians(ang))@(R-H));an.append((.2+.6*t,ang));bi.append((.2+.6*t,math.degrees(math.atan2(-d.z,d.x)),d.length))
print("fin",round(an[-1][1],2),"depart",round(an[0][1],2),"ecart",round(max(abs(b[2]-Lr) for b in bi),5),"bielle",round(Lr,3),[round(b[1]) for b in bi][::4])
q=Quaternion(Y,math.radians(DO))
for v in bm.verts: v.co=q@(v.co-H)
o=O["TRAPPE_JAMBE_AV"];me=o.data;me.materials.clear()
for m in MT: me.materials.append(D.materials[m])
for f in bm.faces: f.smooth=True
bm.to_mesh(me);bm.free();me.set_sharp_from_angle(angle=math.radians(35))
def cles(L):
    k=[0.0,0.0]
    for t,a in L: k+=[float(t),float(a)]
    return k+[1.0,float(L[-1][1])]
an[0]=(.2,DO);an[-1]=(.8,0.0);o["cles"]=cles([(t,a-DO) for t,a in an])
R0=H+q@(R-H);d=(Q-R0).normalized();bm=bmesh.new();uv=bm.loops.layers.uv.new("UVMap")
tour(R0+d*.012,d,[(0,.007),(.004,.0095),(.05,.0095),(.052,.012),(.075,.012),(.077,.0095),(Lr-.076,.0095),(Lr-.074,.0125),(Lr-.050,.0125),(Lr-.048,.0095),(Lr-.028,.0095),(Lr-.024,.007)],2,16)
for c in(R0,Q): cyl(c-Y*.0135,c+Y*.0135,.0135,2,18)
cyl(Q-Y*.026,Q+Y*.026,.0065,3,12);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.normal_update()
for f in bm.faces:
    f.smooth=True;e=ech[f.material_index];f.material_index-=2;a=[abs(z) for z in f.normal];ax=a.index(max(a))
    for l in f.loops:
        k=l.vert.co;l[uv].uv=(k.y/e,k.z/e) if ax==0 else (k.x/e,k.z/e) if ax==1 else (k.x/e,k.y/e)
for v in bm.verts: v.co-=R0
b=O["BIELLE_TRAPPE_AV"];me=b.data;bm.to_mesh(me);bm.free();me.set_sharp_from_angle(angle=math.radians(35));b.location=R0-H
a0=an[0][1];g0=bi[0][1];b["cles"]=cles([(t,(g-g0)-(a-a0)) for (t,a),(t2,g,l) in zip(an,bi)])
# ---- lampe : une par phare
L=O["LUM_TRAIN"];dx=Vector((1,0,-.03)).normalized()
for c,s in(("G",1),("D",-1)):
    n="LUM_TRAIN_"+c;l=O.get(n)
    if l is None:
        l=L.copy();l.data=L.data.copy();l.name=n;l.data.name=n
        for k in L.users_collection: k.objects.link(l)
    l.parent=O["PHARE_TRAIN_"+c];l.matrix_parent_inverse=Matrix();M=O["PHARE_TRAIN_"+c].matrix_world
    pos=P+A*.742+F*.066+Y*.0835*s+dx*.085;rot=(-dx).to_track_quat("Z","Y").to_matrix().to_4x4()
    l.matrix_basis=M.inverted()@(Matrix.Translation(pos)@rot);l["cd"]=L["cd"]/2;l.data.energy=L.data.energy/2
D.objects.remove(L);bpy.context.view_layer.update()
print([(l.name,[round(x,3) for x in l.matrix_world.translation],[round(x,3) for x in (l.matrix_world.to_3x3()@Vector((0,0,-1)))],l["cd"]) for l in O if l.type=="LIGHT" and "TRAIN" in l.name])
