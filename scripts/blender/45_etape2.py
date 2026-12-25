# etape 2, 2026-12-24T10:25:54.193Z

import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
# pylones : loft reechantillonne (5 -> 25 stations)
for l,s in(("G",1),("D",-1)):
    o=O["PYLONE_"+l];m=o.data;vs=[v.co.copy() for v in m.vertices];ys=sorted({round(abs(v.y),2) for v in vs})
    bm=bmesh.new();bm.from_mesh(m);bm.verts.ensure_lookup_table()
    # chaines : une arete relie deux stations voisines
    st={v:ys.index(min(ys,key=None) if False else sorted(ys,key=None)[[abs(abs(v.co.y)-k)<.02 for k in ys].index(True)]) for v in bm.verts}
    loop0=[v for v in bm.verts if st[v]==0];chains=[]
    # ordre de la boucle station 0
    ordre=[loop0[0]];vu={loop0[0]}
    while True:
        nx=[e.other_vert(ordre[-1]) for e in ordre[-1].link_edges if st[e.other_vert(ordre[-1])]==0 and e.other_vert(ordre[-1]) not in vu and any(st[w]==1 for f in e.link_faces for w in f.verts)]
        if not nx: break
        ordre.append(nx[0]);vu.add(nx[0])
    for v in ordre:
        ch=[v]
        for k in range(1,len(ys)):
            c=[e.other_vert(ch[-1]) for e in ch[-1].link_edges if st[e.other_vert(ch[-1])]==k]
            c=[w for w in c if any(len(f.verts)==4 and ch[-1] in f.verts and w in f.verts for f in w.link_faces)] or c
            ch.append(min(c,key=None) if False else c[0])
        chains.append([w.co.copy() for w in ch])
    print(l,len(loop0),len(ordre),[len(c) for c in chains][:3])
    bm.free();n=bmesh.new();N=25;G=[];per=[0]
    for a,b in zip(ys,ys[1:]): per.append(per[-1]+1)
    for ch in chains:
        r=[]
        for i in range(N):
            u=(len(ys)-1)*i/(N-1);k=min(int(u),len(ys)-2);t=u-k;b,c=ch[k],ch[k+1];a=ch[k-1] if k else b*2-c;e=ch[k+2] if k+2<len(ch) else c*2-b
            r.append(n.verts.new(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-e)*t*t+(3*b-a-3*c+e)*t**3)))
        G.append(r)
    for a,b in zip(G,G[1:]+G[:1]):
        for i in range(N-1): n.faces.new((a[i],a[i+1],b[i+1],b[i]))
    n.faces.new([g[0] for g in G]);n.faces.new([g[-1] for g in G]);bmesh.ops.recalc_face_normals(n,faces=n.faces)
    for e in n.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<.6
    for f in n.faces: f.smooth=True
    n.to_mesh(m);n.free()
# ecope refaite
o=O["ECOPE_DOS_G"];z0=1.262
PT=[(-5.50,.30,z0+.112,.118),(-5.68,.303,z0+.105,.134),(-5.92,.318,z0+.060,.152),(-6.18,.345,z0-.015,.168),(-6.45,.38,z0-.110,.178),(-6.75,.42,z0-.24,.18)]
bm=bmesh.new();N=48
def anneau(p,d,r):
    Y=Vector((0,0,1)).cross(d).normalized();Z=d.cross(Y);return [bm.verts.new(p+Y*r*math.cos(2*math.pi*i/N)+Z*r*math.sin(2*math.pi*i/N)) for i in range(N)]
C=[Vector(q[:3]) for q in PT];ext=[]
for i in range(len(PT)-1):
    for k in range(5):
        t=k/5;a=C[i-1] if i else C[0]*2-C[1];b,c=C[i],C[i+1];e=C[min(len(C)-1,i+2)]
        q=.5*(2*b+(c-a)*t+(2*a-5*b+4*c-e)*t*t+(3*b-a-3*c+e)*t**3);dq=.5*((c-a)+2*(2*a-5*b+4*c-e)*t+3*(3*b-a-3*c+e)*t*t)
        ext.append((q,dq.normalized(),PT[i][3]+(PT[i+1][3]-PT[i][3])*t))
d0=ext[0][1];q0=C[0]
seq=[(q0+d0*.38,d0,.095,1),(q0+d0*.10,d0,.100,1),(q0+d0*.015,d0,.104,1),(q0+d0*.003,d0,.108,0),(q0-d0*.001,d0,.112,0),(q0+d0*.004,d0,.1165,0)]+[(q,d,r,0) for q,d,r in ext[1:]]
R=[(anneau(q,d,r),mi) for q,d,r,mi in seq];bm.faces.new(R[0][0]).material_index=1
for (a,ma),(b,mb) in zip(R,R[1:]):
    for i in range(N): bm.faces.new((a[i],a[(i+1)%N],b[(i+1)%N],b[i])).material_index=ma
bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<.7
for f in bm.faces: f.smooth=True
bm.to_mesh(o.data);bm.free();bpy.context.view_layer.update();bpy.ops.wm.save_mainfile()

