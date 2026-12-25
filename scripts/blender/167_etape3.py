# etape 3, 2026-12-24T14:06:20.595Z
import bpy,bmesh,math
from math import sin,cos,pi,radians
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
LM=["INT_PANNEAU","INT_NOIR","INT_METAL","INT_ROUGE","INT_JAUNE","INT_CUIR","INT_PLASTIQUE","INT_GRAVURE","INT_VERRE","INT_PARE_SOLEIL","INT_BOUTON"]
PAN,NOI,MET,ROU,JAU,CUI,PLA,GRA,VER,PSO,BOU=range(11)
def rep(p,n,av):
    n=Vector(n).normalized();a=Vector(av);a=(a-n*a.dot(n)).normalized();b=n.cross(a);M=Matrix((a,b,n)).transposed().to_4x4();M.translation=Vector(p);return M
def T(x,y,z): return Matrix.Translation(Vector((x,y,z)))
def tour(bm,M,pr,s,mi,lis=True):
    an=[]
    for r,h in pr: an.append([bm.verts.new(M@Vector((r*cos(2*pi*(i+.5)/s),r*sin(2*pi*(i+.5)/s),h))) for i in range(s)] if r>1e-6 else [bm.verts.new(M@Vector((0,0,h)))])
    for k in range(len(an)-1):
        A,B=an[k],an[k+1]
        for i in range(s):
            j=(i+1)%s
            f=bm.faces.new((A[0],B[i],B[j])) if len(A)==1 else bm.faces.new((A[i],A[j],B[0])) if len(B)==1 else bm.faces.new((A[i],A[j],B[j],B[i]))
            f.material_index=mi[k] if isinstance(mi,list) else mi;f.smooth=lis
def boite(bm,M,c,d,mi,b=0,seg=2):
    t=bmesh.new();bmesh.ops.create_cube(t,size=1);bmesh.ops.scale(t,vec=d,verts=t.verts)
    if b: bmesh.ops.bevel(t,geom=t.edges[:],offset=b,segments=seg,affect='EDGES',profile=.5)
    for f in t.faces: f.material_index=mi;f.smooth=True
    t.transform(M@Matrix.Translation(Vector(c)));m=D.meshes.new("_t");t.to_mesh(m);t.free();bm.from_mesh(m);D.meshes.remove(m)
def lisse(P,n=6):
    P=[Vector(p) for p in P];R=[]
    for i in range(len(P)-1):
        a,b,c,d=P[max(i-1,0)],P[i],P[i+1],P[min(i+2,len(P)-1)]
        for k in range(n):
            t=k/n;R.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    R.append(P[-1]);return R
def regul(P,pas):
    R=[P[0]];reste=pas
    for a,b in zip(P,P[1:]):
        l=(b-a).length;x=reste
        while x<=l: R.append(a+(b-a)*(x/l));x+=pas
        reste=x-l
    return R
def tube(bm,P,rr,s,mi):
    an=[];u=None
    for i,p in enumerate(P):
        d=(P[min(i+1,len(P)-1)]-P[max(i-1,0)]).normalized()
        if u is None: u=d.orthogonal().normalized()
        u=(u-d*u.dot(d)).normalized();c=d.cross(u);r=rr[i] if isinstance(rr,list) else rr;an.append([bm.verts.new(p+(u*cos(2*pi*k/s)+c*sin(2*pi*k/s))*r) for k in range(s)])
    for i in range(len(P)-1):
        for k in range(s): f=bm.faces.new((an[i][k],an[i][(k+1)%s],an[i+1][(k+1)%s],an[i+1][k]));f.material_index=mi;f.smooth=True
    for q in(an[0],an[-1]): bm.faces.new(q).material_index=mi
def rrect(a,b,r,n=5):
    R=[]
    for cx,cy,t in((a-r,b-r,0),(r-a,b-r,90),(r-a,r-b,180),(a-r,r-b,270)):
        for i in range(n+1): w=radians(t+90*i/n);R.append((cx+r*cos(w),cy+r*sin(w)))
    return R
def loft(bm,A,mi,f0=None,f1=None):
    V=[[bm.verts.new(p) for p in q] for q in A];n=len(V[0])
    for k in range(len(V)-1):
        for i in range(n): f=bm.faces.new((V[k][i],V[k][(i+1)%n],V[k+1][(i+1)%n],V[k+1][i]));f.material_index=mi[k] if isinstance(mi,list) else mi;f.smooth=True
    for q,m in((V[0],f0),(V[-1],f1)):
        if m is not None: bm.faces.new(q).material_index=m
