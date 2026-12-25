# etape 3, 2026-12-24T14:11:06.734Z
import bpy,bmesh
from mathutils import Vector
D=bpy.data;O=D.objects
M1={"GE_METAL_BRUT":.5,"GE_TITANE":.5,"GE_PUITS":1,"GE_BLANC":.6,"GE_CONDUIT":.6,"GE_NOIR":.5,"GE_VERRE":1,"GE_VERRE_POSTE":1,"GE_VERRE_HUBLOT":1,"GE_VERRE_OPTIQUE":1,"GE_VERRE_PHARE":.06,"GE_PHARE":.06,"GE_REFLECTEUR":.1,"GE_CHROME":.1,"GE_FEU_ROUGE":.04,"GE_FEU_VERT":.04,"GE_FEU_BLANC":.04,"GE_ECLAT":.04,"GE_ANTICOLLISION":.04,"GE_TUYERE":1,"GE_PNEU":.4,"GE_PNEU_BANDE":.4,"GE_FORMATION":.6,"GE_LUEUR_VERTE":.6,
"INT_PANNEAU":.2,"INT_BOUTON":.04,"INT_PLASTIQUE":.12,"INT_NOIR":.5,"INT_PARE_SOLEIL":.35,"INT_ROUGE":.04,"INT_JAUNE":.04,"INT_METAL":.25,"INT_CHROME":.2,"INT_ALU":.25,"INT_CUIR":.25,"INT_CUIR_CLAIR":.25,"INT_MOQUETTE":.5,"INT_RIDEAU":.15,"INT_SANGLE":.15,"INT_TABLE":.4,"INT_PAROI":.4,"INT_PAROI_GRIS":.25,"INT_PAROI_POSTE":.3,"INT_GRAVURE":.1,"INT_VERT":.1,"INT_LUMIERE":.1,"INT_VERRE":.6,"INT_TOUCHES":.04,"INT_POUSSOIRS":.04}
# console laterale gauche
o=O["CONSOLE_LAT_G"];me=o.data;ms=[m.name for m in me.materials];bm=bmesh.new();bm.from_mesh(me);bm.normal_update();pl=ms.index("PL_CONSOLE_LATERALE_GAUCHE")
for no,co in(((0,1,0),(0,.765,0)),((0,1,0),(0,1.025,0)),((1,0,0),(11.53,0,0)),((1,0,0),(11.79,0,0))):
    G=[f for f in bm.faces if f.normal.z>.9 and max([v.co.x for v in f.verts])>11.53 and min([v.co.x for v in f.verts])<11.79 and max([v.co.y for v in f.verts])>.765 and min([v.co.y for v in f.verts])<1.025 and f.calc_area()>.002]
    g=list(G)+list({e for f in G for e in f.edges})+list({v for f in G for v in f.verts});bmesh.ops.bisect_plane(bm,geom=g,plane_co=co,plane_no=no,dist=1e-5)
bm.normal_update();uv=bm.loops.layers.uv.verify();S={}
for f in bm.faces:
    c=f.calc_center_median()
    if f.normal.z>.9 and 11.53<c.x<11.79 and .765<c.y<1.025 and f.calc_area()>.0008:
        k=(ms[f.material_index],round(c.z,3));S[k]=round(S.get(k,0)+f.calc_area(),4)
print(S);zt=max([(v,k) for k,v in S.items()])[1]
for f in bm.faces:
    c=f.calc_center_median()
    if f.normal.z>.9 and 11.53<c.x<11.79 and .765<c.y<1.025 and (ms[f.material_index],round(c.z,3))==zt:
        f.material_index=pl
        for l in f.loops: l[uv].uv=((1.025-l.vert.co.y)/.26,(l.vert.co.x-11.53)/.26)
bm.to_mesh(me);bm.free()
# meshes a UV par defaut (carre unite par face)
vus=set();N=[]
for c in("COCKPIT_0","CABINE_0","LOD_0_300"):
    for o in D.collections[c].all_objects:
        if o.type!="MESH" or o.data.name in vus or not o.data.polygons: continue
        vus.add(o.data.name);me=o.data;ms=[m.name if m else "" for m in me.materials];L=me.uv_layers[0];U=[0.0]*(2*len(me.loops));L.data.foreach_get("uv",U);V=me.vertices;Q=[p for p in me.polygons if len(p.vertices)==4]
        d=0
        def unite(p): return all([abs(U[2*i+k]*(1-U[2*i+k]))<1e-6 for i in p.loop_indices for k in(0,1)]) and {(round(U[2*i]),round(U[2*i+1])) for i in p.loop_indices}=={(0,0),(1,0),(1,1),(0,1)}
        W=[p for p in Q if unite(p)];tout=len(W)>.9*len(Q) and len(Q)>0;k=0
        if not W: continue
        for p in (me.polygons if tout else W):
            m=ms[p.material_index] if ms else ""
            if m.startswith("PL_") or m in("INT_ECRAN","GE_PEINTURE","GE_RADOME","GE_METAL_POLI") : continue
            if not tout and m in("INT_TOUCHES","INT_POUSSOIRS","INT_VERRE","GE_FORMATION"): continue
            e=M1.get(m,.25);a=[abs(v) for v in p.normal];ax=a.index(max(a))
            for i,j in zip(p.loop_indices,p.vertices):
                q=V[j].co;u,v=((q.y,q.z) if ax==0 else (-q.x,q.z) if ax==1 else (-q.x,q.y));U[2*i]=u/e;U[2*i+1]=v/e
            k+=1
        if k: L.data.foreach_set("uv",U);me.update();N.append((o.name,tout,k))
print(len(N),N[:80])
bpy.ops.wm.save_mainfile()
