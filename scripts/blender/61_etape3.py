# etape 3, 2026-12-24T10:44:48.119Z

import bpy,bmesh,math
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
ref=O["REF_FUSELAGE_LISSE"];t=BVHTree.FromPolygons([ref.matrix_world@v.co for v in ref.data.vertices],[p.vertices for p in ref.data.polygons])
# casquette avancee et relevee
m=O["CASQUETTE_POSTE"].data
for v in m.vertices:
    if v.co.z>.30 or v.co.x>11.6: 
        v.co.x+=.016;v.co.z+=.012
        h=t.ray_cast(Vector((10.8,v.co.y,v.co.z)),Vector((1,0,0)))
        if h[0] and v.co.x>h[0].x-.028: v.co.x=h[0].x-.028
m.update()
# garnissage : tableaux de fenetre decales vers l'interieur de l'ouverture
src=bmesh.new()
for n in("CABINE_PILOTAGE","FUSELAGE_AV","FUSELAGE_CENTRE","FUSELAGE_AR"): src.from_mesh(O[n].data)
bmesh.ops.remove_doubles(src,verts=src.verts,dist=.002)
N={};dist={}
for v in src.verts:
    q,n,i,d=t.find_nearest(v.co);r=Vector((0,v.co.y,v.co.z));N[v]=n if n.dot(r)>0 else -n;dist[v]=d
bmesh.ops.delete(src,geom=[f for f in src.faces if max(dist[v] for v in f.verts)>.006],context='FACES')
def garnir(nom,x0,x1,ep,zmin,dec):
    bm=bmesh.new();vm={};fs=[f for f in src.faces if x0<=f.calc_center_median().x<=x1 and f.calc_center_median().z>zmin];S={}
    ar=[]
    for f in fs:
        for e in f.edges:
            if e.is_boundary:
                a,b=e.verts;c=(a.co+b.co)/2
                if (9.1<c.x<10.05 and c.y>.8) or c.z<-.78 or c.x>12.9: continue
                ar.append((a,b));u=(b.co-a.co).normalized();n=(N[a]+N[b]).normalized();k=n.cross(u)
                if k.dot(c-f.calc_center_median())<0: k=-k
                for v in(a,b): S[v]=S.get(v,Vector((0,0,0)))+k
    for v in S: S[v]=S[v].normalized()*dec
    for f in fs:
        for v in f.verts:
            if v not in vm: vm[v]=bm.verts.new(v.co-N[v]*ep+S.get(v,Vector((0,0,0))))
        bm.faces.new([vm[v] for v in reversed(f.verts)]).material_index=0
    vo={}
    for a,b in ar:
        for v in(a,b):
            if v not in vo: vo[v]=bm.verts.new(v.co-N[v]*.006+S[v])
        bm.faces.new((vo[a],vo[b],vm[b],vm[a])).material_index=1
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);f=[f for f in bm.faces if f.material_index==0 and abs(f.normal.y)>.5][0];c=f.calc_center_median()
    if f.normal.dot(Vector((0,-c.y,-c.z)))<0: bmesh.ops.reverse_faces(bm,faces=bm.faces)
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<.6
    for f in bm.faces: f.smooth=True
    m=O[nom].data;bm.to_mesh(m);bm.free();m.update()
garnir("PAROI_CABINE",-4.62,10.24,.10,-1.0,.004);garnir("PAROI_POSTE",10.24,12.9,.05,-.84,.005);src.free()
def mat(n): return D.materials[n]
# habillage du bas : tunnel, cloison pare-feu, genouilleres, comblements, consoles laterales
def hw(x,z): h=t.ray_cast(Vector((x,0,z)),Vector((0,1,0)));return h[3] if h[0] else 0
def add(bm,tt,M,mi):
    for f in tt.faces: f.material_index=mi
    bmesh.ops.transform(tt,matrix=M,verts=tt.verts);bmesh.ops.recalc_face_normals(tt,faces=tt.faces);m=D.meshes.new("_t");tt.to_mesh(m);tt.free();bm.from_mesh(m);D.meshes.remove(m)
