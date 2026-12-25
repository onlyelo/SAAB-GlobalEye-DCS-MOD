# etape 2, 2026-12-24T10:22:21.999Z

import bpy,bmesh,math
from mathutils import Vector,Quaternion
D=bpy.data;O=D.objects
for l in "GD":
    o=O["TRAPPE_JAMBE_"+l]
    if abs(o["deg"])>120:
        q=Quaternion(Vector(o["axe"]),math.radians(o["deg"]*24/122))
        for v in o.data.vertices: v.co=q@v.co
        o["deg"]=o["deg"]*98/122;o.data.update()
C=Vector((10.498,0,-1.6));R=.165;YP=.146
def interp(T,x):
    # Hermite monotone simple
    n=len(T)
    for i in range(n-1):
        a,b=T[i],T[i+1]
        if x<=b[0] or i==n-2:
            h=b[0]-a[0];t=min(1,max(0,(x-a[0])/h));s=(b[1]-a[1])/h
            m0=s if i==0 else (s+(a[1]-T[i-1][1])/(a[0]-T[i-1][0]))/2
            m1=s if i==n-2 else (s+(T[i+2][1]-b[1])/(T[i+2][0]-b[0]))/2
            return a[1]*(2*t**3-3*t*t+1)+m0*h*(t**3-2*t*t+t)+b[1]*(3*t*t-2*t**3)+m1*h*(t**3-t*t)
def fini(name,bm,mats,org,ang=28):
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(ang)
    for f in bm.faces: f.smooth=True
    m=D.meshes.new(name);bm.to_mesh(m);bm.free()
    for k in mats: m.materials.append(D.materials[k])
    o=O.get(name)
    if not o: o=D.objects.new(name,m);D.collections["CAPTEURS"].objects.link(o)
    o.data=m;return o
# carenage
ZB=[(8.70,-1.24),(8.92,-1.376),(9.19,-1.563),(9.42,-1.674),(9.68,-1.755),(9.97,-1.784),(10.17,-1.772),(10.27,-1.755)]
WB=[(8.70,.02),(8.92,.115),(9.19,.198),(9.42,.248),(9.68,.285),(9.97,.303),(10.17,.300),(10.27,.294)]
XS=[8.70+(10.17-8.70)*i/44 for i in range(45)];rc=.075
XF=[10.27-rc+rc*math.sin(math.pi/2*i/9) for i in range(1,10)]
XS=[x for x in XS if x<10.27-rc-.004]+[10.27-rc]+XF
bm=bmesh.new();L=[]
for x in XS:
    zb=interp(ZB,x);w=interp(WB,x);k=max(0,(x-(10.27-rc))/rc);r=rc*(1-math.sqrt(max(0,1-k*k)));w-=r;zb+=r;z0=-1.15-(-1.15-zb)*.42;row=[]
    for j in range(5): row.append(bm.verts.new((x,w,-1.10+(z0+1.10)*j/5)))
    n=2.5
    for j in range(41):
        a=math.pi*j/40;c=math.cos(a);s=math.sin(a);row.append(bm.verts.new((x,w*math.copysign(abs(c)**(2/n),c),z0-(z0-zb)*s**(2/n))))
    for j in range(4,-1,-1): row.append(bm.verts.new((x,-w,-1.10+(z0+1.10)*j/5)))
    L.append(row)
for a,b in zip(L,L[1:]):
    for j in range(len(a)-1): bm.faces.new((a[j],a[j+1],b[j+1],b[j]))
bm.faces.new(L[-1])
fini("CARENAGE_EO",bm,["GE_PEINTURE"],None)
# embase : dessous plat, arete nette
def contour(P,n=16):
    Q=[]
    for i in range(len(P)-1):
        p0=P[max(0,i-1)] if i else (P[1][0],-P[1][1]);p1,p2=P[i],P[i+1];p3=P[min(len(P)-1,i+2)]
        for k in range(n):
            t=k/n;Q.append(tuple(.5*(2*p1[c]+(p2[c]-p0[c])*t+(2*p0[c]-5*p1[c]+4*p2[c]-p3[c])*t*t+(3*p1[c]-p0[c]-3*p2[c]+p3[c])*t**3) for c in(0,1)))
    Q.append(P[-1]);return Q
BAS=contour([(10.79,0),(10.785,.10),(10.745,.185),(10.62,.236),(10.40,.270),(10.15,.298),(9.90,.300),(9.62,.235)],8)
HT=contour([(10.925,0),(10.915,.13),(10.86,.225),(10.69,.292),(10.42,.318),(10.15,.324),(9.90,.312),(9.62,.235)],8)
ZE=-1.443;bm=bmesh.new();rows=[]
for f,z in((0,ZE),(.33,ZE+.055),(.66,ZE+.11),(1,ZE+.165),(1.6,ZE+.29)):
    r=[]
    for sg in(1,-1):
        K=list(zip(BAS,HT));K=K if sg>0 else K[:0:-1]
        for a,b in K: r.append(bm.verts.new((a[0]+(b[0]-a[0])*min(f,1.25),(a[1]+(b[1]-a[1])*min(f,1.25))*sg,z)))
    rows.append(r)
n=len(rows[0])
for a,b in zip(rows,rows[1:]):
    for j in range(n):
        if (rows[0][j].co-rows[0][(j+1)%n].co).length>1e-6: bm.faces.new((a[j],a[(j+1)%n],b[(j+1)%n],b[j]))
