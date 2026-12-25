# etape 2, 2026-12-24T10:30:35.932Z

import bpy,bmesh,math
from mathutils import Vector,Quaternion
from mathutils.bvhtree import BVHTree
O=bpy.data.objects
h=O["ESCALIER_HAUT"];b=O["ESCALIER_BAS"];dz=.07
def coupe(o,n):
    bm=bmesh.new();bm.from_mesh(o.data);bm.verts.ensure_lookup_table();bmesh.ops.delete(bm,geom=bm.verts[len(bm.verts)-n:],context='VERTS');return bm
def capsule(bm,a,c,r,x0,x1):
    d=(c-a).normalized();n=Vector((0,-d.z,d.y));L=[]
    for x in(x0,x1):
        q=[]
        for i in range(13):
            t=math.pi*i/12;q.append(bm.verts.new(Vector((x,0,0))+c+d*r*math.sin(t)+n*r*math.cos(t)))
        for i in range(13):
            t=math.pi*i/12;q.append(bm.verts.new(Vector((x,0,0))+a-d*r*math.sin(t)-n*r*math.cos(t)))
        L.append(q)
    N=26;fs=[bm.faces.new(L[0]),bm.faces.new(L[1])]+[bm.faces.new((L[0][i],L[0][(i+1)%N],L[1][(i+1)%N],L[1][i])) for i in range(N)]
    bmesh.ops.recalc_face_normals(bm,faces=fs)
    for f in fs[2:]: f.smooth=True
    for f in fs[:2]:
        for e in f.edges: e.smooth=False
P=Vector((0,-.2094,1.9326-dz));R=Quaternion((1,0,0),math.radians(-174)).to_matrix().inverted()
bm=coupe(h,104)
for s in(1,-1): capsule(bm,Vector((0,-.150,1.70)),P,.022,min(s*.325,s*.333),max(s*.325,s*.333))
bm.to_mesh(h.data);bm.free();h.data.update()
bm=coupe(b,208)
for v in bm.verts: v.co.z+=dz
b.location=P
B=R@(Vector((0,-.125,1.985))-P)
for s in(1,-1):
    capsule(bm,Vector((0,0,0)),B,.022,min(s*.334,s*.342),max(s*.334,s*.342));capsule(bm,Vector((0,0,-.0005)),Vector((0,0,.0005)),.012,min(s*.318,s*.349),max(s*.318,s*.349))
bm.to_mesh(b.data);bm.free();b.data.update()
def key(c,t):
    if t<=c[0]: return c[1]
    for i in range(0,len(c)-2,2):
        if t<=c[i+2]: return c[i+1]+(c[i+3]-c[i+1])*(t-c[i])/max(1e-9,c[i+2]-c[i])
    return c[-1]
L=[o for o in bpy.data.collections["LOD_0_300"].all_objects if o.get("cmd")=="porte"]
def tree(n): o=O[n];return BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[p.vertices for p in o.data.polygons])
for t in(0,.1,.2,.3,.4,.5,.6,.7,.8,.9,1):
    for o in L: o.rotation_mode='QUATERNION';o.rotation_quaternion=Quaternion(Vector(o["axe"]),math.radians(o["deg"]*(key(list(o["cles"]),t) if "cles" in o else t)))
    bpy.context.view_layer.update()
    if t==0:
        ref=tree("REF_FUSELAGE_LISSE")
        for o in(h,b):
            r=[]
            for v in o.data.vertices:
                p=o.matrix_world@v.co;q,nn,i,d=ref.find_nearest(p);r.append(d if (p-q).dot(q-Vector((p.x,0,0)))>0 else -d)
            print(o.name,"peau",round(max(r),3))
    print(t,[(a,c,len(tree(a).overlap(tree(c)))) for a,c in(("ESCALIER_HAUT","FUSELAGE_AV"),("ESCALIER_HAUT","CADRE_PORTE"),("ESCALIER_BAS","FUSELAGE_AV"),("ESCALIER_BAS","CADRE_PORTE"),("ESCALIER_BAS","PORTE_PRINCIPALE")) if tree(a).overlap(tree(c))])
print("bas",min((b.matrix_world@v.co).z for v in b.data.vertices))