def cadre(bm,M,S,mi,f0=None,f1=None): loft(bm,[[M@Vector((x,y,h)) for x,y in rrect(a,b,r)] for a,b,r,h in S],mi,f0,f1)
def vis(bm,M,r=.0032): tour(bm,M,[(r,-.0006),(r*.94,.0010),(r*.35,.0012),(r*.28,.0004),(0,.0004)],14,[MET,MET,NOI,NOI])
def mail(bm,nom,a=.6):
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<a
    m=D.meshes.new(nom);bm.to_mesh(m);bm.free()
    for q in LM: m.materials.append(D.materials[q])
    return m
def pose(nom,m,col):
    o=O.get(nom)
    if o is None: o=O.new(nom,m);D.collections[col].objects.link(o)
    o.data=m;return o
def bvh(o): return BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[p.vertices for p in o.data.polygons])
PP=bvh(O["PAROI_POSTE"])
def plaf(x,y):
    h=PP.ray_cast(Vector((x,y,.45)),Vector((0,0,1)))
    if h[0] is None: return None,None
    n=h[1] if h[1].z<0 else -h[1];return h[0],n
# ===== projecteur du viseur
Y=.53;bm=bmesh.new();SE=[(10.990,.071,.880,.968,.010),(10.993,.080,.871,.977,.012),(11.004,.085,.866,.983,.014),(11.10,.085,.862,.966,.014),(11.20,.085,.857,.944,.014),(11.30,.083,.850,.914,.013)]
A=[[Vector((x,Y+a*1.,z)) for a,z in [(p,(z0+z1)/2+q) for p,q in rrect(h,(z1-z0)/2,r)]] for x,h,z0,z1,r in SE]
# nez incline vers la glace : face avant penchee
for x0,h,z0,z1,r,pen in((11.350,.080,.846,.900,.012,.012),(11.358,.074,.850,.895,.010,.012)): A.append([Vector((x0+(z-(z0+z1)/2)/(z1-z0)*2*pen,Y+p,z)) for p,z in [(p,(z0+z1)/2+q) for p,q in rrect(h,(z1-z0)/2,r)]])
loft(bm,A,PLA,PLA,PLA)
n=Vector((1,0,-.533)).normalized();F=rep((11.358,Y,.8725),n,(0,1,0))
cadre(bm,F,[(.064,.0205,.006,-.002),(.064,.0205,.006,.0035),(.0625,.019,.005,.0050),(.0575,.0145,.004,.0050),(.0560,.0130,.003,.0008)],[NOI]*4,None,VER)
for a in(-.0605,.0605): vis(bm,F@T(a,0,.0048),.0016)
# flancs : ouies de refroidissement, visserie
for s in(-1,1):
    G=rep((11.115,Y+s*.085,.913),(0,s,0),(1,0,0));cadre(bm,G,[(.066,.0285,.004,-.001),(.066,.0285,.004,.0012),(.064,.0265,.003,.0018),(.0615,.024,.002,.0018),(.0605,.023,.002,.0004)],[PAN]*4,None,NOI)
    for i in range(15): boite(bm,G@Matrix.Translation(Vector((-.056+i*.008,0,.0014)))@Matrix.Rotation(.5,4,'Y'),(0,0,0),(.0052,.045,.0008),PAN,.0002,1)
    for a in(-.0628,.0628):
        for b in(-.0250,.0250): vis(bm,G@T(a,b,.0016),.0016)
    for x,z in((11.215,.885),(11.215,.922),(11.295,.875),(11.295,.899)): vis(bm,rep((x,Y+s*(.0838+(.0012 if x<11.25 else -.0005)),z),(0,s,0),(1,0,0)),.0026)
# capot inferieur demontable et plaque signaletique
e=math.atan2(.866-.850,11.30-11.004);U=rep((11.150,Y,.8592),(-sin(e),0,-cos(e)),(1,0,0));cadre(bm,U,[(.135,.068,.008,-.002),(.135,.068,.008,.0012),(.1338,.0668,.007,.0020)],PAN,None,PAN)
for a in(-.126,0,.126):
    for b in(-.060,.060): vis(bm,U@T(a,b,.0020),.0026)
