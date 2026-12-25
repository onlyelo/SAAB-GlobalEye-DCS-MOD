# etape 2, 2026-12-24T10:29:33.489Z

import bpy,bmesh,collections
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
def tree(n): o=O[n];return BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[p.vertices for p in o.data.polygons])
for s,l in((1,"G"),(-1,"D")):
    a=O["AILE_"+l+"_INT"];M=a.matrix_world;bm=bmesh.new();bm.from_mesh(a.data)
    P=[Vector((-1.15,s*1.513,-1.026)),Vector((-1.15,s*1.96,-.995)),Vector((-1.079,s*1.96,-.982)),Vector((-.965,s*1.513,-.991))]
    bv=[v for v in bm.verts if v.is_boundary]
    Q=[min(bv,key=None) if False else sorted([((M@v.co-p).length,v.index,v) for v in bv])[0] for p in P];print(l,[round(q[0],4) for q in Q])
    f=bm.faces.new([q[2] for q in Q]);f.normal_update()
    if f.normal.z<0: f.normal_flip()
    f.smooth=True;f.material_index=Q[0][2].link_faces[0].material_index;bm.to_mesh(a.data);bm.free();a.data.update()
    T=[tree(n) for n in("KARMAN",a.name)];lo=O["LOGEMENT_PRINC_"+l];m=lo.matrix_world;im=m.inverted();nb=0
    for v in lo.data.vertices:
        p=m@v.co
        h=[r[0].z for r in(t.ray_cast(Vector((p.x,p.y,1)),Vector((0,0,-1))) for t in T) if r[0]]
        if h and max(h)-.025<p.z<max(h)+.03: p.z=max(h)-.025;v.co=im@p;nb+=1
    lo.data.update();print("plafond baisse",nb)
bpy.context.view_layer.update();dg=bpy.context.evaluated_depsgraph_get();sc=bpy.context.scene
for s in(1,-1):
    c=collections.Counter();ex=[]
    for i in range(140):
        for j in range(140):
            x=-1.85+i*.0105;y=.12+j*.0145;r=sc.ray_cast(dg,Vector((x,s*y,-.2)),Vector((0,0,-1)))
            if r[0]:
                c[r[4].name]+=1
                if "LOGEMENT" in r[4].name: ex.append((round(x,2),round(y,2)))
    print(c,ex[:10])

