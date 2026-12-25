# etape 3, 2026-12-24T12:37:06.540Z
import bpy,bmesh
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
for l in "GD":
    W=O["AILE_%s_INT"%l].data;b=bmesh.new();b.from_mesh(W);T=BVHTree.FromPolygons([v.co for v in O["SAUV_AILE_%s_INT"%l].data.vertices],[p.vertices for p in O["SAUV_AILE_%s_INT"%l].data.polygons])
    Z=[v for v in b.verts if 1.74<abs(v.co.y)<2.03 and v.co.x>3.8 and -1.1<v.co.z<-.93]
    r=[(tuple(round(k,3) for k in v.co),round(h[3],4),len(v.link_faces)) for v in Z for h in[T.find_nearest(v.co)] if h[3]>.003]
    print(l,len(Z),"loin de la peau",len(r),r[:12]);b.free()
for a in D.screens[0].areas if False else []: pass