boite(bm,U,(-.085,0,.0023),(.050,.030,.0008),MET,.0003,1);boite(bm,U,(-.085,.006,.0029),(.040,.0025,.0003),NOI);boite(bm,U,(-.085,-.001,.0029),(.040,.0015,.0003),NOI);boite(bm,U,(-.092,-.008,.0029),(.026,.0015,.0003),NOI)
# suspension : quatre plots fixes au plafond
for x,zt in((11.045,.978),(11.235,.936)):
    for b in(-.055,.055):
        p,nn=plaf(x,Y+b);tube(bm,[Vector((x,Y+b,zt-.006)),Vector((x,Y+b,p.z+.004))],.0075,18,MET);tour(bm,T(x,Y+b,zt-.004),[(.014,0),(.014,.006),(.012,.009),(.0075,.009)],24,NOI)
        tour(bm,rep(p,nn,(1,0,0)),[(.021,-.004),(.021,.003),(.019,.005),(.010,.006),(.0075,.010)],28,PAN)
        for i in range(3): vis(bm,rep(p,nn,(1,0,0))@Matrix.Rotation(2*pi*i/3,4,'Z')@T(.0155,0,.0052),.0020)
# cable d'alimentation
p,nn=plaf(10.93,Y-.02);C0=rep((10.990,Y-.02,.925),(-1,0,0),(0,0,1));tour(bm,C0,[(.013,-.002),(.013,.006),(.0115,.0075),(.0115,.016),(.0085,.020),(.0055,.026)],26,[MET,MET,MET,NOI,NOI])
tube(bm,lisse([(10.970,Y-.02,.925),(10.945,Y-.02,.932),(10.928,Y-.02,.965),tuple(p+Vector((0,0,-.03))),tuple(p+Vector((0,0,.004)))],8),.0050,16,NOI);tour(bm,rep(p,nn,(1,0,0)),[(.014,-.003),(.014,.002),(.010,.004),(.0075,.012),(.0050,.013)],24,NOI)
# chape de la charniere : deux bras et oeilletons autour de l'axe
PV=Vector((11.47,Y,.865))
for s in(-1,1):
    y=Y+s*.0610;a=Vector((11.330,y,.886));b=PV.copy();b.y=y;d=b-a;L=d.length;R=rep((a+b)/2,(0,1,0),d);boite(bm,R,(0,0,0),(L-.018,.020,.011),PLA,.003,3)
    tour(bm,rep((b.x,y-.0055,b.z),(0,1,0),(1,0,0)),[(.0085,.001),(.0085,0),(.0150,0),(.0160,.001),(.0160,.010),(.0150,.011),(.0085,.011),(.0085,.010)],32,[MET,MET,PLA,PLA,PLA,MET,MET])
boite(bm,rep((11.402,Y,.8755),(-.149,0,-1),(1,0,0)),(0,0,0),(.018,.124,.009),PLA,.003,3)
pose("PROJECTEUR_VISEUR",mail(bm,"PROJECTEUR_VISEUR"),"CK_PLAFOND")
# ===== pare-soleil : sur le cote exterieur, hors du projecteur
for l,s in(("G",1),("D",-1)):
    yb=.850
    while plaf(11.43,s*yb)[0] is None or plaf(11.29,s*yb)[0] is None: yb-=.005
    P1,n1=plaf(11.43,s*.660);P2,n2=plaf(11.43,s*yb);C1=(plaf(11.29,s*.660)[0]+plaf(11.29,s*yb)[0])/2;mi_=(P1+P2)/2
    a=(P2-P1).normalized();b=(C1-mi_);b=(b-a*b.dot(a)).normalized();nn=a.cross(b)
    if nn.z>0: a=-a;nn=a.cross(b)
    c=mi_+nn*.026;M=Matrix((a,b,nn)).transposed().to_4x4();L=(P2-P1).length/2;w=L-.016;bm=bmesh.new()
    # ecran teinte cerclé
    cadre(bm,M@T(0,.070,0),[(w-.003,.055,.012,-.0012),(w-.003,.055,.012,.0012)],PSO,PSO,PSO)
    cadre(bm,M@T(0,.070,0),[(w-.0042,.0538,.011,-.0022),(w,.058,.015,-.0022),(w+.0006,.0586,.0156,0),(w,.058,.015,.0022),(w-.0042,.0538,.011,.0022)],NOI)
    tube(bm,[M@Vector((-L-.004,0,0)),M@Vector((L+.004,0,0))],.0040,18,MET)
    for q in(-1,1):
        N=M@T(q*w*.55,0,0);boite(bm,N,(0,.010,0),(.026,.028,.0095),NOI,.003,3);vis(bm,N@T(0,.017,.0048),.0026)
        tour(bm,N@Matrix.Rotation(pi/2,4,'Y')@T(0,0,-.013),[(.0042,0),(.0072,.0005),(.0078,.002),(.0078,.024),(.0072,.0255),(.0042,.026)],22,NOI)
    boite(bm,M,(0,.1295,0),(.034,.010,.006),NOI,.0025,3)
    bm.transform(Matrix.Translation(-c));o=O["CK_PARE_SOLEIL_"+l];o.data=mail(bm,"CK_PARE_SOLEIL_"+l);o.location=c;o["axe"]=[a.x,a.y,a.z];o["deg"]=95.
    bm=bmesh.new()
    for q in(-1,1):
        pt=M@Vector((q*(L-.001),0,0));h=PP.ray_cast(pt,-nn);pc=h[0];hn=h[1] if h[1].dot(nn)>0 else -h[1];S=rep(pc,hn,a)
        cadre(bm,S,[(.013,.020,.004,-.004),(.013,.020,.004,.0025),(.012,.019,.003,.0035)],PAN,None,PAN)
        for v in(-.014,.014): vis(bm,S@T(0,v,.0035),.0024)
        H=(pt-pc).length;boite(bm,rep((pt+pc)/2,nn,a),(0,0,0),(.0075,.014,H),NOI,.002,2)
        tour(bm,rep(pt-a*.0045,a,nn),[(.0042,0),(.0088,0),(.0096,.001),(.0096,.008),(.0088,.009),(.0042,.009)],26,NOI)
    pose("SUPPORT_PARE_SOLEIL_"+l,mail(bm,"SUPPORT_PARE_SOLEIL_"+l),"CK_PLAFOND");print(l,"pare-soleil",round(yb,3),[round(k,3) for k in c],[round(k,2) for k in a],round(2*w,3))
