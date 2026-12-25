# consoles et train avant, 2026-12-24T15:47:20.519Z
import bpy,bmesh,math
from mathutils import Vector,Matrix,Quaternion
D=bpy.data;O=D.objects;V=Vector
P=V((11.9,0,-1.2));A=V((.0833,0,-.99652)).normalized();F=V((.99652,0,.0833)).normalized();S=V((0,1,0))
def L(r,u,v): return P+A*r+F*u+S*v
for n,s in(("GE_ROUGE","INT_ROUGE"),("GE_JAUNE","INT_JAUNE")):
    if n not in D.materials: D.materials[s].copy().name=n
MT=["GE_BLANC","GE_NOIR","GE_METAL_BRUT","GE_ROUGE","GE_JAUNE","GE_CHROME","GE_REFLECTEUR","GE_PHARE","GE_VERRE_PHARE"]
ECH={"GE_BLANC":.6,"GE_NOIR":.5,"GE_METAL_BRUT":.5,"GE_ROUGE":.04,"GE_JAUNE":.04,"GE_CHROME":.1,"GE_REFLECTEUR":.1,"GE_PHARE":.06,"GE_VERRE_PHARE":.06}
def base(ax):
    ax=ax.normalized();t=V((0,1,0)) if abs(ax.y)<.9 else V((1,0,0));x=t.cross(ax).normalized();return x,ax.cross(x)
def tour(bm,o,ax,prof,m=0,n=24,capot=True):
    ax=ax.normalized();x,y=base(ax);R=[]
    for t,r in prof:
        if r<1e-6: R.append([bm.verts.new(o+ax*t)])
        else: R.append([bm.verts.new(o+ax*t+(x*math.cos(2*math.pi*i/n)+y*math.sin(2*math.pi*i/n))*r) for i in range(n)])
    for a,b in zip(R,R[1:]):
        for i in range(n):
            j=(i+1)%n
            if len(a)==1 and len(b)==1: continue
            f=bm.faces.new((a[0],b[j],b[i])) if len(a)==1 else bm.faces.new((a[i],a[j],b[0])) if len(b)==1 else bm.faces.new((a[i],a[j],b[j],b[i]))
            f.material_index=m
    if capot:
        if len(R[0])>1: bm.faces.new(R[0][::-1]).material_index=m
        if len(R[-1])>1: bm.faces.new(R[-1]).material_index=m
def cyl(bm,a,b,r,m=0,n=16,ch=.002):
    l=(b-a).length;ch=min(ch,r*.4,l*.3);tour(bm,a,b-a,[(0,r-ch),(ch,r),(l-ch,r),(l,r-ch)],m,n)
def boite(bm,c,X,Y,Z,dx,dy,dz,m=0,ch=.0025):
    X,Y,Z=X.normalized(),Y.normalized(),Z.normalized();g=bmesh.ops.create_cube(bm,size=1)["verts"]
    for q in g: q.co=c+X*q.co.x*dx+Y*q.co.y*dy+Z*q.co.z*dz
    fs={f for q in g for f in q.link_faces};bmesh.ops.recalc_face_normals(bm,faces=list(fs))
    for f in fs: f.material_index=m
    if ch: 
        r=bmesh.ops.bevel(bm,geom=list({e for f in fs for e in f.edges}),offset=min(ch,.3*min(dx,dy,dz)),segments=1,affect="EDGES",profile=.5)
        for f in r["faces"]: f.material_index=m
def tuyau(bm,pts,r,m=1,n=8,k=5):
    Q=[]
    for i in range(len(pts)-1):
        a,b,c,d=pts[max(0,i-1)],pts[i],pts[i+1],pts[min(len(pts)-1,i+2)]
        for j in range(k):
            t=j/k;Q.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    Q.append(pts[-1]);x,y=base(Q[1]-Q[0]);R=[]
    for i,q in enumerate(Q):
        t=(Q[min(i+1,len(Q)-1)]-Q[max(i-1,0)]).normalized();x=(x-t*x.dot(t)).normalized();y=t.cross(x)
        R.append([bm.verts.new(q+(x*math.cos(2*math.pi*h/n)+y*math.sin(2*math.pi*h/n))*r) for h in range(n)])
    for a,b in zip(R,R[1:]):
        for h in range(n): bm.faces.new((a[h],a[(h+1)%n],b[(h+1)%n],b[h])).material_index=m
    bm.faces.new(R[0][::-1]).material_index=m;bm.faces.new(R[-1]).material_index=m
