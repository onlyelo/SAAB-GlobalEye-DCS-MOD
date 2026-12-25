# etape 3, 2026-12-24T14:09:30.167Z
import bpy,bmesh
from mathutils import Vector
D=bpy.data;O=D.objects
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
B=Vector((4.22,-.045,-.356));me=O["CB_CEINTURE_1"].data;bm=bmesh.new();bm.from_mesh(me);k=0
for C in ilots(bm):
    c=sum([v.co for v in C],Vector())/len(C)
    if len(C)==30 and C[0].link_faces[0].material_index==1 and c.z<B.z+.05 and (c-B).length<.12: d=c-B;d.z=0;bmesh.ops.translate(bm,verts=C,vec=d.normalized()*.026+Vector((0,0,.001)));k+=1
bm.to_mesh(me);bm.free();print("barrettes",k)
sc=bpy.context.scene
for q in("CK_ACCOUDOIR_D_D","CK_ACCOUDOIR_D_G","CK_ACCOUDOIR_G_D","CK_ACCOUDOIR_G_G","SIEGE_PILOTE_D","SIEGE_PILOTE_G"):
    me=D.meshes[q];mats=me.materials[:];bm=bmesh.new();bm.from_mesh(me);S=[];I=[]
    for C in ilots(bm):
        fs={f for v in C for f in v.link_faces};cu=sum(["CUIR" in mats[f.material_index].name for f in fs])/len(fs);I.append((len(C),round(cu,2)))
        L=max([(v.co-C[0].co).length for v in C])
        if 100<len(C)<1000 and len(C)!=420 and L>.15 and cu==1: S+=C
    if not S: print(q,"rien",I);bm.free();continue
    S=set(S);t=bm.copy();ids={v.index for v in S};t.verts.ensure_lookup_table()
    bmesh.ops.delete(t,geom=[v for v in t.verts if v.index not in ids],context='VERTS');bmesh.ops.delete(bm,geom=list(S),context='VERTS')
    # contracte les anneaux trop serres pour obtenir un bout bombe
    bmesh.ops.remove_doubles(t,verts=t.verts,dist=.0025);m=D.meshes.new("_t");t.to_mesh(m);t.free();o=O.new("_t",m);sc.collection.objects.link(o);md=o.modifiers.new("s","SUBSURF");md.levels=1
    bpy.context.view_layer.update();ev=o.evaluated_get(bpy.context.evaluated_depsgraph_get());r=D.meshes.new_from_object(ev)
    w=bmesh.new();w.from_mesh(r)
    for it in range(4): bmesh.ops.smooth_vert(w,verts=w.verts,factor=.5,use_axis_x=True,use_axis_y=True,use_axis_z=True)
    w.to_mesh(r);w.free();bm.from_mesh(r);O.remove(o);D.meshes.remove(m);D.meshes.remove(r)
    for f in bm.faces: f.smooth=True
    for e in bm.edges:
        if len(e.link_faces)==2: e.smooth=e.calc_face_angle(0)<.7
    bm.to_mesh(me);bm.free();print(q,len(ids),"->",len(me.vertices))
bpy.context.view_layer.update();bpy.ops.wm.save_mainfile()
