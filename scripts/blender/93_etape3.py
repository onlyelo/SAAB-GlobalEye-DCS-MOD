# etape 3, 2026-12-24T11:24:16.661Z
import bpy,bmesh,math,random
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
def iles(bm):
    vu=set();L=[]
    for f in bm.faces:
        if f in vu: continue
        I=[f];vu.add(f)
        for g in I:
            for e in g.edges:
                for h in e.link_faces:
                    if h not in vu: vu.add(h);I.append(h)
        L.append(I)
    return L
fait=set()
for o in D.collections["TRAIN"].objects:
    if not o.name.startswith("ROUE") or o.data.name in fait: continue
    fait.add(o.data.name);bm=bmesh.new();bm.from_mesh(o.data);R=max(math.hypot(v.co.x,v.co.z) for v in bm.verts);K=[]
    for I in iles(bm):
        s=0
        if len(I)<20: continue
        ym=sum(f.calc_center_median().y for f in I)/len(I)
        for f in I:
            c=f.calc_center_median();a=f.calc_area()
            if I[0].material_index==0:
                r=Vector((c.x,0,c.z)).normalized()*R*.77;s+=f.normal.dot(c-r)*a
            else: s+=f.normal.y*(1 if ym>0 else -1)*a
        if s<0: K+=I
    if K: bmesh.ops.reverse_faces(bm,faces=K);bm.to_mesh(o.data);o.data.update()
    print(o.name,len(K));bm.free()
o=O["CASQUETTE_POSTE"];bm=bmesh.new();bm.from_mesh(o.data)
for I in iles(bm):
    z=sum(f.normal.z*f.calc_area() for f in I);print("casquette",len(I),round(z,3))
    if len(I)>100 and z<0: bmesh.ops.reverse_faces(bm,faces=I)
bm.to_mesh(o.data);bm.free();o.data.update()
for n in("LOGEMENT_AV","LOGEMENT_PRINC_G","LOGEMENT_PRINC_D"):
    m=O[n].data;bm=bmesh.new();bm.from_mesh(m);c0=Vector((12.6,0,-.9)) if "AV" in n else Vector((-1.1,(.9 if n[-1]=="G" else -.9),-1.4));k=0
    for I in iles(bm):
        if I[0].material_index==1 and len(I)>=5:
            # le bourrelet doit regarder vers l'interieur du puits
            s=0;q=sum([f.calc_center_median() for f in I],Vector())/len(I)
            ref=None
            for f in I:
                # sommet du profil : la face verticale du milieu
                pass
            s=sum(f.normal.dot(Vector((c0.x-f.calc_center_median().x,c0.y-f.calc_center_median().y,0)))*f.calc_area() for f in I if abs(f.normal.z)<.3)
            if s<0: bmesh.ops.reverse_faces(bm,faces=I);k+=1
    bm.to_mesh(m);bm.free();m.update();print(n,"joints retournes",k)
# vue de l'interieur
V=[];F=[];own=[];names=[]
for c in("LOD_0_300","COCKPIT_0","CABINE_0"):
    for o in D.collections[c].all_objects:
        if o.type!="MESH" or not len(o.data.polygons): continue
        if any("VERRE" in m.name or "VITR" in m.name for m in o.data.materials if m) and (c=="LOD_0_300" or len(o.data.materials)==1): continue
        k=len(names);names.append((o.name,c));b=len(V);M=o.matrix_world;V+=[M@v.co for v in o.data.vertices]
        for p in o.data.polygons: F.append([b+i for i in p.vertices]);own.append(k)
T=BVHTree.FromPolygons(V,F);random.seed(5);R={};vide=[]
yeux=[(11.12,.53,.62),(11.12,-.53,.62),(10.5,0,.6),(9.6,0,.5),(8.2,0,.5),(6,0,.5),(4.5,-.4,.5),(3,-.4,.45),(1.5,-.3,.45),(0.2,0,.45),(-1.5,0,.4),(-3.2,0,.3)]
for y in yeux:
    for _ in range(9000):
        u=random.uniform(-1,1);f=random.uniform(0,2*math.pi);r=math.sqrt(1-u*u);d=Vector((r*math.cos(f),r*math.sin(f),u));h=T.ray_cast(Vector(y),d)
        if h[0] is None:
            if abs(d.z)>.6: vide.append((y,tuple(round(k,2) for k in d)))
            continue
        nm,c=names[own[h[2]]]
        if h[1].dot(d)>.05 or c=="LOD_0_300": R.setdefault((nm,"dos" if h[1].dot(d)>.05 else "face"),[]).append((y[0],h[0]))
print("vide",len(vide),vide[:4])
for k in sorted(R):
    v=R[k]
    if len(v)>2: print(k,len(v),"yeux",sorted({a for a,p in v})[:6],[(round(min(p[i] for a,p in v),2),round(max(p[i] for a,p in v),2)) for i in range(3)])
