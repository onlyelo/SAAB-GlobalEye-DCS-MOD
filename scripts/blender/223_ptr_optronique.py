# Zone cliquable manquante de l'interrupteur optronique (plafond), posee comme celle du radar de mission.
import bpy
O=bpy.data.objects;m=O["PTR_RADAR_MISSION"];r=O["CK_RADAR_MISSION"];c=O["CK_OPTRONIQUE_MISSION"]
if "PTR_OPTRONIQUE_MISSION" not in O:
    p=m.copy();p.name="PTR_OPTRONIQUE_MISSION"
    for k in m.users_collection: k.objects.link(p)
    if m.parent==r: p.parent=c;p.matrix_parent_inverse=m.matrix_parent_inverse.copy()
    bpy.context.view_layer.update();w=m.matrix_world.copy();w.translation+=c.matrix_world.translation-r.matrix_world.translation;p.matrix_world=w
    bpy.context.view_layer.update();print("AJOUT",p.name,p.parent and p.parent.name,tuple(round(x,3) for x in p.matrix_world.translation),tuple(round(x,3) for x in m.matrix_world.translation),r.matrix_world.translation)
    bpy.ops.wm.save_mainfile()