# ===== casques-micro
def casque(bm,M):
    def bande(P,w,e,mi,out=0):
        A=[]
        for i,p in enumerate(P):
            d=(P[min(i+1,len(P)-1)]-P[max(i-1,0)]).normalized();n=Vector((-d.y,d.x,0));A.append([M@(p+n*(y+out)+Vector((0,0,x))) for x,y in rrect(w/2,e/2,min(w,e)*.45,3)])
        loft(bm,A,mi,mi,mi)
    def arc(a0,a1,r,n): return [Vector((r*cos(radians(a0+(a1-a0)*i/n)),-.088+(r+.005)*sin(radians(a0+(a1-a0)*i/n)),0)) for i in range(n+1)]
    bande(arc(-6,186,.081,40),.016,.0022,MET);bande(arc(24,156,.081,34),.034,.0125,CUI,.0016);bande(arc(27,153,.0815,30),.028,.004,PLA,-.0072)
    for s in(-1,1):
        boite(bm,M,(s*.0815,-.103,0),(.0065,.036,.021),PLA,.0022,3);vis(bm,M@rep((s*.0848,-.097,0),(s,0,0),(0,1,0)),.0028)
        for i in range(4): boite(bm,M,(s*.0852,-.106-i*.0035,0),(.001,.0012,.012),NOI)
        tube(bm,[M@Vector((s*.0815,-.152+.0425*sin(pi*i/20),.0425*cos(pi*i/20))) for i in range(21)],.0028,12,MET)
        for q in(-1,1): tour(bm,M@rep((s*.0815,-.152,q*.030),(0,0,q),(0,1,0)),[(.0045,0),(.0045,.0145),(.0058,.0145),(.0058,.0170),(.0048,.0180),(0,.0180)],16,[PLA,MET,MET,MET,MET])
        N=M@rep((s*.0700,-.152,0),(s,0,0),(0,1,0))@Matrix.Diagonal(Vector((1.2,1,1,1)))
        tour(bm,N,[(0,-.013),(.017,-.013),(.0185,-.018),(.0225,-.0245),(.0280,-.0260),(.0330,-.0225),(.0345,-.016),(.0335,-.009),(.0310,-.006),(.0300,-.004),(.0318,-.003),(.0330,0),(.0330,.010),(.0310,.0165),(.0265,.0205),(.0205,.0220),(.0200,.0210),(.0150,.0212),(0,.0222)],36,[NOI]+[CUI]*8+[NOI]+[PLA]*6+[NOI,NOI])
    # perche : rotule sur l'oreillette, flexible, micro
    tour(bm,M@rep((-.0905,-.152,0),(-1,0,0),(0,1,0)),[(.0125,-.003),(.0125,.005),(.0110,.0070),(.0045,.0075),(0,.0075)],24,[NOI,NOI,MET,MET]);boite(bm,M@T(-.0945,-.158,.012)@Matrix.Rotation(-.45,4,'X'),(0,0,0),(.0085,.013,.024),NOI,.003,3)
    P=regul(lisse([(-.0945,-.160,.016),(-.0955,-.172,.036),(-.088,-.193,.054),(-.066,-.210,.062),(-.040,-.217,.062)],10),.0022);tube(bm,[M@p for p in P],[.0030 if i%2 else .0025 for i in range(len(P))],10,MET)
    d=(P[-1]-P[-3]).normalized();tour(bm,M@rep(P[-1]-d*.004,d,(0,1,0)),[(0,0),(.0042,0),(.0050,.003),(.0050,.008),(.0088,.011),(.0100,.016),(.0100,.026),(.0085,.031),(.0045,.034),(0,.0345)],20,[NOI]*3+[CUI]*6)
    tour(bm,M@rep((-.074,-.186,0),(0,-1,0),(1,0,0)),[(.0062,-.004),(.0062,.003),(.0050,.005),(.0046,.018),(.0030,.020)],16,NOI)
    return M@Vector((-.074,-.204,0))
