# etape 3, 2026-12-24T11:52:40.272Z
import bpy
from mathutils import Vector
O=bpy.data.objects
for n in("QUILLE_G","BEC_G1","APU","ESCALIER_BAS","ESCALIER_HAUT","PORTE_PRINCIPALE","POTEAU_RAMPE_AR","MAIN_COURANTE_AR","NACELLE_G_TUYERE","NACELLE_G_LEVRE","BA_STAB_G","BA_DERIVE","DETECTEUR_AR_G1","CONE_QUEUE","FUSELAGE_AR","AILE_G_INT","RADOME_VENTRAL","PHARE_ATT_G1","VERRE_PHARE_G","AILE_RACINE_G","RADOME_LATERAL_G"):
    o=O[n];print(n,"loc",[round(x,3) for x in o.location],"rot",[round(x,2) for x in o.rotation_euler],"par",o.parent.name if o.parent else None,len(o.data.polygons),[m.name for m in o.data.materials],[c.name for c in o.children][:6],[c.name for c in o.users_collection],[m.type for m in o.modifiers])
o=O["QUILLE_G"];print(len(o.data.vertices),[tuple(round(x,3) for x in (o.matrix_world@v.co)) for v in o.data.vertices][:60])
print({m.name:[round(x,2) for x in next(n for n in m.node_tree.nodes if n.type=="BSDF_PRINCIPLED").inputs["Base Color"].default_value][:3] for m in bpy.data.materials if m.name.startswith("GE_")})
