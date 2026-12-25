import bpy,bmesh,math
from mathutils import Vector
SX,OX,SY,OZ=1.0405,14.4,1.0437,-.665
def T(p): return Vector((SX*p[0]+OX,SY*p[1],p[2]+OZ))
CE=bpy.data.collections["EMPENNAGE"]
for n in("DERIVE_BAS","DERIVE_HAUT","GOUVERNE_DIRECTION"): bpy.data.objects.remove(bpy.data.objects[n])
def smooth(tab,k,x,key=0):
    t=[tab[i] for _,i in sorted((r[key],i) for i,r in enumerate(tab))];n=len(t);h=[t[i+1][key]-t[i][key] for i in range(n-1)];d=[(t[i+1][k]-t[i][k])/h[i] for i in range(n-1)];m=[d[0]]
    for i in range(1,n-1):
        if d[i-1]*d[i]<=0:m.append(0)
        else:
            a=2*h[i]+h[i-1];b=h[i]+2*h[i-1];m.append((a+b)/(a/d[i-1]+b/d[i]))
    m.append(d[-1]);x=min(max(x,t[0][key]),t[-1][key]);i=0
    while i<n-2 and t[i+1][key]<x:i+=1
    u=(x-t[i][key])/h[i]
    return (1+2*u)*(1-u)**2*t[i][k]+u*(1-u)**2*h[i]*m[i]+u*u*(3-2*u)*t[i+1][k]+u*u*(u-1)*h[i]*m[i+1]
def yt(x,tc):
    x=min(max(x,0),1);return 5*tc*(.2969*math.sqrt(x)-.126*x-.3516*x*x+.2843*x**3-.1036*x**4)+.0015*x
def cs(a,b,n):
    u=math.sqrt(a);v=math.sqrt(b);return [(u+(v-u)*i/n)**2 for i in range(n+1)]
def bez(a,b,c,n): return [a*(1-i/n)**2+b*2*(i/n)*(1-i/n)+c*(i/n)**2 for i in range(n+1)]
def prof(kind,tc,h=.7):
    e=.004
    if kind=='full': return [Vector((x,yt(x,tc))) for x in reversed(cs(0,1,26))]+[Vector((x,-yt(x,tc))) for x in cs(0,1,26)][1:]
    if kind=='box': return [Vector((x,yt(x,tc))) for x in reversed(cs(0,h-e,22))]+[Vector((x,-yt(x,tc))) for x in cs(0,h-e,22)][1:]+bez(Vector((h-e,-yt(h,tc))),Vector((h-.045,0)),Vector((h-e,yt(h,tc))),8)[1:-1]
    n=10;k=(1-h)/n
    return [Vector((1-k*i,yt(1-k*i,tc))) for i in range(n+1)]+bez(Vector((h,yt(h,tc))),Vector((h-.035,0)),Vector((h,-yt(h,tc))),8)[1:-1]+[Vector((h+k*i,-yt(h+k*i,tc))) for i in range(n+1)]
def loft(bm,secs):
    V=[[bm.verts.new(p) for p in s] for s in secs];n=len(V[0])
    for a,b in zip(V,V[1:]):
        for i in range(n): bm.faces.new((a[i],a[(i+1)%n],b[(i+1)%n],b[i]))
    f=[bm.faces.new(V[0]),bm.faces.new(V[-1])];bmesh.ops.triangulate(bm,faces=f,ngon_method='EAR_CLIP')
def fini(name,bm,hinge=None):
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(38)
    for f in bm.faces: f.smooth=True
    m=bpy.data.meshes.new(name);bm.to_mesh(m);bm.free();o=bpy.data.objects.new(name,m);m.materials.append(bpy.data.materials["GE_PEINTURE"])
    if hinge:
        a,b=hinge;o.location=(a+b)/2
        for v in m.vertices: v.co-=o.location
        o["axe"]=(b-a).normalized()
    CE.objects.link(o)
LEz=[(-19.75,1.2),(-19.95,1.9),(-20.12,2.2),(-20.32,2.42),(-20.62,2.62),(-21.01,2.90),(-21.98,3.75),(-22.95,4.59),(-23.57,5.18),(-23.75,5.3)]
def fst(z):
    a=smooth(LEz,0,z,1);b=-24.21-.692*(z-1.28);c=a-b;return (Vector((a,0,z)),Vector((-c,0,0)),Vector((0,c,0)))
def ftc(z): return min(.105,-.42/fst(z)[1].x)
def hh(z):
    s=fst(z);X=-23.0-(z-1.5)*(25.40-23.0)/3.05;return (X-s[0].x)/s[1].x
def rng(a,b,h):
    n=max(1,round((b-a)/h));return [a+(b-a)*i/n for i in range(n+1)]
def fsec(z,k):
    st=fst(z);return [T(st[0]+st[1]*p.x+st[2]*p.y) for p in prof(k,ftc(z),hh(z))]
for nm,bays in(("DERIVE_BAS",[(1.2,1.5,'full'),(1.5,3.1,'box')]),("DERIVE_HAUT",[(3.1,4.55,'box'),(4.55,5.2,'full')])):
    bm=bmesh.new()
    for a,b,k in bays: loft(bm,[fsec(z,k) for z in rng(a,b,.1)])
    fini(nm,bm)
bm=bmesh.new();loft(bm,[fsec(z,'gov') for z in rng(1.51,4.54,.15)])
def fh(z):
    s=fst(z);return T(s[0]+s[1]*(hh(z)+.012))
fini("GOUVERNE_DIRECTION",bm,(fh(1.51),fh(4.54)))
# rotation d'essai : la gouverne tourne-t-elle sans quitter son logement ?
print("h",[round(hh(z),3) for z in(1.5,2,2.5,3,3.5,4,4.5)])
s=bpy.data.scenes["RENDU"];s.camera=bpy.data.objects["R_arriere"];bpy.data.objects["REND_SOL"].hide_render=False
s.render.filepath="D:\\DEVELOPPEMENT\\GLOBALEYE-DCS\\rendus\\etape1_arriere.png";bpy.ops.render.render(scene="RENDU",write_still=True)
sc=bpy.data.scenes["COMPARAISON"];im=next(n for n in sc.node_tree.nodes if n.type=='IMAGE')
F={"v5":"ab729fdd","v2":"4dbcf544","v3":"da3112ad","v4":"e371ba9d","v6":"dda2a00d"}
for k,h in F.items():
    sc.camera=bpy.data.objects["CMP_"+k];im.image=next(i for i in bpy.data.images if h in i.filepath)
    sc.render.filepath="D:\\DEVELOPPEMENT\\GLOBALEYE-DCS\\rendus\\comparaison_"+k+".png";bpy.ops.render.render(scene="COMPARAISON",write_still=True)
bpy.ops.wm.save_mainfile()