def prise(bm,J):
    # boitier jack : z vers la piece, x = vers le bas ; renvoie les deux entrees
    cadre(bm,J,[(.018,.028,.004,-.004),(.018,.028,.004,.018),(.0165,.0265,.003,.0205)],PAN,None,PAN);R=[]
    for q in(-1,1):
        vis(bm,J@T(-.0125,q*.0225,.0205),.0020);E=J@rep((.018,q*.0125,.0085),(1,0,0),(0,1,0));tour(bm,E,[(.0070,-.001),(.0070,.0015),(.0060,.0025),(.0042,.0025)],20,MET)
        tour(bm,E,[(.0030,0),(.0030,.004),(.0056,.0045),(.0060,.006),(.0060,.022),(.0050,.024),(.0030,.034),(.0020,.036)],18,[MET,NOI,ROU if q>0 else NOI,NOI,NOI,NOI,NOI]);R.append(E@Vector((0,0,.034)))
    return R
def cordon(bm,P0,PM,R,dn):
    # tronc commun, repartiteur moule, deux brins jusqu'aux fiches
    P=lisse([P0]+PM,10);tube(bm,P,.0026,12,NOI);y=P[-1];d=(P[-1]-P[-3]).normalized();tour(bm,rep(y-d*.006,d,dn),[(.0026,0),(.0050,.002),(.0062,.008),(.0062,.018),(.0045,.022),(0,.0225)],16,NOI)
    for r in R:
        q=y+d*.014;tube(bm,lisse([q,q+d*.018+(r-q)*.12,r+dn*.030+(q-r)*.12,r+dn*.012,r],8),.0019,10,NOI)
