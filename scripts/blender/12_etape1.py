import bpy,math
from mathutils import Vector,Matrix
SX,OX,SY,OZ=1.0405,14.4,1.0437,-.665
D=[(0,0),(1.79,0),(6.1,1.7),(13.1,3.0),(15,3.0)]
def lerp(t,x):
    for a,b in zip(t,t[1:]):
        if x<=b[0]: return a[1]+(b[1]-a[1])*(x-a[0])/(b[0]-a[0])
def dz(p,wl):
    y=min(abs(p.y)/SY,13.1);X=(p.x-OX)/SX;c=max(0,-12.32-.8065*(y-5)-X)
    f=1
    if wl: f=max(0,1-max(0,p.z-OZ-.02)/.6)
    return -math.tan(math.radians(lerp(D,y)))*c*f
for o in list(bpy.data.collections["AILES"].objects)+[bpy.data.objects["REF_AILE_G"],bpy.data.objects["REF_AILE_D"]]:
    if o.name.startswith("ESM"):
        o.location.z+=.035;continue
    wl=o.name.startswith("WINGLET");l0=o.location.copy()
    W=[v.co+l0 for v in o.data.vertices];W=[p+Vector((0,0,dz(p,wl))) for p in W]
    if l0.length>.01:o.location=l0+Vector((0,0,dz(l0,wl)))
    for v,w in zip(o.data.vertices,W): v.co=w-o.location
    o.data.update()
for o in bpy.data.collections["TRAIN"].objects:
    if o.name.startswith("ROUE_AV"):
        for v in o.data.vertices: v.co=Vector((v.co.x*.91,v.co.y,v.co.z*.91))
        o.location.z-=.0
for o in bpy.data.collections["RADAR"].objects:
    if o.name.startswith("RADAR_"): o.location.x-=.05
bpy.context.view_layer.update()
lod=bpy.data.collections["LOD_0_300"]
mn=[1e9]*3;mx=[-1e9]*3
for o in lod.all_objects:
    for v in o.data.vertices:
        p=o.location+v.co
        for i in range(3): mn[i]=min(mn[i],p[i]);mx[i]=max(mx[i],p[i])
print([round(b-a,3) for a,b in zip(mn,mx)])
sc=bpy.data.scenes["COMPARAISON"];im=next(n for n in sc.node_tree.nodes if n.type=='IMAGE')
F={"v5":"ab729fdd","v2":"4dbcf544","v3":"da3112ad","v4":"e371ba9d","v6":"dda2a00d"}
for k,h in F.items():
    sc.camera=bpy.data.objects["CMP_"+k];im.image=next(i for i in bpy.data.images if h in i.filepath)
    sc.render.filepath="D:\\DEVELOPPEMENT\\GLOBALEYE-DCS\\rendus\\comparaison_"+k+".png";bpy.ops.render.render(scene="COMPARAISON",write_still=True)
bpy.ops.wm.save_mainfile()
