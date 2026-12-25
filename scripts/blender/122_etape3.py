# etape 3, 2026-12-24T11:58:10.762Z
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
def fin(bm,nom,col,par=None):
    o=O.get(nom)
    if o is not None: O.remove(o,do_unlink=True)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges:
        if len(e.link_faces)==2 and e.calc_face_angle(0)>.7: e.smooth=False
    me=bpy.data.meshes.new(nom);bm.to_mesh(me);bm.free()
    for m in MA: me.materials.append(MT[m])
    o=O.new(nom,me);CO[col].objects.link(o)
    if par is not None: o.parent=par;o.matrix_parent_inverse=par.matrix_world.inverted()
    print(nom,len(me.polygons))
def casque(bm,M):
    # casque micro accroche : arceau dans le plan local x/z, x = largeur
    tube(bm,[M@Vector((.078*cos(a),0,.078*sin(a)*1.1)) for a in [pi*i/16 for i in range(17)]],.007,8,"NOIR")
    tube(bm,[M@Vector((.07*cos(a),0,.004+.07*sin(a)*1.1)) for a in [pi*(.2+.6*i/10) for i in range(11)]],.012,8,"CUIR")
    for s in(-1,1):
        N=M@Matrix.Translation(Vector((s*.062,0,-.03)))@Matrix.Rotation(s*pi/2,4,'Y')
        tour(bm,N,[(0,-.022),(.032,-.022),(.037,-.012),(.037,0),(.034,.002),(.034,.014),(.026,.024),(0,.026)],20,["CUIR","CUIR","CUIR","NOIR","PLASTIQUE","PLASTIQUE","PLASTIQUE"])
    tube(bm,lisse([M@Vector(p) for p in((.088,0,-.035),(.085,.045,-.075),(.055,.07,-.098),(.03,.075,-.10))]),.0028,6,"METAL")
    N=M@Matrix.Translation(Vector((.02,.075,-.10)));boite(bm,N,(0,0,0),(.028,.014,.014),"NOIR",.004)
    tube(bm,lisse([M@Vector(p) for p in((-.085,0,-.06),(-.10,.01,-.13),(-.085,.015,-.21),(-.11,.005,-.27))]),.003,6,"NOIR")
con=O["CONSOLE_LAT_G"];pc=O["PAROI_POSTE"]
# --- poste
for s,g in(("G",1),("D",-1)):
    cs=O["CONSOLE_LAT_"+s]
    r=ray(cs,(10.60,.93*g,.4),(0,0,-1));z=r[0].z;print("dessus console",s,round(z,3))
    # boite de masque a oxygene : deux volets, languettes rouges, voyant
    bm=bmesh.new();M=Matrix.Translation(Vector((10.58,.93*g,z)))
    boite(bm,M,(0,0,.032),(.21,.17,.07),"PANNEAU",.006)
    for q in(-1,1): boite(bm,M,(q*.051,0,.070),(.096,.150,.008),"PLASTIQUE",.002);boite(bm,M,(q*.016,-.03*g,.079),(.022,.036,.014),"ROUGE",.003)
    tour(bm,M@Matrix.Translation(Vector((.068,.05*g,.074))),[(.014,0),(.014,.006),(.011,.006),(.010,.004),(0,.004)],18,["METAL","METAL","NOIR","JAUNE"])
    boite(bm,M,(-.06,.05*g,.076),(.05,.018,.003),"GRAVURE")
    tube(bm,lisse([M@Vector(p) for p in((-.105,.03*g,.03),(-.14,.04*g,.035),(-.155,.07*g,.0),(-.17,.10*g,-.03))]),.008,8,"NOIR")
    fin(bm,"MASQUE_OXYGENE_"+s,"CK_STRUCTURE")
    # casque accroche a la paroi, derriere le siege
    r=ray(pc,(10.47,.3*g,.26),(0,g,0));p=r[0];bm=bmesh.new()
    tube(bm,lisse([p+Vector((0,.01*g,.012)),p+Vector((0,-.05*g,.012)),p+Vector((0,-.065*g,.03))]),.007,8,"METAL")
    boite(bm,rep(p,r[1],(0,0,1)),(0,0,.003),(.06,.04,.01),"PANNEAU",.003)
    casque(bm,Matrix.Translation(p+Vector((0,-.045*g,-.072)))@Matrix.Rotation(0 if g>0 else pi,4,'Z'))
    fin(bm,"CASQUE_"+s,"CK_STRUCTURE")
    # liseuse sur col de cygne au rebord de vitre
    rb=O["REBORD_VITRE_"+s];r=ray(rb,(11.05,1.02*g,.8),(0,0,-1));bm=bmesh.new()
    if r:
        p=r[0];tour(bm,Matrix.Translation(p),[(.018,-.004),(.018,.008),(.010,.012),(0,.012)],18,"NOIR")
        P=lisse([p+Vector((0,0,.008)),p+Vector((0,0,.08)),p+Vector((.015,-.02*g,.14)),p+Vector((.04,-.06*g,.165)),p+Vector((.06,-.10*g,.15))]);tube(bm,P,.0045,8,"NOIR")
        d=Vector((.25,-.35*g,-.9)).normalized();tour(bm,rep(P[-1]-d*.008,d,(1,0,0)),[(0,0),(.009,0),(.012,.02),(.017,.045),(.015,.045),(.012,.036),(0,.036)],16,["NOIR","NOIR","NOIR","METAL","METAL","LUMIERE"])
        fin(bm,"LISEUSE_"+s,"CK_STRUCTURE")
    # haut-parleur de plafond et bouche d'air
    d=Vector((-.0,.55*g,.83)).normalized();r=ray(pc,(10.62,.15*g,.4),d)
    if r:
        n=r[1] if r[1].dot(d)<0 else -r[1];M=rep(r[0],n,(1,0,0));bm=bmesh.new()
        boite(bm,M,(0,0,.003),(.15,.15,.010),"PANNEAU",.003)
        for i in range(-3,4):
            for j in range(-3,4):
                if i*i+j*j<=10: tour(bm,M@Matrix.Translation(Vector((i*.016,j*.016,.0082))),[(.0045,0),(0,.0002)],8,"NOIR")
        for i in(-1,1):
            for j in(-1,1): tour(bm,M@Matrix.Translation(Vector((i*.065,j*.065,.008))),[(.004,0),(.004,.0012),(0,.0014)],10,"METAL")
        fin(bm,"HAUT_PARLEUR_"+s,"CK_STRUCTURE")
