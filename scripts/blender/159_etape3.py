# etape 3, 2026-12-24T12:47:09.627Z
import bpy,bmesh,math
from math import sin,cos,pi
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects;MT=D.materials
def bv(o): return BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[p.vertices for p in o.data.polygons])
def rep(p,n,av):
    n=Vector(n).normalized();a=Vector(av);a=(a-n*a.dot(n)).normalized();b=n.cross(a);M=Matrix((a,b,n)).transposed().to_4x4();M.translation=p;return M
def tour(bm,M,pr,s,mi,lis=True):
    an=[]
    for r,h in pr: an.append([bm.verts.new(M@Vector((r*cos(2*pi*(i+.5)/s),r*sin(2*pi*(i+.5)/s),h))) for i in range(s)] if r>1e-6 else [bm.verts.new(M@Vector((0,0,h)))])
    for k in range(len(an)-1):
        A,B=an[k],an[k+1]
        for i in range(s):
            j=(i+1)%s
            f=bm.faces.new((A[0],B[i],B[j])) if len(A)==1 else bm.faces.new((A[i],A[j],B[0])) if len(B)==1 else bm.faces.new((A[i],A[j],B[j],B[i]))
            f.material_index=mi[k] if isinstance(mi,list) else mi;f.smooth=lis
def fin(bm,nom,mats,col,Mw=None):
    o=O.get(nom);ex={}
    if o is not None:
        ex={k:o[k] for k in o.keys()};O.remove(o,do_unlink=True)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<.6
    if Mw is not None: bm.transform(Mw.inverted())
    me=D.meshes.new(nom);bm.to_mesh(me);bm.free()
    for m in mats: me.materials.append(MT[m])
    o=O.new(nom,me);D.collections[col].objects.link(o)
    if Mw is not None: o.matrix_world=Mw
    for k,v in ex.items(): o[k]=v
    return o
# ---------- EVS : vitre plate affleurante
E=bv(O["EVS"]);V=[O["EVS_VITRE"].data.vertices[i].co.copy() for i in range(12)];n=Vector((.968,0,.2515)).normalized()
c=sum(V,Vector())/12;ec=[]
for v in V:
    h=E.ray_cast(v.lerp(c,.1)+n*.1,-n);ec.append(((v.lerp(c,.1)-h[0]).dot(n)) if h[0] else None)
print("vitre au-dessus de la face",[None if x is None else round(x,4) for x in ec])
d0=max(x for x in ec if x is not None)
bm=bmesh.new()
def an(f,h): return [bm.verts.new(c+(v-c)*f+n*(h-d0)) for v in V]
R=[an(1.0,-.004),an(1.0,.0016),an(.965,.0026),an(.915,.0026),an(.90,.0012)]
for k in range(4):
    for i in range(12): f=bm.faces.new((R[k][i],R[k][(i+1)%12],R[k+1][(i+1)%12],R[k+1][i]));f.material_index=0
bm.faces.new(R[4]).material_index=1
fin(bm,"EVS_VITRE",["GE_NOIR","GE_VERRE_OPTIQUE"],"CAPTEURS")
# ---------- sondes
PE=[bv(O[k]) for k in("CABINE_PILOTAGE","FUSELAGE_AV","NEZ_RADOME")]
def peau(p,n):
    b=None
    for t in PE:
        h=t.ray_cast(p+n*.25,-n,.5)
        if h[0] and (b is None or h[3]<b[2]): b=(h[0],h[1],h[3])
    return b
def plaque(bm,M,a,b,e,nv,rv,mi,s=48):
    N=M.col[2].to_3d();Z=[]
    for q,h in((1,-.003),(1,e*.6),(.965,e),(.6,e),(.3,e)):
        Z.append([bm.verts.new(peau(M@Vector((a*q*cos(2*pi*i/s),b*q*sin(2*pi*i/s),0)),N)[0]+N*h) for i in range(s)])
    for A,B in zip(Z,Z[1:]):
        for i in range(s): f=bm.faces.new((A[i],A[(i+1)%s],B[(i+1)%s],B[i]));f.material_index=mi;f.smooth=True
    bm.faces.new(Z[-1]).material_index=mi
    for i in range(nv):
        t=2*pi*(i+.5)/nv;p=peau(M@Vector((a*.82*cos(t),b*.82*sin(t),0)),N)[0]+N*(e-.0002);tour(bm,rep(p,N,(1,0,0)),[(rv,0),(rv*.85,.0009),(rv*.35,.0009),(rv*.3,.0002),(0,.0002)],12,[mi,mi,1,1])
def aile(bm,M,st,mi,s=12):
    # st : (hauteur, avance du bord d'attaque, corde, epaisseur)
    P=[]
    for i in range(s+1):
        x=(1-cos(pi*i/s))/2;P.append((x,5*(.2969*x**.5-.126*x-.3516*x*x+.2843*x**3-.1036*x**4)))
    ct=[(x,y) for x,y in P]+[(x,-y) for x,y in reversed(P[1:-1])];Z=[]
    for h,x0,c,e in st: Z.append([bm.verts.new(M@Vector((x0-c*x,e*y,h))) for x,y in ct])
    m=len(ct)
    for A,B in zip(Z,Z[1:]):
        for i in range(m): f=bm.faces.new((A[i],A[(i+1)%m],B[(i+1)%m],B[i]));f.material_index=mi;f.smooth=True
    bm.faces.new(Z[-1]).material_index=mi
