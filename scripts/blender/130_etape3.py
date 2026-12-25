# etape 3, 2026-12-24T11:44:51.429Z
import bpy
O=bpy.data.objects
for n in("CK_LEVIER_TRAIN","CK_LEVIER_VOLETS","CK_LEVIER_SPOILERS","CK_MANETTE_GAZ_G","CK_INVERSEUR_G","CK_FREIN_PARC","CK_VISEUR_BRAS","CK_PARE_SOLEIL_G","CK_ACCOUDOIR_G_G","CK_ACCOUDOIR_G_D","CB_TABLETTE_1","CB_FAUTEUIL_1","CK_VOLANT_G_TRIM","CK_STAB_COUPURE_G","CK_HYD_COUPURE","VERRE_VISEUR","CK_PALONNIER_G_G"):
    o=O[n];print(n,"parent",o.parent.name if o.parent else None,[(c.name) for c in o.children],{k:(o[k].to_list() if hasattr(o[k],"to_list") else o[k]) for k in o.keys()},[round(x,3) for x in o.location],[c.name for c in o.users_collection])
for n in("BT_KORRY_PLAFOND","BT_FEU_PLAFOND","BT_PB_BANDEAU","BT_WARN_BANDEAU","BT_CAUT_BANDEAU","BT_GARDE_PLAFOND"):
    me=bpy.data.meshes[n];d={}
    for f in me.polygons: d[me.materials[f.material_index].name]=d.get(me.materials[f.material_index].name,0)+1
    print(n,d)
for o in O:
    if o.animation_data: print("anim",o.name)
print([ (m.name,[ (n.type) for n in m.node_tree.nodes][:3]) for m in bpy.data.materials if m.name in("INT_VERT","INT_LUMIERE","INT_ROUGE")])
