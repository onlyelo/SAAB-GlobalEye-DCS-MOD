# etape 3, 2026-12-24T11:53:24.451Z
import bpy,bmesh
from math import sin,cos,pi
from mathutils import Vector,Matrix
O=bpy.data.objects;MT=bpy.data.materials;CO=bpy.data.collections
V=Vector
def mat(nom,col,met,rug):
    m=MT.get(nom)
    if m is None:
        m=MT.new(nom);m.use_nodes=True
    b=[n for n in m.node_tree.nodes if n.type=="BSDF_PRINCIPLED"][0]
    b.inputs["Base Color"].default_value=(col[0],col[1],col[2],1);b.inputs["Metallic"].default_value=met;b.inputs["Roughness"].default_value=rug
    m.diffuse_color=(col[0],col[1],col[2],1);return m
mat("GE_METAL_POLI",(.86,.87,.88),1.,.1);mat("GE_TUYERE",(.055,.05,.048),.85,.55)
def tir(o,p,d):
    M=o.matrix_world;I=M.inverted();d=V(d).normalized()
    r=o.ray_cast(I@V(p),(I.to_3x3()@d).normalized())
    if not r[0]: raise ValueError("rien "+o.name+str(p))
    return M@r[1],(M.to_3x3()@r[2]).normalized()
def rep(p,n,av):
    n=V(n).normalized();a=V(av);a=(a-n*a.dot(n)).normalized();b=n.cross(a)
    M=Matrix((a,b,n)).transposed().to_4x4();M.translation=p;return M
def tour(bm,M,pr,s,mi):
    an=[]
    for r,h in pr: an.append([bm.verts.new(M@V((r*cos(2*pi*i/s),r*sin(2*pi*i/s),h))) for i in range(s)] if r>1e-6 else [bm.verts.new(M@V((0,0,h)))])
    for k in range(len(an)-1):
        A,B=an[k],an[k+1]
        for i in range(s):
            j=(i+1)%s
            if len(A)==1 and len(B)==1: continue
            f=bm.faces.new((A[0],B[j],B[i])[::-1]) if len(A)==1 else (bm.faces.new((A[i],A[j],B[0])) if len(B)==1 else bm.faces.new((A[i],A[j],B[j],B[i])))
            f.material_index=mi[k] if isinstance(mi,list) else mi;f.smooth=True
def boite(bm,M,c,d,mi):
    v=[bm.verts.new(M@V((c[0]+x*d[0]/2,c[1]+y*d[1]/2,c[2]+z*d[2]/2))) for x in(-1,1) for y in(-1,1) for z in(-1,1)]
    for q in((0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)):
        f=bm.faces.new([v[i] for i in q]);f.material_index=mi
def fin(bm,nom,mats,col,par=None,loc=None):
    o=O.get(nom)
    if o is not None: O.remove(o,do_unlink=True)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    loc=V(loc) if loc is not None else V()
    bmesh.ops.translate(bm,verts=bm.verts,vec=-loc)
    me=bpy.data.meshes.new(nom);bm.to_mesh(me);bm.free()
    for m in mats: me.materials.append(MT[m])
    for e in me.edges: pass
    o=O.new(nom,me);CO[col].objects.link(o);o.location=loc
    if par is not None:
        o.parent=par;o.matrix_parent_inverse=Matrix();o.location=loc-par.matrix_world.translation
    md=me
    return o
def aretes(o,ang=.6):
    me=o.data
    bm=bmesh.new();bm.from_mesh(me)
    for e in bm.edges: e.smooth=not(len(e.link_faces)==2 and e.calc_face_angle(0)>ang)
    bm.to_mesh(me);bm.free()
# metal poli et tuyeres
for o in list(O):
    n=o.name
    if o.type=="MESH" and (n.startswith("BEC_") or n.startswith("BA_") or n.endswith("_LEVRE")):
        for i,m in enumerate(o.data.materials):
            if m and m.name=="GE_METAL_BRUT": o.data.materials[i]=MT["GE_METAL_POLI"]
for s,y in(("G",2.35),("D",-2.35)):
    o=O["NACELLE_"+s+"_TUYERE"];me=o.data
    if "GE_TUYERE" not in [m.name for m in me.materials]: me.materials.append(MT["GE_TUYERE"])
    k=[m.name for m in me.materials].index("GE_TUYERE");c=0
    for f in me.polygons:
        r=V((0,f.center.y-y,f.center.z-.34))
        if f.normal.dot(r)<0: f.material_index=k;c+=1
    print(o.name,"faces interieures",c,"/",len(me.polygons))
for s,g in(("G",1),("D",-1)):
    arr=O["FUSELAGE_AR"];con=O["CONE_QUEUE"]
    # grille rectangulaire
    p,n=tir(arr,(-5.75,1.42*g,-.52),(0,-g,0));M=rep(p,n,(1,0,0));bm=bmesh.new()
    boite(bm,M,(0,0,.002),(.30,.20,.006),1)
    for q in((0,.105,.33,.014),(0,-.105,.33,.014),(.158,0,.014,.21),(-.158,0,.014,.21)): boite(bm,M,(q[0],q[1],.005),(q[2],q[3],.014),0)
    for i in range(8): boite(bm,M@Matrix.Translation(V((-.13+i*.037,0,.007)))@Matrix.Rotation(.6,4,'Y'),(0,0,0),(.004,.2,.014),0)
    fin(bm,"GRILLE_AR_"+s,["GE_PEINTURE","GE_NOIR"],"FUSELAGE")
    # sortie ronde a deux barrettes
    p,n=tir(con,(-7.15,1.42*g,-.33),(0,-g,0));M=rep(p,n,(1,0,0));bm=bmesh.new()
    tour(bm,M,[(0,.003),(.078,.003),(.080,.010),(.088,.010),(.092,0)],32,[1,0,0,0])
    for x in(-.028,.028): boite(bm,M@Matrix.Rotation(-.35*g,4,'Z'),(x,0,.007),(.008,.148,.01),0)
    aretes(fin(bm,"SORTIE_RONDE_"+s,["GE_PEINTURE","GE_NOIR"],"FUSELAGE"))
# echappement du groupe auxiliaire (gauche) et pointe metal
apu=O["APU"];p,n=tir(apu,(-11.35,1.4,.24),(0,-1,0));M=rep(p,n,(1,0,0));bm=bmesh.new()
tour(bm,M,[(0,-.035),(.098,-.035),(.104,.012),(.116,.012),(.126,-.004)],40,[1,1,2,2]);aretes(fin(bm,"ECHAPPEMENT_APU",["GE_PEINTURE","GE_TUYERE","GE_METAL_BRUT"],"FUSELAGE"))
v=[apu.matrix_world@x.co for x in apu.data.vertices];bout=min(v,key=None) if False else None
xm=min([q.x for q in v]);z=[q.z for q in v if q.x<xm+.02];zc=(min(z)+max(z))/2
M=rep(V((xm+.004,0,zc)),(-1,0,0),(0,0,1));bm=bmesh.new();tour(bm,M,[(.03,-.05),(.031,0),(.02,.02),(.008,.05),(.004,.13),(0,.135)],20,0);fin(bm,"POINTE_QUEUE",["GE_METAL_BRUT"],"FUSELAGE")
# feu rouge arriere du radar
ra=O["RADAR_AR"];v=[ra.matrix_world@x.co for x in ra.data.vertices];xm=min([q.x for q in v]);z=[q.z for q in v if q.x<xm+.03];print("arriere radar",xm,min(z),max(z))
