# etape 3, 2026-12-24T14:10:44.798Z
import bpy,bmesh,re
from mathutils import Vector
D=bpy.data;O=D.objects
M1={"GE_METAL_BRUT":.5,"GE_TITANE":.5,"GE_PUITS":1,"GE_BLANC":.6,"GE_CONDUIT":.6,"GE_NOIR":.5,"GE_VERRE":1,"GE_VERRE_POSTE":1,"GE_VERRE_HUBLOT":1,"GE_VERRE_OPTIQUE":1,"GE_VERRE_PHARE":.06,"GE_PHARE":.06,"GE_REFLECTEUR":.1,"GE_CHROME":.1,"GE_FEU_ROUGE":.04,"GE_FEU_VERT":.04,"GE_FEU_BLANC":.04,"GE_ECLAT":.04,"GE_ANTICOLLISION":.04,"GE_TUYERE":1,"GE_PEINTURE":2,"GE_RADOME":1,"GE_METAL_POLI":1,"GE_PNEU":.4,"GE_PNEU_BANDE":.4,"GE_FORMATION":.6,"GE_LUEUR_VERTE":.6,
"INT_PANNEAU":.2,"INT_BOUTON":.04,"INT_PLASTIQUE":.12,"INT_NOIR":.5,"INT_PARE_SOLEIL":.35,"INT_ROUGE":.04,"INT_JAUNE":.04,"INT_METAL":.25,"INT_CHROME":.2,"INT_ALU":.25,"INT_CUIR":.25,"INT_CUIR_CLAIR":.25,"INT_MOQUETTE":.5,"INT_RIDEAU":.15,"INT_SANGLE":.15,"INT_TABLE":.4,"INT_PAROI":.4,"INT_PAROI_GRIS":.25,"INT_PAROI_POSTE":.3,"INT_GRAVURE":.1,"INT_VERT":.1,"INT_LUMIERE":.1,"INT_VERRE":.6,"INT_TOUCHES":.04,"INT_POUSSOIRS":.04}
# 1. console laterale gauche
o=O["CONSOLE_LAT_G"];me=o.data;ms=[m.name for m in me.materials];bm=bmesh.new();bm.from_mesh(me);bm.normal_update();uv=bm.loops.layers.uv.verify();n=0
if "PL_CONSOLE_LATERALE_GAUCHE" not in ms: me.materials.append(D.materials["PL_CONSOLE_LATERALE_GAUCHE"]);ms.append("PL_CONSOLE_LATERALE_GAUCHE")
zz={}
for f in bm.faces:
    if f.normal.z<.95: continue
    Q=[o.matrix_world@l.vert.co for l in f.loops];U=[(1.025-q.y)/.26 for q in Q];V=[(q.x-11.53)/.26 for q in Q]
    if min(U)>-.003 and max(U)<1.003 and min(V)>-.003 and max(V)<1.003: k=(ms[f.material_index],round(Q[0].z,3),len(f.verts)>4);zz[k]=round(zz.get(k,0)+f.calc_area(),5)
print("dessus console G",zz);bm.free()
# 2. UV des faces nouvelles (surface UV nulle) : projection cubique a l'echelle du motif
tot=0;NB={}
vus=set()
for c in("COCKPIT_0","CABINE_0","LOD_0_300"):
    for o in D.collections[c].all_objects:
        if o.type!="MESH" or o.data.name in vus or not o.data.polygons: continue
        vus.add(o.data.name);me=o.data;ms=[m.name if m else "" for m in me.materials]
        L=me.uv_layers[0] if me.uv_layers else me.uv_layers.new(name="UVMap");U=[0.0]*(2*len(me.loops));L.data.foreach_get("uv",U);k=0
        V=me.vertices
        for p in me.polygons:
            m=ms[p.material_index] if ms else ""
            if m.startswith("PL_") or m=="INT_ECRAN" : continue
            li=list(p.loop_indices);x=[U[2*i] for i in li];y=[U[2*i+1] for i in li]
            if p.area<1e-12: continue
            ar=abs(sum([x[i]*y[(i+1)%len(li)]-x[(i+1)%len(li)]*y[i] for i in range(len(li))]))/2
            if ar>1e-10 or (max(x)-min(x))+(max(y)-min(y))>1e-5: continue
            e=M1.get(m,.25);a=[abs(v) for v in p.normal];ax=a.index(max(a));vi=p.vertices
            for i,j in zip(li,vi):
                q=V[j].co
                u,v=((q.y,q.z) if ax==0 else (-q.x,q.z) if ax==1 else (-q.x,q.y));U[2*i]=u/e;U[2*i+1]=v/e
            k+=1;NB[m]=NB.get(m,0)+1
        if k: L.data.foreach_set("uv",U);me.update();tot+=k
print("faces deplient",tot,NB)
bpy.ops.wm.save_mainfile()
