# etape 2, 2026-12-24T10:23:00.218Z

import bpy,bmesh,math
from mathutils import Vector
D=bpy.data;O=D.objects;R=.165;YP=.146
def dirv(az,el): a=math.radians(az);e=math.radians(el);return Vector((math.cos(e)*math.cos(a),math.cos(e)*math.sin(a),math.sin(e)))
LEN=[(dirv(0,6),.066),(dirv(37,-29),.036),(dirv(-37,-29),.036),(dirv(43,-1),.016),(dirv(0,-44),.021)]
bm=bmesh.new();bmesh.ops.create_uvsphere(bm,u_segments=96,v_segments=64,radius=R)
for d,h in((Vector((0,1,0)),YP),(Vector((0,-1,0)),YP)):
    bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],dist=1e-5,plane_co=d*h,plane_no=d,clear_outer=True)
    bmesh.ops.edgeloop_fill(bm,edges=[e for e in bm.edges if e.is_boundary])
for d,a in LEN:
    h=math.sqrt(R*R-a*a)
    bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],dist=1e-5,plane_co=d*h,plane_no=d,clear_outer=True)
    V=[v for v in bm.verts if v.is_boundary];bmesh.ops.remove_doubles(bm,verts=V,dist=a*.045)
    f=bmesh.ops.edgeloop_fill(bm,edges=[e for e in bm.edges if e.is_boundary])["faces"][0]
    f.normal_update()
    if f.normal.dot(d)<0: f.normal_flip()
    # anneaux concentriques reguliers par projection radiale de la couronne
    base=[v for v in f.verts];c=d*h;bm.faces.remove(f);prev=base;n=len(base);A=[]
    for q,p in((a*.86,0),(a*.84,-.002),(a*.84,-.012)):
        cur=[]
        for v in base:
            r=v.co-c;r-=d*r.dot(d);cur.append(bm.verts.new(c+r.normalized()*q+d*p))
        for i in range(n): bm.faces.new((prev[i],prev[(i+1)%n],cur[(i+1)%n],cur[i])).material_index=1 if p<-.01 else 0
        prev=cur
    bm.faces.new(prev).material_index=1
bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(20)
for f in bm.faces: f.smooth=True
m=D.meshes.new("EO_BOULE");bm.to_mesh(m);bm.free()
for k in("GE_PEINTURE","GE_NOIR"): m.materials.append(D.materials[k])
O["EO_BOULE"].data=m
bpy.context.view_layer.update();bpy.ops.wm.save_mainfile()

