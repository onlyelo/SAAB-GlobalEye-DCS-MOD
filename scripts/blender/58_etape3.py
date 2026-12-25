# etape 3, 2026-12-24T10:42:13.735Z

import bpy,bmesh,math
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
def add(bm,t,M,mi):
    for f in t.faces: f.material_index=mi
    bmesh.ops.transform(t,matrix=M,verts=t.verts);bmesh.ops.recalc_face_normals(t,faces=t.faces);m=D.meshes.new("_t");t.to_mesh(m);t.free();bm.from_mesh(m);D.meshes.remove(m)
def box(bm,c,d,b=0,mi=0,R=None,seg=2):
    t=bmesh.new();bmesh.ops.create_cube(t,size=1);bmesh.ops.scale(t,vec=d,verts=t.verts)
    if b: bmesh.ops.bevel(t,geom=t.edges[:],offset=b,segments=seg,affect='EDGES',profile=.5)
    add(bm,t,Matrix.Translation(c)@(R or Matrix()),mi)
def cyl(bm,c,ax,r,h,n=16,mi=0,b=0,r2=None):
    t=bmesh.new();bmesh.ops.create_cone(t,cap_ends=True,segments=n,radius1=r,radius2=r if r2 is None else r2,depth=h)
    if b: bmesh.ops.bevel(t,geom=[e for e in t.edges if abs(e.verts[0].co.z-e.verts[1].co.z)<1e-5],offset=b,segments=2,affect='EDGES',profile=.5)
    add(bm,t,Matrix.Translation(c)@Vector(ax).to_track_quat('Z','Y').to_matrix().to_4x4(),mi)
def prisme(bm,poly,x0,x1,mi):
    t=bmesh.new();a=[t.verts.new((x0,y,z)) for y,z in poly];b=[t.verts.new((x1,y,z)) for y,z in poly];n=len(poly);t.faces.new(a);t.faces.new(b)
    for i in range(n): t.faces.new((a[i],a[(i+1)%n],b[(i+1)%n],b[i]))
    add(bm,t,Matrix(),mi)
def put(name,bm,mats,col,org=(0,0,0),ang=35,parent=None,**k):
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(ang)
    for f in bm.faces: f.smooth=True
    bmesh.ops.translate(bm,verts=bm.verts,vec=-Vector(org));m=D.meshes.new(name);bm.to_mesh(m);bm.free()
    for q in mats: m.materials.append(D.materials[q])
    o=O.get(name)
    if not o: o=D.objects.new(name,m);D.collections[col].objects.link(o)
    o.data=m;o.location=org
    for q in k: o[q]=k[q]
    return o
ref=O["REF_FUSELAGE_LISSE"];tr=BVHTree.FromPolygons([ref.matrix_world@v.co for v in ref.data.vertices],[p.vertices for p in ref.data.polygons])
def hw(x,z): h=tr.ray_cast(Vector((x,0,z)),Vector((0,1,0)));return h[3] if h[0] else 0
def cloison(nom,x,ep,y0,y1,zp,sol,mat,col,mg=.095):
    bm=bmesh.new()
    zs=[sol+(1.33-sol)*i/40 for i in range(41)]
    for s,yb in((1,y1),(-1,-y0)):
        pts=[(hw(x,z)-mg,z) for z in zs if hw(x,z)-mg>yb+.01];poly=[(yb,sol)]+pts+[(yb,pts[-1][1])];prisme(bm,[(s*y,z) for y,z in poly],x-ep/2,x+ep/2,0)
    # imposte
    zh=[z for z in zs if hw(x,z)-mg>max(y1,-y0)+.01][-1]
    if zp<zh-.02: prisme(bm,[(y0,zp),(y1,zp),(y1,zh),(y0,zh)],x-ep/2,x+ep/2,0)
    # encadrement
    H=zp-sol
    for y in(y0,y1): box(bm,(x,y,sol+H/2),(ep+.02,.035,H),.005,1)
    box(bm,(x,(y0+y1)/2,zp),(ep+.02,y1-y0+.035,.035),.005,1)
    return put(nom,bm,[mat,"INT_ALU"],col)
