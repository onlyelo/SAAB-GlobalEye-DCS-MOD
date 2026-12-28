# etape 3, 2026-12-24T11:02:01.957Z

import bpy,bmesh,math
from mathutils import Vector
from mathutils.geometry import delaunay_2d_cdt
D=bpy.data;O=D.objects;o=O["PAROI_CABINE"];P=o.data
PR=[(-.073,1.242),(0.,1.244),(.07,1.2425),(.139,1.2367),(.209,1.2265),(.277,1.2135),(.344,1.1955),(.412,1.1745),(.476,1.150),(.541,1.121),(.603,1.089)]
def yz(z):
    for (a,b),(c,d) in zip(PR,PR[1:]):
        if z<=c: return b+(d-b)*(z-a)/(c-a)
    return PR[-1][1]
def nrm(z):
    e=.03;return Vector((0,2*e,yz(z-e)-yz(z+e))).normalized()
def boucle(cx,w,h,r,z0=.268):
    L=[]
    for q in range(4):
        a0=q*math.pi/2;sx=1 if q in(0,3) else -1;sz=1 if q in(0,1) else -1
        for k in range(9):
            a=a0+k*math.pi/16;L.append((cx+sx*(w-r)+r*math.cos(a),z0+sz*(h-r)+r*math.sin(a)))
        A=L[-1];q2=(q+1)%4;sx2=1 if q2 in(0,3) else -1;sz2=1 if q2 in(0,1) else -1
        B=(cx+sx2*(w-r)+r*math.cos(q2*math.pi/2),z0+sz2*(h-r)+r*math.sin(q2*math.pi/2))
        for k in(1,2,3): L.append((A[0]+(B[0]-A[0])*k/4,A[1]+(B[1]-A[1])*k/4))
    return L
def dedans(p,L):
    r=False;j=len(L)-1
    for i in range(len(L)):
        a,b=L[i],L[j]
        if (a[1]>p[1])!=(b[1]>p[1]) and p[0]<(b[0]-a[0])*(p[1]-a[1])/(b[1]-a[1])+a[0]: r=not r
        j=i
    return r
def cx_de(n):
    x=O["HUBLOT_"+n];b=[(x.matrix_world@Vector(c)).x for c in x.bound_box];return (min(b)+max(b))/2
bm=bmesh.new();bm.from_mesh(D.meshes["PAROI_CABINE_AVANT"])
for s,c0,c1,noms in((-1,.87,1.685,["D9"]),(-1,2.54,8.785,["D%d"%i for i in range(1,8)]),(1,6.28,8.785,["G1","G2","G3"])):
    F=[]
    for f in bm.faces:
        c=f.calc_center_median()
        if c.y*s>.9 and c0<c.x<c1 and 0<c.z<.541: F.append(f)
    S=set(F);B=[]
    for f in F:
        for e in f.edges:
            if len(e.link_faces)>1:
                if sum(1 for g in e.link_faces if g in S)==1: B.append(e)
            elif f.material_index==0:
                m=(e.verts[0].co+e.verts[1].co)/2
                if m.z<.01 or m.z>.53 or m.x<c0+.02 or m.x>c1-.02: B.append(e)
    B=list(dict.fromkeys(B))
    V=[];ix={};E=[]
    BV=list(dict.fromkeys(v for e in B for v in e.verts))
    for v in BV: ix[v]=len(V);V.append(Vector((v.co.x,v.co.z)))
    nb=len(BV);deg={}
    for e in B:
        a,b=ix[e.verts[0]],ix[e.verts[1]];E.append((a,b));deg[a]=deg.get(a,0)+1;deg[b]=deg.get(b,0)+1
    print(noms,len(F),len(B),"degre !=2:",[(tuple(round(k,3) for k in V[a]),d) for a,d in deg.items() if d!=2])
    X0=min(v[0] for v in V);X1=max(v[0] for v in V)
    CX=[cx_de(n) for n in noms];H=[boucle(cx,.174,.206,.1035) for cx in CX]
    for L in H:
        i0=len(V)
        for p in L: V.append(Vector(p))
        E+=[(i0+k,i0+(k+1)%len(L)) for k in range(len(L))]
    for z,_ in PR[2:9]:
        a=len(V);V.append(Vector((X0+.0005,z)));V.append(Vector((X1-.0005,z)));E.append((a,a+1))
    r=delaunay_2d_cdt(V,E,[],0,1e-5)
    nv=[]
    for i in range(len(r[0])):
        w=[k for k in r[3][i] if k<nb];nv.append(BV[w[0]] if w else None)
    bmesh.ops.delete(bm,geom=F,context='FACES_ONLY')
    for t in r[2]:
        c=sum((r[0][i] for i in t),Vector((0,0)))/len(t)
        if any(dedans(c,L) for L in H): continue
        for i in t:
            if nv[i] is None: nv[i]=bm.verts.new((r[0][i][0],s*yz(r[0][i][1]),r[0][i][1]))
        T=[nv[i] for i in t]
        if len(set(T))<3 or bm.faces.get(T): continue
        f=bm.faces.new(T);f.normal_update();f.smooth=True;f.material_index=0
        if f.normal.y*s>0: f.normal_flip()
    ii={}
    for i in range(len(r[0])):
        for k in r[3][i]: ii[k]=nv[i]
    k0=nb
    for cx in CX:
        prec=[ii[k0+k] for k in range(48)];k0+=48
        for w,h,rr,dep in((.1655,.1975,.0945,.004),(.1605,.1925,.0900,.014),(.160,.192,.0895,.0935)):
            R=[]
            for x,z in boucle(cx,w,h,rr):
                p=Vector((x,yz(z),z))+nrm(z)*dep;R.append(bm.verts.new((p.x,s*p.y,p.z)))
            for k in range(48):
                f=bm.faces.new((prec[k],prec[(k+1)%48],R[(k+1)%48],R[k]));f.smooth=True;f.material_index=1;f.normal_update()
                m=f.calc_center_median()-Vector((cx,0,.268));m.y=0
                if dep>.01:
                    if f.normal.dot(m)>0: f.normal_flip()
                elif f.normal.y*s>0: f.normal_flip()
            prec=R
bmesh.ops.delete(bm,geom=[e for e in bm.edges if not e.link_faces],context='EDGES')
for v in [v for v in bm.verts if not v.link_faces]: bm.verts.remove(v)
bm.to_mesh(P);P.update();bm.free();print(len(P.vertices),len(P.polygons))
S=D.scenes["RENDU"];e0=S.view_settings.exposure;S.view_settings.exposure=.75
p="C:\\Users\\JOUEUR\\AppData\\Local\\Temp\\claude\\s\\752409464844\\scratchpad\\"
c=O["RI_test"];d=c.copy();d.data=c.data.copy();d.name="RI_test2";S.collection.objects.link(d);d.data.lens=18
a=Vector((1.55,-.15,.35));b=Vector((2.05,-1.2,.2));d.location=a;d.rotation_quaternion=(b-a).to_track_quat('-Z','Y')
for c,f in(("RI_test","hub.png"),("RI_test2","hub2.png"),("RI_consoles","hub3.png")):
    S.camera=O[c];S.render.filepath=p+f;bpy.ops.render.render(write_still=True,scene="RENDU")
S.view_settings.exposure=e0

