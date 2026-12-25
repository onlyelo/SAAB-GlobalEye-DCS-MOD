# etape 3, 2026-12-24T11:16:00.186Z
import bpy,bmesh,math
from mathutils import Vector,Quaternion
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects;CL=D.collections["LOGEMENTS"]
# copies de surete
CC=D.collections["_CONSTRUCTION"]
for n in("KARMAN","AILE_G_INT","AILE_D_INT","PLANCHER_POSTE","DESSOUS_PLANCHE"):
    if not O.get("SAUV3_"+n):
        q=O[n].copy();q.data=O[n].data.copy();q.name="SAUV3_"+n;CC.objects.link(q)
SRC={n:D.objects["SAUV_"+n].data for n in("AILE_G_INT","AILE_D_INT","CABINE_PILOTAGE")};SRC["KARMAN"]=D.meshes["KARMAN_FIN"]
BV={n:BVHTree.FromPolygons([v.co for v in m.vertices],[p.vertices for p in m.polygons]) for n,m in SRC.items()}
def skin(x,y,L):
    for j in((0,0),(.0007,.0004),(-.0009,.0006),(.002,-.0017),(-.003,.0023),(.006,-.005),(-.008,-.007)):
        z=[]
        for n in L:
            h=BV[n].ray_cast(Vector((x+j[0],y+j[1],-4)),Vector((0,0,1)))
            if h[0]: z.append(h[0].z)
        if z: return min(z)
    print("PAS DE PEAU",x,y);return -1.3
def haut(x,y,L):
    z=[-9];b=skin(x,y,L)
    for n in L:
        h=BV[n].ray_cast(Vector((x,y,-.3)),Vector((0,0,-1)))
        if h[0] and h[0].z>b+.12: z.append(h[0].z)
    return max(z) if max(z)>-9 else -.3
def cutbox(bm,x0,x1,y0,y1,zm,z0=-9):
    e=.02
    for co,no in(((x0,0,0),(1,0,0)),((x1,0,0),(1,0,0)),((0,y0,0),(0,1,0)),((0,y1,0),(0,1,0))):
        F=[]
        for f in bm.faces:
            X=[v.co.x for v in f.verts];Y=[v.co.y for v in f.verts];Z=[v.co.z for v in f.verts]
            if max(X)>x0-e and min(X)<x1+e and max(Y)>y0-e and min(Y)<y1+e and min(Z)<zm and max(Z)>z0: F.append(f)
        if not F: return
        E={k for f in F for k in f.edges};V={k for f in F for k in f.verts}
        bmesh.ops.bisect_plane(bm,geom=list(V)+list(E)+F,plane_co=co,plane_no=no,dist=.0002)
    K=[]
    for f in bm.faces:
        c=f.calc_center_median()
        if x0<c.x<x1 and y0<c.y<y1 and z0<c.z<zm: K.append(f)
    bmesh.ops.delete(bm,geom=K,context='FACES');return len(K)
def coupe(n,L):
    o=O[n];bm=bmesh.new();bm.from_mesh(o.data);bmesh.ops.transform(bm,matrix=o.matrix_world,verts=bm.verts)
    r=[cutbox(bm,*q) for q in L];bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS')
    bmesh.ops.transform(bm,matrix=o.matrix_world.inverted(),verts=bm.verts);bm.to_mesh(o.data);bm.free();o.data.update();print(n,r)
YC=1.45;YD=1.66;YE=1.985;XA=13.437
def mir(b): return(b[0],b[1],-b[3],-b[2])+tuple(b[4:])
A=[(-1.70,-1.15,YC,YD,-1.2),(-1.15,-.58,1.96,YE,-1.2)]
coupe("AILE_G_INT",A);coupe("AILE_D_INT",[mir(b) for b in A]);coupe("KARMAN",A[:1]+[mir(A[0])])
P=[(12.146,12.74,-.254,.254,-.40,-1.3),(12.716,XA,-.374,.374,-.40,-1.3)]
coupe("PLANCHER_POSTE",P);coupe("DESSOUS_PLANCHE",P)
# ---- logements
for o in list(CL.objects): D.objects.remove(o)
def box(bm,c,u,v,w,mi=0):
    P=[bm.verts.new(c+u*a+v*b+w*d) for a in(-1,1) for b in(-1,1) for d in(-1,1)]
    for q in((0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)): bm.faces.new([P[i] for i in q]).material_index=mi
