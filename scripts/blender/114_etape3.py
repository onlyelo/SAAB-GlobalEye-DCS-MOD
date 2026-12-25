# etape 3, 2026-12-24T11:53:52.885Z
import bpy,bmesh
from math import sin,cos,pi
from mathutils import Vector,Matrix
O=bpy.data.objects;MT=bpy.data.materials;CO=bpy.data.collections
def mat(nom,col,met,rug):
    m=MT.get(nom)
    if m is None:
        m=MT.new(nom);m.use_nodes=True
    b=[n for n in m.node_tree.nodes if n.type=="BSDF_PRINCIPLED"][0]
    b.inputs["Base Color"].default_value=(col[0],col[1],col[2],1);b.inputs["Metallic"].default_value=met;b.inputs["Roughness"].default_value=rug
    m.diffuse_color=(col[0],col[1],col[2],1)
mat("GE_METAL_POLI",(.86,.87,.88),1.,.1);mat("GE_TUYERE",(.055,.05,.048),.85,.55)
def tir(o,p,d):
    M=o.matrix_world;I=M.inverted();d=Vector(d).normalized()
    r=o.ray_cast(I@Vector(p),(I.to_3x3()@d).normalized())
    if not r[0]: raise ValueError("rien "+o.name+str(p))
    return M@r[1],(M.to_3x3()@r[2]).normalized()
def rep(p,n,av):
    n=Vector(n).normalized();a=Vector(av);a=(a-n*a.dot(n)).normalized();b=n.cross(a)
    M=Matrix((a,b,n)).transposed().to_4x4();M.translation=p;return M
def tour(bm,M,pr,s,mi):
    an=[]
    for r,h in pr:
        if r>1e-6: an.append([bm.verts.new(M@Vector((r*cos(2*pi*i/s),r*sin(2*pi*i/s),h))) for i in range(s)])
        else: an.append([bm.verts.new(M@Vector((0,0,h)))])
    for k in range(len(an)-1):
        A,B=an[k],an[k+1]
        for i in range(s):
            j=(i+1)%s
            if len(A)==1: f=bm.faces.new((A[0],B[i],B[j]))
            elif len(B)==1: f=bm.faces.new((A[i],A[j],B[0]))
            else: f=bm.faces.new((A[i],A[j],B[j],B[i]))
            f.material_index=mi[k] if isinstance(mi,list) else mi;f.smooth=True
def boite(bm,M,c,d,mi):
    v=[bm.verts.new(M@Vector((c[0]+x*d[0]/2,c[1]+y*d[1]/2,c[2]+z*d[2]/2))) for x in(-1,1) for y in(-1,1) for z in(-1,1)]
    for q in((0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)):
        f=bm.faces.new([v[i] for i in q]);f.material_index=mi
def fin(bm,nom,mats,col,par=None):
    o=O.get(nom)
    if o is not None: O.remove(o,do_unlink=True)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges:
        if len(e.link_faces)==2 and e.calc_face_angle(0)>.6: e.smooth=False
    if par is not None: bmesh.ops.translate(bm,verts=bm.verts,vec=-par.matrix_world.translation)
    me=bpy.data.meshes.new(nom);bm.to_mesh(me);bm.free()
    for m in mats: me.materials.append(MT[m])
    o=O.new(nom,me);CO[col].objects.link(o)
    if par is not None: o.parent=par;o.matrix_parent_inverse=Matrix()
    return o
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
        r=Vector((0,f.center.y-y,f.center.z-.34))
        if f.normal.dot(r)<0: f.material_index=k;c+=1
    print(o.name,"faces interieures",c,"/",len(me.polygons))
