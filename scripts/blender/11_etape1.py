import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
SX,OX,SY,OZ=1.0405,14.4,1.0437,-.665
def T(p): return Vector((SX*p[0]+OX,SY*p[1],p[2]+OZ))
lod=bpy.data.collections["LOD_0_300"];tmp=bpy.data.collections["_CONSTRUCTION"];CO=bpy.data.collections["AILES"]
for o in list(CO.objects): bpy.data.objects.remove(o)
for o in list(tmp.objects):
    if o.name.startswith("REF_AILE"): bpy.data.objects.remove(o)
def lerp(t,x,k):
    for a,b in zip(t,t[1:]):
        if x<=b[0] or b is t[-1]: return a[k]+(b[k]-a[k])*(x-a[0])/(b[0]-a[0])
def af(x,s,tc,m):
    x=min(max(x,0),1);p=.5
    yt=5*tc*(.2969*math.sqrt(x)-.126*x-.3516*x*x+.2843*x**3-.1036*x**4)+.0012*x
    yc=m/p**2*(2*p*x-x*x) if x<p else m/(1-p)**2*((1-2*p)+2*p*x-x*x)
    return yc+s*yt
def U(x,q): return Vector((x,af(x,1,q[0],q[1])))
def L(x,q): return Vector((x,af(x,-1,q[0],q[1])))
def cs(a,b,n):
    u=math.sqrt(a);v=math.sqrt(b);return [(u+(v-u)*i/n)**2 for i in range(n+1)]
def bez(a,b,c,n): return [a*(1-i/n)**2+b*2*(i/n)*(1-i/n)+c*(i/n)**2 for i in range(n+1)]
D=.012
def mid(x,q): return (U(x,q)+L(x,q))/2
def box(front,rear,q):
    ru={'plein':1,'volet':.72,'spoiler':.60,'aileron':.738}[rear];rl={'plein':1,'volet':.685,'spoiler':.685,'aileron':.738}[rear]
    fu,fl=(.15,.055) if front=='bec' else (0,0)
    o=[U(x,q) for x in reversed(cs(fu,ru,20))]
    if front=='bec': o+=bez(U(fu,q)-Vector((0,.003)),Vector((.012,mid(.02,q).y)),L(fl,q)+Vector((0,.003)),10)
    o+=[L(x,q) for x in cs(fl,rl,20)][(0 if front=='bec' else 1):]
    if rear in('volet','spoiler'):
        d=Vector((0,D));o+=[L(rl,q)+d*.7,L(.645,q)+d,U(.645,q)-d,U(ru,q)-d*(.6 if rear=='volet' else 1)]
    if rear=='aileron': o+=bez(L(rl,q),mid(.70,q),U(ru,q),8)[1:-1]
    return o
def slat(q):
    o=[U(x,q) for x in reversed(cs(0,.147,14))]+[L(x,q) for x in cs(0,.052,8)][1:]
    return o+bez(L(.052,q)+Vector((0,.002)),Vector((.004,mid(.02,q).y)),U(.147,q)-Vector((0,.002)),10)
def flap(q):
    d=Vector((0,D));o=[U(1-.28*i/12,q) for i in range(13)]+[U(.715,q)-d*1.05]
    a=U(.70,q)-d*1.15;c=L(.688,q)+d*.3;o+=bez(a,Vector((.625,(a.y+c.y)/2-.004)),c,10)
    return o+[L(.69+.31*i/12,q) for i in range(13)]
def ail(q): return [U(1-.258*i/10,q) for i in range(11)]+bez(U(.742,q),mid(.712,q),L(.742,q),8)[1:-1]+[L(.742+.258*i/10,q) for i in range(11)]
def spo(q):
    n=6;xx=[.602+.116*i/n for i in range(n+1)]
    return [U(x,q) for x in reversed(xx)]+[U(x,q)-Vector((0,D*(.95-.6*(x-.602)/.116))) for x in xx]
