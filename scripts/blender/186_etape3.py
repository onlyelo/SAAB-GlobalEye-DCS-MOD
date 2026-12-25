# etape 3, 2026-12-24T14:24:19.433Z
import bpy
D=bpy.data
for o in D.objects:
    if o.type=="MESH" and any(m and m.name=="INT_ECRANS" for m in o.data.materials) and not o.name.startswith("CONSOLE"):
        s=[m.name if m else "" for m in o.data.materials].index("INT_ECRANS")
        L=[l for p in o.data.polygons if p.material_index==s for l in p.loop_indices];u=[o.data.uv_layers[0].data[l].uv for l in L]
        print(o.name,o.data.name,o.data.users,[round(x,3) for x in(min(q.x for q in u),min(q.y for q in u),max(q.x for q in u),max(q.y for q in u))] if u else None)
