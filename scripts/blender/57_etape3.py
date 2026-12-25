# etape 3, 2026-12-24T10:41:30.260Z

import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
# materiaux interieurs
for n,c,r,m,e in(("INT_PAROI",(.62,.63,.64),.6,0,0),("INT_PAROI_GRIS",(.30,.31,.33),.65,0,0),("INT_PANNEAU",(.055,.06,.068),.55,0,0),("INT_NOIR",(.012,.012,.013),.6,0,0),("INT_PLASTIQUE",(.10,.105,.11),.45,0,0),("INT_BOUTON",(.03,.03,.033),.4,0,0),("INT_GRAVURE",(.8,.82,.8),.5,0,0),("INT_CUIR",(.16,.165,.175),.5,0,0),("INT_CUIR_CLAIR",(.42,.41,.38),.5,0,0),("INT_MOQUETTE",(.045,.048,.055),.95,0,0),("INT_METAL",(.62,.63,.65),.28,1,0),("INT_ALU",(.45,.46,.47),.45,.8,0),("INT_ECRAN",(.004,.006,.01),.12,0,0),("INT_VERRE",(.9,.95,.95),.03,0,0),("INT_LUMIERE",(1,.98,.93),.5,0,2.5),("INT_ROUGE",(.55,.02,.02),.45,0,0),("INT_JAUNE",(.7,.42,.02),.45,0,0),("INT_VERT",(.05,.6,.12),.4,0,1.2),("INT_TABLE",(.50,.51,.52),.4,0,0),("INT_RIDEAU",(.07,.075,.085),.95,0,0)):
    k=D.materials.get(n) or D.materials.new(n);k.use_nodes=True
    b=[q for q in k.node_tree.nodes if q.type=="BSDF_PRINCIPLED"][0];b.inputs["Base Color"].default_value=(*c,1);b.inputs["Roughness"].default_value=r;b.inputs["Metallic"].default_value=m;k.diffuse_color=(*c,1)
    if e: b.inputs["Emission Color"].default_value=(*c,1);b.inputs["Emission Strength"].default_value=e
    if n=="INT_VERRE": b.inputs["Alpha"].default_value=.12;k.blend_method='BLEND'
# collections
ex=D.collections["Export"]
def coll(n,p):
    c=D.collections.get(n) or D.collections.new(n)
    if c.name not in p.children: p.children.link(c)
    return c
CK=coll("COCKPIT_0",ex);CB=coll("CABINE_0",ex)
for n in("CK_STRUCTURE","CK_PLANCHE","CK_PYLONE","CK_PLAFOND","CK_COMMANDES","CK_SIEGES","CK_ECRANS"): coll(n,CK)
for n in("CB_STRUCTURE","CB_CONSOLES","CB_REPOS","CB_ARMOIRES"): coll(n,CB)
def put(name,bm,mats,col,ang=35):
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(ang)
    for f in bm.faces: f.smooth=True
    m=D.meshes.new(name);bm.to_mesh(m);bm.free()
    for k in mats: m.materials.append(D.materials[k])
    o=O.get(name)
    if not o: o=D.objects.new(name,m);D.collections[col].objects.link(o)
    o.data=m;return o
# peau continue des 4 troncons -> garnissage par decalage
src=bmesh.new()
for n in("CABINE_PILOTAGE","FUSELAGE_AV","FUSELAGE_CENTRE","FUSELAGE_AR"): src.from_mesh(O[n].data)
bmesh.ops.remove_doubles(src,verts=src.verts,dist=.002);src.normal_update()
F0,F1=-.86,-.70
def garnir(nom,x0,x1,ep,zmin,mats,col):
    bm=bmesh.new();vm={};fs=[]
    for f in src.faces:
        c=f.calc_center_median()
        if x0<=c.x<=x1 and c.z>zmin: fs.append(f)
    S=set(fs)
    for f in fs:
        for v in f.verts:
            if v not in vm: vm[v]=bm.verts.new(v.co-v.normal*ep)
        bm.faces.new([vm[v] for v in reversed(f.verts)]).material_index=0
    vo={}
    for f in fs:
        for e in f.edges:
            if e.is_boundary:
                a,b=e.verts;m=(a.co+b.co)/2
                if 9.1<m.x<10.05 and m.y>.8: continue
                if m.z<-.78 or m.x>12.9: continue
                for v in(a,b):
                    if v not in vo: vo[v]=bm.verts.new(v.co-v.normal*.002)
                bm.faces.new((vo[a],vo[b],vm[b],vm[a])).material_index=1
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    # vers l'interieur
    f=min(bm.faces,key=None) if False else [f for f in bm.faces if f.material_index==0][0]
    c=f.calc_center_median()
    if f.normal.dot(Vector((0,-c.y,-c.z)))<0: bmesh.ops.reverse_faces(bm,faces=bm.faces)
    print(nom,len(bm.faces));return put(nom,bm,mats,col)
