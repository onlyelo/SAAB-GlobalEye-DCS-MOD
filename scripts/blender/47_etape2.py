# etape 2, 2026-12-24T10:28:45.394Z

import bpy
from mathutils import Vector,Quaternion
from mathutils.bvhtree import BVHTree
O=bpy.data.objects
h=O["ESCALIER_HAUT"];b=O["ESCALIER_BAS"]
print("haut",sorted({(round(v.co.x,3),round(v.co.y,3),round(v.co.z,3)) for v in h.data.vertices if v.co.z>1.62 and v.co.x>.2}))
R=b.rotation_quaternion.to_matrix()
print("bas (repere porte)",sorted({tuple(round(k,3) for k in (b.location+R@v.co)) for v in b.data.vertices if v.co.x>.25}))
print("bas local",sorted({tuple(round(k,3) for k in v.co) for v in b.data.vertices if v.co.x>.30}))
dg=bpy.context.evaluated_depsgraph_get();sc=bpy.context.scene
import collections
for s,l in((1,"G"),(-1,"D")):
    c=collections.Counter();ex=[]
    for i in range(60):
        for j in range(60):
            x=-1.75+i*.0217;y=.12+j*.031
            r=sc.ray_cast(dg,Vector((x,s*y,-.2)),Vector((0,0,-1)))
            if r[0]:
                c[r[4].name]+=1
                if "LOGEMENT" in r[4].name:
                    o=O["KARMAN"];q=o.ray_cast(o.matrix_world.inverted()@Vector((x,s*y,3)),Vector((0,0,-1)));ex.append((round(x,2),round(y,2),round(r[1].z,3),round((o.matrix_world@q[1]).z,3) if q[0] else None))
    print(l,c,ex[::12])