KK=6.1
TEt=[(1.0,-15.95),(1.79,-16.05),(KK,-16.63),(13.1,-20.04)];TC=[(1,.122),(1.79,.122),(KK,.105),(13.1,.095)]
def lead(y): return -12.32-.8065*(y-5)
def wing(y):
    le=lead(y);te=lerp(TEt,y,1);c=le-te;z=-.51+.0407*y;a=math.radians(2-4*max(0,(y-1.79))/11.31)
    return (Vector((le,y,z+.4*c*math.sin(a))),Vector((-c*math.cos(a),0,-c*math.sin(a))),Vector((-math.sin(a)*c,0,math.cos(a)*c)),(lerp(TC,y,1),.012))
def wpt(st,p): return st[0]+st[1]*p.x+st[2]*p.y
def ys(a,b,h=.45):
    k=[a,b]+([KK] if a<KK<b else []);k.sort();o=[k[0]]
    for u,v in zip(k,k[1:]):
        n=max(1,round((v-u)/h));o+=[u+(v-u)*i/n for i in range(1,n+1)]
    return o
def loft(bm,secs,cap=True):
    V=[[bm.verts.new(p) for p in s] for s in secs];n=len(V[0])
    for a,b in zip(V,V[1:]):
        for i in range(n): bm.faces.new((a[i],a[(i+1)%n],b[(i+1)%n],b[i]))
    if cap:
        f=[bm.faces.new(V[0]),bm.faces.new(V[-1])];bmesh.ops.triangulate(bm,faces=f,ngon_method='EAR_CLIP')
def mir(p,s): return T((p.x,p.y*s,p.z))
REF={}
def fin(name,bm,ma,side,hinge=None):
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(38)
    for f in bm.faces: f.smooth=True
    m=bpy.data.meshes.new(name);bm.to_mesh(m);bm.free();o=bpy.data.objects.new(name,m);m.materials.append(bpy.data.materials[ma])
    if side in REF:
        bv,rm=REF[side];N=[]
        cn=[c.vector.copy() for c in m.corner_normals]
        for p in m.polygons:
            for li in p.loop_indices:
                loc,nn,i,d=bv.find_nearest(m.vertices[m.loops[li].vertex_index].co);q=nn
                if d<.004:
                    vs=rm.polygons[i].vertices;w=[1/((rm.vertices[k].co-loc).length+1e-5) for k in vs];q=Vector()
                    for k,a in zip(vs,w): q+=rm.vertices[k].normal*a
                    q.normalize()
                N.append(q if d<.004 and q.dot(p.normal)>.9 else cn[li])
        m.normals_split_custom_set(N)
    if hinge:
        a,b=hinge;o.location=(a+b)/2
        for v in m.vertices: v.co-=o.location
        o["axe"]=(b-a).normalized()
    dst=tmp if name.startswith("REF") else CO
    dst.objects.link(o);return o
def full(q): return [U(x,q) for x in reversed(cs(0,1,28))]+[L(x,q) for x in cs(0,1,28)][1:]
E=.008
def sec(y,kind,s,front=None,rear=None):
    st=wing(y);q=st[3]
    if kind=='full': P=full(q)
    elif kind=='slat': P=slat(q)
    elif kind=='flap': P=flap(q)
    elif kind=='ail': P=ail(q)
    elif kind=='spo': P=spo(q)
    else: P=box(front,rear,q)
    return [mir(wpt(st,p),s) for p in P]
def hg(y,x,k,s):
    st=wing(y);q=st[3];p=mid(x,q)
    if k<0: p=Vector((x,L(x,q).y-.03))
    if k>0: p=U(x,q)
    return mir(wpt(st,p),s)
K=[(12.9,.015,-18.69,-19.94),(13.1,.023,-18.853,-20.04),(13.3,.07,-19.10,-20.16),(13.42,.25,-19.40,-20.29),(13.5,.5,-19.7,-20.42),(13.62,.95,-20.12,-20.69),(13.75,1.42,-20.55,-20.97),(13.77,1.49,-20.64,-20.99)]
def cr(i,t):
    p=[Vector(K[max(0,min(len(K)-1,i-1+h))]) for h in range(4)]
    return .5*((2*p[1])+(p[2]-p[0])*t+(2*p[0]-5*p[1]+4*p[2]-p[3])*t*t+(3*p[1]-p[0]-3*p[2]+p[3])*t**3)
