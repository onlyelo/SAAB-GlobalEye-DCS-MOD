# etape 3, 2026-12-24T11:56:44.264Z
import bpy,bmesh
from math import sin,cos,pi
from mathutils import Vector,Matrix
O=bpy.data.objects;MT=bpy.data.materials;CO=bpy.data.collections
def rep(p,n,av):
    n=Vector(n).normalized();a=Vector(av);a=(a-n*a.dot(n)).normalized();b=n.cross(a)
    M=Matrix((a,b,n)).transposed().to_4x4();M.translation=p;return M
def boite(bm,M,c,d,mi):
    v=[bm.verts.new(M@Vector((c[0]+x*d[0]/2,c[1]+y*d[1]/2,c[2]+z*d[2]/2))) for x in(-1,1) for y in(-1,1) for z in(-1,1)]
    for q in((0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)):
        f=bm.faces.new([v[i] for i in q]);f.material_index=mi
def ovale(bm,M,rx,ry,h,s,mi,c=(0,0)):
    A=[bm.verts.new(M@Vector((c[0]+rx*cos(2*pi*i/s),c[1]+ry*sin(2*pi*i/s),-.01))) for i in range(s)]
    B=[bm.verts.new(M@Vector((c[0]+rx*.94*cos(2*pi*i/s),c[1]+ry*.94*sin(2*pi*i/s),h))) for i in range(s)]
    for i in range(s): bm.faces.new((A[i],A[(i+1)%s],B[(i+1)%s],B[i])).material_index=mi
    bm.faces.new(B).material_index=mi
def fin(bm,nom,mats,col,par=None):
    o=O.get(nom)
    if o is not None: O.remove(o,do_unlink=True)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    if par is not None: bmesh.ops.translate(bm,verts=bm.verts,vec=-par.matrix_world.translation)
    me=bpy.data.meshes.new(nom);bm.to_mesh(me);bm.free()
    for m in mats: me.materials.append(MT[m])
    o=O.new(nom,me);CO[col].objects.link(o)
    if par is not None: o.parent=par;o.matrix_parent_inverse=Matrix()
def ray(o,p,d):
    I=o.matrix_world.inverted();r=o.ray_cast(I@Vector(p),(I.to_3x3()@Vector(d)).normalized())
    return (o.matrix_world@r[1],r[2]) if r[0] else None
for s,g in(("G",1),("D",-1)):
    # 4 cases : axe = plus grande face plane tournee vers l'avant du detecteur
    o=O["DETECTEUR_VENTRE_"+s];me=o.data;k=[i for i,m in enumerate(me.materials) if m.name=="GE_PHARE"][0]
    vs=set();N=Vector()
    for f in me.polygons:
        if f.material_index==k:
            for i in f.vertices: vs.add(i)
    P=[me.vertices[i].co for i in vs];c=sum(P,Vector())/len(P)
    for f in me.polygons:
        if f.material_index==k: N+=f.normal*f.area
    N.normalize()
    if N.x<0: N=-N
    h=max([(q-c).dot(N) for q in P]);r=max([((q-c)-N*(q-c).dot(N)).length for q in P])
    print(s,"axe",[round(x,2) for x in N],"rayon",round(r,3),"h",round(h,3))
    M=rep(o.matrix_world@c,N,(0,0,1));e=r*1.25;bm=bmesh.new()
    boite(bm,M,(0,0,h+.002),(e,e,.012),0)
    for a in(-1,1):
        for b in(-1,1): boite(bm,M,(a*e*.235,b*e*.235,h+.009),(e*.38,e*.38,.004),1)
    fin(bm,"DETECTEUR_RADAR_"+s,["GE_BLANC","GE_NOIR"],"CAPTEURS")
    # grille du premier bec : posee par l'exterieur
    bc=O["BEC_"+s+"1"];t=Vector((3.45,2.42*g,-.98));d=Vector((.62,.25*g,-.72)).normalized();r=ray(bc,t+d*1.5,-d);n=r[1] if r[1].dot(d)>0 else -r[1]
    M=rep(r[0],n,(-.6,.8*g,0));bm=bmesh.new();boite(bm,M,(0,0,.001),(.30,.05,.006),1)
    for q in((0,.031,.33,.012),(0,-.031,.33,.012),(.16,0,.012,.074),(-.16,0,.012,.074),(0,0,.02,.06)): boite(bm,M,(q[0],q[1],.003),(q[2],q[3],.012),0)
    fin(bm,"GRILLE_BEC_"+s,["GE_METAL_POLI","GE_NOIR"],"AILES",bc)
    # nacelle : poignee ovale, trappe de visite, ouies, drain
    cp=O["NACELLE_"+s+"_CAPOT"];cy=2.35*g;cz=.34;bm=bmesh.new()
    for x,a,rx,ry in((-5.0,.15,.05,.022),(-6.2,.15,.05,.022),(-5.6,-.55,.05,.022)):
        d=Vector((0,g*cos(a),sin(a)));r=ray(cp,Vector((x,cy,cz))+d*2,-d);M=rep(r[0],r[1] if r[1].dot(d)>0 else -r[1],(1,0,0));ovale(bm,M,rx*1.25,ry*1.5,.002,28,0);ovale(bm,M,rx,ry,.003,28,1);boite(bm,M,(0,0,.007),(rx*1.5,.012,.008),2)
    fin(bm,"POIGNEES_NACELLE_"+s,["GE_PEINTURE","GE_NOIR","GE_METAL_BRUT"],"MOTEURS")
    a=.95;d=Vector((0,g*cos(a),sin(a)));r=ray(cp,Vector((-5.45,cy,cz))+d*2,-d);M=rep(r[0],r[1] if r[1].dot(d)>0 else -r[1],(1,0,0));bm=bmesh.new()
    boite(bm,M,(0,0,-.002),(.24,.13,.008),1)
    for i in range(6): boite(bm,M@Matrix.Translation(Vector((-.1+.04*i,0,.004)))@Matrix.Rotation(-.6,4,'Y'),(0,0,0),(.034,.13,.003),0)
    fin(bm,"OUIES_NACELLE_"+s,["GE_PEINTURE","GE_NOIR"],"MOTEURS")
    d=Vector((0,0,-1));r=ray(cp,Vector((-5.8,cy,cz))+d*2,-d);z=r[0].z;bm=bmesh.new()
    A=[(-5.62,.0),(-5.92,.0),(-5.92,-.13),(-5.84,-.13)];w=.014
    L=[bm.verts.new((x,cy-w,z+.02+q)) for x,q in A];R=[bm.verts.new((x,cy+w,z+.02+q)) for x,q in A]
    bm.faces.new(L);bm.faces.new(R)
    for i in range(4): bm.faces.new((L[i],L[(i+1)%4],R[(i+1)%4],R[i]))
    fin(bm,"DRAIN_NACELLE_"+s,["GE_PEINTURE"],"MOTEURS")
# feu rouge arriere du radar
ra=O["RADAR_AR"];r=ray(ra,(-4,0,3.22),(1,0,0));bm=bmesh.new();M=rep(r[0],(-1,0,0),(0,1,0));print("radar",[round(x,2) for x in r[0]])
ovale(bm,M,.055,.04,.012,24,0);ovale(bm,M,.044,.03,.04,24,1);fin(bm,"FEU_ANTICOLLISION_RADAR",["GE_METAL_BRUT","GE_FEU_ROUGE"],"FEUX")