for l,s in(("G",1),("D",-1)):
    TC=bvh(O["CONSOLE_LAT_"+l]);h=PP.ray_cast(Vector((10.47,.3*s,.26)),Vector((0,s,0)));p=h[0];n=h[1] if h[1].y*s<0 else -h[1];bm=bmesh.new();S=rep(p,n,(0,0,1))
    cadre(bm,S,[(.030,.018,.005,-.004),(.030,.018,.005,.0035),(.0285,.0165,.004,.005)],PAN,None,PAN)
    for q in(-.022,.022): vis(bm,S@T(q,0,.005),.0030)
    M=Matrix(((1,0,0,p.x),(0,0,-s,p.y-s*.052),(0,1,0,p.z-.002),(0,0,0,1)))
    yk=-.0115;P=lisse([p+Vector((0,.004*s,yk)),p+Vector((0,-.03*s,yk)),p+Vector((0,-.066*s,yk)),p+Vector((0,-.080*s,yk+.005)),p+Vector((0,-.085*s,yk+.020))],8);tube(bm,P,.0052,16,MET);tour(bm,rep(P[-1],P[-1]-P[-2],(1,0,0)),[(.0052,-.002),(.0066,0),(.0066,.004),(.004,.0065),(0,.007)],16,NOI)
    # l'arceau repose sur le crochet
    M=Matrix.Translation(Vector((0,0,yk+.0052+.0110)))@M;b0=casque(bm,M)
    h=PP.ray_cast(Vector((10.605,.3*s,.085)),Vector((0,s,0)));n=h[1] if h[1].y*s<0 else -h[1];R=prise(bm,rep(h[0],n,(0,0,-1)));zc=TC.ray_cast(Vector((10.5,1.13*s,.3)),Vector((0,0,-1)))[0].z+.0030
    yy=b0.y;cordon(bm,b0,[Vector((b0.x,yy,b0.z-.03)),Vector((b0.x+.012,yy-.004*s,zc+.008)),Vector((b0.x+.045,yy-.012*s,zc)),Vector((b0.x+.10,yy-.006*s,zc)),Vector((b0.x+.150,yy+.012*s,zc))],R,Vector((0,0,-1)))
    pose("CASQUE_"+l,mail(bm,"CASQUE_"+l),"CK_STRUCTURE")
    # boite de masque
    z=TC.ray_cast(Vector((10.60,.93*s,.4)),Vector((0,0,-1)))[0].z;bm=bmesh.new();M=T(10.58,.93*s,z)
    cadre(bm,M,[(.112,.092,.008,-.002),(.112,.092,.008,.004),(.110,.090,.007,.005),(.104,.084,.007,.005),(.104,.084,.007,.062),(.102,.082,.006,.064)],[PAN]*5,None,NOI)
    for q in(-1,1):
        cadre(bm,M@T(q*.0508,0,0),[(.0500,.0815,.005,.0630),(.0500,.0815,.005,.0685),(.0485,.0800,.004,.0700)],PLA,None,PLA)
        cadre(bm,M@T(q*.017,-.030*s,0),[(.0125,.019,.004,.069),(.0125,.019,.004,.0745),(.0110,.0175,.003,.0770)],ROU,None,ROU);boite(bm,M,(q*.017,-.030*s,.0772),(.012,.003,.0012),GRA)
        for v in(-.055,0,.055): tour(bm,M@rep((q*.1035,v-.011,.0655),(0,1,0),(0,0,1)),[(0,0),(.0034,0),(.0034,.022),(0,.022)],14,MET)
        for v in(-.0875,.0875): vis(bm,M@T(q*.1075,v,.0045),.0026)
    tour(bm,M@T(.068,.050*s,.070),[(.015,-.001),(.015,.004),(.0135,.0055),(.0115,.0055),(.0110,.0035),(0,.0030)],28,[MET,MET,MET,NOI,JAU]);boite(bm,M,(-.056,.050*s,.0704),(.054,.020,.0010),GRA,.0003,1)
    # tuyau annele : raccord coude sur la boite, embase vissee sur la console
    q0=Vector((.070,.0835*s,.042));tour(bm,M@rep(q0,(0,s,0),(0,0,1)),[(.0155,-.002),(.0155,.003),(.0125,.005),(.0125,.012),(.0115,.013),(.0115,.016)],24,[MET,MET,PAN,MET,NOI])
    P=regul(lisse([tuple(q0+Vector((0,.012*s,0))),(.070,.112*s,.047),(.070,.140*s,.045),(.070,.1575*s,.028),(.070,.160*s,.010)],14),.0021);tube(bm,[M@v for v in P],[.0104 if i%2 else .0086 for i in range(len(P))],18,NOI)
    tour(bm,M@T(.070,.160*s,0),[(.0205,-.002),(.0205,.003),(.0190,.0045),(.0130,.0045),(.0130,.011),(.0118,.0135)],28,[MET,MET,MET,PAN,NOI])
    for i in range(4): vis(bm,M@T(.070,.160*s,.0045)@Matrix.Rotation(pi/4+pi/2*i,4,'Z')@T(.0165,0,0),.0021)
    pose("MASQUE_OXYGENE_"+l,mail(bm,"MASQUE_OXYGENE_"+l),"CK_STRUCTURE")
# casque des operateurs, pose a plat sur le bureau
bm=bmesh.new();M=Matrix(((1,0,0,3.90),(0,-1,0,.362),(0,0,1,-.133+.0450),(0,0,0,1)))
b0=casque(bm,M);R=prise(bm,rep((3.800,.7262,-.092),(0,-1,0),(0,0,-1)))
zc=-.1302;cordon(bm,b0,[Vector((b0.x,b0.y+.03,-.102)),Vector((b0.x-.008,b0.y+.065,zc)),Vector((b0.x+.01,b0.y+.095,zc)),Vector((b0.x-.012,b0.y+.118,zc))],R,Vector((0,-.55,-.35)).normalized())
m=mail(bm,"CB_CASQUE")
for i in range(5): O["CB_CASQUE_"+str(i+1)].data=m
print("polys casque",len(m.polygons));bpy.ops.wm.save_mainfile()
