# etape 3, 2026-12-24T12:28:55.719Z
import bpy,bmesh,math,re,time
from mathutils import Vector
D=bpy.data;O=D.objects;t0=time.time()
o=O["CONSOLE_LAT_G"];me=o.data;ms=[m.name for m in me.materials];bm=bmesh.new();bm.from_mesh(me);bm.normal_update();uv=bm.loops.layers.uv.verify();n=0
for f in bm.faces:
    if ms[f.material_index]!="INT_PANNEAU" or f.normal.z<.95: continue
    Q=[o.matrix_world@l.vert.co for l in f.loops];U=[(1.025-q.y)/.26 for q in Q];V=[(q.x-11.53)/.26 for q in Q]
    if abs(Q[0].z+.02)<.003 and min(U)>-.003 and max(U)<1.003 and min(V)>-.003 and max(V)<1.003:
        f.material_index=ms.index("PL_CONSOLE_LATERALE_GAUCHE");n+=1
        for l,x,y in zip(f.loops,U,V): l[uv].uv=(x,y)
bm.to_mesh(me);bm.free();print("console lat",n)
G=[("AILE_G","(AILE|BEC|VOLET|SPOILER|AILERON|RAIL_VOLET|RAIL_FIXE|GRILLE_BEC|DETECTEUR_AILE|DETECTEUR_BAS|ESM_BOUT_AILE|WINGLET|TRAPPE_PRINC|TRAPPE_JAMBE).*_G\\d?(_|$)"),("AILE_D","(AILE|BEC|VOLET|SPOILER|AILERON|RAIL_VOLET|RAIL_FIXE|GRILLE_BEC|DETECTEUR_AILE|DETECTEUR_BAS|ESM_BOUT_AILE|WINGLET|TRAPPE_PRINC|TRAPPE_JAMBE).*_D\\d?(_|$)"),
("EMPENNAGE","DERIVE|GOUVERNE|BA_DERIVE|BULBE|STAB_|BA_STAB|PROFONDEUR|PRISE_DERIVE"),("MOTEURS","NACELLE|PYLONE_|RADAR_|MAT_A|CONTREFICHE_[GD]|CARENAGE_MAT|CARENAGE_RADAR|BARRETTES|OUIES|POIGNEES_NAC|DRAIN|PRISE_RADAR|DETECTEUR_RADAR"),
("FUS_AR","FUSELAGE_AR|CONE_QUEUE|APU|KARMAN|RADOME_VENTRAL|PRISE_DORSALE|QUILLE|CARENAGE_QUILLE|DETECTEUR_(AR|QUILLE)|GRILLE_AR|SORTIE_RONDE|ECOPE|ECHAPP|POINTE_QUEUE"),("FUS_AV",".")]
def mat(n,src):
    m=D.materials.get(n)
    if not m: m=D.materials[src].copy();m.name=n
    return m
SUF={"GE_PEINTURE":"","GE_RADOME":"_RADOME","GE_METAL_POLI":"_POLI"};R={}
for o in D.collections["LOD_0_300"].all_objects:
    if o.type!="MESH": continue
    I=[i for i,m in enumerate(o.data.materials) if m and m.name in SUF];used=set([p.material_index for p in o.data.polygons])
    I=[i for i in I if i in used]
    if not I: continue
    for g,r in G:
        if re.match(r,o.name): break
    R.setdefault(g,[]).append(o.name)
    for i in I: s=o.data.materials[i].name;o.data.materials[i]=mat("PEAU_"+g+SUF[s],s)
for g in R: print(g,len(R[g]),sum([len(O[q].data.polygons) for q in R[g]]),R[g] if g in("FUS_AV","FUS_AR","MOTEURS") else "")
cachees=[o.name for o in D.collections["LOD_0_300"].all_objects if o.type=="MESH" and not o.visible_get()];print("cachees",cachees[:9],len(cachees),time.time()-t0)
