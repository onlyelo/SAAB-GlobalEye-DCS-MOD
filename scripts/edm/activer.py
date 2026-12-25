import bpy
r=bpy.ops.preferences.addon_enable(module='io_scene_edm')
print("ACTIVE",r,'io_scene_edm' in bpy.context.preferences.addons)
bpy.ops.wm.save_userpref()
print("OP",hasattr(bpy.types,'EDM_OT_export') , [o for o in dir(bpy.ops.edm)])
