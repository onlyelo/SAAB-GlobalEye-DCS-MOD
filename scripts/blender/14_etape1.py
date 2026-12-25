import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.interpolate import poly_3d_calc
SX,OX,SY,OZ=1.0405,14.4,1.0437,-.665
def T(x,y,z): return Vector((SX*x+OX,SY*y,z+OZ))
tmp=bpy.data.collections["_CONSTRUCTION"]
for n in("FUSELAGE","VITRAGE","PORTES"):
    for o in list(bpy.data.collections[n].objects): bpy.data.objects.remove(o)
ref=bpy.data.objects["REF_FUSELAGE_LISSE"];me=ref.data
bpy.context.window.scene=bpy.data.scenes[0] if bpy.data.scenes[0].name not in("COMPARAISON","RENDU") else next(s for s in bpy.data.scenes if s.name not in("COMPARAISON","RENDU"))
tmp.hide_viewport=False
def rr(cx,cz,w,h,r,n=6):
    o=[]
    for sx,sz,a0 in((1,1,0),(-1,1,90),(-1,-1,180),(1,-1,270)):
        for i in range(n+1):
            a=math.radians(a0+90*i/n);o.append((cx+sx*(w/2-r)+r*math.cos(a),cz+sz*(h/2-r)+r*math.sin(a)))
    return o
def rpoly(pts,r=.05,n=5):
    o=[];N=len(pts)
    for i in range(N):
        p=Vector(pts[i]);a=(Vector(pts[i-1])-p).normalized();b=(Vector(pts[(i+1)%N])-p).normalized()
        for k in range(n+1):
            t=k/n;q=(p+a*r)*(1-t)**2+p*2*t*(1-t)+(p+b*r)*t*t;o.append((q.x,q.y))
    return o
def pp(axis,q,d):
    return T(q[0],d,q[1]) if axis=='y' else T(d,q[0],q[1])
def prism(name,out,axis,a,b):
    bm=bmesh.new()
    A=[bm.verts.new(pp(axis,q,a)) for q in out];B=[bm.verts.new(pp(axis,q,b)) for q in out];n=len(out)
    for i in range(n):bm.faces.new((A[i],A[(i+1)%n],B[(i+1)%n],B[i]))
    bm.faces.new(A);bm.faces.new(B);bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    m=bpy.data.meshes.new(name);bm.to_mesh(m);bm.free();o=bpy.data.objects.new("_c_"+name,m);tmp.objects.link(o);return o
C=[]
for s,l in((1,'G'),(-1,'D')):
    q=[(s*.04,1.46),(s*.40,1.445),(s*.755,1.40),(s*.875,1.075),(s*.45,1.068),(s*.04,1.065)]
    C.append(("PAREBRISE_"+l,prism("PB"+l,rpoly(q,.04),'x',-3.05,.5),None))
    C.append(("VITRE_LAT_"+l,prism("VL"+l,rpoly([(-3.64,1.40),(-2.90,1.40),(-2.68,1.065),(-3.61,1.065)],.045),'y',s*.35,s*2),None))
R=[-5.80,-6.53,-7.27,-8.79,-9.52,-10.28,-11.03,-11.89,-12.69]
for i,X in enumerate(R): C.append(("HUBLOT_D%d"%(i+1),prism("HD%d"%i,rr(X,.955,.315,.42,.09),'y',-.9,-2),None))
for i,X in enumerate(R[:3]): C.append(("HUBLOT_G%d"%(i+1),prism("HG%d"%i,rr(X,.955,.315,.42,.09),'y',.9,2),None))
C.append(("PORTE_PRINCIPALE",prism("PP",rr(-4.62,.72,.76,1.86,.12),'y',.45,2),prism("PP2",rr(-4.62,.72,.75,1.85,.116),'y',.45,2)))
C.append(("ISSUE_SECOURS",prism("IS",rr(-11.875,.945,.69,1.05,.11),'y',-.45,-2),prism("IS2",rr(-11.875,.945,.68,1.04,.106),'y',-.45,-2)))
def boo(o,cut,op):
    m=o.modifiers.new("b",'BOOLEAN');m.operation=op;m.object=cut;m.solver='EXACT'
    dg=bpy.context.evaluated_depsgraph_get();dg.update();r=bpy.data.meshes.new_from_object(o.evaluated_get(dg));o.modifiers.remove(m);return r