for l in("G","D"):
    for nn in("PITOT_"+l+"1","PITOT_"+l+"2"):
        o=O[nn];p=o.matrix_world.translation.copy();h=peau(p,Vector((0,1 if l=="G" else -1,0)));N=h[1] if h[1].y*(1 if l=="G" else -1)>0 else -h[1];M=rep(h[0],N,(1,0,0))
        bm=bmesh.new();plaque(bm,M,.070,.042,.0022,8,.0032,0)
        aile(bm,M,[(-.004,.050,.096,.030),(.004,.046,.086,.021),(.016,.047,.078,.0165),(.045,.062,.070,.0145),(.080,.080,.064,.0135),(.100,.092,.066,.0135)],0)
        T=rep(M@Vector((.045,0,.104)),M.col[0].to_3d(),N)
        tour(bm,T,[(0,-.062),(.0035,-.059),(.0075,-.046),(.0110,-.024),(.0128,.004),(.0128,.094),(.0122,.098),(.0100,.112),(.0098,.200),(.0104,.201),(.0104,.207),(.0098,.208),(.0092,.232),(.0072,.2365),(.0058,.2365),(.0052,.232),(.0048,.19),(0,.19)],28,[0]*15+[1,1])
        for z in(.128,.140):
            for i in range(4):
                a=pi/4+pi/2*i;d=T.to_3x3()@Vector((cos(a),sin(a),0));tour(bm,rep(T@Vector((.0098*cos(a),.0098*sin(a),z)),d,(1,0,0)),[(.0014,-.001),(.0014,.00025),(0,.00025)],10,1)
        fin(bm,nn,["GE_METAL_BRUT","GE_NOIR"],"SONDES")
    # girouette d'incidence : platine fixe + ailette mobile
    o=O["GIROUETTE_AOA_"+l];Mw=o.matrix_world.copy();p=Mw.translation.copy();h=peau(p,Vector((0,1 if l=="G" else -1,0)));N=h[1] if h[1].y*(1 if l=="G" else -1)>0 else -h[1]
    ax=Vector(o["axe"]);print(nn,"axe",[round(x,3) for x in ax],"normale",[round(x,3) for x in N],"pivot-peau",round((p-h[0]).length,4))
    N=ax.normalized() if ax.normalized().dot(N)>0 else -ax.normalized();q=peau(p,N);M=rep(q[0],N,(1,0,0))
    bm=bmesh.new();plaque(bm,M,.048,.048,.0024,8,.0030,0);tour(bm,M,[(.026,-.002),(.026,.0045),(.0245,.0060),(.0185,.0060),(.0180,.0035),(0,.0035)],36,[0,0,0,1,1]);fin(bm,"GIROUETTE_BASE_"+l,["GE_METAL_BRUT","GE_NOIR"],"SONDES")
    bm=bmesh.new();tour(bm,M,[(.0172,.0030),(.0172,.0085),(.0160,.0100),(.0095,.0125),(.0080,.0160),(.0078,.024),(.0060,.026),(0,.026)],32,0)
    aile(bm,M,[(.012,.016,.050,.0095),(.022,.014,.058,.0085),(.055,-.004,.056,.0070),(.090,-.024,.050,.0056),(.0935,-.029,.042,.0035)],0)
    tour(bm,rep(M@Vector((.004,0,.018)),M.col[0].to_3d(),N),[(.0055,0),(.0055,.018),(.0045,.024),(.002,.027),(0,.0275)],16,0)
    fin(bm,"GIROUETTE_AOA_"+l,["GE_METAL_BRUT","GE_NOIR"],"SONDES",Mw)
    # sonde de temperature totale
    o=O["SONDE_TEMP_"+l];p=o.matrix_world.translation.copy();h=peau(p,Vector((0,1 if l=="G" else -1,0)));N=h[1] if h[1].y*(1 if l=="G" else -1)>0 else -h[1];M=rep(h[0],N,(1,0,0))
    bm=bmesh.new();plaque(bm,M,.052,.034,.0022,6,.0030,0);aile(bm,M,[(-.004,.034,.066,.030),(.004,.030,.058,.022),(.014,.028,.050,.018),(.056,.024,.044,.018)],0)
    T=rep(M@Vector((-.002,0,.070)),M.col[0].to_3d(),N);tour(bm,T,[(.0135,-.036),(.0160,-.036),(.0180,-.010),(.0184,.020),(.0172,.038),(.0156,.0415),(.0140,.0395),(.0130,.030),(.0128,.004),(0,.004)],32,[0,0,0,0,0,0,0,1,1])
    tour(bm,T,[(.0136,-.0355),(.0125,-.028),(0,-.028)],32,1);tour(bm,T,[(.0035,.004),(.0035,.026),(.0025,.029),(0,.0295)],14,0)
    for i in range(3): tour(bm,rep(T@Vector((-.0182,0,-.004+.009*i)),-N,(1,0,0)),[(.0016,-.001),(.0016,.0002),(0,.0002)],10,1)
    fin(bm,"SONDE_TEMP_"+l,["GE_METAL_BRUT","GE_NOIR"],"SONDES")
