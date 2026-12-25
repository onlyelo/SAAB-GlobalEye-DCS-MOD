# etape 3, 2026-12-24T10:40:43.387Z

import bpy,bmesh
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
def tree(n): o=O[n];return BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[p.vertices for p in o.data.polygons])
for n in("CABINE_PILOTAGE","FUSELAGE_AV","FUSELAGE_CENTRE","FUSELAGE_AR"):
    o=O[n];bm=bmesh.new();bm.from_mesh(o.data);M=o.matrix_world
    print(n,len(bm.faces),[round(k,2) for k in o.location],[m.name for m in o.data.materials])
    vu=set()
    for e in bm.edges:
        if e.is_boundary and e not in vu:
            L=[e];vu.add(e);P=[]
            while L:
                f=L.pop();P+=[M@v.co for v in f.verts]
                for v in f.verts:
                    for g in v.link_edges:
                        if g.is_boundary and g not in vu: vu.add(g);L.append(g)
            print("  bord",len(P)//2,[(round(min(p[i] for p in P),2),round(max(p[i] for p in P),2)) for i in range(3)])
    bm.free()
lo=O["LOGEMENT_PRINC_G"];w=[lo.matrix_world@v.co for v in lo.data.vertices]
print("logement princ dans fuselage",round(max(p.z for p in w if abs(p.y)<1.12),3),[ (y,round(max([p.z for p in w if y-.1<p.y<y+.1]+[-9]),2)) for y in(.2,.4,.6,.8,1.0,1.2,1.4)])
t=tree("REF_FUSELAGE_LISSE")
def hw(x,z): h=t.ray_cast(Vector((x,0,z)),Vector((0,1,0)));return round(h[3],2) if h[0] else None
def ht(x,y): h=t.ray_cast(Vector((x,y,0)),Vector((0,0,1)));return round(h[3],2) if h[0] else None
for x in(-1,-2,-3,-4,-5,-6): print(x,[hw(x,z) for z in(-.8,-.4,0,.4,.8,1.0)],ht(x,0))
print("plafond poste x: y0,.3,.6",[(x,ht(x,0),ht(x,.3),ht(x,.6),ht(x,.8)) for x in(12.7,12.4,12.1,11.8,11.5,11.2,10.9,10.6,10.3)])
print("largeur z=.34/.2/0/-.2/-.7",[(x,[hw(x,z) for z in(.34,.2,0,-.2,-.7)]) for x in(12.9,12.7,12.5,12.3,12.1,11.9,11.7)])

