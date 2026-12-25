# etape 3, 2026-12-24T12:36:16.580Z
import bpy,bmesh
D=bpy.data;O=D.objects
for n in("AILE_G_EXT","AILE_G_MED","AILE_G_INT","RAIL_VOLET_G3","RAIL_VOLET_G2","VOLET_G2","AILERON_G"):
    o=O[n];b=bmesh.new();b.from_mesh(o.data);vu=set()
    for f in b.faces:
        if f in vu: continue
        I=[f];vu.add(f)
        for g in I:
            for e in g.edges:
                for h in e.link_faces:
                    if h not in vu: vu.add(h);I.append(h)
        P=[o.matrix_world@v.co for g in I for v in g.verts];print(n,len(I),[(round(min(p[i] for p in P),3),round(max(p[i] for p in P),3)) for i in range(3)],"bord",sum(1 for g in I for e in g.edges if e.is_boundary))
    b.free()
print({k:(v if isinstance(v,(str,int,float)) else [round(float(x),3) for x in v]) for k,v in O["RAIL_VOLET_G3"].items()},O["RAIL_VOLET_G3"].parent)
