# etape 3, 2026-12-24T10:53:29.087Z

import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
def dep(n,y):
    o=O[n]
    for v in o.data.vertices: v.co.y+=y
    o.data.update()
for i in(1,2,3,4): dep("FAUTEUIL_REPOS_%d"%i,-.10)
dep("TABLE_REPOS_G",-.09)
for i in(5,6): dep("FAUTEUIL_REPOS_%d"%i,.08)
dep("TABLE_REPOS_D",.08);dep("MEUBLE_BAS",.05);dep("POIGNEE_G",-.03);dep("POIGNEE_D",.03)
q=O["REF_FUSELAGE_LISSE"];T=BVHTree.FromPolygons([q.matrix_world@v.co for v in q.data.vertices],[p.vertices for p in q.data.polygons])
for tour in(1,2):
    for col in("COCKPIT_0","CABINE_0"):
        for o in D.collections[col].all_objects:
            if o.name[:6]=="PAROI_": continue
            k=0;mx=-9;W=o.matrix_world;Wi=W.inverted()
            for v in o.data.vertices:
                p=W@v.co;c,n,i,d=T.find_nearest(p);r=c-Vector((c.x,0,0));u=n if n.dot(r)>0 else -n;s=(p-c).dot(u)
                if s>-.008:
                    k+=1;mx=max(mx,s)
                    if tour==1: v.co=Wi@(p-u*(s+.014))
            if k: print(tour,o.name,k,round(mx,3));o.data.update()
for o in O:
    if o.name=="FAUTEUIL_REPOS_1": print(len(o.data.users_collection) if hasattr(o.data,"users_collection") else o.data.users)
bpy.context.view_layer.update();bpy.ops.object.select_all(action='DESELECT')
for c in("LOD_0_300","COCKPIT_0","CABINE_0"):
    for o in D.collections[c].all_objects: o.select_set(True)
bpy.ops.wm.save_mainfile()

