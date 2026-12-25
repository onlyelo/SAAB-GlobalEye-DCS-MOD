# etape 2, 2026-12-24T10:11:00.320Z

import bpy,bmesh,math
from mathutils import Vector,Quaternion
from mathutils.bvhtree import BVHTree
D=bpy.data
T={}
for n in("FUSELAGE_AV","FUSELAGE_CENTRE","FUSELAGE_AR"):
    o=D.objects[n];T[n]=BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[q.vertices for q in o.data.polygons])
def rr(cx,cz,w,h,r,n=6):
    o=[]
    for sx,sz,a0 in((1,1,0),(-1,1,90),(-1,-1,180),(1,-1,270)):
        for i in range(n+1):
            a=math.radians(a0+90*i/n);o.append((cx+sx*(w/2-r)+r*math.cos(a),cz+sz*(h/2-r)+r*math.sin(a)))
    P=[]
    for i,a in enumerate(o):
        b=o[(i+1)%len(o)];L=math.dist(a,b);m=max(1,round(L/.03)) if L>.05 else 1
        for k in range(m): P.append((a[0]+(b[0]-a[0])*k/m,a[1]+(b[1]-a[1])*k/m))
    return P
for o in [o for o in D.objects if o.name.startswith("HUBLOT_OBTURE")]:
    P=[o.matrix_world@v.co for v in o.data.vertices];sd=1 if P[0].y>0 else -1
    x=(min(p.x for p in P)+max(p.x for p in P))/2;z=.955-.665;bm=bmesh.new();R=[];base=rr(0,0,.328,.42,.09)
    for k,d in((1.0,-.001),(.985,.003),(.75,.003),(.5,.003),(.25,.003),(.08,.003)):
        r=[]
        for a,b in base:
            best=None
            for t in T.values():
                h=t.ray_cast(Vector((x+a*k,3*sd,z+b*k)),Vector((0,-sd,0)))
                if h[0] and (best is None or h[3]<best[3]): best=h
            n=best[1] if best[1].y*sd>0 else -best[1];r.append(bm.verts.new(best[0]+n*d))
        R.append(r)
    for a,b in zip(R,R[1:]):
        for i in range(len(a)): bm.faces.new((a[i],a[(i+1)%len(a)],b[(i+1)%len(a)],b[i]))
    bm.faces.new(R[-1]);bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    if sum(f.normal.y*sd for f in bm.faces)<0: bmesh.ops.reverse_faces(bm,faces=bm.faces)
    for f in bm.faces: f.smooth=True
    o.matrix_world=o.matrix_world.Identity(4);bm.to_mesh(o.data);bm.free()
bpy.ops.wm.save_mainfile()
L=D.collections["LOD_0_300"].all_objects
print("nb",len(L));
for o in L:
    if "cmd" in o or "axe" in o: print(o.name,o.get("cmd"),[round(k,2) for k in o.get("axe",[])],o.get("deg"),o.get("glisse"),[round(k,2) for k in o.get("cles",[])],o.parent and o.parent.name)

