# etape 3, 2026-12-24T11:22:53.535Z
import bpy,bmesh,math
from mathutils import Vector,Quaternion
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
bpy.context.view_layer.update()
SRC={n:D.objects["SAUV_"+n].data for n in("AILE_G_INT","AILE_D_INT","CABINE_PILOTAGE")};SRC["KARMAN"]=D.meshes["KARMAN_FIN"]
BV={n:BVHTree.FromPolygons([v.co for v in m.vertices],[p.vertices for p in m.polygons]) for n,m in SRC.items()}
def sk(x,y,L):
    z=[h[0].z for n in L for h in [BV[n].ray_cast(Vector((x,y,-4)),Vector((0,0,1)))] if h[0]];return min(z) if z else None
for o in D.collections["TRAPPES"].objects:
    if not o.name.startswith("TRAPPE") or o.name=="TRAPPE_JAMBE_AV": continue
    L=["CABINE_PILOTAGE"] if "AV" in o.name else ["KARMAN","AILE_%s_INT"%o.name[-1]]
    ro=Quaternion(Vector(o["axe"]),math.radians(o["deg"])) if "JAMBE" in o.name or "PIVOT" in o.name else Quaternion();ri=ro.inverted();w=o.location;m=o.data;pu={i for p in m.polygons if p.material_index==1 for i in p.vertices};pe={i for p in m.polygons if p.material_index==0 for i in p.vertices};n=0
    for i in pu-pe:
        p=ro@m.vertices[i].co+w;z=sk(p.x,p.y,L)
        if z is not None and p.z<z+.008: p.z=z+.010;m.vertices[i].co=ri@(p-w);n+=1
    m.update();print(o.name,"corriges",n)
# jours : aretes libres des peaux exterieures loin de toute autre surface
ext=[o for o in D.collections["LOD_0_300"].all_objects if o.type=="MESH" and len(o.data.polygons)]
T={o.name:BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[p.vertices for p in o.data.polygons]) for o in ext}
bb={}
for o in ext:
    w=[o.matrix_world@Vector(c) for c in o.bound_box];bb[o.name]=[(min(p[i] for p in w),max(p[i] for p in w)) for i in range(3)]
tot={}
for o in ext:
    if any(k in o.name for k in("ROUE","JAMBE","TIGE","COMPAS","VERIN","CONTREF")): continue
    bm=bmesh.new();bm.from_mesh(o.data);M=o.matrix_world;C=[]
    for e in bm.edges:
        if e.is_boundary and e.calc_length()>.004:
            p=M@((e.verts[0].co+e.verts[1].co)/2);d=9
            for n,t in T.items():
                if n==o.name: continue
                b=bb[n]
                if any(p[i]<b[i][0]-.03 or p[i]>b[i][1]+.03 for i in range(3)): continue
                h=t.find_nearest(p,.03)
                if h[0]: d=min(d,h[3])
            if d>.004: C.append((p,e.calc_length(),d))
    bm.free()
    if C:
        tot[o.name]=(round(sum(c[1] for c in C),2),len(C),[(round(min(c[0][i] for c in C),2),round(max(c[0][i] for c in C),2)) for i in range(3)],sum(1 for c in C if c[2]>1))
for k,v in sorted(tot.items(),key=lambda_none) if False else tot.items(): print(k,v)