def box(bm,c,d,b=0,mi=0,R=None,seg=2):
    k=bmesh.new();bmesh.ops.create_cube(k,size=1);bmesh.ops.scale(k,vec=d,verts=k.verts)
    if b: bmesh.ops.bevel(k,geom=k.edges[:],offset=b,segments=seg,affect='EDGES',profile=.5)
    add(bm,k,Matrix.Translation(c)@(R or Matrix()),mi)
def cyl(bm,c,ax,r,h,n=16,mi=0,b=0,r2=None):
    k=bmesh.new();bmesh.ops.create_cone(k,cap_ends=True,segments=n,radius1=r,radius2=r if r2 is None else r2,depth=h)
    if b: bmesh.ops.bevel(k,geom=[e for e in k.edges if abs(e.verts[0].co.z-e.verts[1].co.z)<1e-5],offset=b,segments=2,affect='EDGES',profile=.5)
    add(bm,k,Matrix.Translation(c)@Vector(ax).to_track_quat('Z','Y').to_matrix().to_4x4(),mi)
def put(name,bm,mats,col,ang=35):
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(ang)
    for f in bm.faces: f.smooth=True
    m=D.meshes.new(name);bm.to_mesh(m);bm.free()
    for q in mats: m.materials.append(D.materials[q])
    o=O.get(name)
    if not o: o=D.objects.new(name,m);D.collections[col].objects.link(o)
    o.data=m;return o
bm=bmesh.new()
box(bm,(12.33,0,-.56),(1.16,.76,.24),.03,0);box(bm,(12.88,0,-.2),(.02,1.72,1.02),0,1)
RY=lambda_ = None
for s in(-1,1):
    box(bm,(11.945,s*.690,.115),(.03,.09,.36),.004,0,Matrix.Rotation(math.radians(-s*18),4,'Z')@Matrix.Rotation(math.radians(10),4,'Y'))
    box(bm,(11.965,s*.45,-.095),(.05,.50,.06),.012,0,Matrix.Rotation(math.radians(35),4,'Y'))
    box(bm,(11.83,s*.82,-.09),(.05,.36,.05),.012,0,Matrix.Rotation(math.radians(-s*37),4,'Z'))
box(bm,(12.40,0,-.055),(.90,1.30,.012),0,1)
put("DESSOUS_PLANCHE",bm,["INT_PANNEAU","INT_NOIR"],"CK_PLANCHE")
for s,l in((1,"G"),(-1,"D")):
    bm=bmesh.new();xs=[10.42+i*.155 for i in range(10)];R=[]
    for x in xs:
        yi=.835-max(0,x-11.2)*.10;a=hw(x,-.02)-.045;b=hw(x,-.45)-.045;c=hw(x,-.70)-.035;R.append([(x,s*yi,-.695),(x,s*yi,-.06),(x,s*(yi+.012),-.035),(x,s*(yi+.03),-.028),(x,s*a,-.02)])
    V=[[bm.verts.new(p) for p in r] for r in R]
    for a,b in zip(V,V[1:]):
        for i in range(4): bm.faces.new((a[i],a[i+1],b[i+1],b[i])).material_index=0 if i==0 else 1
    for r in(V[0],V[-1]):
        k=bm.verts.new((r[-1].co.x,s*(hw(r[-1].co.x,-.45)-.045),-.45));q=bm.verts.new((r[-1].co.x,s*(hw(r[-1].co.x,-.69)-.035),-.695));bm.faces.new(r+[k,q])
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);g=[f for f in bm.faces if abs(f.normal.z)>.8][0]
    if g.normal.z<0: bmesh.ops.reverse_faces(bm,faces=bm.faces)
    # vide-poche, porte-gobelet, trappe a masque, accoudoir
    y=s*.965;cyl(bm,(11.42,y,-.022),(0,0,1),.046,.012,32,3,.003);cyl(bm,(11.42,y,-.0155),(0,0,1),.038,.004,32,2)
    box(bm,(11.12,s*.98,-.012),(.24,.17,.03),.008,2);box(bm,(11.12,s*.98,.004),(.10,.02,.006),.002,3);box(bm,(10.75,s*.97,-.005),(.36,.13,.045),.02,4,None,4)
    put("CONSOLE_LAT_"+l,bm,["INT_PAROI_GRIS","INT_PANNEAU","INT_NOIR","INT_METAL","INT_CUIR"],"CK_STRUCTURE")
bpy.context.view_layer.update();bpy.ops.wm.save_mainfile()