def plaque(bm,o,X,Y,cont,trous,ep,m=0,ch=.002):
    X=X.normalized();Y=Y.normalized();N=X.cross(Y);cu=D.curves.new("tmp","CURVE");cu.dimensions="2D";cu.fill_mode="BOTH";cu.extrude=ep/2-ch;cu.bevel_depth=ch;cu.bevel_resolution=0
    for t in [cont]+[([(a+r*math.cos(i*math.pi/8),b+r*math.sin(i*math.pi/8)) for i in range(16)]) if len(z)==3 and isinstance(z[2],float) else z for z in trous for (a,b,r) in [z if len(z)==3 and isinstance(z[2],float) else (0,0,0.)]]:
        s=cu.splines.new("POLY");s.points.add(len(t)-1);s.use_cyclic_u=True
        for p,(a,b) in zip(s.points,t): p.co=(a,b,0,1)
    ob=O.new("tmp",cu);bpy.context.scene.collection.objects.link(ob);dg=bpy.context.evaluated_depsgraph_get();me=D.meshes.new_from_object(ob.evaluated_get(dg));vs=[bm.verts.new(o+X*v.co.x+Y*v.co.y+N*v.co.z) for v in me.vertices]
    for p in me.polygons:
        try: bm.faces.new([vs[i] for i in p.vertices]).material_index=m
        except ValueError: pass
    O.remove(ob);D.curves.remove(cu);D.meshes.remove(me)
def etiq(bm,c,X,Y,l,h,m=3):
    X=X.normalized();Y=Y.normalized();N=X.cross(Y)
    for dl,dn,mm in((.004,.0006,0),(0,.0012,m)):
        q=[bm.verts.new(c+X*a*(l+dl)/2+Y*b*(h+dl)/2+N*dn) for a,b in((-1,-1),(1,-1),(1,1),(-1,1))];bm.faces.new(q).material_index=mm
def poser(n,bm,parent=None,loc=None,col="TRAIN",props=None,garde=False):
    o=O.get(n)
    if o is None:
        o=O.new(n,D.meshes.new(n));D.collections[col].objects.link(o)
        if parent: o.parent=O[parent];o.matrix_parent_inverse=Matrix();bpy.context.view_layer.update();o.location=O[parent].matrix_world.inverted()@loc
        else: o.location=loc
        bpy.context.view_layer.update()
    me=o.data;bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-6);bm.normal_update();I=o.matrix_world.inverted();bm.transform(I)
    uv=bm.loops.layers.uv.verify()
    for f in bm.faces:
        f.smooth=True;e=ECH[MT[f.material_index]];a=[abs(q) for q in f.normal];ax=a.index(max(a))
        for l in f.loops: q=l.vert.co;l[uv].uv=(q.y/e,q.z/e) if ax==0 else (-q.x/e,q.z/e) if ax==1 else (-q.x/e,q.y/e)
    us=sorted({f.material_index for f in bm.faces});
    for f in bm.faces: f.material_index=us.index(f.material_index)
    me.materials.clear()
    for i in us: me.materials.append(D.materials[MT[i]])
    bm.to_mesh(me);bm.free();me.update();me.set_sharp_from_angle(angle=math.radians(38))
    for k,v in (props or {}).items(): o[k]=v
    return o