F0=-.86
cloison("CLOISON_POSTE",10.25,.05,-.30,.30,1.02,F0,"INT_PAROI","CB_STRUCTURE")
cloison("CLOISON_ENTREE",9.05,.04,-.32,.32,1.02,F0,"INT_PAROI","CB_STRUCTURE")
cloison("CLOISON_REPOS",5.525,.04,-.45,.35,1.02,F0,"INT_PAROI","CB_STRUCTURE")
cloison("CLOISON_ARRIERE",-.53,.04,-.32,.32,.95,F0,"INT_PAROI","CB_STRUCTURE")
# fond etanche
bm=bmesh.new();x=-4.6;zs=[-.745+(1.2+.745)*i/36 for i in range(37)];zs=[z for z in zs if hw(x,z)>.2]
L=[(hw(x,z)-.09,z) for z in zs];prisme(bm,L+[(-y,z) for y,z in reversed(L)],x-.03,x,0)
for i in(-2,-1,0,1,2): box(bm,(x+.015,i*.38,.1),(.03,.03,1.6),.004,0)
for z in(-.4,.1,.6): box(bm,(x+.012,0,z),(.024,2.05,.03),.004,0)
put("FOND_ETANCHE",bm,["INT_PAROI_GRIS"],"CB_STRUCTURE")
# portes
def porte(nom,x,y0,y1,z0,z1,cote,deg):
    bm=bmesh.new();ym=(y0+y1)/2;w=y1-y0-.045;h=z1-z0-.04;box(bm,(x,ym,(z0+z1)/2),(.032,w,h),.006,0)
    box(bm,(x,ym,z0+.28),(.036,w*.62,.24),.004,1)
    for i in range(7): box(bm,(x,ym,z0+.19+i*.03),(.040,w*.58,.012),.002,0)
    yh=y0+.09 if cote>0 else y1-.09
    for s in(-1,1): cyl(bm,(x+s*.022,yh,z0+.95),(1,0,0),.028,.014,20,2,.003);box(bm,(x+s*.045,yh+cote*.045,z0+.95),(.014,.12,.022),.005,2);cyl(bm,(x+s*.034,yh,z0+.95),(1,0,0),.010,.03,12,2)
    put(nom,bm,["INT_PAROI","INT_ALU","INT_METAL"],"CB_STRUCTURE",(x,y1-.02 if cote>0 else y0+.02,z0),35,axe=[0.,0.,1.],cmd="portes_interieures",deg=float(deg))
porte("PORTE_POSTE",10.25,-.30,.30,F0,1.02,-1,95);porte("PORTE_ARRIERE",-.53,-.32,.32,F0,.95,-1,95)
# rideau replie a la cloison repos/mission
bm=bmesh.new();t=bmesh.new();A=[];B_=[]
for i in range(61): y=-.44+i*.0035;xx=5.46+.03*math.sin(i*.9);A.append(t.verts.new((xx,y,F0+.02)));B_.append(t.verts.new((xx*.999+.004,y,1.0)))
for i in range(60): t.faces.new((A[i],A[i+1],B_[i+1],B_[i]))
m=D.meshes.new("_t");t.to_mesh(m);t.free();bm.from_mesh(m);D.meshes.remove(m);g=bmesh.ops.duplicate(bm,geom=bm.faces[:]);bmesh.ops.reverse_faces(bm,faces=[f for f in g["geom"] if isinstance(f,bmesh.types.BMFace)]);bmesh.ops.translate(bm,verts=[v for v in g["geom"] if isinstance(v,bmesh.types.BMVert)],vec=(.003,0,0))
cyl(bm,(5.46,-.05,1.01),(0,1,0),.010,.84,12,1);put("RIDEAU_REPOS",bm,["INT_RIDEAU","INT_ALU"],"CB_STRUCTURE")
# fauteuil de repos : dossier, assise, accoudoirs. d = sens du regard en x
def fauteuil(nom,x,y,d,sol=F0,l=.50):
    bm=bmesh.new();R=Matrix.Rotation(math.radians(-14*d),4,'Y')
    box(bm,(x,y,sol+.15),(.44,l-.06,.30),.02,1);box(bm,(x+d*.02,y,sol+.37),(.52,l-.10,.15),.05,0,None,4)
    box(bm,(x-d*.27,y,sol+.72),(.15,l-.06,.68),.055,0,R,4);box(bm,(x-d*.335,y,sol+1.09),(.125,l-.18,.19),.05,0,R,4)
    for s in(-1,1): box(bm,(x-d*.01,y+s*(l/2-.035),sol+.53),(.44,.065,.09),.028,0,None,3);box(bm,(x-d*.01,y+s*(l/2-.035),sol+.33),(.40,.045,.36),.012,1)
    for s in(-1,1): box(bm,(x+d*.03,y+s*.085,sol+.450),(.40,.004,.006),0,1)
    return put(nom,bm,["INT_CUIR","INT_PANNEAU"],"CB_REPOS")
