# etape 3, 2026-12-24T14:02:30.524Z
import bpy,bmesh,math
from math import sin,cos,pi,radians
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
def frep(o,t,yaw=0):
    a=radians(t);s,c=sin(a),cos(a);M=Matrix(((0,s,-c),(-1,0,0),(0,c,s))).to_4x4();return Matrix.Translation(o)@Matrix.Rotation(radians(yaw),4,'Z')@M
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
def tube(bm,P,rr,s,mi,ax=None,ap=1.):
    an=[];u=Vector(ax) if ax else None
    for i,p in enumerate(P):
        d=(P[min(i+1,len(P)-1)]-P[max(i-1,0)]).normalized()
        if u is None: u=d.orthogonal().normalized()
        u=(u-d*u.dot(d)).normalized();c=d.cross(u);r=rr[i] if isinstance(rr,list) else rr;an.append([bm.verts.new(p+(u*cos(2*pi*k/s)*ap+c*sin(2*pi*k/s))*r) for k in range(s)])
    for i in range(len(P)-1):
        for k in range(s): f=bm.faces.new((an[i][k],an[i][(k+1)%s],an[i+1][(k+1)%s],an[i+1][k]));f.material_index=mi;f.smooth=True
    for q in(an[0],an[-1]): bm.faces.new(q).material_index=mi
def mail(bm,nom,mats,a=.6):
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<a
    m=D.meshes.new(nom);bm.to_mesh(m);bm.free()
    for q in mats: m.materials.append(q)
    return m
# ---- volants
hx,hz=11.60,.02
for l,s in(("G",1),("D",-1)):
    y=s*.53;o=O["CK_VOLANT_"+l];org=Vector((hx,y,hz));bm=bmesh.new();H=rep((hx+.025,y,hz),(-1,0,0),(0,0,1))
    tour(bm,H,[(0,0),(.041,0),(.046,.005),(.0465,.012),(.0465,.036),(.0450,.043),(.0405,.0485),(.0395,.0490),(.0395,.0515),(.0375,.0530),(.0335,.0530),(.0325,.0518),(.0300,.0518),(.0290,.0530),(.012,.0545),(0,.0548)],56,[1,1,1,1,1,1,1,3,3,3,3,2,2,2,2])
    for i in range(3): tour(bm,H@Matrix.Rotation(2*pi*i/3+.5,4,'Z')@T(.0355,0,.0528),[(.0016,0),(.0014,.0007),(.0006,.0007),(.0005,.0001),(0,.0001)],12,[3,3,1,1])
    for q in(1,-1):
        P=lisse([(hx,y+q*.030,hz-.004),(hx,y+q*.075,hz-.022),(hx-.002,y+q*.118,hz-.020),(hx-.006,y+q*.143,hz+.018),(hx-.010,y+q*.146,hz+.066),(hx-.012,y+q*.138,hz+.104),(hx-.012,y+q*.129,hz+.126)],9);n=len(P)-1;rr=[]
        for i in range(len(P)):
            t=i/n*6;k=[.018,.0185,.0175,.0162,.0170,.0178,.0165];j=min(int(t),5);rr.append(k[j]+(k[j+1]-k[j])*(t-j))
        tube(bm,P,rr,24,2,(1,0,0),1.12)
        B=T(hx-.0165,y+q*.129,hz+.116)@Matrix.Rotation(-q*.30,4,'X');boite(bm,B,(0,0,0),(.041,.044,.062),1,.0125,6)
        F=B@rep((-.0205,0,0),(-1,0,0),(0,0,1))
        boite(bm,F,(0,0,.0002),(.050,.033,.0022),0,.0010,2)
        for u,v in((-.0215,.013),(.0215,-.013)): tour(bm,F@T(u,v,.0012),[(.0018,0),(.0016,.0006),(.0005,.0006),(.0004,.0001),(0,.0001)],12,[3,3,1,1])
        boite(bm,B,(.0215,0,-.004),(.007,.013,.026),2,.003,3)
    for nm,q,dy,dz,r in(("PA_COUPURE",s,-.004,.128,.0074),("TRIM",s,.006,.108,.0084),("ALTERNAT",-s,.0,.118,.0066),("SYNC",-s,.004,.100,.0066)):
        c=Vector((hx-.0372,y+q*(.128+dy),hz+dz));tour(bm,rep(c,(-1,0,0),(0,0,1)),[(r,-.002),(r,.0022),(r-.0005,.0028),(r-.0011,.0028),(r-.0013,.0006),(0,.0006)],28,[3,3,3,1,1])
        b=O["CK_VOLANT_%s_%s"%(l,nm)];t=bmesh.new();L=rep((0,0,0),(-1,0,0),(0,0,1))
        if nm=="TRIM":
            tour(t,L,[(.0066,-.004),(.0066,.0010),(.0058,.0020),(0,.0022)],28,2)
            for k in range(-2,3): boite(t,L,(k*.0022,0,.0026),(.0011,.0080,.0018),2,.0003,1)
            boite(t,L,(0,0,.0033),(.0007,.0066,.0010),4)
        elif nm=="PA_COUPURE": tour(t,L,[(.0058,-.004),(.0058,.0030),(.0053,.0040),(.0045,.0043),(.0030,.0036),(0,.0033)],28,8)
        else:
            tour(t,L,[(.0050,-.004),(.0050,.0026),(.0045,.0035),(.0034,.0038),(.0020,.0034),(0,.0033)],28,2);tour(t,L,[(.0014,.0034),(.0012,.0038),(0,.0038)],14,4)
        b.data=mail(t,"VOLANT_%s_%s"%(l,nm),b.data.materials[:])
    bm.transform(Matrix.Translation(-org));o.data=mail(bm,"CK_VOLANT_"+l,o.data.materials[:])
