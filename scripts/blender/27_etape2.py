# etape 2, 2026-12-24T10:08:15.061Z

import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;X=Vector((1,0,0));CF=D.collections["FEUX"];tmp=D.collections["_CONSTRUCTION"]
for o in list(D.objects):
    if o.name.startswith(("PHARE_ATT","VERRE_PHARE","CUT_PHARE")): D.objects.remove(o)
K=D.objects["KARMAN"];s=D.objects.get("SAUV_KARMAN_PHARES")
if s: K.data=s.data.copy();K.data.name="KARMAN";D.objects.remove(s)
def fin(name,bm,mats,loc,dst,ang=35,rec=True):
    if rec: bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(ang)
    for f in bm.faces: f.smooth=True
    m=D.meshes.new(name);bm.to_mesh(m);bm.free();o=D.objects.new(name,m)
    for x in mats: m.materials.append(D.materials[x])
    loc=Vector(loc)
    for v in m.vertices: v.co-=loc
    o.location=loc;dst.objects.link(o);return o
def lathe(bm,a,d,prof,mi=0,n=28):
    d=Vector(d).normalized();u=d.orthogonal().normalized();v=d.cross(u);a=Vector(a)
    V=[[bm.verts.new(a+d*h+u*(r*math.cos(2*math.pi*i/n))+v*(r*math.sin(2*math.pi*i/n))) for i in range(n)] for h,r in prof];F=[]
    for p,q in zip(V,V[1:]):
        for i in range(n): F.append(bm.faces.new((p[i],p[(i+1)%n],q[(i+1)%n],q[i])))
    F+=[bm.faces.new(V[0]),bm.faces.new(V[-1])]
    for f in F: f.material_index=mi
def bvh(o): return BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[q.vertices for q in o.data.polygons])
TK=bvh(K)
for sg,l in((1,'G'),(-1,'D')):
    n="AILE_%s_INT"%l;W=D.objects[n];sv=D.objects.get("SAUV_"+n+"_PHARES")
    if not sv:
        sv=D.objects.new("SAUV_"+n+"_PHARES",W.data.copy());tmp.objects.link(sv);sv.hide_render=True
    W.data=sv.data.copy();W.data.name=n;TW=bvh(W)
    def front(y,z): return TW.ray_cast(Vector((12,y,z)),-X)[0]
    def nez(y):
        best=None
        for i in range(80):
            z=-1.4+.01*i;h=front(y,z)
            if h and (best is None or h.x>best.x): best=h
        return best
    if sg>0:
        for y in(1.7,1.8,1.9,2.0,2.03,2.06):
            b=nez(y);zz=[(-1.4+.01*i) for i in range(80) if front(y,-1.4+.01*i) and front(y,-1.4+.01*i).x>b.x-.12];k=TK.ray_cast(Vector((12,y,b.z)),-X)[0];print(y,[round(q,3) for q in b],round(min(zz),2),round(max(zz),2),k and round(k.x,2))
    ya,yb=1.735,2.015;ny,nz=12,8;bm=bmesh.new();A=[];B=[];S=[];hz=.062
    for i in range(ny+1):
        y=(ya+(yb-ya)*i/ny)*sg;c=nez(y).z
        for j in range(nz+1):
            z=c-hz+2*hz*j/nz;p=front(y,z);S.append(p-X*.0015);A.append(bm.verts.new((p.x+.12,y,z)));B.append(bm.verts.new((nez(y).x-.16,y,z)))
    w=nz+1
    for i in range(ny):
        for j in range(nz):
            k=i*w+j;bm.faces.new((A[k],A[k+w],A[k+w+1],A[k+1]));bm.faces.new((B[k],B[k+1],B[k+w+1],B[k+w]))
    for i in range(ny):
        for j in(0,nz): k=i*w+j;bm.faces.new((A[k],A[k+w],B[k+w],B[k]))
    for j in range(nz):
        for i in(0,ny): k=i*w+j;bm.faces.new((A[k],A[k+1],B[k+1],B[k]))
    c=fin("CUT_PHARE_"+l,bm,["GE_PUITS"],(0,0,0),tmp)
    if "GE_PUITS" not in [q.name for q in W.data.materials if q]: W.data.materials.append(D.materials["GE_PUITS"])
    md=W.modifiers.new("b",'BOOLEAN');md.operation='DIFFERENCE';md.solver='EXACT';md.object=c;md.material_mode='TRANSFER';bpy.context.view_layer.update()
    n0=len(W.data.polygons);me=D.meshes.new_from_object(W.evaluated_get(bpy.context.evaluated_depsgraph_get()));W.modifiers.clear();W.data=me;me.name=n;D.objects.remove(c);print(n,n0,len(me.polygons))
    for i,y in enumerate((1.785,1.878,1.971)):
        p=nez(y*sg)-X*.125;bm=bmesh.new()
        lathe(bm,p,X,[(0,.015),(.012,.034),(.045,.040),(.05,.040)],0);lathe(bm,p+X*.051,X,[(0,.043),(.008,.043),(.010,.038)],1);lathe(bm,p+X*.055,X,[(0,.037),(.008,.033),(.012,.015)],2)
        fin("PHARE_ATT_%s%d"%(l,i+1),bm,["GE_REFLECTEUR","GE_METAL_BRUT","GE_PHARE"],p,CF)
    bm=bmesh.new();V=[bm.verts.new(p) for p in S]
    for i in range(ny):
        for j in range(nz): k=i*w+j;bm.faces.new((V[k],V[k+w],V[k+w+1],V[k+1]))
    bm.normal_update()
    if sum(f.normal.x for f in bm.faces)<0: bmesh.ops.reverse_faces(bm,faces=bm.faces)
    fin("VERRE_PHARE_"+l,bm,["GE_VERRE"],(0,0,0),CF,35,False)
bpy.ops.wm.save_mainfile()