N=bmesh.new
# ---------- jambe
bm=N()
tour(bm,P,A,[(-.056,.045),(-.052,.060),(-.03,.078),(.055,.080),(.062,.073),(.20,.071),(.205,.078),(.235,.078),(.24,.071),(.40,.069),(.405,.079),(.425,.079),(.43,.070),(.52,.071),(.527,.083),(.632,.083),(.64,.072),(.70,.070),(.705,.076),(.725,.076),(.73,.070),(.788,.070),(.790,.080),(.7995,.080)],0,32)
cyl(bm,L(0,0,-.235),L(0,0,.235),.040,0,20)
for s in(1,-1):
    cyl(bm,L(0,0,.190*s),L(0,0,.224*s),.055,0,20);cyl(bm,L(0,0,.2241*s),L(0,0,.2300*s),.030,2,6)
    plaque(bm,L(.0,-.02,.097*s),A,F,[(-.02,-.04),(.24,-.012),(.262,.010),(.262,.034),(.03,.060),(-.02,.06)],[(.06,.012,.013),(.12,.014,.010),(.17,.016,.008)],.016)
    boite(bm,L(.33,.0,.077*s),A,F,S,.17,.062,.020);boite(bm,L(.33,.0,.0885*s),A,F,S,.115,.026,.006,1,.001)
    for a in(-.07,.07): cyl(bm,L(.33+a,.018,.086*s),L(.33+a,.018,.092*s),.005,2,6);cyl(bm,L(.33+a,-.018,.086*s),L(.33+a,-.018,.092*s),.005,2,6)
    # support et bras de phare
    boite(bm,L(.742,.066,.040*s),F,S,A,.030,.050,.026);cyl(bm,L(.742,.070,.03*s),L(.742,.070,.082*s),.010,0,12)
cyl(bm,L(.576,.050,-.125),L(.576,.050,.125),.027,0,20)
for s in(1,-1): cyl(bm,L(.576,.050,.1251*s),L(.576,.050,.133*s),.016,2,6)
boite(bm,L(.576,.045,0),F,S,A,.085,.075,.085)
# contre-verrouillage : deux ressorts et patte
for s in(1,-1):
    tour(bm,L(.44,.074,.030*s),A,[(i*.0045,.0085 if i%2 else .0062) for i in range(20)],2,10);cyl(bm,L(.41,.074,.030*s),L(.445,.074,.030*s),.004,2,8);cyl(bm,L(.525,.074,.030*s),L(.55,.070,.030*s),.004,2,8)
boite(bm,L(.408,.076,0),F,S,A,.022,.085,.012)
# plateaux de direction (fixes) et fut inferieur
def plat(r,ep):
    c=[(-.098*math.cos(t),.098*math.sin(t)) for t in [math.radians(-75+15*i) for i in range(11)]]
    c=[(-.095*math.cos(math.radians(q)),.095*math.sin(math.radians(q))) for q in range(80,-81,-16)]
    plaque(bm,L(r,0,0),F,S,c+[(.06,-.122),(.135,-.128),(.15,-.112),(.15,-.050),(.10,-.030),(.10,.030),(.15,.050),(.15,.112),(.135,.128),(.06,.122)],[],ep)
plat(.806,.012);plat(.962,.012)
for s in(1,-1):
    for u in(.075,.135): cyl(bm,L(.797,u,.105*s),L(.973,u,.105*s),.0065,2,6)
tour(bm,L(.968,0,0),A,[(0,.066),(.006,.0625),(.075,.0605),(.078,.066),(.094,.066),(.098,.060)],0,32)
for i in range(16):
    t=i*math.pi/8;c=L(1.058,0,0)+(F*math.cos(t)+S*math.sin(t))*.0655;boite(bm,c,F*math.cos(t)+S*math.sin(t),-F*math.sin(t)+S*math.cos(t),A,.007,.011,.018,2,.001)
# verins de direction : deux corps vers l'avant
ra=.884
for s in(1,-1):
    o=L(ra,.050,.084*s);tour(bm,o,F,[(0,.030),(.004,.036),(.050,.036),(.053,.046),(.066,.046),(.069,.0395),(.150,.0395),(.153,.045),(.163,.045),(.166,.0395),(.215,.0395),(.218,.045),(.232,.045),(.235,.036),(.258,.034),(.264,.024)],0,28)
    tour(bm,o+F*.178,F,[(0,.0402),(.001,.0408),(.017,.0408),(.018,.0402)],4,28,False);tour(bm,o+F*.258,F,[(0,.014),(.004,.017),(.016,.017),(.020,.011)],2,6)
    for i in range(8):
        t=i*math.pi/4+.39;d=S*math.cos(t)+A*math.sin(t);cyl(bm,o+F*.230+d*.0395,o+F*.2365+d*.0395,.0035,2,6)
    cyl(bm,o+F*.243-A*.030,o+F*.243-A*.052,.008,2,10);cyl(bm,o+F*.066-A*.040,o+F*.066-A*.056,.007,2,10);cyl(bm,o+F*.243+A*.030,o+F*.243+A*.042,.007,0,10)
    # placards rouges cote exterieur
    q=o+F*.108+S*.0402*s;etiq(bm,q,F*s,-A,.050,.018);etiq(bm,L(.66,.0725,0),S,-A,.034,.022) if s>0 else None
