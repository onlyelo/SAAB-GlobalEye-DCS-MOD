# consoles et train avant, 2026-12-24T16:00:28.713Z
import bpy
from mathutils import Vector
D=bpy.data;O=D.objects
R={"RAD_COM":[0.00195,0.51341,0.06055,0.54909],"RAD_NAV":[0.06445,0.51341,0.12305,0.54909],"RAD_DATA":[0.12695,0.51341,0.18555,0.54909],"RAD_MENU":[0.18945,0.51341,0.24805,0.54909],"INT_L1":[0.25195,0.50876,0.31055,0.55374],"INT_L2":[0.31445,0.50876,0.37305,0.55374],"INT_L3":[0.37695,0.50876,0.43555,0.55374],"INT_L4":[0.43945,0.50876,0.49805,0.55374],"APPEL":[0.50195,0.51079,0.56055,0.55171],"CHRONO":[0.56445,0.5128,0.62305,0.5497],"CHRONO_RAZ":[0.62695,0.5128,0.68555,0.5497],"PAGE_AIR":[0.68945,0.51129,0.74805,0.55121],"PAGE_MER":[0.75195,0.51129,0.81055,0.55121],"PAGE_ESM":[0.81445,0.51129,0.87305,0.55121],"PAGE_OPTRO":[0.87695,0.51129,0.93555,0.55121],"PAGE_LIAISON":[0.93945,0.51129,0.99805,0.55121],"AUD_VHF1":[0.00195,0.44836,0.06055,0.48914],"AUD_VHF2":[0.06445,0.44836,0.12305,0.48914],"AUD_VHF3":[0.12695,0.44836,0.18555,0.48914],"AUD_UHF1":[0.18945,0.44836,0.24805,0.48914],"AUD_UHF2":[0.25195,0.44836,0.31055,0.48914],"AUD_HF":[0.31445,0.44836,0.37305,0.48914],"AUD_L16":[0.37695,0.44836,0.43555,0.48914],"AUD_SATCOM":[0.43945,0.44836,0.49805,0.48914],"AUD_INT1":[0.50195,0.44836,0.56055,0.48914],"AUD_INT2":[0.56445,0.44836,0.62305,0.48914],"AUD_CABINE":[0.62695,0.44836,0.68555,0.48914],"AUD_PILOTE":[0.68945,0.44836,0.74805,0.48914],"AUD_ECOUTE":[0.75195,0.44836,0.81055,0.48914],"AUD_EMISSION":[0.81445,0.44836,0.87305,0.48914],"AUD_VEILLE":[0.87695,0.44836,0.93555,0.48914],"AUD_ALERTE":[0.93945,0.44836,0.99805,0.48914],"AUD_ESSAI":[0.00195,0.38586,0.06055,0.42664],"AUD_LAMPE":[0.06445,0.38586,0.12305,0.42664]}
sc=bpy.context.scene
if not sc.get("touches_4096"):
    vus=set();n=0
    for o in O:
        if o.type!="MESH" or o.data.name in vus: continue
        vus.add(o.data.name);me=o.data
        if me.name.startswith("OP_"): continue
        ix={i for i,m in enumerate(me.materials) if m and m.name=="INT_TOUCHES"}
        if not ix: continue
        L=me.uv_layers[0].data;f=False
        for p in me.polygons:
            if p.material_index in ix:
                f=True
                for l in p.loop_indices: L[l].uv=(L[l].uv.x,.5+.5*L[l].uv.y)
        n+=f
    sc["touches_4096"]=1;print("anciennes touches",n)
V=Vector((0,.66437,.74740))
for s,(a,b,c,d) in R.items():
    me=D.meshes["OP_"+s];L=me.uv_layers[0].data;k=me.materials.find("INT_TOUCHES")
    for p in me.polygons:
        if p.material_index!=k: continue
        Q=[(l,me.vertices[me.loops[l].vertex_index].co) for l in p.loop_indices];u=[q.x for _,q in Q];v=[q.dot(V) for _,q in Q]
        for (l,q),x,y in zip(Q,u,v): L[l].uv=(a+(c-a)*(x-min(u))/(max(u)-min(u)),b+(d-b)*(y-min(v))/(max(v)-min(v)))
me=D.meshes["CLAVIER_OP"]
if me.materials.find("INT_TOUCHES")<0: me.materials.append(D.materials["INT_TOUCHES"])
k=me.materials.find("INT_TOUCHES");L=me.uv_layers[0].data;n=0
for p in me.polygons:
    if p.normal.z>.93 and p.center.z>.0213:
        p.material_index=k;n+=1
        for l in p.loop_indices:
            q=me.vertices[me.loops[l].vertex_index].co;L[l].uv=((q.x+.175)/.35,1-(2568+(.058-q.y)*11702.9)/4096)
print("clavier",n)
bpy.ops.wm.save_mainfile()