def bay(name,xs,ys,H,L,s=1):
    bm=bmesh.new();inside=[]
    def hz(c,i,j): return H[c][(i-c[0])+2*(j-c[1])]
    def wall(p,q,za,zb,inn,ext):
        n=max(1,round((q-p).length/.03));A=[]
        for k in range(n+1):
            r=p.lerp(q,k/n);top=za+(zb-za)*k/n;t=r+inn*.0015;bot=skin(t.x,t.y,L)+.0004 if ext is None else ext[0]+(ext[1]-ext[0])*k/n
            A.append((bm.verts.new((r.x,r.y,bot)),bm.verts.new((r.x,r.y,top))))
        for a,b in zip(A,A[1:]):
            f=bm.faces.new((a[0],b[0],b[1],a[1]));inside.append((f,inn))
        if ext is None:
            d=(q-p).normalized();m=max(1,round((q-p).length/.23))
            # joint d'etancheite : bourrelet continu derriere le bord de trappe
            J=[]
            for k in range(n+1):
                r=p.lerp(q,k/n);z=skin(r.x+inn.x*.0015,r.y+inn.y*.0015,L)+.026
                J.append([bm.verts.new((r.x+inn.x*a,r.y+inn.y*a,z+h)) for a,h in((0,0),(.010,0),(.014,.004),(.014,.010),(.010,.014),(0,.014))])
            for a,b in zip(J,J[1:]):
                for i in range(5):
                    f=bm.faces.new((a[i],b[i],b[i+1],a[i+1]));f.material_index=1
            for k in range(1,m):
                r=p.lerp(q,k/m)+inn*.010;b=skin(r.x,r.y,L)+.046;t=za+(zb-za)*k/m-.004
                if t-b>.08: box(bm,Vector((r.x,r.y,(b+t)/2)),d*.006,inn*.010,Vector((0,0,(t-b)/2)))
    for c in H:
        i,j=c;P=[Vector((xs[i],ys[j]*s,0)),Vector((xs[i+1],ys[j]*s,0)),Vector((xs[i],ys[j+1]*s,0)),Vector((xs[i+1],ys[j+1]*s,0))]
        f=bm.faces.new([bm.verts.new((P[k].x,P[k].y,H[c][k])) for k in(0,1,3,2)]);inside.append((f,Vector((0,0,-1))))
        for (di,dj),(a,b),inn in(((-1,0),(0,2),Vector((1,0,0))),((1,0),(1,3),Vector((-1,0,0))),((0,-1),(0,1),Vector((0,s,0))),((0,1),(2,3),Vector((0,-s,0)))):
            nb=(i+di,j+dj)
            if nb in H:
                ij=[(i+k%2,j+k//2) for k in(a,b)];z=[hz(nb,*q) for q in ij]
                if z[0]<H[c][a]-.001 or z[1]<H[c][b]-.001: wall(P[a],P[b],H[c][a],H[c][b],inn,z)
            else: wall(P[a],P[b],H[c][a],H[c][b],inn,None)
    for f,n in inside:
        f.normal_update()
        if f.normal.dot(n)<0: f.normal_flip()
    m=D.meshes.new(name);bm.to_mesh(m);bm.free();o=D.objects.new(name,m);m.materials.append(D.materials["GE_PUITS"]);m.materials.append(D.materials["GE_NOIR"]);CL.objects.link(o)
zc=-.765
for s,l in((1,'G'),(-1,'D')):
    L=["KARMAN","AILE_%s_INT"%l];xs=[-1.70,-1.15,-.58];ys=[.17,1.10,YC,YD,YE]
    def hh(x,y,z):
        m=min([haut(x+a,(y+b_)*s,L) for a in(-.06,0,.06) for b_ in(-.04,0,.04)])-.025;return min(z,m)
    H={}
    for i in(0,1):
        for j in range(4):
            if i==0 and j==3: continue
            z=[zc,zc,-.80,-.965,-.965];H[(i,j)]=[hh(xs[i],ys[j],z[j]) if j else zc,hh(xs[i+1],ys[j],z[j]) if j else zc,hh(xs[i],ys[j+1],z[j+1]),hh(xs[i+1],ys[j+1],z[j+1])]
    if s>0: print({k:[round(q,3) for q in v] for k,v in H.items()})
    bay("LOGEMENT_PRINC_"+l,xs,ys,H,L,s)
bay("LOGEMENT_AV",[11.78,12.15,12.72,XA],[-.37,-.25,.25,.37],{(0,1):[-1.02]*4,(1,1):[-.47]*4,(2,0):[-.47]*4,(2,1):[-.47]*4,(2,2):[-.47]*4},["CABINE_PILOTAGE"])
print([(o.name,len(o.data.polygons)) for o in CL.objects])
