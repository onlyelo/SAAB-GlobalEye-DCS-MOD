# etape 2, 2026-12-24T10:30:01.383Z

import bpy,bmesh,math
from mathutils import Vector,Quaternion
from mathutils.bvhtree import BVHTree
O=bpy.data.objects
h=O["ESCALIER_HAUT"];b=O["ESCALIER_BAS"];P=Vector((0,-.2094,1.9326));R=b.rotation_quaternion.to_matrix().inverted()
def capsule(bm,a,c,r,x0,x1,mi):
    d=(c-a).normalized();n=Vector((0,-d.z,d.y));L=[]
    for x in(x0,x1):
        q=[]
        for i in range(13):
            t=math.pi*i/12;q.append(bm.verts.new(Vector((x,0,0))+c+d*r*math.sin(t)+n*r*math.cos(t)))
        for i in range(13):
            t=math.pi*i/12;q.append(bm.verts.new(Vector((x,0,0))+a-d*r*math.sin(t)-n*r*math.cos(t)))
        L.append(q)
    N=26;fs=[bm.faces.new(L[0]),bm.faces.new(L[1])]+[bm.faces.new((L[0][i],L[0][(i+1)%N],L[1][(i+1)%N],L[1][i])) for i in range(N)]
    for f in fs: f.material_index=mi
    bmesh.ops.recalc_face_normals(bm,faces=fs)
    for f in fs[2:]: f.smooth=True
    for f in fs[:2]:
        for e in f.edges: e.smooth=False
for o,lst in((h,[(Vector((0,-.155,1.735)),P,.030,.325,.333)]),(b,[(Vector((0,0,0)),R@(Vector((0,-.125,2.115))-P),.030,.334,.342),(Vector((0,0,-.0005)),Vector((0,0,.0005)),.014,.318,.349)])):
    bm=bmesh.new();bm.from_mesh(o.data)
    for a,c,r,x0,x1 in lst:
        for s in(1,-1): capsule(bm,a,c,r,min(s*x0,s*x1),max(s*x0,s*x1),0)
    bm.to_mesh(o.data);bm.free();o.data.update()
# essai sur toute la course
def key(c,t):
    if t<=c[0]: return c[1]
    for i in range(0,len(c)-2,2):
        if t<=c[i+2]: return c[i+1]+(c[i+3]-c[i+1])*(t-c[i])/max(1e-9,c[i+2]-c[i])
    return c[-1]
L=[o for o in bpy.data.collections["LOD_0_300"].all_objects if o.get("cmd")=="porte"]
def tree(n): o=O[n];return BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[p.vertices for p in o.data.polygons])
for t in(0,.1,.2,.3,.45,.6,.8,.9,1):
    for o in L: o.rotation_quaternion=Quaternion(Vector(o["axe"]),math.radians(o["deg"]*(key(list(o["cles"]),t) if "cles" in o else t)))
    bpy.context.view_layer.update()
    print(t,[(a,c,len(tree(a).overlap(tree(c)))) for a in("ESCALIER_HAUT","ESCALIER_BAS") for c in("FUSELAGE_AV","CADRE_PORTE","CARENAGE_EO") if tree(a).overlap(tree(c))])
print("bas",min((b.matrix_world@v.co).z for v in b.data.vertices),"sol -2.735")