n=0
for x,d in((8.55,-1),(7.05,1)):
    for y in(.90,.44): n+=1;fauteuil("FAUTEUIL_REPOS_%d"%n,x,y,d,l=.46 if y<.8 else .46)
for x,d in((8.45,-1),(7.15,1)): n+=1;fauteuil("FAUTEUIL_REPOS_%d"%n,x,-.86,d,l=.50)
for nom,y,w,l in(("TABLE_REPOS_G",.70,.86,.62),("TABLE_REPOS_D",-.93,.42,.50)):
    bm=bmesh.new();box(bm,(7.80,y,F0+.70),(l,w,.032),.012,0,None,3);box(bm,(7.80,y,F0+.34),(.07,.07,.68),.01,1);box(bm,(7.80,y,F0+.012),(.34,.30,.024),.008,1);put(nom,bm,["INT_TABLE","INT_ALU"],"CB_REPOS")
# office, cote droit de l'entree, et armoire
bm=bmesh.new()
def bloc(x0,x1,yi,z0,z1,mi=0):
    zs=[z0+(z1-z0)*i/14 for i in range(15)];pts=[(-(hw((x0+x1)/2,z)-.105),z) for z in zs];prisme(bm,[(yi,z0)]+pts+[(yi,z1)],x0,x1,mi)
bloc(9.10,10.20,-.42,F0,.02);bloc(9.10,10.20,-.62,.45,1.02);bloc(9.10,10.20,-.41,.02,.05,1);bloc(9.10,9.13,-.55,.05,.45);bloc(10.17,10.20,-.55,.05,.45)
for i in range(3):
    xc=9.285+i*.365
    for z,h in((-.68,.30),(-.36,.28),(-.10,.18)): box(bm,(xc,-.415,z),(.345,.018,h),.004,0);box(bm,(xc,-.400,z+h/2-.04),(.10,.012,.014),.003,2)
    box(bm,(xc,-.615,.735),(.345,.018,.50),.004,0);box(bm,(xc,-.600,.53),(.10,.012,.014),.003,2)
box(bm,(9.40,-.80,.20),(.30,.24,.28),.01,3);box(bm,(9.40,-.677,.20),(.24,.01,.18),.004,4);cyl(bm,(9.95,-.72,.055),(0,0,1),.12,.012,24,2,.003);cyl(bm,(9.95,-.86,.13),(0,0,1),.011,.16,12,2);cyl(bm,(9.95,-.80,.21),(0,1,0),.010,.13,12,2)
put("OFFICE",bm,["INT_PAROI","INT_TABLE","INT_METAL","INT_PANNEAU","INT_NOIR"],"CB_REPOS")
bpy.context.view_layer.update();bpy.ops.wm.save_mainfile()
s=bpy.context.scene
def cam(n,p,c,f):
    o=O.get(n)
    if not o: o=D.objects.new(n,D.cameras.new(n));s.collection.objects.link(o)
    o.location=p;o.rotation_mode='QUATERNION';o.rotation_quaternion=(Vector(c)-Vector(p)).to_track_quat('-Z','Y');o.data.lens=f;o.data.clip_start=.02;return o
cam("I_repos",(5.75,-.1,.55),(9.0,.15,-.25),18);cam("I_mission",(5.3,-.6,.6),(0,.3,-.2),18);cam("I_poste",(10.45,0,.72),(12.5,0,.05),18);s.camera=O["I_repos"]

