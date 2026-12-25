# etape 3, 2026-12-24T15:07:51.265Z
import bpy
from math import pi
D=bpy.data
for c in("LUMIERES_EXT","LUMIERES_INT"):
    for o in D.collections[c].objects: o.data.energy=o["cd"]*4*pi
sc=bpy.context.scene;w=sc.world
for n in w.node_tree.nodes: print(n.type,n.name,[i.name for i in n.inputs])
print(sc.view_settings.view_transform,sc.view_settings.exposure)
for n in("GE_PHARE","GE_FEU_ROUGE","PL_PYLONE_AVANT","INT_LUMIERE","INT_ECRANS"):
    b=next(x for x in D.materials[n].node_tree.nodes if x.type=="BSDF_PRINCIPLED");print(n,b.inputs["Emission Strength"].default_value,[round(x,2) for x in b.inputs["Emission Color"].default_value],b.inputs["Emission Color"].is_linked)
