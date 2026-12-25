# etape 3, 2026-12-24T14:23:56.567Z
import bpy
for i in bpy.data.images:
    if i.source=="FILE" and i.has_data: i.reload()
n=0
for me in bpy.data.meshes:
    if len(me.uv_layers)==1 and me.uv_layers[0].name!="Float2": me.uv_layers[0].name="Float2";n+=1
# references de couche UV par nom dans les materiaux
k=[(m.name,nd.uv_map) for m in bpy.data.materials if m.use_nodes for nd in m.node_tree.nodes if nd.type in("UVMAP","NORMAL_MAP") and nd.uv_map]
print(n,len(k),k[:5])
bpy.ops.wm.save_mainfile()
