# etape 3, 2026-12-24T14:20:18.170Z
import bpy
S=bpy.context.scene;e=S.eevee
print(e.use_bloom,e.bloom_threshold,e.bloom_intensity,e.use_gtao,e.use_ssr,S.world.name if S.world else None,S.view_settings.view_transform,S.view_settings.exposure)
if S.world and S.world.use_nodes: print([(n.type,[round(x,3) for x in n.inputs[0].default_value] if n.type=="BACKGROUND" else "") for n in S.world.node_tree.nodes])
print([(o.name,o.data.type,round(o.data.energy,2),o.hide_get()) for o in S.objects if o.type=="LIGHT"])
a=[a for a in bpy.context.window_manager.windows[0].screen.areas if a.type=="VIEW_3D"][0].spaces[0].shading
print(a.type,a.use_scene_world,a.use_scene_lights,a.studio_light,a.studiolight_intensity)
