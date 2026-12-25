# etape 3, 2026-12-24T10:42:28.982Z

import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
ref=O["REF_FUSELAGE_LISSE"];t=BVHTree.FromPolygons([ref.matrix_world@v.co for v in ref.data.vertices],[p.vertices for p in ref.data.polygons])
src=bmesh.new()
for n in("CABINE_PILOTAGE","FUSELAGE_AV","FUSELAGE_CENTRE","FUSELAGE_AR"): src.from_mesh(O[n].data)
bmesh.ops.remove_doubles(src,verts=src.verts,dist=.002)
N={};dist={}
for v in src.verts:
    q,n,i,d=t.find_nearest(v.co);r=Vector((0,v.co.y,v.co.z));N[v]=n if n.dot(r)>0 else -n;dist[v]=d
bad=[f for f in src.faces if max(dist[v] for v in f.verts)>.006];print("retours retires",len(bad),"/",len(src.faces))
bmesh.ops.delete(src,geom=bad,context='FACES')
def garnir(nom,x0,x1,ep,zmin,mats,col):
    bm=bmesh.new();vm={};fs=[f for f in src.faces if x0<=f.calc_center_median().x<=x1 and f.calc_center_median().z>zmin]
    for f in fs:
        for v in f.verts:
            if v not in vm: vm[v]=bm.verts.new(v.co-N[v]*ep)
        bm.faces.new([vm[v] for v in reversed(f.verts)]).material_index=0
    vo={};aretes=[]
    for f in fs:
        for e in f.edges:
            if e.is_boundary:
                a,b=e.verts;m=(a.co+b.co)/2
                if (9.1<m.x<10.05 and m.y>.8) or m.z<-.78 or m.x>12.9: continue
                aretes.append((a,b))
    for a,b in aretes:
        for v in(a,b):
            if v not in vo: vo[v]=bm.verts.new(v.co-N[v]*.004)
        bm.faces.new((vo[a],vo[b],vm[b],vm[a])).material_index=1
    bm.normal_update()
    for f in bm.faces:
        c=f.calc_center_median()
        if f.material_index==0 and f.normal.dot(Vector((0,-c.y,-c.z)))<0: f.normal_flip()
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);f=[f for f in bm.faces if f.material_index==0 and abs(f.normal.y)>.5][0];c=f.calc_center_median()
    if f.normal.dot(Vector((0,-c.y,-c.z)))<0: bmesh.ops.reverse_faces(bm,faces=bm.faces)
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<.6
    for f in bm.faces: f.smooth=True
    m=O[nom].data;bm.to_mesh(m);bm.free();m.update();print(nom,len(m.polygons))
garnir("PAROI_CABINE",-4.62,10.24,.10,-1.0,0,0);garnir("PAROI_POSTE",10.24,12.9,.05,-.84,0,0);src.free()
bpy.context.scene.camera=O["I_repos"];bpy.ops.wm.save_mainfile()

