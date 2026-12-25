# consoles et train avant, 2026-12-24T16:43:26.930Z
import bpy,bmesh
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
O=bpy.data.objects;D=bpy.data
for n in("JAMBE_AV","CONTREFICHE_BAS_AV"):
    if n+"_AVANT_FILS" not in D.meshes:
        s=O[n].data.copy();s.name=n+"_AVANT_FILS";s.use_fake_user=True
DZ=.016
def ilots(me):
    adj={}
    for e in me.edges:
        a,b=e.vertices;adj.setdefault(a,[]).append(b);adj.setdefault(b,[]).append(a)
    vu=set();I={}
    for v in range(len(me.vertices)):
        if v in vu: continue
        p=[v];vu.add(v);g=[]
        while p:
            x=p.pop();g.append(x)
            for y in adj.get(x,[]):
                if y not in vu: vu.add(y);p.append(y)
        g=sorted(g);I[g[0]]=g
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
o=O["JAMBE_AV"];me=o.data;M=o.matrix_world.copy();src=D.meshes["JAMBE_AV_AVANT_FILS"];co=[M@v.co for v in src.vertices];nv=[c.copy() for c in co];I=ilots(src)
def axe(g,n=8): return [sum((co[i] for i in g[k:k+n]),Vector())/n for k in range(0,len(g),n)]
def poser(g,D1,n=8):
    C=axe(g,n);A=[g[k:k+n] for k in range(0,len(g),n)];m=len(A)
    for k,a in enumerate(A):
        lo,hi=max(0,k-1),min(m-1,k+1);q=(C[hi]-C[lo]).normalized().rotation_difference((D1[hi]-D1[lo]).normalized())
        for i in a: nv[i]=D1[k]+q@(co[i]-C[k])
def trouver(nb,test):
    r=[g for g in I.values() if len(g)==nb and test(sum((co[i] for i in g),Vector())/nb)];assert len(r)==1,(nb,len(r));return r[0]
MAT={}
for p in src.polygons:
    for v in p.vertices: MAT[v]=p.material_index
for s in(1,-1):
    # tube metallique : sort du dessus du bloc, passe entre les deux phares, rejoint le verin
    g=trouver(168,lambda_ if False else None) if False else [q for q in I.values() if len(q)==168 and src.materials[MAT[q[0]]].name=="GE_METAL_BRUT" and co[q[0]].y*s>0][0]
    poser(g,courbe([(12.064,.0115*s,-1.950),(12.066,.0115*s,-1.932),(12.082,.0115*s,-1.921),(12.104,.0115*s,-1.930),(12.120,.014*s,-1.955),(12.137,.024*s,-1.981),(12.162,.045*s,-1.999),(12.195,.072*s,-2.005),(12.228,.083*s,-1.999),(12.250,.084*s,-1.9955),(12.261,.084*s,-2.000),(12.262,.084*s,-2.009)],21))
    # flexible noir : contourne le bord de la platine
    g=[q for q in I.values() if len(q)==104 and co[q[0]].y*s>0 and co[q[0]].x>12.05][0]
    poser(g,courbe([(12.083,.012*s,-1.971),(12.102,.016*s,-1.974),(12.121,.027*s,-1.987),(12.134,.046*s,-1.9985),(12.143,.068*s,-1.998),(12.147,.082*s,-2.003),(12.147,.084*s,-2.018)],13))
    # raccord du flexible sur le verin
    g=[q for q in I.values() if len(q)==40 and (sum((co[i] for i in q),Vector())/40-Vector((12.0855,.084*s,-2.0235))).length<.006];assert len(g)==1
    for i in g[0]: nv[i]=co[i]+Vector((12.147-12.0855,0,0))
    # raccord du tube metallique : couche sur le cote -> debout sur le bloc
    g=[q for q in I.values() if len(q)==24 and (sum((co[i] for i in q),Vector())/24-Vector((12.059,.0425*s,-1.964))).length<.006];assert len(g)==1,len(g)
    c=sum((co[i] for i in g[0]),Vector())/24;R=Matrix.Rotation(1.5708,3,'X')
    for i in g[0]: nv[i]=Vector((12.064,.0115*s,-1.9425))+R@(co[i]-c)
    # grande tuyauterie laterale (rouge a gauche) : sous le phare, jusqu'au flanc du bloc
    L=[q for q in I.values() if len(q)==368 and co[q[0]].y*s>0];assert len(L)==2
    for g in L:
        C=axe(g);fin=C[-1]
        if fin.z<-1.955:
            k0=min(k for k,c in enumerate(C) if c.z<-1.86);N=courbe([C[k0-1],C[k0],(11.950,.0865*s,-1.915),(11.976,.0885*s,-1.948),(12.004,.0815*s,-1.970),(12.034,.063*s,-1.9775),(12.050,.046*s,-1.9765),(12.053,.032*s,-1.974)],400)
            base=[c.copy() for c in C[:k0]];z=min(range(400),key=[(n-C[k0]).length for n in N].__getitem__) if False else 0
            d=[(n-C[k0]).length for n in N];z=d.index(min(d));Q=N[z:];m=len(C)-k0
            poser(g,base+[Q[round(j*(len(Q)-1)/(m-1))] for j in range(m)])
        else:
            for i in g:
                w=min(1.,max(0.,(co[i].x-11.90)/.075));w=w*w*(3-2*w);nv[i]=co[i]+Vector((0,0,DZ*w))
    for nb,ref in((48,(12.032,.056*s,-1.934)),(24,(12.0275,.040*s,-1.934))):
        g=[q for q in I.values() if len(q)==nb and (sum((co[i] for i in q),Vector())/nb-Vector(ref)).length<.010]
        print("support",nb,len(g))
        for q in g:
            for i in q: nv[i]=co[i]+Vector((0,0,DZ))
Mi=M.inverted()
for i,v in enumerate(me.vertices[:len(nv)]) if False else enumerate(nv): me.vertices[i].co=Mi@v
me.update()
for c in "GD":
    p=O["PHARE_TRAIN_"+c]
    if "remonte" not in p.keys(): p.matrix_world=Matrix.Translation((0,0,DZ))@p.matrix_world;p["remonte"]=1
bpy.context.view_layer.update()
print([ (n,[round(x,3) for x in O[n].matrix_world.translation]) for n in("LUM_TRAIN_G","LUM_TRAIN_D","PHARE_TRAIN_G")])