garnir("PAROI_CABINE",-4.62,10.24,.10,F0-.14,["INT_PAROI","INT_PAROI"],"CB_STRUCTURE")
garnir("PAROI_POSTE",10.24,12.9,.05,F1-.14,["INT_PAROI_GRIS","INT_NOIR"],"CK_STRUCTURE")
src.free()
ref=O["REF_FUSELAGE_LISSE"];t=BVHTree.FromPolygons([ref.matrix_world@v.co for v in ref.data.vertices],[p.vertices for p in ref.data.polygons])
def hw(x,z): h=t.ray_cast(Vector((x,0,z)),Vector((0,1,0)));return h[3] if h[0] else .3
def plancher(nom,xs,z,mg,mat,col):
    bm=bmesh.new();R=[]
    for x in xs: w=hw(x,z)-mg;R.append([bm.verts.new((x,y*w,z)) for y in(-1,-.5,0,.5,1)])
    for a,b in zip(R,R[1:]):
        for i in range(4):
            f=bm.faces.new((a[i],a[i+1],b[i+1],b[i]));f.normal_update()
            if f.normal.z<0: f.normal_flip()
    return put(nom,bm,[mat],col)
plancher("PLANCHER_CABINE",[-.52+i*.6 for i in range(18)]+[10.28],F0,.06,"INT_MOQUETTE","CB_STRUCTURE")
plancher("PLANCHER_ARRIERE",[-4.62+i*.5125 for i in range(9)],-.745,.06,"INT_PAROI_GRIS","CB_STRUCTURE")
plancher("PLANCHER_POSTE",[10.28+i*.2 for i in range(14)],F1,.03,"INT_MOQUETTE","CK_STRUCTURE")
# contremarches
for nom,x,za,zb,mg,col,sg in(("MARCHE_POSTE",10.28,F0,F1,.05,"CB_STRUCTURE",-1),("MARCHE_ARRIERE",-.52,F0,-.745,.06,"CB_STRUCTURE",1)):
    bm=bmesh.new();w=hw(x,zb)-mg;f=bm.faces.new([bm.verts.new(p) for p in((x,-w,za),(x,w,za),(x,w,zb),(x,-w,zb))]);f.normal_update()
    if f.normal.x*sg<0: f.normal_flip()
    put(nom,bm,["INT_ALU"],col)
# plafonds et casquettes
P=[(-1.12,.60),(-.93,.575),(-.84,.590),(-.77,.66),(-.71,.80),(-.65,.90),(-.58,.935),(-.50,.94)];Q=[(-.47,1.02),(-.40,1.055),(-.2,1.085),(0,1.095)]
def ruban(nom,prof,xs,mat,col,ouvert=True):
    bm=bmesh.new();R=[[bm.verts.new((x,y,z)) for y,z in prof] for x in xs]
    for a,b in zip(R,R[1:]):
        for i in range(len(prof)-1):
            f=bm.faces.new((a[i],a[i+1],b[i+1],b[i]));f.normal_update();c=f.calc_center_median()
            if f.normal.dot(Vector((0,-c.y*.6,.1-c.z)))<0: f.normal_flip()
    return put(nom,bm,[mat],col,40)
def xs(a,b): n=max(1,round(abs(b-a)/.9));return [a+(b-a)*i/n for i in range(n+1)]
mir=[(-y,z) for y,z in reversed(P)];cen=Q+[(-y,z) for y,z in reversed(Q[:-1])]
for z,a,b in(("REPOS",5.55,9.03),("MISSION",-.50,5.50)):
    ruban("CASQUETTE_"+z+"_D",P,xs(a,b),"INT_PAROI","CB_STRUCTURE");ruban("CASQUETTE_"+z+"_G",mir,xs(a,b),"INT_PAROI","CB_STRUCTURE");ruban("PLAFOND_"+z,cen,xs(a,b),"INT_PAROI","CB_STRUCTURE")
    for s,l in((-1,"D"),(1,"G")): ruban("LUMIERE_"+z+"_"+l,[(s*.50,.941),(s*.47,1.019)],xs(a,b),"INT_LUMIERE","CB_STRUCTURE")
ruban("PLAFOND_ENTREE",[(-.72,1.10),(-.3,1.105),(.3,1.105),(.72,1.10)],xs(9.08,10.22),"INT_PAROI","CB_STRUCTURE")
ruban("PLAFOND_ARRIERE",[(-.80,.99),(-.3,1.0),(.3,1.0),(.80,.99)],xs(-4.60,-.56),"INT_PAROI","CB_STRUCTURE")
bpy.context.view_layer.update();bpy.ops.wm.save_mainfile()

