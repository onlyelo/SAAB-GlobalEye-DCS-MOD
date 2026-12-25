# etape 2, 2026-12-24T10:19:23.880Z

import bpy,bmesh,math
from mathutils import Vector
D=bpy.data;CA=D.collections["AILES"];tmp=D.collections["_CONSTRUCTION"]
bpy.context.view_layer.update()
def sauv(n):
    s=D.objects.get("SAUV_"+n)
    if not s:
        o=D.objects[n];m=o.data.copy();m.transform(o.matrix_world);s=D.objects.new("SAUV_"+n,m);tmp.objects.link(s);s.hide_render=True
    return s.data
def lisse(bm,ang=32):
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(ang)
    for f in bm.faces: f.smooth=True
def coupe(m,co,no,garde):
    # garde le cote de la normale (garde=1) ou l'autre, et bouche la coupe
    b=bmesh.new();b.from_mesh(m)
    r=bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],dist=1e-5,plane_co=co,plane_no=no,clear_inner=garde>0,clear_outer=garde<0)
    E=[e for e in b.edges if e.is_boundary and all(abs((v.co-Vector(co)).dot(Vector(no)))<1e-4 for v in e.verts)]
    if E: bmesh.ops.edgeloop_fill(b,edges=E)
    return b
def pose(name,b,mats,loc,parent=None):
    o=D.objects.get(name)
    lisse(b);m=D.meshes.new(name);bmesh.ops.translate(b,verts=b.verts,vec=-Vector(loc));b.to_mesh(m);b.free()
    for k in mats: m.materials.append(k)
    if o: o.data=m
    else:
        o=D.objects.new(name,m);CA.objects.link(o)
    o.parent=parent;o.location=Vector(loc)-(parent.matrix_world.translation if parent else Vector())
    return o
for s,l in((1,'G'),(-1,'D')):
    n="VOLET_%s1"%l;src=sauv(n);v1=D.objects[n];org=v1.matrix_world.translation.copy();mt=list(v1.data.materials)
    pose(n,coupe(src,(0,2.304*s,0),(0,s,0),1),mt,org)
    pose("AILE_RACINE_"+l,coupe(src,(0,2.296*s,0),(0,s,0),-1),mt,(0,0,0))
    v2=D.objects["VOLET_%s2"%l];v2["deg"]=math.copysign(35.,v2["deg"]);v1["deg"]=math.copysign(32.,v1["deg"])
    for i,v in((1,v1),(2,v2),(3,v2)):
        n="RAIL_VOLET_%s%d"%(l,i);src=sauv(n);mt=list(D.objects[n].data.materials);P=[q.co for q in src.vertices];y=(min(p.y for p in P)+max(p.y for p in P))/2
        a=Vector(v["axe"]);w=v.matrix_world.translation;xh=w.x+a.x/a.y*(y-w.y)
        pose(n,coupe(src,(xh,0,0),(1,0,0),-1),mt,(xh,y,w.z+a.z/a.y*(y-w.y)),v)
        b=coupe(src,(xh-.34,0,0),(1,0,0),1)
        bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],dist=1e-5,plane_co=(xh+.004,0,0),plane_no=(1,0,0));bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],dist=1e-5,plane_co=(xh-.004,0,0),plane_no=(1,0,0))
        Q=[k for k in b.verts if k.co.x<xh-.003];zm=(min(k.co.z for k in Q)+max(k.co.z for k in Q))/2
        for k in Q: k.co.y=y+(k.co.y-y)*.90;k.co.z=zm+(k.co.z-zm)*.90
        pose("RAIL_FIXE_%s%d"%(l,i),b,mt,(0,0,0));print(n,round(xh,2))
bpy.context.view_layer.update();bpy.ops.wm.save_mainfile()

