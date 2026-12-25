# etape 3, 2026-12-24T11:58:50.729Z
import bpy,bmesh
from math import sin,cos,pi
from mathutils import Vector,Matrix
O=bpy.data.objects;MT=bpy.data.materials;CO=bpy.data.collections
MA=["INT_PANNEAU","INT_NOIR","INT_METAL","INT_ROUGE","INT_JAUNE","INT_CUIR","INT_PLASTIQUE","INT_LUMIERE","INT_VERT","INT_ALU","INT_GRAVURE","INT_PAROI"]
K={n[4:]:i for i,n in enumerate(MA)}
def rep(p,n,av):
    n=Vector(n).normalized();a=Vector(av);a=(a-n*a.dot(n)).normalized();b=n.cross(a)
    M=Matrix((a,b,n)).transposed().to_4x4();M.translation=Vector(p);return M
def ray(o,p,d):
    I=o.matrix_world.inverted();r=o.ray_cast(I@Vector(p),(I.to_3x3()@Vector(d)).normalized())
    return (o.matrix_world@r[1],(o.matrix_world.to_3x3()@r[2]).normalized()) if r[0] else None
def boite(bm,M,c,d,m,ch=0):
    v=[bm.verts.new(M@Vector((c[0]+x*d[0]/2,c[1]+y*d[1]/2,c[2]+z*d[2]/2))) for x in(-1,1) for y in(-1,1) for z in(-1,1)];F=[]
    for q in((0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)):
        f=bm.faces.new([v[i] for i in q]);f.material_index=K[m];F.append(f)
    if ch>0: bmesh.ops.bevel(bm,geom=list({e for f in F for e in f.edges}),offset=ch,segments=2,affect='EDGES',profile=.5)
def tour(bm,M,pr,s,m):
    an=[]
    for r,h in pr:
        if r>1e-6: an.append([bm.verts.new(M@Vector((r*cos(2*pi*i/s),r*sin(2*pi*i/s),h))) for i in range(s)])
        else: an.append([bm.verts.new(M@Vector((0,0,h)))])
    for k in range(len(an)-1):
        A,B=an[k],an[k+1];mm=K[m[k]] if isinstance(m,list) else K[m]
        for i in range(s):
            j=(i+1)%s
            if len(A)==1: f=bm.faces.new((A[0],B[i],B[j]))
            elif len(B)==1: f=bm.faces.new((A[i],A[j],B[0]))
            else: f=bm.faces.new((A[i],A[j],B[j],B[i]))
            f.material_index=mm;f.smooth=True
def lisse(P,n=5):
    P=[Vector(p) for p in P];R=[]
    for i in range(len(P)-1):
        a,b,c,d=P[max(i-1,0)],P[i],P[i+1],P[min(i+2,len(P)-1)]
        for k in range(n):
            t=k/n;R.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    R.append(P[-1]);return R
def tube(bm,P,r,s,m):
    an=[];u=None
    for i,p in enumerate(P):
        d=(P[min(i+1,len(P)-1)]-P[max(i-1,0)]).normalized()
        if u is None: u=d.orthogonal().normalized()
        u=(u-d*u.dot(d)).normalized();c=d.cross(u);an.append([bm.verts.new(p+(u*cos(2*pi*k/s)+c*sin(2*pi*k/s))*r) for k in range(s)])
    for i in range(len(P)-1):
        for k in range(s):
            f=bm.faces.new((an[i][k],an[i][(k+1)%s],an[i+1][(k+1)%s],an[i+1][k]));f.material_index=K[m];f.smooth=True
    bm.faces.new(an[0]).material_index=K[m];bm.faces.new(an[-1]).material_index=K[m]
def sangle(bm,P,N,l,e,m):
    an=[]
    for i,p in enumerate(P):
        d=(P[min(i+1,len(P)-1)]-P[max(i-1,0)]).normalized();n=(N[i]-d*N[i].dot(d)).normalized();b=d.cross(n)
        an.append([bm.verts.new(p+b*x*l/2+n*y) for x,y in((-1,0),(1,0),(1,e),(-1,e))])
    for i in range(len(P)-1):
        for k in range(4): bm.faces.new((an[i][k],an[i][(k+1)%4],an[i+1][(k+1)%4],an[i+1][k])).material_index=K[m]
    bm.faces.new(an[0]).material_index=K[m];bm.faces.new(an[-1]).material_index=K[m]
