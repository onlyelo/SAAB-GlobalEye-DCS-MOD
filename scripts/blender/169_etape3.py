# etape 3, 2026-12-24T14:08:24.422Z
import bpy,bmesh,math
from math import sin,cos,pi,radians
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
LM=["INT_SANGLE","INT_METAL","INT_ROUGE","INT_NOIR","INT_CUIR","INT_GRAVURE"]
SAN,MET,ROU,NOI,CUI,GRA=range(6)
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
def rrect(a,b,r,n=4):
    R=[]
    for cx,cy,t in((a-r,b-r,0),(r-a,b-r,90),(r-a,r-b,180),(a-r,r-b,270)):
        for i in range(n+1): w=radians(t+90*i/n);R.append((cx+r*cos(w),cy+r*sin(w)))
    return R
def loft(bm,A,mi,f0=None,f1=None,ferme=False):
    V=[[bm.verts.new(p) for p in q] for q in A];n=len(V[0]);K=len(V)
    for k in range(K if ferme else K-1):
        for i in range(n): f=bm.faces.new((V[k][i],V[k][(i+1)%n],V[(k+1)%K][(i+1)%n],V[(k+1)%K][i]));f.material_index=mi[k] if isinstance(mi,list) else mi;f.smooth=True
    for q,m in((V[0],f0),(V[-1],f1)):
        if m is not None: bm.faces.new(q).material_index=m
def cadre(bm,M,S,mi,f0=None,f1=None): loft(bm,[[M@Vector((x,y,h)) for x,y in rrect(a,b,r)] for a,b,r,h in S],mi,f0,f1)
def anneau(bm,M,a,b,r,e,h,mi):
    # boucle rectangulaire percee : a,b demi-dimensions exterieures, e largeur du metal, h epaisseur
    S=[(a,b,r,-h/2+.0006),(a-.0006,b-.0006,r,-h/2),(a-e+.0006,b-e+.0006,max(r-e,.0012),-h/2),(a-e,b-e,max(r-e,.0010),-h/2+.0006),(a-e,b-e,max(r-e,.0010),h/2-.0006),(a-e+.0006,b-e+.0006,max(r-e,.0012),h/2),(a-.0006,b-.0006,r,h/2),(a,b,r,h/2-.0006)]
    loft(bm,[[M@Vector((x,y,k)) for x,y in rrect(p,q,s)] for p,q,s,k in S],mi,ferme=True)
def vis(bm,M,r=.0026): tour(bm,M,[(r,-.0006),(r*.94,.0010),(r*.35,.0012),(r*.28,.0004),(0,.0004)],12,[MET,MET,NOI,NOI])
def ilots(bm):
    vu=set();R=[]
    for v0 in bm.verts:
        if v0 in vu: continue
        L=[v0];vu.add(v0);C=[]
        while L:
            v=L.pop();C.append(v)
            for e in v.link_edges:
                w=e.other_vert(v)
                if w not in vu: vu.add(w);L.append(w)
        R.append(C)
    return R
def regul(P,pas):
    n=max(2,round(sum([(b-a).length for a,b in zip(P,P[1:])])/pas));L=[0]
    for a,b in zip(P,P[1:]): L.append(L[-1]+(b-a).length)
    R=[]
    for k in range(n+1):
        t=L[-1]*k/n;i=0
        while i<len(P)-2 and L[i+1]<t: i+=1
        R.append(P[i].lerp(P[i+1],min(1,max(0,(t-L[i])/max(1e-9,L[i+1]-L[i])))))
    return R
