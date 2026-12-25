# etape 3, 2026-12-24T12:39:54.281Z
import bpy,bmesh,math
from mathutils import Vector
D=bpy.data;O=D.objects
o=O["BULBE_EMPENNAGE"];M=o.matrix_world;b=bmesh.new();b.from_mesh(o.data);b.transform(M)
xc=-11.2
bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],dist=1e-5,plane_co=(xc,0,0),plane_no=(1,0,0),clear_outer=True)
B=[e for e in b.edges if e.is_boundary and all(abs(v.co.x-xc)<1e-4 for v in e.verts)]
vs=list({v for e in B for v in e.verts});print("bord",len(B),len(vs))
# ordonner
L=[vs[0]];av=None
while True:
    v=L[-1];nx=[e.other_vert(v) for e in v.link_edges if e in B and e.other_vert(v) is not av and e.other_vert(v) not in L]
    if not nx: break
    av=v;L.append(nx[0])
z1=max(v.co.z for v in L);z0=min(v.co.z for v in L);w=max(abs(v.co.y) for v in L);zm=(z0+z1)/2;h=(z1-z0)/2;print(len(L),"z",z0,z1,"w",w)
U=[(v.co.y/w,(v.co.z-zm)/h) for v in L]
def pchip(T,x):
    X=[t[0] for t in T];Y=[t[1] for t in T];n=len(T);d=[(Y[i+1]-Y[i])/(X[i+1]-X[i]) for i in range(n-1)]
    m=[d[0]]+[0 if d[i-1]*d[i]<=0 else 2*d[i-1]*d[i]/(d[i-1]+d[i]) for i in range(1,n-1)]+[d[-1]]
    i=max(0,min(n-2,sum(1 for q in X if q<=x)-1));q=X[i+1]-X[i];t=(x-X[i])/q
    return (2*t**3-3*t*t+1)*Y[i]+(t**3-2*t*t+t)*q*m[i]+(-2*t**3+3*t*t)*Y[i+1]+(t**3-t*t)*q*m[i+1]
xt=-9.50;zt0=4.225
# distances depuis la pointe
ZT=[(0,zt0),(.02,4.262),(.08,4.318),(.2,4.40),(.4,4.515),(.7,4.665),(1.0,4.80),(1.3,4.935),(1.5,5.005),(1.7,z1)]
ZB=[(0,zt0),(.02,4.188),(.08,4.140),(.2,4.090),(.4,4.045),(.7,4.012),(1.0,3.997),(1.3,3.988),(1.5,3.984),(1.7,z0)]
WW=[(0,0),(.02,.030),(.08,.058),(.2,.090),(.4,.121),(.7,.157),(1.0,.187),(1.3,.211),(1.5,.223),(1.7,w)]
S=[.004,.012,.025,.045,.075,.11,.16,.22,.29,.37,.46,.56,.67,.79,.92,1.05,1.18,1.31,1.44,1.57]
prev=L;n=len(L);nf=[]
for s in reversed(S):
    k=math.sqrt(s/.02) if s<.02 else 1
    a,c,d=(pchip(ZT,s),pchip(ZB,s),pchip(WW,s)) if s>=.02 else (zt0+(4.262-zt0)*k,zt0+(4.188-zt0)*k,.030*k)
    f=max(0,min(1,s/1.7));q=[]
    for y,z in U:
        # section : ronde a la pointe, superellipse ensuite
        r=math.hypot(y,z);yy=y/r*(1-f)+y*f;zz=z/r*(1-f)+z*f
        q.append(b.verts.new((xt-s,yy*d,(a+c)/2+zz*(a-c)/2)))
    for i in range(n): nf.append(b.faces.new((prev[i],prev[(i+1)%n],q[(i+1)%n],q[i])))
    prev=q
p=b.verts.new((xt,0,zt0))
for i in range(n): nf.append(b.faces.new((prev[i],prev[(i+1)%n],p)))
for f in nf: f.material_index=0;f.smooth=True
bmesh.ops.recalc_face_normals(b,faces=b.faces)
for e in b.edges:
    if len(e.link_faces)==2: e.smooth=e.calc_face_angle(3)<math.radians(32)
b.transform(M.inverted());b.to_mesh(o.data);b.free();o.data.update()
if o.data.has_custom_normals:
    o.data.normals_split_custom_set([(0,0,0)]*len(o.data.loops))
for n in("STAB_G_INT","STAB_D_INT","DERIVE_HAUT"):
    m=O[n].data;print(n,"custom",m.has_custom_normals)