for s,g in(("G",1),("D",-1)):
    arr=O["FUSELAGE_AR"];con=O["CONE_QUEUE"]
    p,n=tir(arr,(-5.75,1.42*g,-.52),(0,-g,0));M=rep(p,n,(1,0,0));bm=bmesh.new()
    boite(bm,M,(0,0,.002),(.30,.20,.006),1)
    for q in((0,.105,.33,.014),(0,-.105,.33,.014),(.158,0,.014,.21),(-.158,0,.014,.21)): boite(bm,M,(q[0],q[1],.005),(q[2],q[3],.014),0)
    for i in range(8): boite(bm,M@Matrix.Translation(Vector((-.13+i*.037,0,.007)))@Matrix.Rotation(.6,4,'Y'),(0,0,0),(.004,.2,.014),0)
    fin(bm,"GRILLE_AR_"+s,["GE_PEINTURE","GE_NOIR"],"FUSELAGE")
    p,n=tir(con,(-7.15,1.42*g,-.33),(0,-g,0));M=rep(p,n,(1,0,0));bm=bmesh.new()
    tour(bm,M,[(0,.003),(.078,.003),(.080,.010),(.088,.010),(.092,0)],32,[1,0,0,0])
    for x in(-.028,.028): boite(bm,M@Matrix.Rotation(-.35*g,4,'Z'),(x,0,.007),(.008,.148,.01),0)
    fin(bm,"SORTIE_RONDE_"+s,["GE_PEINTURE","GE_NOIR"],"FUSELAGE")
    # carenage triangulaire au pied de l'ailette
    qu=O["QUILLE_"+s];S=14;L=[]
    for i in range(S+1):
        t=i/S;x=-6.15-2.0*t;k=min(1,(t/.55))**.7;zr=-.655+.10*max(0,(-x-6.2)/2.05)
        a,na=tir(con if x<-6.84 else arr,(x,1.5*g,zr+.02+.19*k),(0,-g,0))
        b,nb=tir(qu,(x,1.6*g,zr-.03-.17*k),(0,-g,0))
        c=(a+b)/2+((na+nb).normalized())*(.012+.085*k)
        L.append((a-na*.01,c,b-nb*.01))
    bm=bmesh.new();W=[[bm.verts.new(q) for q in t] for t in L]
    for i in range(S):
        for j in(0,1): bm.faces.new((W[i][j],W[i+1][j],W[i+1][j+1],W[i][j+1]))
    # pan coupe arriere
    m=bm.verts.new(L[-1][1]+Vector((-.12,-.05*g,.0)));q=W[-1]
    d=bm.verts.new((L[-1][0]+L[-1][2])/2+Vector((-.22,-.02*g,.03)))
    bm.faces.new((q[0],d,q[1]));bm.faces.new((q[1],d,q[2]));bm.verts.remove(m)
    bm.faces.new(W[0])
    for f in bm.faces: f.smooth=True
    fin(bm,"CARENAGE_QUILLE_"+s,["GE_PEINTURE"],"CARENAGES")
    # detecteur carre sur la face interne
    for i,(x,z) in enumerate(((-7.55,-1.18),(-6.75,-1.12))):
        p,n=tir(qu,(x,.02*g,z),(0,g,0));M=rep(p,n,(1,0,0));bm=bmesh.new()
        tour(bm,M,[(.085,-.01),(.085,.028),(.072,.05),(0,.05)],24,0);boite(bm,M,(0,0,.054),(.09,.09,.012),1)
        for a in(-.028,0,.028):
            for b in(-.028,0,.028): boite(bm,M,(a,b,.061),(.007,.007,.003),2)
        fin(bm,"DETECTEUR_QUILLE_"+s+str(i+1),["GE_PEINTURE","GE_BLANC","GE_NOIR"],"CAPTEURS")
    v=[qu.matrix_world@q.co for q in qu.data.vertices];bm=bmesh.new()
    for zz in(-1.02,-1.3):
        w=[q for q in v if abs(q.z-zz)<.09]
        if not w: continue
        xm=min([q.x for q in w]);b=[q for q in w if q.x==xm][0]
        tour(bm,rep(b+Vector((.03,0,0)),(-1,0,0),(0,0,1)),[(.006,0),(.006,.05),(.003,.06),(.002,.2),(0,.2)],8,0)
    fin(bm,"DEPERDITEURS_QUILLE_"+s,["GE_METAL_BRUT"],"ANTENNES")
apu=O["APU"];p,n=tir(apu,(-11.35,1.4,.24),(0,-1,0));M=rep(p,n,(1,0,0));bm=bmesh.new()
tour(bm,M,[(0,-.035),(.098,-.035),(.104,.012),(.116,.012),(.126,-.004)],40,[1,1,2,2]);fin(bm,"ECHAPPEMENT_APU",["GE_PEINTURE","GE_TUYERE","GE_METAL_BRUT"],"FUSELAGE")
fq=O["FEU_NAV_QUEUE"];v=[fq.matrix_world@x.co for x in fq.data.vertices];xm=min([q.x for q in v]);zc=(min([q.z for q in v])+max([q.z for q in v]))/2
bm=bmesh.new();tour(bm,rep(Vector((xm+.004,0,zc)),(-1,0,0),(0,0,1)),[(.012,-.004),(.009,.02),(.004,.03),(.003,.13),(0,.135)],14,0);fin(bm,"POINTE_QUEUE",["GE_METAL_BRUT"],"FUSELAGE")
ra=O["RADAR_AR"];v=[ra.matrix_world@x.co for x in ra.data.vertices];xm=min([q.x for q in v]);z=[q.z for q in v if q.x<xm+.03];print("arriere radar",round(xm,3),round(min(z),3),round(max(z),3),"queue",round(zc,3))
