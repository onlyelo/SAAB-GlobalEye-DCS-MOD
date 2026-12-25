# etape 3, 2026-12-24T11:16:32.352Z
import bpy,bmesh
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
S={l:D.objects["SAUV_AILE_%s_INT"%l].data for l in "GD"}
T={l:BVHTree.FromPolygons([v.co for v in m.vertices],[p.vertices for p in m.polygons]) for l,m in S.items()}
k=O["KARMAN"];bm=bmesh.new();bm.from_mesh(k.data);K=[]
for f in bm.faces:
    c=f.calc_center_median()
    if -1.75<c.x<-.5 and 1.45<abs(c.y)<1.95 and -1.25<c.z<-.8:
        ok=True
        for v in f.verts:
            h=T["G" if c.y>0 else "D"].ray_cast(Vector((v.co.x,v.co.y,0)),Vector((0,0,-1)))
            if not h[0] or v.co.z>h[0].z-.003: ok=False
        if ok: K.append(f)
print("karman cache dans l'aile",len(K));bmesh.ops.delete(bm,geom=K,context='FACES');bm.to_mesh(k.data);bm.free();k.data.update()
for l in "GD":
    m=O["LOGEMENT_PRINC_"+l].data
    for v in m.vertices:
        if v.co.z>-.80 and abs(v.co.y)<1.2: v.co.z-=.010
    m.update()
def tr(o): return BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[p.vertices for p in o.data.polygons])
for l,s in(("G",1),("D",-1)):
    t=tr(O["LOGEMENT_PRINC_"+l])
    for n in("KARMAN","PAROI_CABINE","AILE_%s_INT"%l,"FUSELAGE_CENTRE"):
        q=tr(O[n]);R=[]
        for i in range(60):
            for j in range(60):
                x=-1.69+i*.0185;y=s*(.18+j*.0304)
                if x<-1.14 and abs(y)>1.65: continue
                p=Vector((x,y,-2.3));h=t.ray_cast(p,Vector((0,0,1)));g=q.ray_cast(p,Vector((0,0,1)))
                if g[0] and (not h[0] or g[0].z<h[0].z-.001): R.append((round(x,2),round(y,2),round(g[0].z,3),h[0] and round(h[0].z,3)))
        print(l,n,len(R),R[:3])
