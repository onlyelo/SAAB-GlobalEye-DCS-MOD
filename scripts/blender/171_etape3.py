# etape 3, 2026-12-24T14:09:13.093Z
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
for nom,B in(("CEINTURE_PILOTE_G",Vector((11.075,.548,-.153))),("CEINTURE_PILOTE_D",Vector((11.075,-.548,-.153)))):
    me=O[nom].data;bm=bmesh.new();bm.from_mesh(me);G=[]
    for C in ilots(bm):
        fs={f for v in C for f in v.link_faces};n=len(C)
        if all([f.material_index==3 for f in fs]) and n>=120:
            c=sum([v.co for v in C],Vector())/n;d=(c-B).length;sz=max([(v.co-c).length for v in C])
            if .030<sz<.052 and abs(c.y-B.y)>.05 and d<.25: G.append((d,C,round(sz,3),n))
    G.sort(key=None) if False else None
    G=[G[i] for d,i in sorted([(g[0],i) for i,g in enumerate(G)])]
    print(nom,[(round(g[0],3),g[2],g[3]) for g in G])
    if len(G)==4: bmesh.ops.delete(bm,geom=G[0][1]+G[1][1],context='VERTS');bm.to_mesh(me)
    bm.free()
# lissage des boudins (accoudoirs, bourrelets)
sc=bpy.context.scene
for q in("CK_ACCOUDOIR_D_D","CK_ACCOUDOIR_D_G","CK_ACCOUDOIR_G_D","CK_ACCOUDOIR_G_G","FAUTEUIL_OP","SIEGE_PILOTE_D","SIEGE_PILOTE_G"):
    me=D.meshes[q];mats=me.materials[:];bm=bmesh.new();bm.from_mesh(me);S=[]
    for C in ilots(bm):
        fs={f for v in C for f in v.link_faces};ng=[f for f in fs if len(f.verts)>=10]
        L=max([(v.co-C[0].co).length for v in C])
        if len(ng)==2 and len(C)>200 and L>.15 and all(["CUIR" in mats[f.material_index].name for f in fs]): S+=C
    if not S: print(q,"rien");bm.free();continue
    S=set(S);t=bm.copy();ids={v.index for v in S};t.verts.ensure_lookup_table()
    bmesh.ops.delete(t,geom=[v for v in t.verts if v.index not in ids],context='VERTS');bmesh.ops.delete(bm,geom=list(S),context='VERTS')
    # fusionne les anneaux serres du biseau avant de subdiviser
    bmesh.ops.remove_doubles(t,verts=t.verts,dist=.0012);m=D.meshes.new("_t");t.to_mesh(m);t.free();o=O.new("_t",m);sc.collection.objects.link(o);md=o.modifiers.new("s","SUBSURF");md.levels=1;md.render_levels=1
    bpy.context.view_layer.update();ev=o.evaluated_get(bpy.context.evaluated_depsgraph_get());r=D.meshes.new_from_object(ev);bm.from_mesh(r);O.remove(o);D.meshes.remove(m);D.meshes.remove(r)
    for f in bm.faces: f.smooth=True
    for e in bm.edges:
        if len(e.link_faces)==2: e.smooth=e.calc_face_angle(0)<.65
    bm.to_mesh(me);bm.free();print(q,len(ids),"->",len(me.vertices),len(me.materials))
bpy.context.view_layer.update();bpy.ops.wm.save_mainfile()
