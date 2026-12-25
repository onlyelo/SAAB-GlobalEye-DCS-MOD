# consoles et train avant, 2026-12-24T15:57:56.348Z
import bpy
bpy.ops.wm.save_mainfile()
O=bpy.data.objects
print([m.name for m in O["CONSOLE_1"].data.materials],[u.name for u in O["CONSOLE_1"].data.uv_layers])
for n in("CB_OP1_AUD_VHF1","AFF_OP_RADIO_1","CB_OP1_RAD_VOL","CB_OP1_OXYGENE","CK_CLAVIER_G_01","CK_GEN_G"):
    o=O.get(n)
    if o: print(n,[m.name for m in o.data.materials],[u.name for u in o.data.uv_layers],[a.name for a in o.data.color_attributes],len(o.data.polygons))
print([m.name for m in bpy.data.materials if m.name.startswith(("GE_ROUGE","GE_JAUNE","GE_CHROME","GE_PHARE","GE_REFL","GE_VERRE_PH"))])
for n in("JAMBE_AV","PHARE_TRAIN_G","TIGE_AV","ROUE_AV_G","TRAPPE_JAMBE_AV"): print(n,[m.name for m in O[n].data.materials],[u.name for u in O[n].data.uv_layers])
print([c.name for c in bpy.data.collections],[o.name for o in O if o.type=="LIGHT" and "TRAIN" in o.name])
import re
print([o.name for o in O if re.search(r"PHARE|JAMBE_[GD]|JAMBE_PR",o.name)])
