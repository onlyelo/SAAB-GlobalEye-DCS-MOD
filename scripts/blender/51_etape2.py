# etape 2, 2026-12-24T10:29:45.930Z

import bpy,math
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
def tree(n): o=O[n];return BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[p.vertices for p in o.data.polygons])
dn=Vector((0,0,-1))
for s,l in((1,"G"),(-1,"D")):
    T=[tree(n) for n in("KARMAN","AILE_%s_INT"%l)];lo=O["LOGEMENT_PRINC_"+l]
    for it in range(12):
        t=tree(lo.name);bad=set();w=0
        for i in range(140):
            for j in range(140):
                p=Vector((-1.75+i*.009,s*(.15+j*.0135),.3));h=t.ray_cast(p,dn)
                if not h[0]: continue
                e=[r[0].z for r in(k.ray_cast(p,dn) for k in T) if r[0]]
                if not e or h[0].z>max(e)-.004:
                    bad.add(h[2]);w=max(w,h[0].z-(max(e) if e else -9))
        if not bad: break
        vs={v for f in bad for v in lo.data.polygons[f].vertices}
        for v in vs: lo.data.vertices[v].co.z-=.008
        lo.data.update()
    print(l,"passes",it,"reste",len(bad),round(w,3))
# escalier : releve des limons et du pivot
O["PORTE_PRINCIPALE"]
b=O["ESCALIER_BAS"];h=O["ESCALIER_HAUT"]
me=b.data;print([(tuple(round(k,3) for k in me.vertices[i].co)) for p in me.polygons if abs(p.normal.x)>.98 and p.area>.02 for i in p.vertices if me.vertices[i].co.x>.32])
me=h.data;print([(tuple(round(k,3) for k in me.vertices[i].co)) for p in me.polygons if abs(p.normal.x)>.98 and p.area>.02 for i in p.vertices if me.vertices[i].co.x>.32])