for s,l in((1,'G'),(-1,'D')):
    bm=bmesh.new();loft(bm,[sec(y,'full',s) for y in ys(1.0,13.1,.3)]);r=fin("REF_AILE_"+l,bm,"GE_PEINTURE",None);r.data.shade_smooth()
    REF[l]=(BVHTree.FromPolygons([v.co for v in r.data.vertices],[p.vertices for p in r.data.polygons]),r.data)
    parts={"INT":[(1.0,1.9,'plein','plein'),(1.9,1.95,'plein','volet'),(1.95,2.6,'bec','volet'),(2.6,KK,'bec','spoiler')],
     "MED":[(KK,9.0,'bec','spoiler'),(9.0,9.45,'bec','volet')],
     "EXT":[(9.45,9.5,'bec','plein'),(9.5,12.7,'bec','aileron'),(12.7,13.0,'bec','plein'),(13.0,13.1,'plein','plein')]}
    for n,B in parts.items():
        bm=bmesh.new()
        for a,b,f,rr in B: loft(bm,[sec(y,'box',s,f,rr) for y in ys(a,b)])
        fin("AILE_%s_%s"%(l,n),bm,"GE_PEINTURE",l)
    b=[1.95,5.9,8.4,10.9,13.0]
    for i in range(4):
        a,c=b[i]+E,b[i+1]-E;bm=bmesh.new();loft(bm,[sec(y,'slat',s) for y in ys(a,c)]);fin("BEC_%s%d"%(l,i+1),bm,"GE_METAL_BRUT",l,(hg(a,.1,0,s),hg(c,.1,0,s)))
    for i,(a,c) in enumerate(((1.9+E,KK-E),(KK+E,9.45-E))):
        bm=bmesh.new();loft(bm,[sec(y,'flap',s) for y in ys(a,c)]);fin("VOLET_%s%d"%(l,i+1),bm,"GE_PEINTURE",l,(hg(a,.74,-1,s),hg(c,.74,-1,s)))
    b=[2.6,3.75,4.93,KK,7.07,8.03,9.0]
    for i in range(6):
        a,c=b[i]+E,b[i+1]-E;bm=bmesh.new();loft(bm,[sec(y,'spo',s) for y in ys(a,c)]);fin("SPOILER_%s%d"%(l,i+1),bm,"GE_PEINTURE",l,(hg(a,.602,1,s),hg(c,.602,1,s)))
    bm=bmesh.new();loft(bm,[sec(y,'ail',s) for y in ys(9.5+E,12.7-E)]);fin("AILERON_"+l,bm,"GE_PEINTURE",l,(hg(9.5+E,.75,0,s),hg(12.7-E,.75,0,s)))
    SS=[];w0=wing(13.1)
    for i in range(1,len(K)-1):
        n=6 if i<6 else 1
        for j in range(n):
            t=j/n;q=cr(i,t);d=cr(i,t+.01)-cr(i,t-.01);u=Vector((0,d.x,d.y)).normalized();c=q.z-q.w
            SS.append((Vector((q.z,q.x,q.y)),Vector((-c,0,0)),Vector((0,-u.z,u.y))*c,(.095-.015*min(1,len(SS)/25),.006)))
    SS[0]=w0
    for h in(1,2,3):
        f=1-h/4;st=SS[h];a=math.radians(-2*f);c=-st[1].x;SS[h]=(st[0]+Vector((0,0,.4*c*math.sin(a))),Vector((-c,0,-c*math.sin(a))),st[2]+Vector((-math.sin(a)*c,0,0)),st[3])
    e=SS[-1];SS.append((e[0]+Vector((-.05,.012,.045)),e[1]*.86,e[2]*.45,e[3]))
    bm=bmesh.new();loft(bm,[[mir(wpt(st,p),s) for p in full(st[3])] for st in SS]);fin("WINGLET_"+l,bm,"GE_PEINTURE",None)
    bm=bmesh.new();R=[]
    for t,rh,rl in((0,.004,.004),(.015,.03,.03),(.06,.052,.055),(.16,.066,.075),(.3,.07,.085),(.38,.075,.10),(.62,.075,.10),(.7,.07,.085),(.84,.06,.065),(.95,.04,.04),(1,.006,.006)):
        R.append([mir(Vector((-18.5-2.2*t,13.45+rl*math.cos(a)/SY,.12+rh*math.sin(a))),s) for a in [2*math.pi*i/20 for i in range(20)]])
    loft(bm,R);fin("ESM_BOUT_AILE_"+l,bm,"GE_RADOME",None)
    for i,(y,xa,xb,ze) in enumerate(((4.33,-14.36,-17.0,-.66),(6.9,-15.27,-17.62,-.40),(9.8,-17.07,-18.95,-.27))):
        st=wing(y);bm=bmesh.new();R=[];W=.125-.02*i;H=.17-.03*i
        for t,f in((0,.05),(.03,.3),(.1,.58),(.22,.85),(.38,1),(.55,.97),(.72,.78),(.87,.48),(.96,.2),(1,.04)):
            X=xa+(xb-xa)*t;xc=(st[0].x-X)/-st[1].x;zl=wpt(st,L(min(xc,.7),st[3])).z
            xe=(st[0].x-xb)/-st[1].x
            zz=zl-.35*H*f if xc<.7 else zl+(ze-zl)*((xc-.7)/(xe-.7))-.35*H*f*(1-(xc-.7)/(xe-.7))
            R.append([mir(Vector((X,y+W*f*math.cos(a),zz+H*f*math.sin(a))),s) for a in [2*math.pi*i/20 for i in range(20)]])
        loft(bm,R);fin("RAIL_VOLET_%s%d"%(l,i+1),bm,"GE_PEINTURE",None)
