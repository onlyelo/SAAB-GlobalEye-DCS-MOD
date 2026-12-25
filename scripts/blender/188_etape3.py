# etape 3, 2026-12-24T14:25:32.030Z
import bpy,bmesh
D=bpy.data
X={1:(1364,1024),2:(2728,1024),3:(0,2048),4:(1364,2048),5:(2728,2048)}
for k in(1,2,3,4,5):
    o=D.objects["ECRAN_OP_%d"%k];me=o.data
    s=[m.name for m in me.materials].index("INT_ECRANS")
    bm=bmesh.new();bm.from_mesh(me);L=bm.loops.layers.uv.active
    fs=[f for f in bm.faces if f.material_index==s];V=[l[L].uv.copy() for f in fs for l in f.loops]
    u0=min(v.x for v in V);u1=max(v.x for v in V);w0=min(v.y for v in V);w1=max(v.y for v in V)
    a=(X[k][0]+1)/4096;b=(X[k][0]+1359)/4096;c=1-(X[k][1]+891)/4096;d=1-(X[k][1]+1)/4096
    for f in fs:
        for l in f.loops:
            q=l[L].uv;l[L].uv=(a+(q.x-u0)/(u1-u0)*(b-a),c+(q.y-w0)/(w1-w0)*(d-c))
    bm.to_mesh(me);bm.free();me.update()
for k in(1,2,3,4,5):
    o=D.objects["ECRAN_OP_%d"%k];uv=o.data.uv_layers[0].data;s=[m.name for m in o.data.materials].index("INT_ECRANS")
    U=[uv[l].uv for p in o.data.polygons if p.material_index==s for l in p.loop_indices];print(o.name,o.data.users,[round(x,3) for x in(min(q.x for q in U),min(q.y for q in U),max(q.x for q in U),max(q.y for q in U))])
bpy.ops.wm.save_mainfile()
