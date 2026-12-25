# etape 3, 2026-12-24T12:50:02.870Z
import bpy,bmesh,math
from math import sin,cos,pi,radians
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
def frep(o,t,yaw=0):
    a=radians(t);s,c=sin(a),cos(a);M=Matrix(((0,s,-c),(-1,0,0),(0,c,s))).to_4x4();return Matrix.Translation(o)@Matrix.Rotation(radians(yaw),4,'Z')@M
FP=frep((11.29,0,-.285),83.4);FL=frep((11.94,0,.115),10);FS=frep((11.515,0,.9375),-70.4)
def tour(bm,M,pr,s,mi,lis=True):
    an=[]
    for r,h in pr: an.append([bm.verts.new(M@Vector((r*cos(2*pi*(i+.5)/s),r*sin(2*pi*(i+.5)/s),h))) for i in range(s)] if r>1e-6 else [bm.verts.new(M@Vector((0,0,h)))])
    F=[]
    for k in range(len(an)-1):
        A,B=an[k],an[k+1]
        for i in range(s):
            j=(i+1)%s
            f=bm.faces.new((A[0],B[i],B[j])) if len(A)==1 else bm.faces.new((A[i],A[j],B[0])) if len(B)==1 else bm.faces.new((A[i],A[j],B[j],B[i]))
            f.material_index=mi[k] if isinstance(mi,list) else mi;f.smooth=lis;F.append(f)
    return F
def boite(bm,M,c,d,mi,b=0,seg=2):
    t=bmesh.new();bmesh.ops.create_cube(t,size=1);bmesh.ops.scale(t,vec=d,verts=t.verts)
    if b: bmesh.ops.bevel(t,geom=t.edges[:],offset=b,segments=seg,affect='EDGES',profile=.5)
    for f in t.faces: f.material_index=mi;f.smooth=True
    t.transform(M@Matrix.Translation(Vector(c)));m=D.meshes.new("_t");t.to_mesh(m);t.free();bm.from_mesh(m);D.meshes.remove(m)
def lissage(bm,a=.6):
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<a
def stade(x,y,w,h,n=7):
    r=w/2;P=[]
    for i in range(n+1): a=pi*i/n;P.append((x+r*cos(a),y+h/2-r+r*sin(a)))
    for i in range(n+1): a=pi+pi*i/n;P.append((x+r*cos(a),y-h/2+r+r*sin(a)))
    return P
def rond(x,y,r,n=40): return [(x+r*cos(2*pi*(i+.5)/n),y+r*sin(2*pi*(i+.5)/n)) for i in range(n)]
def dedans(p,Q):
    s=0
    for i in range(len(Q)):
        a,b=Q[i],Q[(i+1)%len(Q)];c=(b[0]-a[0])*(p[1]-a[1])-(b[1]-a[1])*(p[0]-a[0])
        if abs(c)<1e-12: continue
        if s==0: s=1 if c>0 else -1
        elif (c>0)!=(s>0): return False
    return True
def ilots(bm):
    vu=set();R=[]
    for v0 in bm.verts:
        if v0 in vu: continue
        L=[v0];vu.add(v0);C=[]
        while L:
            v=L.pop();C.append(v)
            for e in v.link_edges:
                w=e.other_vert(v)
                if w not in vu: vu.add(w);L.append(w)
        R.append(C)
    return R
