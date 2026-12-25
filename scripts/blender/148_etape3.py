# etape 3, 2026-12-24T12:37:58.464Z
import bpy,bmesh,math
from mathutils import Quaternion,Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
for o in D.objects:
    if o.get("cmd")=="porte": o.rotation_quaternion=Quaternion()
bpy.context.view_layer.update()
def tr(o): return BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[p.vertices for p in o.data.polygons])
N=[o for c in("LOD_0_300","CABINE_0","COCKPIT_0") for o in D.collections[c].all_objects if o.type=="MESH" and not o.name.startswith("MAIN_COUR") and not o.name.startswith("POTEAU")]
def near(o):
    b=[o.matrix_world@Vector(c) for c in o.bound_box];return min(p.x for p in b)<9.99 and max(p.x for p in b)>9.2 and max(p.y for p in b)>.6 and min(p.y for p in b)<1.4 and min(p.z for p in b)<1 and max(p.z for p in b)>-.95
L=[(o.name,tr(o)) for o in N if near(o)];print([n for n,_ in L])
for x in(9.258,9.928):
    for z in(-.35,-.42,-.48,-.54,-.6,-.66,-.7,-.74):
        H=[]
        for n,t in L:
            p=Vector((x,.5,z))
            while True:
                h=t.ray_cast(p,Vector((0,1,0)),1.0)
                if not h[0]: break
                H.append((round(h[0].y,3),n));p=h[0]+Vector((0,1e-4,0))
        print(x,z,sorted(H))
F=O["FUSELAGE_AV"];b=bmesh.new();b.from_mesh(F.data)
bo=[e for e in b.edges if e.is_boundary or not e.is_manifold]
Q=[e for e in bo if all(9.1<(F.matrix_world@v.co).x<10.1 and (F.matrix_world@v.co).y>.7 for v in e.verts)];print("bord fuselage",len(Q),len(b.faces),[(m.name) for m in F.data.materials])
o=O["CADRE_PORTE"];c=bmesh.new();c.from_mesh(o.data)
vu=set()
for f in c.faces:
    if f in vu: continue
    I=[f];vu.add(f)
    for g in I:
        for e in g.edges:
            for h in e.link_faces:
                if h not in vu: vu.add(h);I.append(h)
    P=[o.matrix_world@v.co for g in I for v in g.verts];print("ilot",len(I),[(round(min(p[i] for p in P),3),round(max(p[i] for p in P),3)) for i in range(3)])
# anneau le long du contour a une hauteur
for z in(-.3,.2):
    S=sorted((round((o.matrix_world@v.co).x,3),round((o.matrix_world@v.co).y,3)) for v in c.verts if abs((o.matrix_world@v.co).z-z)<.04 and (o.matrix_world@v.co).x<9.5);print(z,S)
S=sorted((round((o.matrix_world@v.co).z,3),round((o.matrix_world@v.co).y,3)) for v in c.verts if abs((o.matrix_world@v.co).x-9.6)<.05 and (o.matrix_world@v.co).z<0);print("seuil",S)