bv=BVHTree.FromPolygons([v.co for v in me.vertices],[p.vertices for p in me.polygons]); vn=[v.normal.copy() for v in me.vertices]
def nclean(p):
    loc,n,i,d=bv.find_nearest(p);vs=me.polygons[i].vertices
    w=poly_3d_calc([me.vertices[k].co for k in vs],loc);q=Vector()
    for k,a in zip(vs,w):q+=vn[k]*a
    return q.normalized(),d
def surf(m):
    bm=bmesh.new();bm.from_mesh(m);kill=[]
    for f in bm.faces:
        q,d=nclean(f.calc_center_median())
        if d>.0025 or q.dot(f.normal)<.6: kill.append(f)
    bmesh.ops.delete(bm,geom=kill,context='FACES');return bm
def setn(o):
    m=o.data;m.shade_smooth();N=[None]*len(m.loops)
    for p in m.polygons:
        for li in p.loop_indices:
            q,d=nclean(m.vertices[m.loops[li].vertex_index].co);N[li]=q if d<.02 and q.dot(p.normal)>.8 else p.normal.copy()
    m.normals_split_custom_set(N)
def rim(bm,dep):
    bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=.0002)
    be=[e for e in bm.edges if e.is_boundary];ex=bmesh.ops.extrude_edge_only(bm,edges=be)['geom']
    mv=[(v,nclean(v.co)[0]*dep) for v in ex if isinstance(v,bmesh.types.BMVert)]
    for v,d in mv: v.co-=d
def add(name,bm,cn,ma):
    m=bpy.data.meshes.new(name);bm.to_mesh(m);bm.free();o=bpy.data.objects.new(name,m);bpy.data.collections[cn].objects.link(o);m.materials.append(bpy.data.materials[ma]);setn(o);return o
cur=ref.copy();cur.data=me.copy();tmp.objects.link(cur)
d8=next(c for n,c,k in C if n=="HUBLOT_D8")
for nm,c,k in C:
    if k:
        r=boo(ref,k,'INTERSECT')
        if nm=="ISSUE_SECOURS":
            t=bpy.data.objects.new("_t",r);tmp.objects.link(t);r=boo(t,d8,'DIFFERENCE');bpy.data.objects.remove(t)
        g=surf(r);rim(g,.03);add(nm,g,"PORTES","GE_PEINTURE")
    else:
        g=surf(boo(ref,c,'INTERSECT'))
        if not g.faces: print("VIDE",nm)
        mv=[(v,nclean(v.co)[0]*.012) for v in g.verts]
        for v,d in mv:v.co-=d
        add(nm,g,"VITRAGE","GE_VERRE")
    if nm!="HUBLOT_D8": cur.data=boo(cur,c,'DIFFERENCE')
bm=surf(cur.data);rim(bm,.035)
cuts=[("NEZ_RADOME",0,-.92),("CABINE_PILOTAGE",-.92,-4.1),("FUSELAGE_AV",-4.1,-8.4),("FUSELAGE_CENTRE",-8.4,-15.6),("FUSELAGE_AR",-15.6,-20.4),("CONE_QUEUE",-20.4,-24.4),("APU",-24.4,-26)]
for _,a,b in cuts[:-1]:
    bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=T(b,0,0),plane_no=(1,0,0),dist=.0001)
