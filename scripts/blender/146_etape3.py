# etape 3, 2026-12-24T12:36:54.247Z
import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.interpolate import poly_3d_calc
D=bpy.data;O=D.objects;X=Vector((1,0,0))
def bvm(m): return BVHTree.FromPolygons([v.co for v in m.vertices],[p.vertices for p in m.polygons])
# --- phares plus bas
ya,yb,za,zb=1.775,2.005,-1.217,-1.107
for sg,l in((1,'G'),(-1,'D')):
    n="AILE_%s_INT"%l;W=O[n].data;ref=O["SAUV_"+n].data;TR=bvm(ref);ip=[q.name for q in W.materials].index("GE_PUITS")
    # surface actuelle hors trou (raccord karman) : SAUV3 hors ouverture, SAUV dans l'ouverture
    b=bmesh.new();b.from_mesh(W);b.faces.ensure_lookup_table()
    K=[f for f in b.faces for c in[f.calc_center_median()] if f.material_index==ip and c.x>3.9 and 1.7<abs(c.y)<2.06 and -1.09<c.z<-.94]
    E={e for f in K for e in f.edges};bmesh.ops.delete(b,geom=K,context='FACES');bmesh.ops.delete(b,geom=[v for v in b.verts if not v.link_faces],context='VERTS')
    bord=[e for e in E if e.is_valid and e.is_boundary];BV={v for e in bord for v in e.verts}
    ny,nz=14,10;V={};a0,a1,c0,c1=1.76,2.01,-1.077,-.953;dm=0
    for i in range(ny+1):
        for j in range(nz+1):
            h=TR.ray_cast(Vector((12,(a0+(a1-a0)*i/ny)*sg,c0+(c1-c0)*j/nz)),-X);V[i,j]=b.verts.new(h[0])
    for v in BV:
        h=TR.ray_cast(Vector((12,v.co.y,v.co.z)),-X);dm=max(dm,abs(h[0].x-v.co.x)) if h[0] else dm
    nf=[]
    for i in range(ny):
        for j in range(nz):
            q=[V[i,j],V[i+1,j],V[i+1,j+1],V[i,j+1]];f=b.faces.new(q if sg<0 else q);f.normal_update()
            if f.normal.x<0: f.normal_flip()
            f.material_index=0;f.smooth=True;nf.append(f)
    # souder le bord du rapiecage a la peau
    per=[V[i,j] for i,j in V if i in(0,ny) or j in(0,nz)];r=bmesh.ops.remove_doubles(b,verts=per+list(BV),dist=.0008)
    print(n,"trou ferme, faces retirees",len(K),"bord",len(bord),"ecart peau max",round(dm,4),"bords restants",sum(1 for v in b.verts if v.is_valid and 1.75<abs(v.co.y)<2.02 and v.co.x>3.95 and -1.08<v.co.z<-.95 and v.is_boundary))
    TW=BVHTree.FromBMesh(b)
    def front(y,z): return TW.ray_cast(Vector((12,y,z)),-X)[0]
    for co,no in(((0,ya*sg,0),(0,1,0)),((0,yb*sg,0),(0,1,0)),((0,0,za),(0,0,1)),((0,0,zb),(0,0,1))):
        F=[f for f in b.faces if max(v.co.x for v in f.verts)>3.85 and 1.7<max(abs(v.co.y) for v in f.verts) and min(abs(v.co.y) for v in f.verts)<2.06 and min(v.co.z for v in f.verts)<-1.05]
        bmesh.ops.bisect_plane(b,geom=list({v for f in F for v in f.verts})+list({e for f in F for e in f.edges})+F,dist=1e-5,plane_co=co,plane_no=no)
    H=[f for f in b.faces for c in[f.calc_center_median()] if c.x>3.9 and ya<abs(c.y)<yb and za<c.z<zb];HS=set(H)
    bd=[e for e in {e for f in H for e in f.edges} if sum(1 for f in e.link_faces if f in HS)==1]
    bmesh.ops.delete(b,geom=H,context='FACES');bd=[e for e in bd if e.is_valid]
    # petit cadre rentrant puis caisson
    ex=bmesh.ops.extrude_edge_only(b,edges=bd)["geom"]
    nv=[g for g in ex if isinstance(g,bmesh.types.BMVert)];nf=[g for g in ex if isinstance(g,bmesh.types.BMFace)];ne=[g for g in ex if isinstance(g,bmesh.types.BMEdge)]
    def fond(y): return front(y*sg,-1.205).x-.135
    f0,f1=fond(ya+.002),fond(yb-.002)
    for v in nv: v.co.x=f0+(f1-f0)*(abs(v.co.y)-ya)/(yb-ya)
    fl=bmesh.ops.edgeloop_fill(b,edges=ne)["faces"];c=Vector((4.1,1.89*sg,-1.162))
    for f in nf+fl:
        f.material_index=ip;f.normal_update()
        if f.normal.dot(c-f.calc_center_median())<0: f.normal_flip()
        for e in f.edges: e.smooth=False
    b.to_mesh(W);b.free();W.update()
    # normales de peau
    A=O["SAUV3_"+n].data;S=[]
    for m in(A,ref): S.append((m,bvm(m),[Vector(q.vector) for q in m.corner_normals]))
    N=[None]*len(W.loops)
    for p in W.polygons:
        p.use_smooth=True;rap=1.76<abs(p.center.y)<2.01 and -1.077<p.center.z<-.953 and p.center.x>4
        m,t,cn=S[1] if rap else S[0]
        for li in p.loop_indices:
            q=W.vertices[W.loops[li].vertex_index].co.lerp(p.center,.02);best=None
            if p.material_index!=ip:
                for h in t.find_nearest_range(q,.01):
                    if h[1].dot(p.normal)>.8 and (best is None or h[3]<best[3]): best=h
            if best is None: N[li]=p.normal.copy();continue
            Q=m.polygons[best[2]];w=poly_3d_calc([m.vertices[i].co for i in Q.vertices],best[0]);z=Vector()
            for k,x in zip(Q.loop_indices,w): z+=cn[k]*x
            N[li]=z.normalized()
    W.normals_split_custom_set(N)
    g=O["VERRE_PHARE_"+l];bm=bmesh.new();V={}
    for i in range(15):
        for j in range(11): V[i,j]=bm.verts.new(front((ya+(yb-ya)*i/14)*sg,za+(zb-za)*j/10)-X*.0012)
    for i in range(14):
        for j in range(10): bm.faces.new((V[i,j],V[i+1,j],V[i+1,j+1],V[i,j+1]))
    bm.normal_update()
    if sum(f.normal.x for f in bm.faces)<0: bmesh.ops.reverse_faces(bm,faces=bm.faces)
    for f in bm.faces: f.smooth=True
    bm.to_mesh(g.data);bm.free();g.data.update()
    for i,y in enumerate((1.818,1.890,1.962)):
        q=O["PHARE_ATT_%s%d"%(l,i+1)]
        if q.data.users>1: q.data=q.data.copy()
        r=max(v.co.z for v in q.data.vertices);k=.0345/r if r>.036 else 1
        for v in q.data.vertices: v.co.y*=k;v.co.z*=k
        q.location=Vector((front(y*sg,-1.200).x-.092,y*sg,-1.162))