def mail(bm,nom):
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges:
        if len(e.link_faces)==2 and e.calc_face_angle(0)>.7: e.smooth=False
    me=bpy.data.meshes.new(nom);bm.to_mesh(me);bm.free()
    for m in MA: me.materials.append(MT[m])
    return me
def pose(nom,me,col,par=None,dec=Vector()):
    o=O.get(nom)
    if o is not None: O.remove(o,do_unlink=True)
    o=O.new(nom,me);CO[col].objects.link(o);o.location=dec
    if par is not None: o.parent=par;o.matrix_parent_inverse=par.matrix_world.inverted()
def casque(bm,M):
    tube(bm,[M@Vector((.078*cos(a),0,.078*sin(a)*1.1)) for a in [pi*i/16 for i in range(17)]],.007,8,"NOIR")
    tube(bm,[M@Vector((.07*cos(a),0,.004+.07*sin(a)*1.1)) for a in [pi*(.2+.6*i/10) for i in range(11)]],.012,8,"CUIR")
    for s in(-1,1):
        N=M@Matrix.Translation(Vector((s*.062,0,-.03)))@Matrix.Rotation(s*pi/2,4,'Y')
        tour(bm,N,[(0,-.022),(.032,-.022),(.037,-.012),(.037,0),(.034,.002),(.034,.014),(.026,.024),(0,.026)],20,["CUIR","CUIR","CUIR","NOIR","PLASTIQUE","PLASTIQUE","PLASTIQUE"])
    tube(bm,lisse([M@Vector(p) for p in((.088,0,-.035),(.085,.045,-.075),(.055,.07,-.098),(.03,.075,-.10))]),.0028,6,"METAL")
    boite(bm,M@Matrix.Translation(Vector((.02,.075,-.10))),(0,0,0),(.028,.014,.014),"NOIR",.004)
fa=O["CB_FAUTEUIL_1"];cx=4.22
for y in(-.3,-.25,-.2,-.1,0,.1,.2,.27): 
    r=ray(fa,(cx,y,-.05),(0,0,-1));print("assise y",y,[round(q,2) for q in r[0]] if r else None)
for z in(-.2,-.1,0,.1,.2):
    r=ray(fa,(cx,.4,z),(0,-1,0));print("dossier z",z,[round(q,2) for q in r[0]] if r else None)
c1=O["CONSOLE_1"];r=ray(c1,(4.62,.2,.4),(0,1,0));print("montant",[[round(q,2) for q in v] for v in r] if r else None)
r=ray(c1,(4.62,.2,.46),(0,1,0));print("montant haut",[[round(q,2) for q in v] for v in r] if r else None)
# ceinture 4 points operateur
bm=bmesh.new()
for g in(-1,1):
    P=[];N=[]
    for i in range(9):
        t=i/8;x=cx+g*(.20-.175*t);y=-.20+.11*t;r=ray(fa,(x,y,-.08),(0,0,-1))
        if r: P.append(r[0]+Vector((0,0,.006)));N.append(Vector((0,0,1)))
    if len(P)>2: sangle(bm,P,N,.045,.003,"NOIR")
    P=[];N=[]
    for i in range(12):
        t=i/11;x=cx+g*(.085-.055*t);z=.20-.36*t;r=ray(fa,(x,.4,z),(0,-1,0))
        if r and r[0].y<.0: P.append(r[0]+Vector((0,.006,0)));N.append(Vector((0,1,0)))
    r=ray(fa,(cx+g*.022,-.10,-.08),(0,0,-1))
    if r: P.append(r[0]+Vector((0,0,.012)));N.append(Vector((0,.3,1)).normalized())
    if len(P)>2: sangle(bm,P,N,.042,.003,"NOIR")