def creuse(nom,M,trous,z0,z1,suppr):
    """perce les faces planes de l'objet ; suppr = boites (x0,x1,y0,y1,z0,z1) des ilots a retirer"""
    o=O[nom];I=M.inverted()@o.matrix_world;bm=bmesh.new();bm.from_mesh(o.data);k=0
    for C in ilots(bm):
        q=[I@v.co for v in C]
        for b in suppr:
            if all(b[0]<p.x<b[1] and b[2]<p.y<b[3] and b[4]<p.z<b[5] for p in q): bmesh.ops.delete(bm,geom=C,context='VERTS');k+=1;break
    bm.normal_update();tri=0;T=[];uvl=list(bm.loops.layers.uv.values());Ii=I.inverted()
    for f in list(bm.faces):
        q=[I@v.co for v in f.verts]
        if max(p.z for p in q)-min(p.z for p in q)>2e-4 or not z0<q[0].z<z1: continue
        Q=[(p.x,p.y) for p in q];H=[h for h in trous if all(dedans(p,Q) for p in h)]
        if H: T.append((f,q,H))
    for f,q,H in T:
        z=q[0].z;mi=f.material_index;n0=f.normal.copy();P0=[v.co.copy() for v in f.verts];U={l:[lp[l].uv.copy() for lp in f.loops] for l in uvl}
        a,b,c=q[0],q[1],q[-1];ux,uy=(b-a),(c-a);dt=ux.x*uy.y-ux.y*uy.x
        E=list(f.edges);bmesh.ops.delete(bm,geom=[f],context='FACES_ONLY');E=[e for e in E if e.is_valid]
        for h in H:
            V=[bm.verts.new(Ii@Vector((x,y,z))) for x,y in h];E+=[bm.edges.new((V[i],V[(i+1)%len(V)])) for i in range(len(V))]
        r=bmesh.ops.triangle_fill(bm,use_beauty=True,use_dissolve=False,edges=E,normal=n0)
        for g in r["geom"]:
            if isinstance(g,bmesh.types.BMFace):
                g.material_index=mi;g.normal_update()
                if g.normal.dot(n0)<0: g.normal_flip()
                tri+=1
                for lp in g.loops:
                    p=I@lp.vert.co-a;s=(p.x*uy.y-p.y*uy.x)/dt;t=(ux.x*p.y-ux.y*p.x)/dt
                    for l in uvl: lp[l].uv=U[l][0]+(U[l][1]-U[l][0])*s+(U[l][-1]-U[l][0])*t
    print(nom,"ilots retires",k,"faces percees",[(len(H),round(q[0].z,4)) for f,q,H in T],"triangles",tri)
    return o,bm,o.matrix_world.inverted()@M
def paroi(bm,M,P,zh,zb,mi,lev=0,mil=1):
    """parois et fond d'une rainure, avec levre fine"""
    n=len(P);cx=sum(p[0] for p in P)/n;cy=sum(p[1] for p in P)/n
    def an(d,z):
        r=[]
        for i,(x,y) in enumerate(P):
            a,b=P[i-1],P[(i+1)%n];t=Vector((b[0]-a[0],b[1]-a[1])).normalized();r.append(bm.verts.new(M@Vector((x+t.y*d,y-t.x*d,z))))
        return r
    R=[an(lev,zh-.0002),an(lev*.85,zh+.0010),an(.0002,zh+.0010),an(0,zh+.0004),an(0,zb)] if lev else [an(0,zh),an(0,zb)]
    for k in range(len(R)-1):
        for i in range(n):
            f=bm.faces.new((R[k][i],R[k][(i+1)%n],R[k+1][(i+1)%n],R[k+1][i]));f.material_index=mil if lev and k<3 else mi;f.smooth=True
    f=bm.faces.new(R[-1]);f.material_index=mi
