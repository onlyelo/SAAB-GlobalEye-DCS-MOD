# etape 3, 2026-12-24T12:25:57.671Z
import bpy
D=bpy.data
S={"GE_PEINTURE","GE_RADOME","GE_METAL_POLI"}
A={};parts=[];mod=[];uvs={}
for c in("COCKPIT_0","CABINE_0","LOD_0_300"):
    for o in D.collections[c].all_objects:
        if o.type!="MESH": continue
        if o.modifiers: mod.append(o.name)
        k=(c,tuple(u.name for u in o.data.uv_layers));uvs[k]=uvs.get(k,0)+1
        ms=[m.name if m else "" for m in o.data.materials]
        if c!="LOD_0_300": continue
        a=0
        for p in o.data.polygons:
            if ms[p.material_index] in S: a+=p.area
        if a>0:
            A[o.name]=round(a,1)
            if o.data.users>1: parts.append(o.name)
print("mod",mod,"partages",parts);print(uvs)
print(sorted(A.items(),key=lambda q:-q[1]) if False else sorted([(v,k) for k,v in A.items()],reverse=True))
for m in D.materials:
    if m.use_nodes:
        b=[n for n in m.node_tree.nodes if n.type=="BSDF_PRINCIPLED"]
        print(m.name,len(m.node_tree.nodes),[round(x,3) for x in b[0].inputs["Base Color"].default_value][:3] if b else None,m.blend_method)