# ---- embases de tous les basculeurs
FF={"PYLONE":frep((11.29,0,-.285),83.4),"PLAFOND":frep((11.515,0,.9375),-70.4),"LAT_G":frep((11.815,.815,.115),10,37),"LAT_D":frep((11.815,-.815,.115),10,-37)}
sans=("BALISE_SECOURS","HYD_COUPURE","LARGAGE_CARB","MASQUES_LARGAGE","STAB_COUPURE_G","STAB_COUPURE_D","LAT_G_HAUT_PARLEUR","LAT_D_HAUT_PARLEUR","LAT_G_MICRO_MASQUE","LAT_D_MICRO_MASQUE");bm=bmesh.new();k=0
for o in O:
    if "genre" in o.keys() and o["genre"]=="TOG" and o.type=="MESH":
        f=o.data.name.replace("BT_TOG_","").replace("_CACHE","");M=FF[f].copy();M.translation=o.matrix_world.translation
        tour(bm,M,[(.0080,.0038),(.0080,.0045),(.0076,.0048),(.0060,.0048)],28,3)
        if o.name[3:] in sans: tour(bm,M,[(.0070,.0046),(.0070,.0068),(.0064,.0073),(.0050,.0073)],6,3,False);k+=1
        tour(bm,M,[(.0059,.0060),(.0059,.0084),(.0056,.0088),(.0052,.0088),(.0049,.0076),(0,.0072)],24,[3,3,3,1,1])
MB=O["PYLONE_CENTRAL"].data.materials[:]
if O.get("EMBASES_BASCULEURS"): O.remove(O["EMBASES_BASCULEURS"])
e=O.new("EMBASES_BASCULEURS",mail(bm,"EMBASES_BASCULEURS",MB));D.collections["CK_STRUCTURE"].objects.link(e);print("ecrous ajoutes",k)
# hauteur de la surface sous les basculeurs
for n,p in(("CK_STAB_COUPURE_G","PYLONE_CENTRAL"),("CK_LARGAGE_CARB","PANNEAU_SUPERIEUR")):
    P=O[p];TB=BVHTree.FromPolygons([P.matrix_world@v.co for v in P.data.vertices],[q.vertices for q in P.data.polygons]);M=FF["PYLONE" if "STAB" in n else "PLAFOND"];z=M.to_3x3()@Vector((0,0,1));x=M.to_3x3()@Vector((.0095,0,0));c=O[n].matrix_world.translation+x
    h=TB.ray_cast(c+z*.05,-z);print(n,"surface a",round(.05-h[3],4) if h[0] else None)
