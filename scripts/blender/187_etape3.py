# etape 3, 2026-12-24T14:24:37.108Z
import bpy
D=bpy.data
X={1:(1364,1024),2:(2728,1024),3:(0,2048),4:(1364,2048),5:(2728,2048)}
x0,y0=X[1]
for k in(2,3,4,5):
    o=D.objects["ECRAN_OP_%d"%k]
    if o.data.users>1: o.data=o.data.copy();o.data.name=o.name
    else: continue
    du=(X[k][0]-x0)/4096;dv=-(X[k][1]-y0)/4096
    s=[m.name for m in o.data.materials].index("INT_ECRANS");uv=o.data.uv_layers[0].data
    for p in o.data.polygons:
        if p.material_index==s:
            for l in p.loop_indices: uv[l].uv=(uv[l].uv[0]+du,uv[l].uv[1]+dv)
    print(o.name,[round(x,3) for x in uv[[p for p in o.data.polygons if p.material_index==s][0].loop_start].uv])
D.objects["ECRAN_OP_1"].data.name="ECRAN_OP_1"
for i in D.images:
    if "PEAU_" in i.name: i.reload()