def pose(o,bm): lissage(bm);bm.normal_update();bm.to_mesh(o.data);bm.free();o.data.update()
# ---- pylone : 4 rainures
F4=[stade(-.020,.200,.0125,.183),stade(.030,.200,.0125,.183),stade(-.062,.195,.0110,.158),stade(.052,-.040,.0110,.128)]
S4=[(-.028,-.012,.10,.30,.003,.006),(.022,.038,.10,.30,.003,.006),(-.070,-.054,.11,.28,.003,.006),(.044,.060,-.107,.027,.003,.006)]
o,bm,Q=creuse("PYLONE_CENTRAL",FP,F4,-.02,.0045,S4)
for h in F4: paroi(bm,Q,h,.004,-.055,1,.0016,6)
pose(o,bm)
# ---- levier de train
h=stade(.219,.020,.0100,.066)
o,bm,Q=creuse("PLANCHE_BORD",FL,[h],-.026,.0062,[]);paroi(bm,Q,h,.0055,-.021,1,.0012,6)
for y in(-.0165,.0565): tour(bm,Q@Matrix.Translation(Vector((.219,y,.0054))),[(.0024,0),(.0022,.0008),(0,.0008)],10,3)
pose(o,bm)
L=O["CK_LEVIER_TRAIN"];R=Matrix.Rotation(radians(-18),4,'Y')@FL.to_3x3().to_4x4();bm=bmesh.new();pf=.050
boite(bm,R,(0,0,(pf+.052)/2),(.0072,.0085,pf+.052),3,.0018)
RX=R@Matrix.Translation(Vector((0,0,pf+.054)))@Matrix.Rotation(pi/2,4,'Y')
tour(bm,RX,[(0,-.0095),(.0105,-.0095),(.0140,-.0070),(.0150,-.0030),(.0138,-.0012),(.0138,.0012),(.0150,.0030),(.0140,.0070),(.0105,.0095),(0,.0095)],36,[4,4,4,4,2,4,4,4,4]);tour(bm,RX,[(.0045,.0090),(.0045,.0104),(0,.0104)],16,3);tour(bm,RX,[(.0045,-.0090),(.0045,-.0104),(0,-.0104)],16,3)
tour(bm,R@Matrix.Translation(Vector((0,0,pf+.030))),[(.0050,0),(.0072,.0015),(.0072,.0075),(.0055,.0095)],20,2)
bmesh.ops.recalc_face_normals(bm,faces=bm.faces);lissage(bm);m=D.meshes.new("LEVIER_TRAIN");bm.to_mesh(m);bm.free()
for q in L.data.materials: m.materials.append(q)
L.data=m;L.location=FL@Vector((.219,.020,-pf));L["deg"]=36.
# ---- aerateurs du plafond
V2=[(-.2175,.140),(.2175,.140)];H=[rond(x,y,.0375) for x,y in V2]
o,bm,Q=creuse("PANNEAU_SUPERIEUR",FS,H,-.004,.0045,[(x-.056,x+.056,y-.056,y+.056,.0025,.03) for x,y in V2])
for x,y in V2:
    T=Q@Matrix.Translation(Vector((x,y,0)))
    tour(bm,T,[(.0535,.0035),(.0535,.0075),(.0520,.0100),(.0490,.0112),(.0440,.0100),(.0405,.0065),(.0390,.0010)],48,3)
    tour(bm,T,[(.0390,.0010),(.0375,-.004),(.0365,-.020),(.0330,-.034),(.0300,-.052),(0,-.052)],48,1)
    tour(bm,T,[(.0095,-.045),(.0095,-.008),(.0120,-.004),(.0120,.0015),(.0105,.0035),(.0050,.0042),(0,.0038)],28,[2,2,3,3,3,3])
    for i in range(14):
        A=T@Matrix.Rotation(2*pi*i/14,4,'Z')@Matrix.Translation(Vector((.0235,0,-.0105)))@Matrix.Rotation(radians(28),4,'X');boite(bm,A,(0,0,0),(.0285,.0012,.0120),2)
    tour(bm,T@Matrix.Translation(Vector((0,0,-.0105))),[(.0255,-.0045),(.0255,.0045),(.0243,.0045),(.0243,-.0045)],40,2)
