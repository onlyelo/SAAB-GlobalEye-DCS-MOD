# etape 3, 2026-12-24T12:40:07.300Z
import bpy,bmesh
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
for n in [o.name for o in D.objects if o.type=="MESH" and any(k in o.name for k in("APU","CONE_QUEUE","DETECTEUR","LEURRES","KARMAN","FUSELAGE_AR","CARENAGE_QUILLE","QUILLE","PRISE_RADAR","SORTIE_RONDE","GRILLE_AR","CARENAGE_AR"))]:
    o=O[n];P=[o.matrix_world@v.co for v in o.data.vertices];b=bmesh.new();b.from_mesh(o.data);bo=sum(e.is_boundary for e in b.edges);b.free()
    print(n,len(o.data.polygons),"bord",bo,[(round(min(p[i] for p in P),2),round(max(p[i] for p in P),2)) for i in range(3)],[m.name for m in o.data.materials],o.data.has_custom_normals,[c.name for c in o.users_collection])
C=O["CONE_QUEUE"];T=BVHTree.FromPolygons([C.matrix_world@v.co for v in C.data.vertices],[p.vertices for p in C.data.polygons])
R=O["REF_FUSELAGE_LISSE"];TR=BVHTree.FromPolygons([R.matrix_world@v.co for v in R.data.vertices],[p.vertices for p in R.data.polygons])
d=[]
for v in C.data.vertices:
    p=C.matrix_world@v.co;q,n,i,e=TR.find_nearest(p)
    if e>.006 : d.append((round(p.x,2),round(p.y,2),round(p.z,2),round(e,3)))
print("cone hors peau",len(d),[(min(k[i] for k in d),max(k[i] for k in d)) for i in range(4)] if d else 0)
for x in(-6.5,-7,-7.5,-7.8,-8,-8.2,-8.4,-8.6,-8.8,-9):
    r=[]
    for y in(0,.2,.4,.6):
        s=[]
        for n in("KARMAN","FUSELAGE_ARRIERE","CONE_QUEUE"):
            if O.get(n):
                q=O[n];t=BVHTree.FromPolygons([q.matrix_world@v.co for v in q.data.vertices],[p.vertices for p in q.data.polygons]);h=t.ray_cast(Vector((x,y,-4)),Vector((0,0,1)));s.append(h[0] and round(h[0].z,3))
        h=TR.ray_cast(Vector((x,y,-4)),Vector((0,0,1)));s.append(("ref",h[0] and round(h[0].z,3)));r.append((y,s))
    print(x,r)