def harnais(ob,nom_ceinture,col,pil,cote):
    # repere (u avant, w cote, z haut)
    def W(u,w,z): return Vector((u,w,z)) if pil else Vector((w,u,z))
    c=.548*cote if pil else 4.22;me=ob.data;bm=bmesh.new();bm.from_mesh(me);mw=ob.matrix_world;IL=ilots(bm)
    zt=.470 if pil else .228;uh=(10.68,10.84) if pil else (-.40,-.24);leve=0
    dos=[];ex=set()
    for C in IL:
        q=[mw@v.co for v in C];Z=[p.z for p in q];U=[p.x if pil else p.y for p in q];V=[(p.y if pil else p.x)-c for p in q]
        tete=min(Z)>zt-.03 and len(C)>200;tige=len(C)<30 and max(Z)>zt and min(Z)>zt-.10;bras=min([abs(v) for v in V])>.19 and min(Z)>-.36
        if tete:
            leve=max(0,zt+.020-min(Z))
            if leve>.002:
                for v in C: v.co.z+=leve
            tz=min(Z)+leve
        if tete or tige or bras: ex|={v for v in C}
    bm.to_mesh(me);bm.verts.index_update()
    F=[[v.index for v in f.verts] for f in bm.faces if not any([v in ex for v in f.verts])];TB=BVHTree.FromPolygons([mw@v.co for v in bm.verts],F);bm.free()
    av=W(1,0,0)-W(0,0,0);la=W(0,1,0)-W(0,0,0);Zv=Vector((0,0,1))
    def tir(p,d,lim=9):
        h=TB.ray_cast(p,d,lim);return h[0]
    def colle(p,e):
        h=TB.find_nearest(p);n=h[1];d=(p-h[0]).dot(n)
        return h[0]+n*e if d<e else p
    def chemin(P,e=.004,pas=.013,fixe=1):
        P=regul(P,pas)
        for it in range(5): P=[P[0]]*1+[P[i]*.5+(P[i-1]+P[i+1])*.25 for i in range(1,len(P)-1)]+[P[-1]]
        P=[p if i<fixe else colle(p,e) for i,p in enumerate(P)]
        for it in range(2): P=[P[0]]+[P[i]*.5+(P[i-1]+P[i+1])*.25 for i in range(1,len(P)-1)]+[P[-1]]
        return P
    def normales(P):
        N=[]
        for i,p in enumerate(P):
            d=(P[min(i+1,len(P)-1)]-P[max(i-1,0)]).normalized();n=TB.find_nearest(p)[1].copy();N.append((n-d*n.dot(d)).normalized())
        for it in range(6): N=[N[0]]+[(N[i-1]+N[i]*2+N[i+1]).normalized() for i in range(1,len(N)-1)]+[N[-1]]
        return N
    def sangle(P,N,l,e,m=SAN,cap=True):
        # bords bourreletes et deux lignes de couture en relief
        A=[];x=l/2
        for i,p in enumerate(P):
            d=(P[min(i+1,len(P)-1)]-P[max(i-1,0)]).normalized();b=d.cross(N[i]).normalized();n=b.cross(d)
            if n.dot(N[i])<0: n=-n
            pr=[(-x,.0002),(-x,e*.75),(-x+.0014,e*1.12),(-x+.0042,e),(-x+.0052,e*1.22),(-x+.0062,e),(0,e*.94),(x-.0062,e),(x-.0052,e*1.22),(x-.0042,e),(x-.0014,e*1.12),(x,e*.75),(x,.0002),(0,0)];r=[]
            for k,(v,h) in enumerate(pr):
                q=p+b*v+n*h
                if h<e*.8: q=colle(q,.0006) if (q-TB.find_nearest(q)[0]).length<.02 else q
                r.append(q)
            A.append(r)
        loft(bm2,A,m,m,m)
    bm2=bmesh.new();e=.0021
    # epaulieres : sortie du dossier, dessus, face avant, assise, boucle
    zb0=tir(W(11.075 if pil else -.045,c,zt-.15),-Zv);ub=11.075 if pil else -.045
    Bp=zb0;Bn=TB.find_nearest(zb0)[1];Bn=(Bn+Zv*2).normalized();RB=.030 if pil else .028;BM=rep(Bp+Bn*.003,Bn,av)
    wd=.108 if pil else .098;l1=.044 if pil else .040;FI=[]
    for k in(-1,1):
        w=c+k*wd;zc=zt-.075;f=tir(W(ub+.5,w,zc),-av);r=tir(W(ub-.9,w,zc),av);cen=(f+r)/2;P=[]
        for i in range(25):
            a=radians(205-205*i/24);d=av*cos(a)+Zv*sin(a);h=tir(cen+d*.35,-d)
            if h is not None: P.append(h)
        z=zc-.012;bas=None
        while z>zb0.z-.02:
            t=max(0,(zc-z)/(zc-zb0.z));h=tir(W(ub+.5,c+k*(wd-(wd-.034)*t**1.5),z),-av)
            if h is None: break
            u=(h.x if pil else h.y)
            if u>ub-.055: break
            P.append(h);z-=.012
        fin=BM@Vector((-RB-.004,k*.020,.0045));u0=(P[-1].x if pil else P[-1].y);w0=(P[-1].y if pil else P[-1].x);uf=fin.x if pil else fin.y;wf=fin.y if pil else fin.x
        for i in range(1,4):
            t=i/4;h=tir(W(u0+(uf-u0)*t,w0+(wf-w0)*t,zb0.z+.10),-Zv)
            if h is not None: P.append(h)
        P.append(fin);P=chemin(P);N=normales(P);sangle(P,N,l1,e);FI.append((P,N))
        # gaine d'epaule matelassee
        S=[0]
        for a,b in zip(P,P[1:]): S.append(S[-1]+(b-a).length)
        d0=S[-1]*.30;d1=S[-1]*.55;ix=[i for i in range(len(P)) if d0<=S[i]<=d1];A=[]
        for j,i in enumerate(ix):
            d=(P[min(i+1,len(P)-1)]-P[i-1]).normalized();b=d.cross(N[i]).normalized();n=b.cross(d);n=n if n.dot(N[i])>0 else -n;g=1 if 0<j<len(ix)-1 else .82
            A.append([P[i]+b*x+n*(y+.0032) for x,y in rrect((l1/2+.0085)*(1 if g==1 else .95),.0062*g,.0055*g,4)])
        loft(bm2,A,CUI,CUI,CUI)
        for j in(ix[1],ix[-2]):
            d=(P[j+1]-P[j-1]).normalized();Q=rep(P[j]+N[j]*.0092,N[j],d);boite(bm2,Q,(0,0,0),(.0026,l1+.006,.0010),NOI,.0003,1)
        # boucle de reglage et brin libre
        j=min(range(len(P)),key=[abs(s_-S[-1]*.68) for s_ in S].index) if False else [i for i in range(len(P)) if S[i]>=S[-1]*.66][0]
        d=(P[j+1]-P[j-1]).normalized();Q=rep(P[j]+N[j]*.0045,N[j],d);anneau(bm2,Q,.0165,l1/2+.0065,.004,.0046,.0036,MET);tour(bm2,Q@rep((0,-l1/2-.003,.0012),(0,1,0),(1,0,0)),[(0,0),(.0026,0),(.0026,l1+.006),(0,l1+.006)],14,MET);boite(bm2,Q,(-.017,0,.0022),(.010,l1*.5,.0026),NOI,.0010,2)
        ib=[i for i in range(len(P)) if S[j]-.004<=S[i]<=S[j]+.075];PL=[P[i]+N[i]*(.0026+.0016*min(1,m_/2)) for m_,i in enumerate(ib)];sangle(PL,[N[i] for i in ib],l1*.96,e*.9)
        q=PL[-1];boite(bm2,rep(q+N[ib[-1]]*.0012,N[ib[-1]],(PL[-1]-PL[-2])),(-.004,0,0),(.012,l1*.98,.0050),NOI,.0014,2)
        # sortie d'enrouleur derriere le dossier
        d=(P[1]-P[0]).normalized();h=TB.find_nearest(P[0]);G=rep(h[0],h[1],Zv);cadre(bm2,G@T(-.010,0,0),[(.022,l1/2+.013,.006,-.003),(.022,l1/2+.013,.006,.010),(.019,l1/2+.010,.005,.013)],NOI,None,NOI)
        for v in(-1,1): vis(bm2,G@T(-.024,v*(l1/2+.004),.013))
    # sangles ventrales, issues de la jonction assise/dossier
    for k in(-1,1):
        P=[];wl=.180 if pil else .175
        for i in range(12):
            t=i/11;u=ub-(.085 if pil else .070)+.085*t*(1 if pil else .82);h=tir(W(u,c+k*(wl-(wl-RB*.9)*t),zb0.z+.13),-Zv)
            if h is not None and h.z<zb0.z+.075: P.append(h)
        P=[P[0]-av*.045-Zv*.016]+P;P.append(BM@Vector((-.006,k*(RB+.004),.0045)));P=chemin(P);N=normales(P);sangle(P,N,l1*1.04,e)
        S=[0]
        for a,b in zip(P,P[1:]): S.append(S[-1]+(b-a).length)
        j=[i for i in range(len(P)) if S[i]>=S[-1]*.62][0];d=(P[j+1]-P[j-1]).normalized();Q=rep(P[j]+N[j]*.0045,N[j],d);anneau(bm2,Q,.0165,l1/2+.0072,.004,.0046,.0036,MET);tour(bm2,Q@rep((0,-l1/2-.003,.0012),(0,1,0),(1,0,0)),[(0,0),(.0026,0),(.0026,l1+.006),(0,l1+.006)],14,MET)
        ib=[i for i in range(len(P)) if S[j]-.06<=S[i]<=S[j]+.004];PL=[P[i]+N[i]*.0040 for i in ib];sangle(PL,[N[i] for i in ib],l1,e*.9)
    # sangle d'entrejambe et passage dans l'assise
    P=[BM@Vector((RB+.004,0,.0045))]
    for i in range(1,8):
        h=tir(W(ub+RB+.004+(.095 if pil else .080)*i/7,c,zb0.z+.12),-Zv)
        if h is not None: P.append(h)
    P=chemin(P);N=normales(P);sangle(P,N,l1*.95,e);G=rep(P[-1],N[-1],av);cadre(bm2,G,[(.013,l1/2+.011,.006,-.004),(.013,l1/2+.011,.006,.0040),(.0112,l1/2+.0092,.005,.0058),(.0058,l1/2+.0030,.003,.0058),(.0052,l1/2+.0022,.0025,.0024)],NOI,None,NOI)
    # boucle centrale : corps, cinq languettes, poignee tournante
    tour(bm2,BM,[(0,0),(RB-.002,0),(RB,.002),(RB,.0095),(RB-.0015,.0112),(RB-.005,.0120),(RB-.006,.0114),(0,.0114)],40,[NOI,NOI,MET,MET,MET,NOI,NOI])
    for x,y in((-RB-.001,-.020),(-RB-.001,.020),(-.006,-RB-.001),(-.006,RB+.001),(RB+.001,0)):
        an=math.atan2(y,x) if abs(x)<RB or y==0 else (pi if x<0 else 0);Q=BM@T(x,y,.0062)@Matrix.Rotation(an,4,'Z');la_=l1*.62 if x<-RB+.002 else l1+.006;boite(bm2,Q,(-.002,0,0),(.022,la_*.62,.0030),MET,.0009,2);anneau(bm2,Q@T(.011,0,0),.0085,la_/2,.003,.0035,.0034,MET)
    R0=RB-.0075;V=[]
    for h,g in((.0112,1),(.0170,1),(.0190,.93),(.0194,.84)): V.append([BM@Vector((R0*g*(1-.10*(.5+.5*cos(3*t_)))*cos(t_),R0*g*(1-.10*(.5+.5*cos(3*t_)))*sin(t_),h)) for t_ in [2*pi*i/48 for i in range(48)]])
    loft(bm2,V,ROU,None,ROU)
    for i in range(3): Q=BM@Matrix.Rotation(2*pi*i/3+pi/3,4,'Z');boite(bm2,Q,(R0*.52,0,.0205),(R0*.72,.0052,.0042),ROU,.0016,2)
    tour(bm2,BM@T(0,0,.0194),[(.0052,-.001),(.0052,.0022),(.0044,.0030),(0,.0032)],20,MET)
    bmesh.ops.recalc_face_normals(bm2,faces=bm2.faces)
    for ed in bm2.edges: ed.smooth=len(ed.link_faces)==2 and ed.calc_face_angle(3)<.75
    m=D.meshes.new(nom_ceinture);bm2.to_mesh(m);bm2.free()
    for q in LM: m.materials.append(D.materials[q])
    print(nom_ceinture,len(m.polygons),"appui-tete leve",round(leve,3),"boucle",[round(x,3) for x in Bp]);return m
for s,g in(("G",1),("D",-1)):
    o=O["CEINTURE_PILOTE_"+s];o.data=harnais(O["SIEGE_PILOTE_"+s],"CEINTURE_PILOTE_"+s,"CK_SIEGES",True,g)
m=harnais(O["CB_FAUTEUIL_1"],"CB_CEINTURE","CB_CONSOLES",False,1)
for i in range(5): O["CB_CEINTURE_"+str(i+1)].data=m
bpy.context.view_layer.update()