r=ray(fa,(cx,-.09,-.08),(0,0,-1));tour(bm,rep(r[0]+Vector((0,0,.008)),(0,.1,1),(1,0,0)),[(.034,0),(.036,.006),(.033,.013),(.024,.013),(.022,.018),(0,.019)],24,["METAL","METAL","METAL","ROUGE","ROUGE"])
mc=mail(bm,"CB_CEINTURE")
for i in range(5): pose("CB_CEINTURE_"+str(i+1),mc,"CB_CONSOLES",O["CB_FAUTEUIL_"+str(i+1)],Vector((-1.05*i,0,0)))
# casque pendu sous la casquette et lampe flexible, par console
bm=bmesh.new();r=ray(c1,(4.62,.2,.02),(0,1,0));p=r[0] if r else Vector((4.62,.8,.02));print("crochet",[round(q,2) for q in p])
tube(bm,lisse([p+Vector((0,.005,.0)),p+Vector((0,-.045,.0)),p+Vector((0,-.058,.018))]),.006,8,"METAL");boite(bm,rep(p,(0,-1,0),(0,0,1)),(0,0,.002),(.045,.03,.008),"PANNEAU",.002)
casque(bm,Matrix.Translation(p+Vector((0,-.04,-.082)))@Matrix.Rotation(pi,4,'Z'));mk=mail(bm,"CB_CASQUE")
bm=bmesh.new();r=ray(c1,(4.66,.52,.2),(0,0,-1));p=r[0];print("pied lampe",[round(q,2) for q in p])
tour(bm,Matrix.Translation(p),[(.024,-.003),(.024,.006),(.012,.014),(0,.014)],20,"NOIR")
P=lisse([p+Vector((0,0,.01)),p+Vector((0,0,.12)),p+Vector((-.02,-.01,.22)),p+Vector((-.09,-.03,.27)),p+Vector((-.16,-.045,.25))]);tube(bm,P,.005,8,"NOIR")
d=Vector((-.45,-.1,-.9)).normalized();tour(bm,rep(P[-1]-d*.01,d,(1,0,0)),[(0,0),(.011,0),(.014,.02),(.021,.05),(.019,.05),(.015,.04),(0,.04)],18,["NOIR","NOIR","NOIR","METAL","METAL","LUMIERE"]);ml=mail(bm,"CB_LAMPE")
for i in range(5): pose("CB_CASQUE_"+str(i+1),mk,"CB_CONSOLES",None,Vector((-1.05*i,0,0)));pose("CB_LAMPE_"+str(i+1),ml,"CB_CONSOLES",None,Vector((-1.05*i,0,0)))
# plafond de mission : trappes de masques, detecteurs de fumee ; bandes lumineuses au sol ; panneaux de sortie
bm=bmesh.new();pl=O["PLAFOND_MISSION"]
for i in range(5):
    r=ray(pl,(4.22-1.05*i,.22,.5),(0,0,1));M=rep(r[0],(0,0,-1),(1,0,0));boite(bm,M,(0,0,.003),(.20,.11,.008),"PAROI",.003);tour(bm,M@Matrix.Translation(Vector((.08,0,.007))),[(.004,0),(.004,.001),(0,.001)],10,"NOIR")
for x in(3.7,1.6): 
    r=ray(pl,(x,-.1,.5),(0,0,1));tour(bm,rep(r[0],(0,0,-1),(1,0,0)),[(.052,0),(.052,.012),(.042,.02),(.040,.03),(.022,.036),(0,.036)],28,["PLASTIQUE","PLASTIQUE","NOIR","PLASTIQUE","PLASTIQUE"])
for y in(-.52,.10):
    boite(bm,Matrix.Translation(Vector((2.5,y,-.858))),(0,0,0),(5.8,.022,.005),"NOIR")
    for i in range(29): boite(bm,Matrix.Translation(Vector((-.3+.2*i,y,-.8552))),(0,0,0),(.05,.012,.002),"LUMIERE")
pose("CB_EQUIPEMENT_PLAFOND",mail(bm,"CB_EQUIPEMENT_PLAFOND"),"CB_STRUCTURE")
bm=bmesh.new()
for x,s in((5.485,-1),(-.495,1),(9.015,-1),(9.085,1),(10.215,-1)):
    M=rep((x,0,1.06 if x<9 else 1.09),(s,0,0),(0,1,0));boite(bm,M,(0,0,.012),(.22,.075,.026),"PLASTIQUE",.004);boite(bm,M,(0,0,.026),(.19,.05,.003),"VERT")
pose("CB_SORTIES",mail(bm,"CB_SORTIES"),"CB_STRUCTURE")
bpy.ops.wm.save_mainfile()
