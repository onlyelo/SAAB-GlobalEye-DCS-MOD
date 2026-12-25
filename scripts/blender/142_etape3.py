# etape 3, 2026-12-24T12:34:26.755Z
import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
m=O["SAUV_CABINE_PILOTAGE"].data;BV=BVHTree.FromPolygons([v.co for v in m.vertices],[p.vertices for p in m.polygons])
for n in("TRAPPE_AV_G","TRAPPE_AV_D","TRAPPE_PIVOT_AV_G","TRAPPE_PIVOT_AV_D"):
    o=O[n];M=o.matrix_world.copy();I=M.inverted();me=o.data;pu={i for p in me.polygons if p.material_index==1 for i in p.vertices};pe={i for p in me.polygons if p.material_index==0 for i in p.vertices};k=0
    for i in pu-pe:
        p=M@me.vertices[i].co;h=BV.ray_cast(Vector((p.x,p.y,-4)),Vector((0,0,1)))
        if h[0] and p.z<h[0].z+.012: p.z=h[0].z+.013;me.vertices[i].co=I@p;k+=1
    me.update();print(n,k)
# qui depasse sous le ventre ?
ext=[o for o in D.collections["LOD_0_300"].all_objects if o.type=="MESH" and len(o.data.polygons)]
r=bpy.context.evaluated_depsgraph_get();sc=bpy.context.scene;c={}
for i in range(120):
    for j in range(120):
        x=-1.75+i*1.25/119;y=-1.99+j*3.98/119
        ok,p,nn,idx,ob,mt=sc.ray_cast(r,Vector((x,y,-4)),Vector((0,0,1)))
        if ok:
            a=c.setdefault(ob.name,[0,9,-9,9,-9]);a[0]+=1;a[1]=min(a[1],x);a[2]=max(a[2],x);a[3]=min(a[3],y);a[4]=max(a[4],y)
for k,v in c.items(): print(k,[round(q,2) for q in v])
for n in("TRAPPE_PRINC_G","TRAPPE_JAMBE_G"):
    me=O[n].data;s={p.material_index for p in me.polygons};print(n,[round(k,3) for k in O[n]["axe"]],O[n]["deg"],s)
print("jeux princ",[ (n,[round(min((O[n].matrix_world@v.co)[i] for v in O[n].data.vertices),4) for i in(0,1)],[round(max((O[n].matrix_world@v.co)[i] for v in O[n].data.vertices),4) for i in(0,1)]) for n in("TRAPPE_PRINC_G","TRAPPE_JAMBE_G")])
