# etape 3, 2026-12-24T11:24:50.205Z
import bpy,bmesh,math,random
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.interpolate import poly_3d_calc
D=bpy.data;O=D.objects
bpy.context.view_layer.update()
for l in "GD":
    a=O["SAUV3_AILE_%s_INT"%l].data;m=O["AILE_%s_INT"%l].data
    T=BVHTree.FromPolygons([v.co for v in a.vertices],[p.vertices for p in a.polygons]);cn=[Vector(n.vector) for n in a.corner_normals];N=[None]*len(m.loops);bad=0
    for p in m.polygons:
        p.use_smooth=True
        for li in p.loop_indices:
            c=m.vertices[m.loops[li].vertex_index].co;q=c.lerp(p.center,.02);best=None
            for h in T.find_nearest_range(q,.01):
                if h[1].dot(p.normal)>.8 and (best is None or h[3]<best[3]): best=h
            if best is None: N[li]=p.normal.copy();bad+=1;continue
            P=a.polygons[best[2]];w=poly_3d_calc([a.vertices[i].co for i in P.vertices],best[0]);n=Vector()
            for k,x in zip(P.loop_indices,w): n+=cn[k]*x
            N[li]=n.normalized()
    m.normals_split_custom_set(N);print(l,"normales",len(N),"sans source",bad)
# issue de secours : face interieure ; rideau : deux faces
for n,ep,mt in(("ISSUE_SECOURS",.022,"INT_PAROI_GRIS"),("RIDEAU_REPOS",.0,None)):
    o=O[n];m=o.data;bm=bmesh.new();bm.from_mesh(m);bm.normal_update()
    if mt:
        if mt not in[k.name for k in m.materials]: m.materials.append(D.materials[mt])
        mi=[k.name for k in m.materials].index(mt)
    src=[f for f in bm.faces if (not mt or f.normal.dot(o.matrix_world.to_3x3().inverted()@Vector((0,-1,0)))>.2) and not any("VERRE" in m.materials[f.material_index].name for _ in(0,))]
    vm={}
    for f in src:
        q=[]
        for v in f.verts:
            if v not in vm: vm[v]=bm.verts.new(v.co-v.normal*ep)
            q.append(vm[v])
        g=bm.faces.new(q[::-1]);g.smooth=f.smooth;g.material_index=mi if mt else f.material_index
    bm.to_mesh(m);bm.free();m.update();print(n,"faces doublees",len(src),[k.name for k in m.materials])
# sieges
for o in D.collections["CABINE_0"].all_objects:
    if o.type=="MESH" and any(k in o.name for k in("FAUTEUIL","SOCLE","PLANCHER","RAIL")):
        w=[o.matrix_world@v.co for v in o.data.vertices];z0=min(p.z for p in w);b=[p for p in w if p.z<z0+.02];print(o.name,o.data.name,"z",round(z0,3),round(max(p.z for p in w),3),"base x",round(min(p.x for p in b),3),round(max(p.x for p in b),3),"y",round(min(p.y for p in b),3),round(max(p.y for p in b),3))
for o in D.collections["COCKPIT_0"].all_objects:
    if o.type=="MESH" and any(k in o.name for k in("SIEGE","FAUTEUIL","SOCLE","RAIL","PLANCHER")):
        w=[o.matrix_world@v.co for v in o.data.vertices];z0=min(p.z for p in w);print(o.name,o.data.name,"z",round(z0,3),round(max(p.z for p in w),3))