# bloc de distribution et tuyauteries
boite(bm,L(.775,.093,0),F,S,A,.050,.070,.036);boite(bm,L(.775,.120,0),F,S,A,.012,.030,.022,2)
for s in(1,-1):
    cyl(bm,L(.775,.095,.035*s),L(.775,.095,.050*s),.007,2,6)
    tuyau(bm,[L(.775,.095,.048*s),L(.772,.118,.066*s),L(.800,.165,.078*s),L(.828,.225,.084*s),L(.822,.280,.084*s),L(.832,.293,.084*s)],.0050,2,8,4)
    tuyau(bm,[L(.784,.118,.012*s),L(.792,.140,.030*s),L(.815,.128,.075*s),L(.830,.116,.084*s)],.0045,1,8,4)
# faisceaux : rouge (hydraulique) et noir (electrique) sur les deux flancs, colliers et reperes jaunes
def flanc(s,w):
    rr=.0062
    tuyau(bm,[L(.02,-.050,.060*s),L(.12,-.052,.062*s),L(.26,-.054,.058*s),L(.42,-.050,.060*s),L(.52,-.040,.082*s),L(.60,-.030,.087*s),L(.69,-.018,.080*s),L(.745,.020,.083*s),L(.772,.070,.060*s),L(.776,.086,.050*s)],rr,w,8,5)
    tuyau(bm,[L(.02,-.062,.044*s),L(.12,-.064,.046*s),L(.26,-.066,.044*s),L(.42,-.064,.044*s),L(.52,-.062,.062*s),L(.60,-.056,.068*s),L(.68,-.046,.062*s),L(.735,.000,.082*s),L(.742,.045,.088*s),L(.742,.070,.084*s)],.0045,1,8,5)
    tuyau(bm,[L(.02,-.070,.028*s),L(.20,-.072,.026*s),L(.42,-.076,.026*s),L(.56,-.086,.030*s),L(.70,-.078,.028*s),L(.785,-.086,.030*s)],.0070,1,8,5)
    for r in(.09,.225,.47,.665): boite(bm,L(r,-.058,.050*s),F*.7+S*.7*s,F*-.7*s+S*.7,A,.030,.052,.014,2,.0015)
    for r in(.16,.37,.60): cyl(bm,L(r,-.0735,.027*s),L(r+.020,-.0735,.027*s),.0082,4,10)
flanc(1,3);flanc(-1,1)
# boite de jonction arriere, butee de verrou train rentre, etrier
boite(bm,L(.35,-.082,0),F,S,A,.030,.060,.090);boite(bm,L(.35,-.098,0),F,S,A,.004,.046,.072,2,.001)
boite(bm,L(.500,.0,0),F,S,A,.150,.020,.022);cyl(bm,L(.500,-.078,-.026),L(.500,-.078,.026),.010,2,12)
o=poser("JAMBE_AV",bm);print("jambe",len(o.data.polygons))
# ---------- collier tournant
bm=N();tour(bm,L(.816,0,0),A,[(0,.078),(.004,.086),(.030,.086),(.034,.080),(.100,.080),(.104,.088),(.134,.088),(.138,.078)],0,32)
for i in range(20):
    t=math.radians(-66+132*i/19);d=F*math.cos(t)+S*math.sin(t);boite(bm,L(.884,0,0)+d*.0825,d,A,d.cross(A),.008,.060,.007,2,.001)
boite(bm,L(.902,-.092,0),F,S,A,.045,.060,.048);cyl(bm,L(.913,-.102,-.030),L(.913,-.102,.030),.010,2,10)
o=poser("DIRECTION_AV",bm);print("collier",len(o.data.polygons))
