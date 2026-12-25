# consoles et train avant, 2026-12-24T16:09:48.304Z
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree
O=bpy.data.objects;o=O["CB_CASQUE_1"];me=o.data
if "CB_CASQUE_AVANT" not in bpy.data.meshes:
    s=me.copy();s.name="CB_CASQUE_AVANT";s.use_fake_user=True
co=[v.co.copy() for v in bpy.data.meshes["CB_CASQUE_AVANT"].vertices];N=len(co);assert N==len(me.vertices)
adj={}
for e in me.edges:
    a,b=e.vertices;adj.setdefault(a,[]).append(b);adj.setdefault(b,[]).append(a)
vu=set();I=[]
for v in range(N):
    if v in vu: continue
    p=[v];vu.add(v);g=[]
    while p:
        x=p.pop();g.append(x)
        for y in adj.get(x,[]):
            if y not in vu: vu.add(y);p.append(y)
    I.append(sorted(g))
def mini(g,k): return min(co[i][k] for i in g)
main=[g for g in I if len(g)==492 and mini(g,1)>.56][0];cords=[g for g in I if len(g)==330]
jonc=[g for g in I if len(g)==81 and mini(g,1)>.67][0];boite=[g for g in I if mini(g,1)>.70 and len(g)<330]
nv=[c.copy() for c in co]
Y0,Z0=.705,-.1205
for g in boite:
    for i in g: c=co[i];nv[i]=Vector((c.x,Y0+(c.z+.092),Z0-(c.y-.718)))
for i in jonc: nv[i]=co[i]+Vector((-.011,-.065,.0035))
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
    return R,L[-1]
def poser(g,n,P):
    A=[g[i:i+n] for i in range(0,len(g),n)];C=[sum((co[i] for i in a),Vector())/n for a in A];D,l=courbe(P,len(A))
    for k,a in enumerate(A):
        lo,hi=max(0,k-1),min(len(A)-1,k+1);t0=(C[hi]-C[lo]).normalized();t1=(D[hi]-D[lo]).normalized();q=t0.rotation_difference(t1)
        for i in a: nv[i]=D[k]+q@(co[i]-C[k])
    print("cable",len(g),"longueur",round(l,3))
poser(main,12,[(3.826,.566,-.088),(3.828,.585,-.106),(3.842,.605,-.1265),(3.860,.612,-.1302),(3.868,.599,-.1302),(3.852,.588,-.1302),(3.828,.591,-.1302),(3.812,.606,-.1290),(3.803,.619,-.1265)])
for g in cords:
    fx=sum(co[i].x for i in g[-10:])/10
    poser(g,10,[(3.792,.628,-.1265),(3.789 if fx<3.8 else 3.799,.637,-.1290),(fx,.646,-.1240),(fx,.653,-.1205)])
for i in range(N): me.vertices[i].co=nv[i]
me.update()
bpy.context.view_layer.update()
def bv(x):
    M=x.matrix_world;return BVHTree.FromPolygons([M@v.co for v in x.data.vertices],[p.vertices[:] for p in x.data.polygons])
def bt(x):
    c=[x.matrix_world@Vector(b) for b in x.bound_box];return [min(v[i] for v in c) for i in range(3)],[max(v[i] for v in c) for i in range(3)]
for n in range(1,6):
    h=O["CB_CASQUE_%d"%n];b=bv(h);a,z=bt(h);T={}
    for x in O:
        if x.type!="MESH" or x==h or not x.visible_get(): continue
        p,q=bt(x)
        if all(p[k]<z[k] and q[k]>a[k] for k in range(3)):
            r=len(b.overlap(bv(x)))
            if r: T[x.name]=r
    print(h.name,"bas",round(min((h.matrix_world@v.co).z for v in h.data.vertices),4),"touche",T)
bpy.ops.wm.save_mainfile()