pose(o,bm)
# ---- manettes de poussee et inverseurs
Yx=Vector((0,1,0));pr=.10
for c,x,s in(("G",-.020,-1),("D",.030,1)):
    a=O["CK_MANETTE_GAZ_"+c];i=O["CK_INVERSEUR_"+c];R=Matrix.Rotation(radians(-30),4,'Y')@FP.to_3x3().to_4x4();bm=bmesh.new();gx=s*.003;zh=pr+.058
    boite(bm,R,(0,0,(pr+.040)/2),(.0085,.020,pr+.040),3,.002);boite(bm,R,(0,0,pr+.040),(.0110,.0225,.012),2,.003,3)
    G=R@Matrix.Translation(Vector((gx,0,zh)))@Matrix.Rotation(pi/2,4,'Y')
    tour(bm,G,[(0,-.0200),(.0085,-.0200),(.0115,-.0185),(.0127,-.0150),(.0127,.0150),(.0115,.0185),(.0085,.0200),(0,.0200)],36,4)
    for k in(-.010,-.005,0,.005,.010): tour(bm,G@Matrix.Translation(Vector((0,0,k))),[(.0126,-.0011),(.0132,-.0006),(.0132,.0006),(.0126,.0011)],36,4)
    bx=R@Matrix.Translation(Vector((gx+s*.0145,-.0120,zh)))@Matrix.Rotation(pi/2,4,'X');tour(bm,bx,[(.0050,-.003),(.0050,.0012),(.0042,.0018),(.0036,.0018)],20,2);tour(bm,bx,[(.0036,.0005),(.0036,.0032),(.0028,.0040),(0,.0042)],20,8)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);lissage(bm);m=D.meshes.new("MANETTE_GAZ_"+c);bm.to_mesh(m);bm.free()
    for q in a.data.materials: m.materials.append(q)
    a.data=m
    bm=bmesh.new();R0=R.to_3x3().to_4x4()
    # articulation sur l'axe de la poignee, barre en orbite a 21,5 mm
    B=Matrix.Rotation(radians(12),4,'Y')@R0
    for e in(-1,1):
        X=e*.0221
        tour(bm,B@Matrix.Translation(Vector((X,0,0)))@Matrix.Rotation(pi/2,4,'Y'),[(0,-.0013),(.0062,-.0013),(.0068,-.0006),(.0068,.0006),(.0062,.0013),(0,.0013)],24,3)
        boite(bm,B,(X,.0110,0),(.0024,.0220,.0085),3,.0008)
    tour(bm,B@Matrix.Translation(Vector((0,.0215,0)))@Matrix.Rotation(pi/2,4,'Y'),[(0,-.0228),(.0045,-.0228),(.0058,-.0215),(.0058,.0215),(.0045,.0228),(0,.0228)],28,2)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);lissage(bm);m=D.meshes.new("INVERSEUR_"+c);bm.to_mesh(m);bm.free()
    for q in i.data.materials: m.materials.append(q)
    i.data=m;i.location=R@Vector((gx,0,zh));i["deg"]=-70.;print("parent inv",[[round(x,3) for x in r] for r in i.matrix_parent_inverse],"rot",a.rotation_mode)
# ---- molette radio
P=FP
FB=frep((11.858,0,.322),12)
for c in "GD":
    v=O["CK_RADIO_%s_VOL"%c];f=O["CK_RADIO_%s_FREQ"%c];f.data=v.data;f.location=v.location+FB.to_3x3()@Vector((.0795,0,0));f["genre"]="ROT"
# ---- tablettes
bpy.context.view_layer.update();Z=[]
for o in O:
    if o.type=="MESH" and o.users_collection and o.users_collection[0].name.startswith("CK") and "TABLETTE" not in o.name and o.users_collection[0].name!="CK_ECRANS" and len(o.data.polygons):
        b=[o.matrix_world@Vector(k) for k in o.bound_box]
        if min(p.x for p in b)<11.65 and max(p.x for p in b)>11.15 and max(p.y for p in b)>.75 and max(p.z for p in b)>-.1 and min(p.z for p in b)<.4: Z.append((o.name,BVHTree.FromPolygons([o.matrix_world@w.co for w in o.data.vertices],[p.vertices for p in o.data.polygons])))
print([z[0] for z in Z])
def essai(cx,cy,cz,yaw,t):
    F=frep((cx,cy,cz),t,yaw);bm=bmesh.new();boite(bm,F,(0,0,-.012),(.262+.016,.200+.016,.030),0)
    bmesh.ops.subdivide_edges(bm,edges=bm.edges[:],cuts=6,use_grid_fill=True);T=BVHTree.FromBMesh(bm);bm.free();return [n for n,z in Z if T.overlap(z)]
B=[]
for cy in(.985,.965,.945,.925,.905,.885,.865):
    for cx in(11.36,11.40,11.44,11.48):
        for yaw in(50,62,74):
            for cz in(.150,.175):
                r=essai(cx,cy,cz,yaw,14)
                if not r: B.append((round(abs(cy-.985)+abs(cx-11.40)*.5+abs(yaw-62)*.001,3),cx,cy,cz,yaw))
B.sort();print(B[:8],essai(11.40,.985,.175,62,14),essai(11.40,.905,.175,62,14))
