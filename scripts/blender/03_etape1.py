import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.interpolate import poly_3d_calc
SX,OX,SY,OZ=1.0405,14.4,1.0437,-.665
def T(x,y,z): return Vector((SX*x+OX,SY*y,z+OZ))
sc=bpy.context.scene
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
sc.unit_settings.system='METRIC'
def coll(n,parent=None):
    c=bpy.data.collections.get(n) or bpy.data.collections.new(n)
    p=parent or sc.collection
    if c.name not in [k.name for k in p.children]: p.children.link(c)
    return c
root=coll("Export"); lod=coll("LOD_0_300",root)
for n in("FUSELAGE","VITRAGE","PORTES"): coll(n,lod)
def mat(n,col,ro,me=0,alpha=1):
    m=bpy.data.materials.get(n) or bpy.data.materials.new(n)
    m.use_nodes=True; b=next(q for q in m.node_tree.nodes if q.type=="BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value=(*col,1); b.inputs["Roughness"].default_value=ro; b.inputs["Metallic"].default_value=me
    b.inputs["Alpha"].default_value=alpha; m.diffuse_color=(*col,alpha); m.metallic=me; m.roughness=ro
    if alpha<1: m.blend_method='BLEND'
    return m
mat("GE_PEINTURE",(.36,.38,.39),.45); mat("GE_RADOME",(.34,.36,.37),.55); mat("GE_VERRE",(.03,.04,.05),.05,0,.45)
mat("GE_METAL_BRUT",(.75,.76,.78),.18,1); mat("GE_NOIR",(.012,.012,.013),.6); mat("GE_PNEU",(.02,.02,.02),.85); mat("GE_BLANC",(.8,.8,.8),.4)
F=[[0,.0,-.0,.0,0],[-.02,.07,-.065,.065,0],[-.06,.125,-.115,.12,0],[-.15,.20,-.18,.20,.01],[-.51,.46,-.33,.42,.05],[-.86,.66,-.44,.57,.09],[-1.21,.86,-.55,.70,.15],[-1.56,1.05,-.62,.80,.22],[-1.91,1.27,-.66,.885,.29],[-2.26,1.52,-.675,.955,.36],[-2.61,1.72,-.68,1.03,.43],[-2.96,1.87,-.68,1.105,.50],[-3.31,1.96,-.68,1.175,.56],[-3.66,2.0,-.68,1.22,.61],[-4.2,2.01,-.68,1.27,.65],[-4.8,2.01,-.68,1.288,.665],[-10,2.01,-.68,1.288,.665],[-18,2.01,-.68,1.288,.665],[-19,1.97,-.60,1.255,.68],[-20,1.88,-.42,1.16,.73],[-21,1.75,-.24,1.0,.77],[-22.1,1.59,-.07,.81,.80],[-23.2,1.42,.165,.59,.82],[-24.3,1.28,.44,.37,.86],[-24.95,1.11,.67,.19,.89],[-25.2,1.0,.79,.09,.90],[-25.31,.93,.88,.025,.905]]
xs=[-r[0] for r in F]
def slopes(k):
    y=[r[k] for r in F];n=len(y);h=[xs[i+1]-xs[i] for i in range(n-1)];d=[(y[i+1]-y[i])/h[i] for i in range(n-1)];m=[d[0]]
    for i in range(1,n-1):
        if d[i-1]*d[i]<=0:m.append(0)
        else:
            a=2*h[i]+h[i-1];b=h[i]+2*h[i-1];m.append((a+b)/(a/d[i-1]+b/d[i]))
    m.append(d[-1]);return m
SL=[slopes(k) if k else None for k in range(5)]
def val(k,X):
    t=min(max(-X,0),xs[-1])
    if t<.06: return F[2][k]*math.sqrt(t/.06)
    i=0
    while i<len(xs)-2 and xs[i+1]<t:i+=1
    h=xs[i+1]-xs[i];u=(t-xs[i])/h;y0=F[i][k];y1=F[i+1][k];m=SL[k]
    return (1+2*u)*(1-u)**2*y0+u*(1-u)**2*h*m[i]+u*u*(3-2*u)*y1+u*u*(u-1)*h*m[i+1]
NS=112
st=[-.002,-.007,-.016,-.03,-.05,-.08,-.12,-.17,-.23,-.32,-.42,-.53]+[-.65-.13*i for i in range(33)]
x=-5.0
while x>-18: st.append(x); x-=.4
st+=[-18-.2*i for i in range(36)]+[-25.05,-25.15,-25.22,-25.27,-25.31]
bm=bmesh.new();V=[]
for X in st:
    t=val(1,X);b=val(2,X);w=val(3,X);zc=val(4,X);r=[]
    for i in range(NS):
        a=2*math.pi*i/NS;c=math.cos(a)
        r.append(bm.verts.new(T(X,w*math.sin(a),zc+((t-zc) if c>0 else (zc-b))*c)))
    V.append(r)
for a,b in zip(V,V[1:]):
    for i in range(NS): bm.faces.new((a[i],a[(i+1)%NS],b[(i+1)%NS],b[i]))
for r,p in((V[0],(0,0,0)),(V[-1],(-25.32,0,.905))):
    q=bm.verts.new(T(*p))
    for i in range(NS): bm.faces.new((q,r[i],r[(i+1)%NS]))
bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
me=bpy.data.meshes.new("REF_FUSELAGE_LISSE"); bm.to_mesh(me); bm.free(); me.shade_smooth()
ref=bpy.data.objects.new("REF_FUSELAGE_LISSE",me); tmp=coll("_CONSTRUCTION"); tmp.objects.link(ref)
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
    m=bpy.data.meshes.new(name);bm.to_mesh(m);bm.free();o=bpy.data.objects.new(name,m);tmp.objects.link(o);return o
C=[]
for s,l in((1,'G'),(-1,'D')):
    C.append((prism("PAREBRISE_"+l,rpoly([(s*.045,1.46),(s*.62,1.40),(s*.76,1.09),(s*.045,1.07)]),'x',-3.0,.5),'V'))
    C.append((prism("VITRE_LAT_"+l,rpoly([(-3.63,1.40),(-2.90,1.40),(-2.68,1.06),(-3.60,1.06)]),'y',s*.35,s*2),'V'))
R=[-5.80,-6.53,-7.27,-8.79,-9.52,-10.28,-11.03,-11.89,-12.69]
for i,X in enumerate(R): C.append((prism("HUBLOT_D%d"%(i+1),rr(X,.955,.315,.42,.09),'y',-.9,-2),'V'))
for i,X in enumerate(R[:3]): C.append((prism("HUBLOT_G%d"%(i+1),rr(X,.955,.315,.42,.09),'y',.9,2),'V'))
C.append((prism("PORTE_PRINCIPALE",rr(-4.62,.72,.76,1.86,.12),'y',.45,2),'P'))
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
def add(name,bm,cn,ma):
    m=bpy.data.meshes.new(name);bm.to_mesh(m);bm.free();o=bpy.data.objects.new(name,m);bpy.data.collections[cn].objects.link(o);m.materials.append(bpy.data.materials[ma]);return o
cur=ref.copy();cur.data=me.copy();tmp.objects.link(cur)
for c,k in C:
    g=surf(boo(ref,c,'INTERSECT'))
    if not g.faces: print("VIDE",c.name)
    mv=[(v,nclean(v.co)[0]*(.012 if k!='P' else .001)) for v in g.verts]
    for v,d in mv:v.co-=d
    nm=c.name;c.name="_c_"+nm
    o=add(nm,g,"VITRAGE" if k!='P' else "PORTES","GE_VERRE" if k!='P' else "GE_PEINTURE");setn(o)
    r=boo(cur,c,'DIFFERENCE');cur.data=r
bm=surf(cur.data);bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=.0002)
be=[e for e in bm.edges if e.is_boundary];print("bords",len(be))
ex=bmesh.ops.extrude_edge_only(bm,edges=be)['geom']
mv=[(v,nclean(v.co)[0]*.035) for v in ex if isinstance(v,bmesh.types.BMVert)]
for v,d in mv: v.co-=d
cuts=[("NEZ_RADOME",0,-1.25),("CABINE_PILOTAGE",-1.25,-4.1),("FUSELAGE_AV",-4.1,-8.4),("FUSELAGE_CENTRE",-8.4,-15.6),("FUSELAGE_AR",-15.6,-20.4),("CONE_QUEUE",-20.4,-24.4),("APU",-24.4,-26)]
for _,a,b in cuts[:-1]:
    bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=T(b,0,0),plane_no=(1,0,0),dist=.0001)
full=bpy.data.meshes.new("full");bm.to_mesh(full);bm.free()
for n,a,b in cuts:
    g=bmesh.new();g.from_mesh(full);xa,xb=T(a,0,0).x,T(b,0,0).x
    bmesh.ops.delete(g,geom=[f for f in g.faces if not(xb<=f.calc_center_median().x<=xa+(.05 if a==0 else 0))],context='FACES')
    o=add(n,g,"FUSELAGE","GE_RADOME" if n=="NEZ_RADOME" else "GE_PEINTURE");setn(o);print(n,len(o.data.polygons))
for c,k in C: bpy.data.objects.remove(c)
bpy.data.objects.remove(cur)
tmp.hide_viewport=True;tmp.hide_render=True
bpy.ops.wm.save_as_mainfile(filepath="D:\\DEVELOPPEMENT\\GLOBALEYE-DCS\\blender\\globaleye.blend")
