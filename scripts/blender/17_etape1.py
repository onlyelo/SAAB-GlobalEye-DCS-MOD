import bpy
for n in("ROUE_AV_G","ROUE_AV_D"): bpy.data.objects[n].location.z=-2.735+.28*.91
bpy.ops.wm.save_mainfile()
lod=bpy.data.collections["LOD_0_300"]
print(len(lod.all_objects),sum(len(p.vertices)-2 for o in lod.all_objects for p in o.data.polygons))
for n in("VOLET_G1","AILERON_G","GOUVERNE_DIRECTION","PROFONDEUR_G","SPOILER_G1","BEC_G1","SOUFFLANTE_G","EO_BOULE"):
    o=bpy.data.objects[n];print(n,[round(x,3) for x in o.location],[round(x,3) for x in o["axe"]])