# --- jeux : etirer les bords le long de l'envergure
def fente(o,din,dex,av=0.):
    M=o.matrix_world;I=M.inverted();P=[M@v.co for v in o.data.vertices];s=1 if sum(p.y for p in P)>0 else -1;Y=[abs(p.y) for p in P];y0,y1=min(Y),max(Y);n=len(P)
    my=sum(Y)/n;vy=sum((y-my)**2 for y in Y);dx=sum((y-my)*p.x for y,p in zip(Y,P))/vy;dz=sum((y-my)*p.z for y,p in zip(Y,P))/vy
    u=Vector((1,-dx*s,0)).normalized();W=[p.dot(u) for p in P]
    # bord avant local
    for v,p,y,w in zip(o.data.vertices,P,Y,W):
        k=(y-y0)/(y1-y0);d=-din*max(0,1-k*4)+dex*max(0,1-(1-k)*4);q=p+Vector((dx*d,s*d,dz*d))
        v.co=I@q
    o.data.update()
def avant(o,d):
    # avance le bord d'attaque de la piece vers l'aile
    a=Vector(o["axe"]).normalized();n=Vector((abs(a.y),-a.x*(1 if a.y>0 else -1),0)).normalized();R=o.matrix_world.to_3x3();P=[R@v.co for v in o.data.vertices];w=[p.dot(n) for p in P];m=max(w);lo=min(w)
    for v,p,k in zip(o.data.vertices,P,w):
        t=max(0,1-(m-k)/((m-lo)*.3));v.co=R.inverted()@(p+n*d*t)
    o.data.update()
for l in "GD":
    for i in range(1,7):
        o=O["SPOILER_%s%d"%(l,i)];fente(o,.005 if i==1 else .0075,.0075 if i<6 else .005);avant(o,.0055 if i<5 else .0035)
    fente(O["BEC_%s1"%l],0,.0075);fente(O["BEC_%s2"%l],.0075,.0075);fente(O["BEC_%s3"%l],.0075,.003);fente(O["BEC_%s4"%l],.003,0)
    fente(O["VOLET_%s1"%l],0,.008);fente(O["VOLET_%s2"%l],.008,0)
# --- carenage de volet exterieur : sous le volet et non sous l'aileron
for s,l in((1,"G"),(-1,"D")):
    v=O["VOLET_%s2"%l];r=O["RAIL_VOLET_%s3"%l];f=O["RAIL_FIXE_%s3"%l];a=O["AILERON_"+l]
    def bas(o,x,y):
        t=BVHTree.FromPolygons([o.matrix_world@q.co for q in o.data.vertices],[p.vertices for p in o.data.polygons]);h=t.ray_cast(Vector((x,y*s,-3)),Vector((0,0,1)));return h[0].z if h[0] else None
    dy=-.70;dx=.37;z0=bas(a,-4.55,10.228);z1=bas(v,-4.55+dx,10.228+dy);d=Vector((dx,dy*s,z1-z0));print(l,"rail",tuple(round(k,3) for k in d))
    r.location+=d;f.location+=d
bpy.context.view_layer.update()
