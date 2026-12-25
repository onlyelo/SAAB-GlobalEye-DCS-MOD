# consoles et train avant, 2026-12-24T16:43:50.146Z
import bpy
from mathutils import Vector,Matrix
O=bpy.data.objects;D=bpy.data
for n in("JAMBE_AV","CONTREFICHE_BAS_AV"):
    if n+"_AVANT_FILS" not in D.meshes:
        s=O[n].data.copy();s.name=n+"_AVANT_FILS";s.use_fake_user=True
DZ=.016
def ilots(me):
    adj={}
    for e in me.edges:
        a,b=e.vertices;adj.setdefault(a,[]).append(b);adj.setdefault(b,[]).append(a)
    vu=set();I=[]
    for v in range(len(me.vertices)):
        if v in vu: continue
        p=[v];vu.add(v);g=[]
        while p:
            x=p.pop();g.append(x)
            for y in adj.get(x,[]):
                if y not in vu: vu.add(y);p.append(y)
        I.append(sorted(g))
    return I
def courbe(P,n):
    P=[Vector(p) for p in P];Q=[P[0]*2-P[1]]+P+[P[-1]*2-P[-2]];S=[]
    for i in range(1,len(Q)-2):
        a,b,c,d=Q[i-1],Q[i],Q[i+1],Q[i+2]
        for k in range(40):
            t=k/40;S.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t*t*t))
    S.append(P[-1]);L=[0.]
    for i in range(1,len(S)): L.append(L[-1]+(S[i]-S[i-1]).length)
    R=[];j=0
    for k in range(n):
        s=L[-1]*k/(n-1)
        while j<len(L)-2 and L[j+1]<s: j+=1
        R.append(S[j].lerp(S[j+1],(s-L[j])/max(1e-9,L[j+1]-L[j])))
    return R
def centre(co,g): return sum((co[i] for i in g),Vector())/len(g)
def axe(co,g): return [centre(co,g[k:k+8]) for k in range(0,len(g),8)]
def poser(co,nv,g,N):
    C=axe(co,g);m=len(C);assert m==len(N)
    for k in range(m):
        lo,hi=max(0,k-1),min(m-1,k+1);q=(C[hi]-C[lo]).normalized().rotation_difference((N[hi]-N[lo]).normalized())
        for i in g[k*8:k*8+8]: nv[i]=N[k]+q@(co[i]-C[k])
def pres(co,I,nb,ref,d):
    r=[g for g in I if len(g)==nb and (centre(co,g)-Vector(ref)).length<d];return r
o=O["JAMBE_AV"];me=o.data;M=o.matrix_world.copy();src=D.meshes["JAMBE_AV_AVANT_FILS"];co=[M@v.co for v in src.vertices];nv=[c.copy() for c in co];I=ilots(src)
for s in(1,-1):
    T=[g for g in I if len(g)==168 and co[g[0]].y*s>0 and co[g[0]].z<-1.9];assert len(T)==1
    poser(co,nv,T[0],courbe([(12.064,.0115*s,-1.950),(12.066,.0115*s,-1.932),(12.082,.0115*s,-1.921),(12.104,.0115*s,-1.930),(12.120,.014*s,-1.955),(12.137,.024*s,-1.981),(12.162,.045*s,-1.999),(12.195,.072*s,-2.005),(12.228,.083*s,-1.999),(12.250,.084*s,-1.9955),(12.261,.084*s,-2.000),(12.262,.084*s,-2.009)],21))
    T=[g for g in I if len(g)==104 and co[g[0]].y*s>0 and co[g[0]].x>12.05 and co[g[0]].z<-1.9];assert len(T)==1
    poser(co,nv,T[0],courbe([(12.083,.012*s,-1.971),(12.102,.016*s,-1.974),(12.121,.027*s,-1.987),(12.134,.046*s,-1.9985),(12.143,.068*s,-1.998),(12.147,.082*s,-2.003),(12.147,.084*s,-2.018)],13))
    T=pres(co,I,40,(12.0855,.084*s,-2.0235),.008);assert len(T)==1
    for i in T[0]: nv[i]=co[i]+Vector((.0615,0,0))
    T=pres(co,I,24,(12.059,.0425*s,-1.964),.004);assert len(T)==1
    c=centre(co,T[0]);R=Matrix.Rotation(1.5708,3,'X')
    for i in T[0]: nv[i]=Vector((12.064,.0115*s,-1.9425))+R@(co[i]-c)
    L=[g for g in I if len(g)==368 and co[g[0]].y*s>0];assert len(L)==2
    for g in L:
        C=axe(co,g)
        if C[-1].z<-1.955:
            k0=min(k for k in range(len(C)) if C[k].z<-1.86);m=len(C)-k0
            N=courbe([C[k0],(11.950,.0865*s,-1.915),(11.976,.0885*s,-1.948),(12.004,.0815*s,-1.970),(12.034,.063*s,-1.9775),(12.050,.046*s,-1.9765),(12.053,.032*s,-1.974)],m)
            poser(co,nv,g,C[:k0]+N)
        else:
            for i in g:
                w=min(1.,max(0.,(co[i].x-11.90)/.075));w=w*w*(3-2*w);nv[i]=co[i]+Vector((0,0,DZ*w))
    for nb,ref in((48,(12.032,.056*s,-1.934)),(24,(12.0275,.040*s,-1.934))):
        T=pres(co,I,nb,ref,.010);print("support",nb,len(T))
        for g in T:
            for i in g: nv[i]=co[i]+Vector((0,0,DZ))
Mi=M.inverted()
for i in range(len(nv)): me.vertices[i].co=Mi@nv[i]
me.update()
for c in "GD":
    p=O["PHARE_TRAIN_"+c]
    if "remonte" not in p.keys(): p.matrix_world=Matrix.Translation((0,0,DZ))@p.matrix_world;p["remonte"]=1
# contrefiche : les deux flexibles entrent dans la ferrure au lieu de s'arreter net
o=O["CONTREFICHE_BAS_AV"];me=o.data;M=o.matrix_world.copy();src=D.meshes["CONTREFICHE_BAS_AV_AVANT_FILS"];co=[M@v.co for v in src.vertices];nv=[c.copy() for c in co];I=ilots(src)
J=Vector((11.998,0,-1.774));E=Vector((12.2095,0,-1.347));d=E-J;l=d.length;d.normalize();S=Vector((0,1,0));n=d.cross(S)
for s in(1,-1):
    T=[g for g in I if len(g)==168 and co[g[0]].y*s>0];assert len(T)==1;C=axe(co,T[0]);print("contrefiche",[round((C[0]-J).dot(q),3) for q in(d,S,n)],[round((C[-1]-J).dot(q),3) for q in(d,S,n)])
    P=[J+d*t+S*(.030+.02*t/l)*s+n*h for t,h in((.046,.0),(.054,-.011),(.072,-.020),(.13,-.020),(.22,-.028),(.31,-.020),(.40,-.022),(.424,-.012),(.432,.0))]
    poser(co,nv,T[0],courbe(P,21))
Mi=M.inverted()
for i in range(len(nv)): me.vertices[i].co=Mi@nv[i]
me.update();bpy.context.view_layer.update()
print([(n,[round(x,3) for x in O[n].matrix_world.translation]) for n in("LUM_TRAIN_G","LUM_TRAIN_D")])