full=bpy.data.meshes.new("full");bm.to_mesh(full);bm.free()
for n,a,b in cuts:
    g=bmesh.new();g.from_mesh(full);xa,xb=T(a,0,0).x,T(b,0,0).x
    bmesh.ops.delete(g,geom=[f for f in g.faces if not(xb<=f.calc_center_median().x<=xa+(.05 if a==0 else 0))],context='FACES')
    add(n,g,"FUSELAGE","GE_RADOME" if n=="NEZ_RADOME" else "GE_PEINTURE")
bpy.data.meshes.remove(full)
for nm,c,k in C:
    bpy.data.objects.remove(c)
    if k: bpy.data.objects.remove(k)
bpy.data.objects.remove(cur);tmp.hide_viewport=True
# EVS : boitier
bpy.data.objects.remove(bpy.data.objects["EVS"])
def simple(name,secs,mats,cn,ang=30):
    bm=bmesh.new();V=[[bm.verts.new(p) for p in s] for s in secs];n=len(V[0])
    for a,b in zip(V,V[1:]):
        for i in range(n): bm.faces.new((a[i],a[(i+1)%n],b[(i+1)%n],b[i]))
    bm.faces.new(V[0]);bm.faces.new(V[-1]);bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges: e.smooth=e.calc_face_angle(3)<math.radians(ang)
    for f in bm.faces: f.smooth=True
    m=bpy.data.meshes.new(name);bm.to_mesh(m);bm.free();o=bpy.data.objects.new(name,m)
    for k in mats: m.materials.append(bpy.data.materials[k])
    bpy.data.collections[cn].objects.link(o);return o
def rs(X,z0,z1,w0,w1,dx=0,n=5,r=.022):
    P=[(-w0,z0),(-w1,z1),(w1,z1),(w0,z0)];o=[]
    for i,p in enumerate(P):
        if i in(0,3): o.append(p);continue
        a=(Vector(P[i-1])-Vector(p)).normalized();b=(Vector(P[(i+1)%4])-Vector(p)).normalized()
        for k in range(n+1):
            t=k/n;q=(Vector(p)+a*r)*(1-t)**2+Vector(p)*2*t*(1-t)+(Vector(p)+b*r)*t*t;o.append((q.x,q.y))
    return [T(X+dx*(z-z0),y,z) for y,z in o]
simple("EVS",[rs(-1.02,.70,.885,.12,.085,-.25),rs(-1.10,.72,.915,.125,.088,-.12),rs(-1.24,.78,.945,.12,.08),rs(-1.36,.86,.955,.09,.055),rs(-1.44,.9,.958,.05,.025)],["GE_PEINTURE"],"CAPTEURS")
simple("EVS_VITRE",[rs(-1.014,.79,.872,.082,.066,-.25,4,.012),rs(-1.03,.79,.872,.082,.066,-.25,4,.012)],["GE_NOIR"],"CAPTEURS")
# ajustements
for n in("EO_AZIMUT","EO_BOULE","EO_OPTIQUE_1","EO_OPTIQUE_2","EO_OPTIQUE_3"): bpy.data.objects[n].location.z+=.05
o=bpy.data.objects["EMBASE_EO"]
for v in o.data.vertices:
    if v.co.z<-.65+OZ: v.co.z-=.045
o=bpy.data.objects["PRISE_DORSALE"]
for v in o.data.vertices: v.co.z-=.10*max(0,min(1,(2.35+OZ-v.co.z)/.35))
o=bpy.data.objects["CONTREFICHE_TRAIN_AV"];bpy.data.objects.remove(o)
a=T(-2.17,0,-1.0);b=T(-1.72,0,-.55);d=(b-a).normalized();v=Vector((0,1,0));u=d.cross(v)
simple("CONTREFICHE_TRAIN_AV",[[p+(u*math.cos(q)+v*math.sin(q))*.03 for q in [2*math.pi*i/16 for i in range(16)]] for p in(a,b)],["GE_BLANC"],"TRAIN")
bpy.ops.wm.save_mainfile()
print(len(bpy.data.collections["LOD_0_300"].all_objects))