# ---- hache, torche et pinces
o=O["HACHE_TORCHE_POSTE"];mats=o.data.materials[:];K={q.name[4:]:i for i,q in enumerate(mats)};print(K)
X=10.285;bm=bmesh.new();A=T(X+.026,-.42,-.60)
z0=[(0,0),(.012,.001),(.0148,.006),(.0148,.014)]
for i in range(9): z0+=[(.0148,.020+i*.015),(.0135,.023+i*.015),(.0135,.027+i*.015),(.0148,.030+i*.015)]
tour(bm,A,z0+[(.0148,.160),(.0125,.166),(.0092,.167)],28,K["NOIR"])
tour(bm,A,[(.0092,.160),(.0092,.392),(.0080,.396),(0,.396)],24,K["METAL"])
tour(bm,A,[(.0092,.318),(.0128,.319),(.0135,.322),(.0135,.384),(.0128,.387),(.0092,.388)],28,K["ROUGE"])
nz=12
for st in([(-.010,.326,.380,.0085,0),(-.026,.324,.381,.0060,0),(-.046,.318,.385,.0045,.001),(-.066,.309,.392,.0032,.003),(-.080,.302,.397,.0022,.006),(-.091,.299,.400,.0002,.008)],[(.010,.334,.374,.0085,0),(.028,.337,.371,.0070,0),(.050,.342,.366,.0052,0),(.072,.347,.360,.0032,0),(.090,.3515,.3545,.0008,0)]):
    g=-1 if st[0][0]<0 else 1;R=[]
    for y,a,b,h,ga in st:
        r=[]
        for sx in(1,-1):
            for i in range(nz+1):
                t=i/nz if sx>0 else 1-i/nz;q=max(0,1-(2*t-1)**2);r.append(bm.verts.new(A@Vector((sx*h*(.35+.65*q**.35 if h>.001 else 1),y+g*ga*q,a+(b-a)*t))))
        R.append(r)
    n=len(R[0])
    for j in range(len(R)-1):
        for i in range(n): f=bm.faces.new((R[j][i],R[j][(i+1)%n],R[j+1][(i+1)%n],R[j+1][i]));f.material_index=K["METAL"] if j>=len(R)-2 else K["ROUGE"];f.smooth=True
    bm.faces.new(R[-1]).material_index=K["METAL"]
def pince(M,r,z,h=.016):
    n=22;R=[]
    for i in range(n+1):
        a=radians(52+256*i/n);u=Vector((cos(a),sin(a),0))
        R.append([bm.verts.new(M@(u*q+Vector((0,0,z+k)))) for q,k in((r+.0004,-h/2),(r+.0028,-h/2),(r+.0028,h/2),(r+.0004,h/2))])
    for i in range(n):
        for k in range(4): f=bm.faces.new((R[i][k],R[i][(k+1)%4],R[i+1][(k+1)%4],R[i+1][k]));f.material_index=K["METAL"];f.smooth=k in(1,3)
    for q in(R[0],R[-1]): bm.faces.new(q).material_index=K["METAL"]
    for s in(-1,1): tour(bm,M@T((r+.0035)*cos(radians(52)),s*(r+.0035)*sin(radians(52)),z-h/2),[(0,0),(.0030,0),(.0030,h),(0,h)],12,K["NOIR"])
    dx=M.translation.x-X;boite(bm,M,(-(r+dx)/2-.0004,0,z),(max(.003,dx-r),.018,h*.9),K["NOIR"],.001);boite(bm,M,(-dx+.0015,0,z),(.003,.058,.022),K["NOIR"],.0012)
    for s in(-1,1): tour(bm,rep(M@Vector((-dx+.003,s*.022,z)),(1,0,0),(0,1,0)),[(.0034,-.0005),(.0032,.0010),(.0010,.0012),(.0008,.0003),(0,.0003)],14,[K["METAL"]]*2+[K["NOIR"]]*2)