# cloison derriere les pilotes : extincteur, hache, torche, fusibles
X=10.285;bm=bmesh.new()
M=Matrix.Translation(Vector((X+.055,.44,-.62)));tour(bm,M,[(0,0),(.045,0),(.05,.008),(.05,.25),(.042,.285),(.018,.30),(.016,.32),(0,.32)],28,["ROUGE"]*5+["METAL"]*2)
boite(bm,M,(.0,0,.335),(.028,.05,.03),"NOIR",.004);boite(bm,M,(.045,0,.355),(.09,.016,.008),"NOIR",.002);tube(bm,lisse([M@Vector(p) for p in((.0,.03,.335),(.02,.062,.31),(.02,.064,.22),(.01,.06,.17))]),.006,8,"NOIR")
for z in(.07,.2): tour(bm,M@Matrix.Translation(Vector((0,0,z))),[(.0502,0),(.0525,0),(.0525,.018),(.0502,.018)],28,"METAL");boite(bm,M,(-.045,0,z+.009),(.03,.05,.018),"METAL")
boite(bm,M,(.0508,0,.13),(.002,.03,.07),"GRAVURE");fin(bm,"EXTINCTEUR_POSTE","CK_STRUCTURE")
bm=bmesh.new();M=Matrix.Translation(Vector((X+.02,-.42,-.60)))
tube(bm,[M@Vector((0,0,0)),M@Vector((0,0,.13))],.013,12,"NOIR");tube(bm,[M@Vector((0,0,.13)),M@Vector((0,0,.36))],.009,12,"METAL")
boite(bm,M,(0,-.03,.345),(.012,.07,.05),"ROUGE",.003);boite(bm,M,(0,.03,.35),(.01,.055,.016),"ROUGE",.002)
for z in(.10,.27): boite(bm,M,(-.008,0,z),(.03,.04,.014),"NOIR",.002)
M=Matrix.Translation(Vector((X+.028,-.53,-.56)));tour(bm,M,[(0,0),(.016,0),(.016,.15),(.024,.17),(.024,.205),(.020,.205),(.018,.197),(0,.197)],20,["JAUNE","JAUNE","JAUNE","NOIR","NOIR","METAL","LUMIERE"])
for z in(.03,.12): boite(bm,M,(-.014,0,z),(.028,.04,.012),"NOIR",.002)
fin(bm,"HACHE_TORCHE_POSTE","CK_STRUCTURE")
bm=bmesh.new();M=rep((X,.45,.12),(1,0,0),(0,1,0));boite(bm,M,(0,0,.004),(.24,.34,.012),"PANNEAU",.003)
for j in range(7):
    boite(bm,M,(0,.147-j*.048+.018,.0105),(.2,.002,.001),"GRAVURE")
    for i in range(8): tour(bm,M@Matrix.Translation(Vector((-.091+i*.026,.14-j*.047,.010))),[(.0075,0),(.0075,.003),(.0052,.003),(.0052,.011),(.0042,.012),(0,.012)],12,["METAL","METAL","NOIR","NOIR","GRAVURE"])
for i in(-1,1):
    for j in(-1,1): tour(bm,M@Matrix.Translation(Vector((i*.111,j*.161,.010))),[(.005,0),(.005,.0015),(0,.0017)],10,"METAL")
fin(bm,"DISJONCTEURS_POSTE","CK_STRUCTURE")
