# etape 3, 2026-12-24T14:09:46.479Z
import bpy,bmesh,math
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects;sc=bpy.context.scene
def ilots(bm):
    vu=set();R=[]
    for v0 in bm.verts:
        if v0 in vu: continue
        L=[v0];vu.add(v0);C=[]
        while L:
            v=L.pop();C.append(v)
            for e in v.link_edges:
                w=e.other_vert(v)
                if w not in vu: vu.add(w);L.append(w)
        R.append(C)
    return R
for q in("CK_ACCOUDOIR_D_D","CK_ACCOUDOIR_D_G","CK_ACCOUDOIR_G_D","CK_ACCOUDOIR_G_G"):
    me=D.meshes[q];mats=[m.name for m in me.materials];bm=bmesh.new();bm.from_mesh(me);S=set([v for C in ilots(bm) if len(C)==378 for v in C])
    print(q,{mats[f.material_index] for v in S for f in v.link_faces})
    t=bm.copy();ids={v.index for v in S};t.verts.ensure_lookup_table();bmesh.ops.delete(t,geom=[v for v in t.verts if v.index not in ids],context='VERTS');bmesh.ops.delete(bm,geom=list(S),context='VERTS')
    bmesh.ops.remove_doubles(t,verts=t.verts,dist=.0020);m=D.meshes.new("_t");t.to_mesh(m);t.free();o=O.new("_t",m);sc.collection.objects.link(o);md=o.modifiers.new("s","SUBSURF");md.levels=1
    bpy.context.view_layer.update();r=D.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get()));w=bmesh.new();w.from_mesh(r)
    for it in range(3): bmesh.ops.smooth_vert(w,verts=w.verts,factor=.5,use_axis_x=True,use_axis_y=True,use_axis_z=True)
    w.to_mesh(r);w.free();bm.from_mesh(r);O.remove(o);D.meshes.remove(m);D.meshes.remove(r)
    for f in bm.faces: f.smooth=True
    for e in bm.edges:
        if len(e.link_faces)==2: e.smooth=e.calc_face_angle(0)<.7
    bm.to_mesh(me);bm.free()
bpy.context.view_layer.update()
# courses : croisements en mouvement
def arbre(o,M): return BVHTree.FromPolygons([M@v.co for v in o.data.vertices],[p.vertices for p in o.data.polygons])
def enfants(o):
    R=[o]
    for c in o.children: R+=enfants(c)
    return R
VOI=[o for o in O if o.type=="MESH" and o.users_collection and o.users_collection[0].name.startswith("CK") and o.visible_get()]
def boite(o,M):
    P=[M@Vector(c) for c in o.bound_box];return [min([p[i] for p in P]) for i in range(3)],[max([p[i] for p in P]) for i in range(3)]
fixe={o.name:(boite(o,o.matrix_world),None) for o in VOI};cache={}
for n in("CK_INVERSEUR_G","CK_INVERSEUR_D","CK_LEVIER_TRAIN","CK_PARE_SOLEIL_G","CK_PARE_SOLEIL_D","CK_VISEUR_BRAS","CK_VOLANT_G","CK_VOLANT_D"):
    o=O[n];E=[x for x in enfants(o) if x.type=="MESH"];par=o.parent;ex={x.name for x in E}|({par.name} if par else set());pv=o.matrix_world.translation.copy();ax=o.matrix_world.to_3x3()@Vector(o["axe"]);RR=[]
    for t in((0,.5,1) if "VOLANT" not in n else (-1,-.5,.5,1)):
        R=Matrix.Translation(pv)@Matrix.Rotation(math.radians(o["deg"]*t),4,ax)@Matrix.Translation(-pv);hit={}
        for x in E:
            M=R@x.matrix_world;a,b=boite(x,M);T=None
            for y in VOI:
                if y.name in ex: continue
                c,d=fixe[y.name][0]
                if any([a[i]>d[i]+.001 or b[i]<c[i]-.001 for i in range(3)]): continue
                if T is None: T=arbre(x,M)
                if y.name not in cache: cache[y.name]=arbre(y,y.matrix_world)
                k=len(T.overlap(cache[y.name]))
                if k: hit[y.name]=hit.get(y.name,0)+k
        RR.append((t,hit))
    print(n,RR)
bpy.ops.wm.save_mainfile()
