# etape 3, 2026-12-24T14:09:58.074Z
import bpy
D=bpy.data
for q in("CK_ACCOUDOIR_D_D","CK_ACCOUDOIR_D_G","CK_ACCOUDOIR_G_D","CK_ACCOUDOIR_G_G","FAUTEUIL_OP","SIEGE_PILOTE_D","SIEGE_PILOTE_G"):
    me=D.meshes[q];N=[m.name for m in me.materials];a=N.index("INT_PANNEAU");b=N.index("INT_CUIR");k=0
    for p in me.polygons:
        if p.material_index==a: p.material_index=b;k+=1
    print(q,k)
bpy.ops.wm.save_mainfile()
O=D.objects;S={}
for c in("COCKPIT_0","CABINE_0","LOD_0_300"):
    L=[o for o in D.collections[c].all_objects if o.type=="MESH" and o.visible_get()]
    print(c,len(L),"tri",sum([len(p.vertices)-2 for o in L for p in o.data.polygons]),"sans UV",len({o.data.name for o in L if not o.data.uv_layers}))
    for o in L:
        seen=set()
        for p in o.data.polygons:
            m=o.data.materials[p.material_index].name if o.data.materials else "?";S[m]=S.get(m,0)+1
print(S)
print({l.name for m in D.meshes for l in m.uv_layers})