pince(A,.0150,.085);pince(A,.0094,.255)
B=T(X+.030,-.545,-.56);tour(bm,B,[(0,0),(.013,0),(.016,.003),(.016,.012),(.0150,.013),(.0150,.015),(.016,.016),(.016,.138),(.0175,.141),(.0175,.146),(.0165,.149),(.0165,.153),(.0235,.170),(.0245,.173),(.0245,.200),(.0232,.205),(.0208,.205),(.0195,.199),(.0120,.190),(0,.188)],36,[K["JAUNE"]]*8+[K["NOIR"]]*8+[K["METAL"]]*2+[K["LUMIERE"]])
for i in range(20): boite(bm,B@Matrix.Rotation(2*pi*i/20,4,'Z'),(.0245,0,.1865),(.0014,.0030,.020),K["NOIR"],.0004,1)
tour(bm,rep(B@Vector((.0155,0,.120)),(1,0,0),(0,0,1)),[(.0070,-.001),(.0070,.0014),(.0060,.0022),(0,.0024)],20,K["NOIR"])
pince(B,.0162,.035);pince(B,.0162,.100)
o.data=mail(bm,"HACHE_TORCHE_POSTE",mats)
# ---- tablettes : pied a cote du porte-gobelet
for l,s in(("G",1),("D",-1)):
    F=frep((11.40,s*.945,.150),14,s*74);con=O["CONSOLE_LAT_"+l];TC=BVHTree.FromPolygons([con.matrix_world@v.co for v in con.data.vertices],[p.vertices for p in con.data.polygons]);bd=9;a=0
    for i in range(-60,61):
        ec=abs((F@Vector((i*.002,-.035,-.045))).x-11.311)
        if ec<bd: bd=ec;a=i*.002
    J=F@Vector((a,-.035,-.045));h=TC.ray_cast(J,Vector((0,0,-1)));p=h[0];t=O["TABLETTE_"+l];bm=bmesh.new();boite(bm,F,(0,0,-.0075),(.262,.200,.015),2,.0055,4);boite(bm,F,(a*.6,0,-.0162),(.150,.110,.004),1,.0015)
    tour(bm,F@T(-.123,0,.0002),[(.0038,-.001),(.0038,.0004),(.0030,.0007),(0,.0005)],20,3)
    for k in(-.03,.0,.03): boite(bm,F,(.1312,k,-.0075),(.0020,.018,.006),3,.0008)
    Z=Matrix.Translation(p);H=J.z-p.z;tour(bm,Z,[(.032,-.001),(.032,.006),(.029,.009),(.016,.011),(.013,.016),(.0085,.020),(.0085,H-.012),(.0110,H-.010),(.0110,H-.002),(.0085,H),(0,H)],36,[1,1,1,1,1,3,2,2,2,2])
    for i in range(4): tour(bm,Z@Matrix.Rotation(pi/4+pi/2*i,4,'Z')@T(.0235,0,.0088),[(.0028,0),(.0028,.0018),(0,.0018)],12,3)
    A2=F@Vector((a,-.035,-.018));tour(bm,rep(J,A2-J,(0,0,1)),[(0,-.012),(.008,-.010),(.0125,-.003),(.0125,.003),(.008,.010),(.0065,.013),(.0065,(A2-J).length-.006),(.018,(A2-J).length-.004),(.018,(A2-J).length+.002)],28,[1,1,1,1,3,3,1,1])
    t.data=mail(bm,"TABLETTE_"+l,t.data.materials[:]);print(l,"pied",[round(x,3) for x in p],round(a,3),round(bd,3))
bpy.ops.wm.save_mainfile()