bm.faces.new(rows[0])
be=[e for e in bm.edges if all(v in rows[0] for v in e.verts)]
bmesh.ops.bevel(bm,geom=be,offset=.006,segments=2,profile=.5,affect='EDGES')
fini("EMBASE_EO",bm,["GE_PEINTURE"],None)
# plateau + fourche (repere centre boule)
bm=bmesh.new()
def disque(bm,r,z0,z1,n=64):
    A=[[bm.verts.new((q*math.cos(2*math.pi*i/n),q*math.sin(2*math.pi*i/n),z)) for i in range(n)] for q,z in((r,z0),(r,z1+.002),(r-.002,z1))]
    for a,b in zip(A,A[1:]):
        for i in range(n): bm.faces.new((a[i],a[(i+1)%n],b[(i+1)%n],b[i]))
    bm.faces.new(A[-1])
disque(bm,.214,.17,.150)
RJ=.106;RS=.205
for sg in(1,-1):
    G=[]  # anneaux concentriques deformes : demi-cercle bas + montant
    N=32
    def prof(q):
        P=[]
        for i in range(N+1):
            a=math.pi+math.pi*i/N;P.append((q*math.cos(a),q*math.sin(a)))
        return [(-q,.151),(-q,.10),(-q,.05)]+P+[(q,.05),(q,.10),(q,.151)]
    qs=[0,.25,.5,.75,.92,1]
    for q in qs:
        G.append([bm.verts.new((x,sg*(math.sqrt(RS*RS-x*x-min(0,z)**2)-(.004 if q==1 else 0)),z)) for x,z in prof(RJ*q)])
    G.append([bm.verts.new((x,sg*.150,z)) for x,z in prof(RJ)])
    for a,b in zip(G,G[1:]):
        for i in range(len(a)-1): bm.faces.new((a[i],a[i+1],b[i+1],b[i]))
    bm.faces.new(G[-1])
bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-5);bmesh.ops.dissolve_degenerate(bm,edges=bm.edges,dist=1e-6)
fini("EO_AZIMUT",bm,["GE_PEINTURE"],None,35)
# boule tronquee sur les cotes, optiques a fleur
def dirv(az,el): a=math.radians(az);e=math.radians(el);return Vector((math.cos(e)*math.cos(a),math.cos(e)*math.sin(a),math.sin(e)))
LEN=[("EO_OPTIQUE_1",dirv(0,6),.066),("EO_OPTIQUE_2",dirv(37,-29),.036),("EO_OPTIQUE_3",dirv(-37,-29),.036),("EO_OPTIQUE_4",dirv(43,-1),.016),("EO_OPTIQUE_5",dirv(0,-44),.021)]
bm=bmesh.new();bmesh.ops.create_uvsphere(bm,u_segments=96,v_segments=64,radius=R)
for d,h in((Vector((0,1,0)),YP),(Vector((0,-1,0)),YP)):
    bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],dist=1e-5,plane_co=d*h,plane_no=d,clear_outer=True)
    bmesh.ops.edgeloop_fill(bm,edges=[e for e in bm.edges if e.is_boundary])
for n,d,a in LEN:
    h=math.sqrt(R*R-a*a)
    bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],dist=1e-5,plane_co=d*h,plane_no=d,clear_outer=True)
    E=[e for e in bm.edges if e.is_boundary];V=list({v for e in E for v in e.verts})
    # anneaux reguliers : bague, chanfrein, puits, fond
    N=48;u=d.orthogonal().normalized();w=d.cross(u);A=[]
    for q,p in((a*.985,0),(a*.86,0),(a*.84,-.002),(a*.84,-.012)):
        A.append([bm.verts.new(d*(h+p)+u*q*math.cos(2*math.pi*i/N)+w*q*math.sin(2*math.pi*i/N)) for i in range(N)])
    E0=[bm.edges.new((A[0][i],A[0][(i+1)%N])) for i in range(N)]
    bmesh.ops.bridge_loops(bm,edges=E+E0)
    for x,y in zip(A,A[1:]):
        for i in range(N): bm.faces.new((x[i],x[(i+1)%N],y[(i+1)%N],y[i])).material_index=0 if y is not A[3] else 1
    bm.faces.new(A[3]).material_index=1
    g=bmesh.new();g0=[]
    for q,p in((a*.835,-.007),(a*.6,-.0052),(a*.3,-.0043)):
        g0.append([g.verts.new(d*(h+p)+u*q*math.cos(2*math.pi*i/N)+w*q*math.sin(2*math.pi*i/N)) for i in range(N)])
    c=g.verts.new(d*(h-.004))
    for x,y in zip(g0,g0[1:]):
        for i in range(N): g.faces.new((x[i],x[(i+1)%N],y[(i+1)%N],y[i]))
    for i in range(N): g.faces.new((g0[-1][i],g0[-1][(i+1)%N],c))
    for f in g.faces: f.normal_update()
    if sum(f.normal.dot(d) for f in g.faces)<0: bmesh.ops.reverse_faces(g,faces=g.faces)
    for f in g.faces: f.smooth=True
    m=D.meshes.new(n);g.to_mesh(m);g.free();m.materials.append(D.materials["GE_VERRE"]);o=O.get(n)
    if not o:
        o=D.objects.new(n,m);D.collections["CAPTEURS"].objects.link(o)
    o.data=m;o.parent=O["EO_BOULE"];o.matrix_parent_inverse.identity();o.location=(0,0,0)
fini("EO_BOULE",bm,["GE_PEINTURE","GE_NOIR"],None,20)
bpy.context.view_layer.update()
F=O["REF_FUSELAGE_LISSE"].data
print([round(min(v.co.z for v in F.vertices if abs(v.co.x-x)<.15),3) for x in(8.8,9.2,9.7,10.2,10.7,10.9)])
bpy.ops.wm.save_mainfile()

