# etape 3, 2026-12-24T14:11:20.607Z
import bpy,bmesh,re
from mathutils import Vector
D=bpy.data;O=D.objects
o=O["CONSOLE_LAT_G"];me=o.data;ms=[m.name for m in me.materials];pl=ms.index("PL_CONSOLE_LATERALE_GAUCHE");L=me.uv_layers[0];k=0
for p in me.polygons:
    c=p.center
    if p.normal.z>.9 and 11.53<c.x<11.79 and .765<c.y<1.025 and -.026<c.z<-.021:
        p.material_index=pl;k+=1
        for i,j in zip(p.loop_indices,p.vertices): q=me.vertices[j].co;L.data[i].uv=((1.025-q.y)/.26,(q.x-11.53)/.26)
print("console",k)
G=[("AILE_G","(AILE|BEC|VOLET|SPOILER|AILERON|RAIL_VOLET|RAIL_FIXE|GRILLE_BEC|DETECTEUR_AILE|DETECTEUR_BAS|ESM_BOUT_AILE|WINGLET|TRAPPE_PRINC|TRAPPE_JAMBE).*_G\\d?(_|$)"),("AILE_D","(AILE|BEC|VOLET|SPOILER|AILERON|RAIL_VOLET|RAIL_FIXE|GRILLE_BEC|DETECTEUR_AILE|DETECTEUR_BAS|ESM_BOUT_AILE|WINGLET|TRAPPE_PRINC|TRAPPE_JAMBE).*_D\\d?(_|$)"),
("EMPENNAGE","DERIVE|GOUVERNE|BA_DERIVE|BULBE|STAB_|BA_STAB|PROFONDEUR|PRISE_DERIVE"),("MOTEURS","NACELLE|PYLONE_|RADAR_|MAT_A|CONTREFICHE_[GD]|CARENAGE_MAT|CARENAGE_RADAR|BARRETTES|OUIES|POIGNEES_NAC|DRAIN|PRISE_RADAR|DETECTEUR_RADAR"),
("FUS_AR","FUSELAGE_AR|CONE_QUEUE|APU|KARMAN|RADOME_VENTRAL|PRISE_DORSALE|QUILLE|CARENAGE_QUILLE|DETECTEUR_(AR|QUILLE)|GRILLE_AR|SORTIE_RONDE|ECOPE|ECHAPP|POINTE_QUEUE"),("FUS_AV",".")]
def mat(n,src):
    m=D.materials.get(n)
    if not m: m=D.materials[src].copy();m.name=n
    return m
SUF={"GE_PEINTURE":"","GE_RADOME":"_RADOME","GE_METAL_POLI":"_POLI"};R={};A={};vus=set()
for o in D.collections["LOD_0_300"].all_objects:
    if o.type!="MESH" or not o.data.polygons: continue
    used=set([p.material_index for p in o.data.polygons]);I=[i for i,m in enumerate(o.data.materials) if m and m.name in SUF and i in used]
    if not I: continue
    if o.data.users>1: print("partage",o.name,o.data.name,o.data.users)
    for g,r in G:
        if re.match(r,o.name): break
    R.setdefault(g,[]).append(o.name)
    ar=sum([p.area for p in o.data.polygons if p.material_index in I]);A[g]=A.get(g,0)+ar
    for i in I: s=o.data.materials[i].name;o.data.materials[i]=mat("PEAU_"+g+SUF[s],s)
for g in R: print(g,len(R[g]),round(A[g],1),"m2",R[g] if g in("FUS_AV","FUS_AR") else "")
print("modes",bpy.context.mode,[ (w.screen.name,[a.type for a in w.screen.areas]) for w in bpy.context.window_manager.windows])
bpy.ops.wm.save_mainfile()
