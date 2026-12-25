# etape 3, 2026-12-24T14:15:02.451Z
import bpy
D=bpy.data
for m in sorted(D.materials,key=lambda m:m.name):
    if m.name[:3] not in("GE_","INT","PL_","PEA"): continue
    n=[x for x in m.node_tree.nodes if x.type=="BSDF_PRINCIPLED"] if m.use_nodes else []
    if n:
        n=n[0];print(m.name,m.users,[round(c,3) for c in n.inputs["Base Color"].default_value[:3]],"m",round(n.inputs["Metallic"].default_value,2),"r",round(n.inputs["Roughness"].default_value,2),"a",round(n.inputs["Alpha"].default_value,2),"t",round(n.inputs["Transmission Weight"].default_value,2),"e",round(n.inputs["Emission Strength"].default_value,2),m.blend_method,m.use_backface_culling)
print([ (o.name,o.type) for o in D.objects if o.type in("LIGHT","CAMERA")][:20],bpy.context.scene.render.engine)
