# etape 3, 2026-12-24T12:50:56.206Z
import bpy,bmesh,math
from math import sin,cos,pi,radians
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
def frep(o,t,yaw=0):
    a=radians(t);s,c=sin(a),cos(a);M=Matrix(((0,s,-c),(-1,0,0),(0,c,s))).to_4x4();return Matrix.Translation(o)@Matrix.Rotation(radians(yaw),4,'Z')@M
FS=frep((11.515,0,.9375),-70.4)
def tour(bm,M,pr,s,mi,lis=True):
    an=[]
    for r,h in pr: an.append([bm.verts.new(M@Vector((r*cos(2*pi*(i+.5)/s),r*sin(2*pi*(i+.5)/s),h))) for i in range(s)] if r>1e-6 else [bm.verts.new(M@Vector((0,0,h)))])
    for k in range(len(an)-1):
        A,B=an[k],an[k+1]
        for i in range(s):
            j=(i+1)%s
            f=bm.faces.new((A[0],B[i],B[j])) if len(A)==1 else bm.faces.new((A[i],A[j],B[0])) if len(B)==1 else bm.faces.new((A[i],A[j],B[j],B[i]))
            f.material_index=mi[k] if isinstance(mi,list) else mi;f.smooth=lis
def boite(bm,M,c,d,mi,b=0,seg=2):
    t=bmesh.new();bmesh.ops.create_cube(t,size=1);bmesh.ops.scale(t,vec=d,verts=t.verts)
    if b: bmesh.ops.bevel(t,geom=t.edges[:],offset=b,segments=seg,affect='EDGES',profile=.5)
    for f in t.faces: f.material_index=mi;f.smooth=True
    t.transform(M@Matrix.Translation(Vector(c)));m=D.meshes.new("_t");t.to_mesh(m);t.free();bm.from_mesh(m);D.meshes.remove(m)
def lissage(bm,a=.6):
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<a
def rond(x,y,r,n=40): return [(x+r*cos(2*pi*(i+.5)/n),y+r*sin(2*pi*(i+.5)/n)) for i in range(n)]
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
o=O["PANNEAU_SUPERIEUR"];Q=o.matrix_world.inverted()@FS;I=Q.inverted();bm=bmesh.new();bm.from_mesh(o.data);bm.normal_update();n1=n2=0;ecrous=[]
for C in ilots(bm):
    q=[I@v.co for v in C];x0,x1,y0,y1,z0,z1=min(p.x for p in q),max(p.x for p in q),min(p.y for p in q),max(p.y for p in q),min(p.z for p in q),max(p.z for p in q)
    if any(x-.0545<x0 and x1<x+.0545 for x in(-.2175,.2175)):
        if .085<y0 and y1<.195 and z0>-.06 and z1<.012: n1+=1;bmesh.ops.delete(bm,geom=C,context='VERTS');continue
        if .1935<y0 and y1<.3065 and .0025<z0 and z1<.03: n2+=1;bmesh.ops.delete(bm,geom=C,context='VERTS');continue
    if .1<x0 and abs(y0-.1015)<.002 and x1-x0<.016 and y1-y0<.016: ecrous.append((C,(x0+x1)/2))
print("retires",n1,n2,"ecrous restants",[round(e[1],3) for e in ecrous])
for C,x in ecrous:
    if abs(abs(x-.2175)-.054)<.004:
        r=bmesh.ops.duplicate(bm,geom=C+list({e for v in C for e in v.link_edges})+list({f for v in C for f in v.link_faces}));d=Q.to_3x3()@Vector((.036 if x<.2175 else -.036,0,0))
        for v in [g for g in r["geom"] if isinstance(g,bmesh.types.BMVert)]: v.co+=d
# face du corps remise entiere
F=[f for f in bm.faces if all(abs((I@v.co).z+.002)<2e-4 for v in f.verts) and sum(f.calc_area() for g in(0,))>0]
S=set(F);V={v for f in F for v in f.verts};G=[v for v in V if any(g not in S for g in v.link_faces)];mi=F[0].material_index;n0=F[0].normal.copy();print("corps",len(F),"coins",len(G))
bmesh.ops.delete(bm,geom=F,context='FACES_ONLY');bmesh.ops.delete(bm,geom=[v for v in V if v.is_valid and v not in G],context='VERTS')
c=sum((v.co for v in G),Vector())/len(G);X=Q.to_3x3()@Vector((1,0,0));Y=Q.to_3x3()@Vector((0,1,0));G.sort(key=None) if False else None
A=sorted((math.atan2((v.co-c).dot(Y),(v.co-c).dot(X)),k) for k,v in enumerate(G))
f=bm.faces.new([G[k] for a,k in A]);f.material_index=mi;f.normal_update()
if f.normal.dot(n0)<0: f.normal_flip()
# percement
H=[(x,.250) for x in(-.2175,.2175)];uvl=list(bm.loops.layers.uv.values());T=[]
for f in list(bm.faces):
    if len(f.verts)!=4: continue
    q=[I@v.co for v in f.verts]
    if max(p.z for p in q)-min(p.z for p in q)>2e-4 or not -.004<q[0].z<.0045: continue
    h=[(x,y) for x,y in H if min(p.x for p in q)<x-.038 and max(p.x for p in q)>x+.038 and min(p.y for p in q)<y-.038 and max(p.y for p in q)>y+.038]
    if h: T.append((f,q,h))
