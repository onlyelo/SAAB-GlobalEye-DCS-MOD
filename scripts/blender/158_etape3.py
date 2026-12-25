# etape 3, 2026-12-24T12:43:15.865Z
import bpy,bmesh,math
from math import sin,cos,pi
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
K=O["KARMAN"];R=O["REF_FUSELAGE_LISSE"];TR=BVHTree.FromPolygons([R.matrix_world@v.co for v in R.data.vertices],[p.vertices for p in R.data.polygons]);b=bmesh.new();b.from_mesh(K.data);x0=-5.9
bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],dist=1e-5,plane_co=(x0,0,0),plane_no=(1,0,0),clear_inner=True)
ES={e for e in b.edges if e.is_boundary and all(abs(v.co.x-x0)<1e-4 for v in e.verts)}
V={v for q in ES for v in q.verts};L=[[v for v in V if sum(1 for w in v.link_edges if w in ES)==1][0]]
while True:
    nx=[w.other_vert(L[-1]) for w in L[-1].link_edges if w in ES and w.other_vert(L[-1]) not in L]
    if not nx: break
    L.append(nx[0])
def ray(x,a):
    c=Vector((x,0,-.2));d=Vector((0,sin(a),-cos(a)));h=TR.ray_cast(c+d*3,-d);return (h[0]-c).length,d
G=[]
for v in L:
    q=v.co-Vector((x0,0,-.2));a=math.atan2(q.y,-q.z);G.append((a,q.length-ray(x0,a)[0]))
Lg=1.25;N=28;prev=L;nf=[]
for k in range(1,N+1):
    t=k/N;x=x0-Lg*t;q=[]
    for a,e in G:
        a2=a*(1-.22*t-.10*t*t);r,d=ray(x,a2);q.append(b.verts.new(Vector((x,0,-.2))+d*(r+e*(.5+.5*cos(pi*t))-.009*t**6*max(.5,e/.045))))
    for i in range(len(q)-1): nf.append(b.faces.new((prev[i],prev[i+1],q[i+1],q[i])))
    prev=q
for f in nf: f.smooth=True;f.material_index=0;f.normal_update()
if sum(f.normal.z*f.calc_area() for f in nf if abs(f.calc_center_median().y)<.3)>0:
    for f in nf: f.normal_flip()
b.to_mesh(K.data);b.free();K.data.update()
# lance-leurres : 5 mm plus haut pour que la plaque interieure passe au-dessus du radome
for l,g in(("G",1),("D",-1)):
    n=Vector((-.22,.52*g,-.83)).normalized()
    for v in O["LANCE_LEURRES_"+l].data.vertices: v.co+=n*.0055
    for v in O["DETECTEUR_BAS_"+l].data.vertices: v.co+=n*.002
bpy.ops.wm.save_mainfile()
