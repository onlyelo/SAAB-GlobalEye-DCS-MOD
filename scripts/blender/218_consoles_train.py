# consoles et train avant, 2026-12-24T16:45:24.803Z
import bpy
from mathutils import Vector,Matrix
O=bpy.data.objects;D=bpy.data
DZ=-.006;PL=-.017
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
def pres(co,I,nb,ref,d): return [g for g in I if len(g)==nb and (centre(co,g)-Vector(ref)).length<d]
o=O["JAMBE_AV"];me=o.data;M=o.matrix_world.copy();src=D.meshes["JAMBE_AV_AVANT_FILS"];co=[M@v.co for v in src.vertices];nv=[c.copy() for c in co];I=ilots(src)
# platine superieure, sa visserie et le haut des entretoises
hau=[g for g in I if len(g)==21 and max(co[i].z for i in g)>-1.99 and min(co[i].z for i in g)>-2.02];assert len(hau)==1
A=[co[i] for i in hau[0]];p0=max(A,key=Vector((1,0,0)).dot);p1=min(A,key=Vector((1,0,0)).dot);pen=(p0.z-p1.z)/(p0.x-p1.x);print("dessus platine",round(p0.z,4),"pente",round(pen,3))
lot=[]
for g in I:
    z=[co[i].z-(p0.z+pen*(co[i].x-p0.x)) for i in g];x=[co[i].x for i in g]
    if min(x)<11.85 or max(x)>12.13 or len(g)>90: continue
    if min(z)>-.035 and max(z)<.010 and min(z)<.003 and max(z)-min(z)<.034 and abs(centre(co,g).z+1.997)<.02:
        lot.append((len(g),[round(q,3) for q in centre(co,g)]))
        for i in g: nv[i]=co[i]+Vector((0,0,PL))
    elif len(g)==24 and max(z)>-.012 and max(z)<.012 and min(z)<-.12:
        lot.append(("entretoise",[round(q,3) for q in centre(co,g)]))
        for i in g:
            if co[i].z>-2.05: nv[i]=co[i]+Vector((0,0,PL))
print(lot)
for s in(1,-1):
    T=[g for g in I if len(g)==168 and co[g[0]].y*s>0 and co[g[0]].z<-1.9];assert len(T)==1
    poser(co,nv,T[0],courbe([(12.064,.0115*s,-1.950),(12.066,.0115*s,-1.934),(12.082,.0115*s,-1.923),(12.104,.0115*s,-1.932),(12.120,.014*s,-1.956),(12.137,.024*s,-1.981),(12.162,.045*s,-1.999),(12.195,.072*s,-2.005),(12.228,.083*s,-1.999),(12.250,.084*s,-1.9955),(12.261,.084*s,-2.000),(12.262,.084*s,-2.009)],21))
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
            poser(co,nv,g,C[:k0]+courbe([C[k0],(11.951,.0865*s,-1.920),(11.976,.0885*s,-1.960),(12.004,.0815*s,-1.986),(12.031,.064*s,-1.9965),(12.047,.047*s,-1.991),(12.053,.031*s,-1.977)],m))
        else:
            for i in g:
                w=min(1.,max(0.,(co[i].x-11.90)/.075));w=w*w*(3-2*w);nv[i]=co[i]+Vector((0,0,DZ*w))
    L=[g for g in I if len(g)==208 and co[g[0]].y*s>0];assert len(L)==1
    for i in L[0]:
        w=min(1.,max(0.,(-1.92-co[i].z)/.06));nv[i]=co[i]+Vector((0,0,-.045*w))
    for nb,ref in((48,(12.032,.056*s,-1.934)),(24,(12.0275,.040*s,-1.934))):
        T=pres(co,I,nb,ref,.010);assert len(T)==1
        for i in T[0]: nv[i]=co[i]+Vector((0,0,DZ))
Mi=M.inverted()
for i in range(len(nv)): me.vertices[i].co=Mi@nv[i]
me.update()
for c in "GD":
    p=O["PHARE_TRAIN_"+c]
    if p.get("remonte")==1: p.matrix_world=Matrix.Translation((0,0,DZ-.016))@p.matrix_world;del p["remonte"]
bpy.context.view_layer.update()
print([(n,[round(x,3) for x in O[n].matrix_world.translation]) for n in("LUM_TRAIN_G","LUM_TRAIN_D")],[k for k in O["PHARE_TRAIN_G"].keys()])