for f,q,hh in T:
    z=q[0].z;mi=f.material_index;n0=f.normal.copy();U={l:[lp[l].uv.copy() for lp in f.loops] for l in uvl};a=q[0];ux=q[1]-a;uy=q[-1]-a;dt=ux.x*uy.y-ux.y*uy.x;E=list(f.edges);bmesh.ops.delete(bm,geom=[f],context='FACES_ONLY')
    for x,y in hh:
        W=[bm.verts.new(Q@Vector((p[0],p[1],z))) for p in rond(x,y,.0375)];E+=[bm.edges.new((W[i],W[(i+1)%len(W)])) for i in range(len(W))]
    for g in bmesh.ops.triangle_fill(bm,use_beauty=True,use_dissolve=False,edges=E,normal=n0)["geom"]:
        if isinstance(g,bmesh.types.BMFace):
            g.material_index=mi;g.normal_update()
            if g.normal.dot(n0)<0: g.normal_flip()
            for lp in g.loops:
                p=I@lp.vert.co-a;s=(p.x*uy.y-p.y*uy.x)/dt;t=(ux.x*p.y-ux.y*p.x)/dt
                for l in uvl: lp[l].uv=U[l][0]+(U[l][1]-U[l][0])*s+(U[l][-1]-U[l][0])*t
print("perces",[(len(h),round(q[0].z,4)) for f,q,h in T])
for x,y in H:
    K=Q@Matrix.Translation(Vector((x,y,0)))
    tour(bm,K,[(.0535,.0035),(.0535,.0075),(.0520,.0100),(.0490,.0112),(.0440,.0100),(.0405,.0065),(.0390,.0010)],48,3)
    tour(bm,K,[(.0390,.0010),(.0375,-.004),(.0365,-.020),(.0330,-.034),(.0300,-.052),(0,-.052)],48,1)
    tour(bm,K,[(.0095,-.045),(.0095,-.008),(.0120,-.004),(.0120,.0015),(.0105,.0035),(.0050,.0042),(0,.0038)],28,[2,2,3,3,3,3])
    for i in range(14): boite(bm,K@Matrix.Rotation(2*pi*i/14,4,'Z')@Matrix.Translation(Vector((.0235,0,-.0105)))@Matrix.Rotation(radians(28),4,'X'),(0,0,0),(.0285,.0012,.0120),2)
    tour(bm,K@Matrix.Translation(Vector((0,0,-.0105))),[(.0255,-.0045),(.0255,.0045),(.0243,.0045),(.0243,-.0045)],40,2)
lissage(bm);bm.to_mesh(o.data);bm.free();o.data.update()
# ---- tablettes degagees du mur
for l,s in(("G",1),("D",-1)):
    F=frep((11.40,s*.945,.150),14,s*74);F0=frep((11.40,s*.985,.175),14,s*62);e=O["ECRAN_TABLETTE_"+l];R=(F.to_3x3()@F0.to_3x3().inverted()).to_4x4()
    e.data.transform(R);e.location=F@Vector((0,0,.0010))
    con=O["CONSOLE_LAT_"+l];TC=BVHTree.FromPolygons([con.matrix_world@v.co for v in con.data.vertices],[p.vertices for p in con.data.polygons]);J=F@Vector((0,-.035,-.050));h=TC.ray_cast(Vector((J.x,J.y,J.z)),Vector((0,0,-1)));print(l,"pied",None if h[0] is None else [round(x,3) for x in h[0]])
    t=O["TABLETTE_"+l];bm=bmesh.new();boite(bm,F,(0,0,-.0075),(.262,.200,.015),2,.0055,4);boite(bm,F,(0,0,-.0162),(.150,.110,.004),1,.0015)
    tour(bm,F@Matrix.Translation(Vector((-.123,0,.0002))),[(.0038,-.001),(.0038,.0004),(.0030,.0007),(0,.0005)],20,3)
    for k in(-.03,.0,.03): boite(bm,F,(.1312,k,-.0075),(.0020,.018,.006),3,.0008)
    p=h[0];Z=Matrix.Translation(p);H=J.z-p.z
    tour(bm,Z,[(.034,-.001),(.034,.006),(.031,.009),(.016,.011),(.013,.016),(.0085,.020),(.0085,H-.012),(.0110,H-.010),(.0110,H-.002),(.0085,H),(0,H)],36,[1,1,1,1,1,3,2,2,2,2])
    for i in range(4): tour(bm,Z@Matrix.Rotation(pi/4+pi/2*i,4,'Z')@Matrix.Translation(Vector((.0245,0,.0088))),[(.0028,0),(.0028,.0018),(0,.0018)],12,3)
    A=F@Vector((0,-.035,-.018));d=(A-J).normalized();a=d.orthogonal().normalized();M=Matrix((a,d.cross(a),d)).transposed().to_4x4();M.translation=J-d*.0;tour(bm,M,[(0,-.012),(.008,-.010),(.0125,-.003),(.0125,.003),(.008,.010),(.0065,.013),(.0065,(A-J).length-.006),(.018,(A-J).length-.004),(.018,(A-J).length+.002)],28,[1,1,1,1,3,3,1,1])
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);lissage(bm);m=D.meshes.new("TABLETTE_"+l);bm.to_mesh(m);bm.free()
    for q in t.data.materials: m.materials.append(q)
    t.data=m;TT=BVHTree.FromPolygons([v.co for v in m.vertices],[p.vertices for p in m.polygons]);bpy.context.view_layer.update()
    X=[]
    for q in O:
        if q.type=="MESH" and q.users_collection and q.users_collection[0].name.startswith("CK") and q is not t and len(q.data.polygons):
            b=[q.matrix_world@Vector(k) for k in q.bound_box]
            if min(v.x for v in b)<11.6 and max(v.x for v in b)>11.2 and max(v.y*s for v in b)>.75 and TT.overlap(BVHTree.FromPolygons([q.matrix_world@w.co for w in q.data.vertices],[p.vertices for p in q.data.polygons])): X.append(q.name)
    print(l,"touche",X)
bpy.ops.wm.save_mainfile()
