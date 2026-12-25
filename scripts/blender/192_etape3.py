# etape 3, 2026-12-24T15:07:43.579Z
import bpy
from math import pi
D=bpy.data
for c in("LUMIERES_EXT","LUMIERES_INT"):
    for o in D.collections[c].objects: o.data.energy=o["cd"]*4*pi
sc=bpy.context.scene;w=sc.world;print([(n.type,n.name,[(i.name,i.default_value if not hasattr(i.default_value,"__len__") else list(i.default_value)) for i in n.inputs]) for n in w.node_tree.nodes][:4])
print(sc.view_settings.view_transform,sc.view_settings.exposure)
for n in("GE_PHARE","GE_FEU_ROUGE","PL_PYLONE_AVANT","INT_LUMIERE","INT_ECRANS"):
    b=next(x for x in D.materials[n].node_tree.nodes if x.type=="BSDF_PRINCIPLED");print(n,b.inputs["Emission Strength"].default_value,list(b.inputs["Emission Color"].default_value),b.inputs["Emission Color"].is_linked)