# plan horizontal : recalage des bords
def ip(t,y): return lerp(t,min(y,t[-1][0]),1)
OL=[(0,-23.62),(4.17,-27.33),(4.33,-27.50),(4.47,-27.74),(4.57,-28.08),(4.63,-28.55)]
NL=[(0,-23.28),(4.17,-27.12),(4.33,-27.29),(4.47,-27.46),(4.57,-27.68),(4.63,-28.35)]
def mv(p):
    X=(p.x-OX)/SX;y=abs(p.y)/SY;a=ip(OL,y);b=-26.68-.5205*y;u=(a-X)/(a-b);a2=ip(NL,y);b2=-26.55-.555*y
    k=1+.015*max(0,y-4.0)/.63
    return Vector((SX*(a2-u*(a2-b2))+OX,p.y*k,p.z))
for o in bpy.data.collections["EMPENNAGE"].objects:
    if o.name.startswith(("STAB_","PROFONDEUR_","BA_STAB")):
        l0=o.location.copy();W=[mv(v.co+l0) for v in o.data.vertices]
        if l0.length>.01: o.location=mv(l0)
        for v,w in zip(o.data.vertices,W): v.co=w-o.location
        o.data.update()
# karman : nez affine
o=bpy.data.objects["KARMAN"]
for v in o.data.vertices:
    X=(v.co.x-OX)/SX;v.co.y*=lerp([(-20,1),(-11.2,1),(-10,.965),(-9,.90),(-8,.84),(-7,.84)],X,1)
o.data.update()
# train avant legerement plus haut
for o in bpy.data.collections["TRAIN"].objects:
    if o.name.startswith("ROUE_AV"): o.location.z+=.0
mn=[1e9]*3;mx=[-1e9]*3
for o in lod.all_objects:
    for v in o.data.vertices:
        p=o.location+v.co
        for i in range(3): mn[i]=min(mn[i],p[i]);mx[i]=max(mx[i],p[i])
print([round(b-a,3) for a,b in zip(mn,mx)])
A=0
for y in range(131):
    pass
bpy.ops.wm.save_mainfile()
sc=bpy.data.scenes["COMPARAISON"];im=next(n for n in sc.node_tree.nodes if n.type=='IMAGE')
F={"v5":"ab729fdd","v2":"4dbcf544","v3":"da3112ad","v4":"e371ba9d","v6":"dda2a00d"}
for k,h in F.items():
    sc.camera=bpy.data.objects["CMP_"+k];im.image=next(i for i in bpy.data.images if h in i.filepath)
    sc.render.filepath="D:\\DEVELOPPEMENT\\GLOBALEYE-DCS\\rendus\\comparaison_"+k+".png";bpy.ops.render.render(scene="COMPARAISON",write_still=True)
