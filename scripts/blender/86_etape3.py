# etape 3, 2026-12-24T11:20:23.323Z
import bpy,bmesh,math
from mathutils import Vector,Quaternion
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
KF=D.meshes["KARMAN_FIN"];BK=BVHTree.FromPolygons([v.co for v in KF.vertices],[p.vertices for p in KF.polygons])
def sk(x,y): 
    h=BK.ray_cast(Vector((x,y,-4)),Vector((0,0,1)));return h[0].z
YN=1.408
def decale(p,ya,yb,yn,s):
    # etire la bande [ya..yb] vers yn en suivant la peau
    y=abs(p.y);u=(y-ya)/(yb-ya)
    if u<=0: return
    y2=ya+(yn-ya)*u;x=min(-.581,max(-1.699,p.x));p.z+=sk(x,y2*s)-sk(x,min(y,1.4999)*s) if True else 0;p.y=y2*s
for s,l in((1,"G"),(-1,"D")):
    o=O["TRAPPE_PRINC_"+l];w=o.location.copy()
    for v in o.data.vertices:
        p=v.co+w
        if abs(p.y)>1.33: decale(p,1.33,1.447,YN-.003,s);v.co=p-w
    o.data.update()
    o=O["TRAPPE_JAMBE_"+l];w=o.location.copy();q=Quaternion(Vector(o["axe"]),math.radians(o["deg"]));qi=q.inverted();n=0
    for v in o.data.vertices:
        p=q@v.co+w
        if abs(p.y)<1.4999: decale(p,1.50,1.453,YN+.003,s);v.co=qi@(p-w);n+=1
    o.data.update();print(l,n)
# lisiere fixe entre le puits et la coque (x < -1,15)
bm=bmesh.new();bm.from_mesh(KF)
G=[]
for s in(1,-1):
    b=bm.copy()
    for co,no in(((-1.70,0,0),(-1,0,0)),((-1.15,0,0),(1,0,0)),((0,YN*s,0),(0,-s,0)),((0,1.45*s,0),(0,s,0))): bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],plane_co=co,plane_no=no,dist=.0002,clear_outer=True)
    bmesh.ops.delete(b,geom=[f for f in b.faces if f.calc_center_median().z>-1.5],context='FACES');bmesh.ops.delete(b,geom=[v for v in b.verts if not v.link_faces],context='VERTS')
    m=D.meshes.new("_t");b.to_mesh(m);print("lisiere",len(b.faces));b.free();G.append(m)
bm.free()
k=O["KARMAN"];bm=bmesh.new();bm.from_mesh(k.data);n0=len(bm.verts)
for m in G: bm.from_mesh(m);D.meshes.remove(m)
r=[v for v in bm.verts if -1.705<v.co.x<-1.145 and abs(abs(v.co.y)-1.45)<.001 or abs(v.co.x+1.7)<.001 and 1.40<abs(v.co.y)<1.452]
a=len(bm.verts);bmesh.ops.remove_doubles(bm,verts=r,dist=.0006);print("soudes",a-len(bm.verts))
for f in bm.faces: 
    if f.calc_center_median().z<-1.5 and -1.71<f.calc_center_median().x<-1.14: f.smooth=True
bm.to_mesh(k.data);bm.free();k.data.update()
# trappes avant : jeux
o=O["TRAPPE_JAMBE_AV"]
for v in o.data.vertices: v.co.y*=.243/.247
for l in "GD":
    o=O["TRAPPE_AV_"+l];x=o.location.x
    for v in o.data.vertices:
        X=v.co.x+x
        if X>13.38: v.co.x-=.0045*(X-13.38)/.054
    o.data.update()
# aretes marquees
for f in O["KARMAN"].data.polygons: pass
print(len(O["KARMAN"].data.polygons))
