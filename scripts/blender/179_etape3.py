# etape 3, 2026-12-24T14:15:39.631Z
import bpy,math
D=bpy.data
L=[]
for k in sorted([m.name for m in D.materials]):
    m=D.materials[k]
    if k[:3] not in("GE_","INT","PL_","PEA") or not m.use_nodes: continue
    n=[x for x in m.node_tree.nodes if x.type=="BSDF_PRINCIPLED"]
    if n:
        n=n[0];I=n.inputs;print(k,m.users,[round(c,3) for c in I["Base Color"].default_value[:3]],"m",round(I["Metallic"].default_value,2),"r",round(I["Roughness"].default_value,2),"a",round(I["Alpha"].default_value,2),"t",round(I["Transmission Weight"].default_value,2),"e",round(I["Emission Strength"].default_value,2),m.blend_method)
print([(o.name,o.type) for o in D.objects if o.type in("LIGHT","CAMERA")][:20],bpy.context.scene.render.engine)
def boite(o):
    P=[o.matrix_world@v.co for v in o.data.vertices];return [round(f([p[i] for p in P]),3) for i in range(3) for f in(min,max)]
for mn in("GE_TUYERE","INT_ECRAN","GE_FORMATION","GE_LUEUR_VERTE"):
    for o in D.objects:
        if o.type!="MESH" or not o.data.polygons: continue
        ix=[i for i,m in enumerate(o.data.materials) if m and m.name==mn]
        F=[p for p in o.data.polygons if p.material_index in ix]
        if not F or o.name not in bpy.context.view_layer.objects: continue
        U=o.data.uv_layers[0].data;u=[U[i].uv for p in F for i in p.loop_indices];P=[o.matrix_world@o.data.vertices[v].co for p in F for v in p.vertices]
        print(mn,o.name,len(F),"uv",[round(x,2) for x in(min([q.x for q in u]),max([q.x for q in u]),min([q.y for q in u]),max([q.y for q in u]))],"pos",[round(f([p[i] for p in P]),3) for i in range(3) for f in(min,max)])
