# etape 3, 2026-12-24T14:08:52.681Z
import bpy,bmesh,math
from mathutils import Vector,Matrix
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
def moy(C): return sum([v.co for v in C],Vector())/len(C)
for nom,B,pil,l in(("CEINTURE_PILOTE_G",Vector((11.075,.548,-.153)),1,.044),("CEINTURE_PILOTE_D",Vector((11.075,-.548,-.153)),1,.044),("CB_CEINTURE_1",Vector((4.22,-.045,-.356)),0,.040)):
    me=O[nom].data;bm=bmesh.new();bm.from_mesh(me);n=0
    for C in ilots(bm):
        m=C[0].link_faces[0].material_index;c=moy(C);lat=abs((c-B).y if pil else (c-B).x);zz=max([v.co.z for v in C])
        if m==0 and zz<B.z+.10:
            far=max([(v.co-B).length for v in C])
            if far>.12 and lat>.05 and len(C)%14==0:
                # bout de sangle ventrale : gaine d'ancrage moulee
                k=max(C,key=None) if False else sorted([((v.co-B).length,i) for i,v in enumerate(C)])[-1][1];lim=(C[k].co-B).length
                E=[v.co for v in C if (v.co-B).length>lim-.045];F=[v.co for v in C if lim-.085<(v.co-B).length<lim-.055]
                if not F: continue
                a=sum(E,Vector())/len(E);b=sum(F,Vector())/len(F);d=(a-b).normalized();up=Vector((0,0,1));up=(up-d*up.dot(d)).normalized();s=d.cross(up);M=Matrix((d,s,up)).transposed().to_4x4();M.translation=a
                if len(C)>300 or lim>.13:
                    t=bmesh.new();bmesh.ops.create_cube(t,size=1);bmesh.ops.scale(t,vec=(.066,l+.016,.019),verts=t.verts);bmesh.ops.bevel(t,geom=t.edges[:],offset=.0065,segments=4,affect='EDGES',profile=.5)
                    for f in t.faces: f.material_index=3;f.smooth=True
                    t.transform(M);q=D.meshes.new("_t");t.to_mesh(q);t.free();bm.from_mesh(q);D.meshes.remove(q);n+=1
        elif m==1 and not pil and zz<B.z+.05 and .05<(c-B).length<.12:
            sz=max([(v.co-c).length for v in C])
            if sz>.026:
                d=c-B;d.z=0;bmesh.ops.translate(bm,verts=C,vec=d.normalized()*.026+Vector((0,0,.001)))
    bm.to_mesh(me);bm.free();print(nom,"gaines",n)
# bouts d'accoudoirs et de bourrelets : arrondir les faces planes
M=set()
for o in O:
    if o.type=="MESH" and ("ACCOUDOIR" in o.name or o.name.startswith(("SIEGE_PILOTE_","CB_FAUTEUIL","CB_SIEGE","FAUTEUIL"))): M.add(o.data.name)
for q in sorted(M):
    me=D.meshes[q];bm=bmesh.new();bm.from_mesh(me);k=0;mats=[m.name for m in me.materials]
    for f in [f for f in bm.faces if len(f.verts)>=10 and "CUIR" in mats[f.material_index]]:
        if not f.is_valid: continue
        c=f.calc_center_median();r=min([(v.co-c).length for v in f.verts])
        if r<.008 or r>.06: continue
        pl=max([abs((v.co-c).dot(f.normal)) for v in f.verts])
        if pl>.002: continue
        bmesh.ops.bevel(bm,geom=f.edges[:],offset=min(.016,r*.55),segments=5,affect='EDGES',profile=.5,clamp_overlap=True);k+=1
    if k:
        for f in bm.faces: f.smooth=True
        for e in bm.edges:
            if len(e.link_faces)==2: e.smooth=e.calc_face_angle(0)<.65
        bm.to_mesh(me)
    bm.free();print(q,"bouts arrondis",k)
bpy.context.view_layer.update();bpy.ops.wm.save_mainfile()
