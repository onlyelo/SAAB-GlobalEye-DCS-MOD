# etape 3, 2026-12-24T14:23:33.720Z
import bpy
D=bpy.data
W=4096
def rect(x,y,w,h): return ((x+1)/W,1-(y+h-1)/W,(x+w-1)/W,1-(y+1)/W)
me=D.objects["CONSOLE_1"].data
m=D.materials["INT_ECRANS"]
if m.name not in [q.name for q in me.materials if q]: me.materials.append(m)
s=[q.name for q in me.materials].index(m.name)
uv=me.uv_layers.active.data
for i,R in ((1778,rect(2,3814,370,276)),(2536,rect(378,3814,300,276)),(3237,rect(684,3814,480,134)),(1291,rect(1170,3814,480,210))):
    p=me.polygons[i];V=[me.vertices[v].co for v in p.vertices]
    x0,x1,z0,z1=min(v.x for v in V),max(v.x for v in V),min(v.z for v in V),max(v.z for v in V)
    p.material_index=s
    for l in p.loop_indices:
        c=me.vertices[me.loops[l].vertex_index].co
        uv[l].uv=(R[0]+(c.x-x0)/(x1-x0)*(R[2]-R[0]),R[1]+(c.z-z0)/(z1-z0)*(R[3]-R[1]))
me.update()
print(s,len(me.uv_layers),[ (i.name,i.filepath) for i in D.images if "ECRANS" in i.name])
