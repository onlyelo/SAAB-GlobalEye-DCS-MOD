# etape 2, 2026-12-24T10:08:40.512Z

import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;X=Vector((1,0,0));CF=D.collections["FEUX"]
o=D.objects.get("VERRE_PHARE_G")
za,zb,ya,yb=-1.077,-.953,1.76,2.01
for sg,l in((1,'G'),(-1,'D')):
    n="AILE_%s_INT"%l;W=D.objects[n];sv=D.objects["SAUV_"+n+"_PHARES"];W.data=sv.data.copy();W.data.name=n
    TW=BVHTree.FromPolygons([v.co for v in W.data.vertices],[q.vertices for q in W.data.polygons]);wl=W.matrix_world.translation
    if "GE_PUITS" not in [q.name for q in W.data.materials if q]: W.data.materials.append(D.materials["GE_PUITS"])
    ip=[q.name for q in W.data.materials].index("GE_PUITS")
    b=bmesh.new();b.from_mesh(W.data);n0=len(b.faces)
    for co,no in(((0,ya*sg,0),(0,1,0)),((0,yb*sg,0),(0,1,0)),((0,0,za),(0,0,1)),((0,0,zb),(0,0,1))):
        F=[f for f in b.faces if max(v.co.x for v in f.verts)>3.9 and min(abs(v.co.y) for v in f.verts)<2.2]
        E=set();V=set()
        for f in F: E.update(f.edges);V.update(f.verts)
        bmesh.ops.bisect_plane(b,geom=list(V)+list(E)+F,dist=1e-5,plane_co=co,plane_no=no)
    H=[f for f in b.faces if f.calc_center_median().x>3.95 and ya<abs(f.calc_center_median().y)<yb and za<f.calc_center_median().z<zb]
    HS=set(H);E=set()
    for f in H: E.update(f.edges)
    bord=[e for e in E if sum(1 for f in e.link_faces if f in HS)==1];nE=len(bord)
    bmesh.ops.delete(b,geom=H,context='FACES')
    bord=[e for e in bord if e.is_valid]
    ex=bmesh.ops.extrude_edge_only(b,edges=bord)["geom"]
    nv=[g for g in ex if isinstance(g,bmesh.types.BMVert)];nf=[g for g in ex if isinstance(g,bmesh.types.BMFace)];ne=[g for g in ex if isinstance(g,bmesh.types.BMEdge)]
    for v in nv: v.co.x=4.36-.81*(abs(v.co.y)-1.76)-.16
    fl=bmesh.ops.edgeloop_fill(b,edges=ne)["faces"]
    c=Vector((4.10,1.885*sg,-1.015))
    for f in nf+fl:
        f.material_index=ip;f.normal_update()
        if f.normal.dot(c+X*.05-f.calc_center_median())<0: f.normal_flip()
        for e in f.edges: e.smooth=False
    b.to_mesh(W.data);b.free();print(n,n0,"trou",len(H),"bord",nE,"fond",len(fl))
    G=D.objects["VERRE_PHARE_"+l];D.objects.remove(G);bm=bmesh.new();ny,nz=14,10;V={}
    for i in range(ny+1):
        for j in range(nz+1): V[i,j]=bm.verts.new(TW.ray_cast(Vector((12,(ya+(yb-ya)*i/ny)*sg,za+(zb-za)*j/nz)),-X)[0]-X*.0015)
    for i in range(ny):
        for j in range(nz): bm.faces.new((V[i,j],V[i+1,j],V[i+1,j+1],V[i,j+1]))
    bm.normal_update()
    if sum(f.normal.x for f in bm.faces)<0: bmesh.ops.reverse_faces(bm,faces=bm.faces)
    for f in bm.faces: f.smooth=True
    m=D.meshes.new("VERRE_PHARE_"+l);bm.to_mesh(m);bm.free();m.materials.append(D.materials["GE_VERRE"]);CF.objects.link(D.objects.new("VERRE_PHARE_"+l,m))
    for i,y in enumerate((1.80,1.885,1.97)):
        q=D.objects["PHARE_ATT_%s%d"%(l,i+1)];q.location=Vector((4.36-.81*(y-1.76)-.13,y*sg,-1.015))
K=D.objects["KARMAN"];b=bmesh.new();b.from_mesh(K.data);b.normal_update()
E=[e for e in b.edges if len(e.link_faces)==2 and e.calc_face_angle(3)<.35 and all(v.co.x<5.2 and v.co.x>-4.5 and abs(v.co.y)>1.15 and v.co.z>-1.45 and not any(q.is_boundary for q in v.link_edges) for v in e.verts)]
n0=len(b.faces);bmesh.ops.subdivide_edges(b,edges=E,cuts=3,smooth=1.0,smooth_falloff='LINEAR',use_grid_fill=True)
for f in b.faces: f.smooth=True
b.to_mesh(K.data);b.free();print("karman",n0,len(K.data.polygons))

