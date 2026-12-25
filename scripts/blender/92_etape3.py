# etape 3, 2026-12-24T11:23:56.559Z
import bpy,bmesh,math
from mathutils import Vector
D=bpy.data;O=D.objects
vus=set();tot={}
def iles(bm):
    vu=set();L=[]
    for f in bm.faces:
        if f in vu: continue
        I=[f];vu.add(f)
        for g in I:
            for e in g.edges:
                for h in e.link_faces:
                    if h not in vu: vu.add(h);I.append(h)
        L.append(I)
    return L
for c in("LOD_0_300","COCKPIT_0","CABINE_0"):
    for o in D.collections[c].all_objects:
        if o.type!="MESH" or not len(o.data.polygons) or o.data.name in vus: continue
        vus.add(o.data.name);m=o.data
        bm=bmesh.new();bm.from_mesh(m);n=0;K=[]
        for I in iles(bm):
            if len(I)<4: continue
            clos=all(len(e.link_faces)==2 for f in I for e in f.edges)
            if not clos: continue
            c0=I[0].calc_center_median();vol=0
            for f in I:
                p=[l.vert.co-c0 for l in f.loops]
                for i in range(1,len(p)-1): vol+=p[0].dot(p[i].cross(p[i+1]))
            if vol<-1e-12: K+=I;n+=1
        if K:
            tot[o.name]=(n,len(K),m.has_custom_normals)
            if m.has_custom_normals: print("personnalisees",o.name)
            bmesh.ops.reverse_faces(bm,faces=K);bm.to_mesh(m);m.update()
        bm.free()
print("iles retournees",len(tot),tot)
for n in("STAB_G_INT","ROUE_AV_G","CASQUETTE_POSTE","CONDUIT_G","SOUFFLANTE_G"):
    m=O[n].data;bm=bmesh.new();bm.from_mesh(m);print(n,[(len(I),sum(1 for f in I for e in f.edges if e.is_boundary),sum(1 for f in I for e in f.edges if len(e.link_faces)>2)) for I in iles(bm)][:6],m.has_custom_normals);bm.free()
