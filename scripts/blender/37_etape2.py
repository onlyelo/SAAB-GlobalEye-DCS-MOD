# etape 2, 2026-12-24T10:17:58.310Z

import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;X=Vector((1,0,0))
def box(bm,c,u,v,w):
    P=[bm.verts.new(c+u*a+v*b+w*d) for a in(-1,1) for b in(-1,1) for d in(-1,1)]
    for q in((0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)): bm.faces.new([P[i] for i in q])
def cyl(bm,c,h,r,n=16):
    R=[[bm.verts.new(c+Vector((r*math.cos(2*math.pi*i/n),y,r*math.sin(2*math.pi*i/n)))) for i in range(n)] for y in(-h,h)]
    for i in range(n): bm.faces.new((R[0][i],R[0][(i+1)%n],R[1][(i+1)%n],R[1][i]))
    bm.faces.new(R[0]);bm.faces.new(R[1])
def link(bm,a,b,w0,w1,t):
    a=Vector(a);b=Vector(b);d=(b-a).normalized();n=d.cross(Vector((0,1,0))).normalized()
    for s in(1,-1):
        p=a+Vector((0,s*w0,0));q=b+Vector((0,s*w1,0));e=(q-p).normalized();sd=n.cross(e);box(bm,(p+q)/2,(q-p)/2,n*t,sd*t*1.3)
    m=a.lerp(b,.55);box(bm,m,Vector((0,w0*.45+w1*.55,0)),n*t*.8,d*t*1.2);cyl(bm,a,w0+t*1.6,t*1.5);cyl(bm,b,w1+t*1.6,t*1.4)
def ik(B,A,l,side):
    d=A-B;q=min(d.length,2*l-1e-5);u=d.normalized();h=math.sqrt(max(0,l*l-q*q/4));return B+u*(q/2)+Vector((-u.y,u.x))*(h*side)
bpy.context.view_layer.update()
for s,l in((1,'G'),(-1,'D')):
    P=Vector((-.916,1.86*s,-1.115));A=Vector((-1.187,1.847*s,-2.305));d=(A-P).normalized();fw=(X-d*X.dot(d)).normalized();aft=-fw
    for n,h0 in(("JAMBE_PRINC_"+l,P+d*.70),("TIGE_PRINC_"+l,A-d*.10)):
        o=D.objects[n];org=o.matrix_world.translation.copy();b=bmesh.new();b.from_mesh(o.data);vu=set();K=[]
        for v in list(b.verts):
            if v in vu: continue
            isl=[v];vu.add(v)
            for w in isl:
                for e in w.link_edges:
                    x=e.other_vert(w)
                    if x not in vu: vu.add(x);isl.append(x)
            if len(isl)==8:
                c=sum([w.co for w in isl],Vector())/8+org
                if (c-h0-aft*.09).length<.02 or (c-h0-fw*.09).length<.02: K+=isl
        print(n,"pattes retirees",len(K)//8)
        if K: bmesh.ops.delete(b,geom=K,context='VERTS')
        box(b,h0-org+fw*.09,fw*.035,Vector((0,.05,0)),d*.03);b.faces.ensure_lookup_table();bmesh.ops.recalc_face_normals(b,faces=b.faces[-6:]);b.to_mesh(o.data);b.free()
    u=P+d*.70+fw*.118;v=A-d*.10+fw*.118;U=Vector((u.x,u.z));V=Vector((v.x,v.z));dd=Vector((d.x,d.z));side=1
    if ik(U,V,.297,1).x<U.x: side=-1
    a1=[];a2=[];ts=(0,.25,.5,.75,1);K0=None
    for t in ts:
        w=V+dd*.16*t;k=ik(U,w,.297,side);K0=K0 or k;q=k-U;a1.append(math.degrees(math.atan2(q.y,q.x)));q=k-w;a2.append(math.degrees(math.atan2(q.y,q.x)))
    for A_ in(a1,a2):
        for i in range(1,5):
            while A_[i]-A_[i-1]>180: A_[i]-=360
            while A_[i]-A_[i-1]<-180: A_[i]+=360
    k3=Vector((K0.x,A.y,K0.y));u.y=A.y;v.y=A.y
    for n,p,A_ in(("COMPAS_HAUT_"+l,u,a1),("COMPAS_BAS_"+l,v,a2)):
        o=D.objects[n];bm=bmesh.new();link(bm,p,k3,.055,.030,.013);bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
        for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<.6
        for f in bm.faces: f.smooth=True
        bmesh.ops.translate(bm,verts=bm.verts,vec=-p);bm.to_mesh(o.data);bm.free();o.location=p-o.parent.matrix_world.translation;c=[]
        for t,x in zip(ts,A_): c+=[float(t),-(x-A_[0])]
        o["cles"]=c
    print(l,"genou compas",k3)
# phares d'aile : nouvelle decoupe sur les ailes refaites
za,zb,ya,yb=-1.077,-.953,1.76,2.01
for sg,l in((1,'G'),(-1,'D')):
    W=D.objects["AILE_%s_INT"%l]
    if "GE_PUITS" not in [q.name for q in W.data.materials if q]: W.data.materials.append(D.materials["GE_PUITS"])
    ip=[q.name for q in W.data.materials].index("GE_PUITS");b=bmesh.new();b.from_mesh(W.data)
    for co,no in(((0,ya*sg,0),(0,1,0)),((0,yb*sg,0),(0,1,0)),((0,0,za),(0,0,1)),((0,0,zb),(0,0,1))):
        F=[f for f in b.faces if max(v.co.x for v in f.verts)>3.9 and min(abs(v.co.y) for v in f.verts)<2.2];E=set();V=set()
        for f in F: E.update(f.edges);V.update(f.verts)
        bmesh.ops.bisect_plane(b,geom=list(V)+list(E)+F,dist=1e-5,plane_co=co,plane_no=no)
    H=[f for f in b.faces if f.calc_center_median().x>3.95 and ya<abs(f.calc_center_median().y)<yb and za<f.calc_center_median().z<zb];HS=set(H);E=set()
    for f in H: E.update(f.edges)
    bord=[e for e in E if sum(1 for f in e.link_faces if f in HS)==1];bmesh.ops.delete(b,geom=H,context='FACES');bord=[e for e in bord if e.is_valid]
    ex=bmesh.ops.extrude_edge_only(b,edges=bord)["geom"];nf=[g for g in ex if isinstance(g,bmesh.types.BMFace)];ne=[g for g in ex if isinstance(g,bmesh.types.BMEdge)]
    for v in ex:
        if isinstance(v,bmesh.types.BMVert): v.co.x=4.36-.81*(abs(v.co.y)-1.76)-.16
    c=Vector((4.15,1.885*sg,-1.015))
    for f in nf+bmesh.ops.edgeloop_fill(b,edges=ne)["faces"]:
        f.material_index=ip;f.normal_update()
        if f.normal.dot(c-f.calc_center_median())<0: f.normal_flip()
        for e in f.edges: e.smooth=False
    b.to_mesh(W.data);b.free();print(l,"trou phare",len(H))
bpy.context.view_layer.update();bpy.ops.wm.save_mainfile()

