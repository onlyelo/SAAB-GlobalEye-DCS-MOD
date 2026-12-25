# etape 3, 2026-12-24T11:54:53.567Z
import bpy,bmesh
from math import sin,cos,pi
from mathutils import Vector,Matrix
O=bpy.data.objects;MT=bpy.data.materials;CO=bpy.data.collections
def rep(p,n,av):
    n=Vector(n).normalized();a=Vector(av);a=(a-n*a.dot(n)).normalized();b=n.cross(a)
    M=Matrix((a,b,n)).transposed().to_4x4();M.translation=p;return M
def tour(bm,M,pr,s,mi):
    an=[]
    for r,h in pr:
        if r>1e-6: an.append([bm.verts.new(M@Vector((r*cos(2*pi*i/s),r*sin(2*pi*i/s),h))) for i in range(s)])
        else: an.append([bm.verts.new(M@Vector((0,0,h)))])
    for k in range(len(an)-1):
        A,B=an[k],an[k+1]
        for i in range(s):
            j=(i+1)%s
            if len(A)==1: f=bm.faces.new((A[0],B[i],B[j]))
            elif len(B)==1: f=bm.faces.new((A[i],A[j],B[0]))
            else: f=bm.faces.new((A[i],A[j],B[j],B[i]))
            f.material_index=mi[k] if isinstance(mi,list) else mi;f.smooth=True
def boite(bm,M,c,d,mi):
    v=[bm.verts.new(M@Vector((c[0]+x*d[0]/2,c[1]+y*d[1]/2,c[2]+z*d[2]/2))) for x in(-1,1) for y in(-1,1) for z in(-1,1)]
    for q in((0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)):
        f=bm.faces.new([v[i] for i in q]);f.material_index=mi
def fin(bm,nom,mats,col):
    o=O.get(nom)
    if o is not None: O.remove(o,do_unlink=True)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges:
        if len(e.link_faces)==2 and e.calc_face_angle(0)>.6: e.smooth=False
    me=bpy.data.meshes.new(nom);bm.to_mesh(me);bm.free()
    for m in mats: me.materials.append(MT[m])
    o=O.new(nom,me);CO[col].objects.link(o);return o
for s,g in(("G",1),("D",-1)):
    # plaque a 4 cases sur le detecteur ventral deja en place
    o=O["DETECTEUR_VENTRE_"+s];me=o.data;C=Vector();N=Vector();A=0
    k=[i for i,m in enumerate(me.materials) if m.name=="GE_PHARE"][0]
    for f in me.polygons:
        if f.material_index==k: C+=(o.matrix_world@f.center)*f.area;N+=f.normal*f.area;A+=f.area
    C/=A;N.normalize();M=rep(C,N,(0,0,1));bm=bmesh.new()
    boite(bm,M,(0,0,.012),(.086,.086,.014),0)
    for a in(-.02,.02):
        for b in(-.02,.02): boite(bm,M,(a,b,.02),(.031,.031,.004),1)
    fin(bm,"DETECTEUR_RADAR_"+s,["GE_BLANC","GE_NOIR"],"CAPTEURS")
    print(s,"detecteur",[round(x,2) for x in C],[round(x,2) for x in N])
    o=O["DETECTEUR_AILE_"+s];o.location=Vector((.75,.62*g,-.12)).normalized()*.045
    rl=O["RADOME_LATERAL_"+s];v=[rl.matrix_world@q.co for q in rl.data.vertices]
    if s=="G":
        for x in(-4.3,-4.2,-4.1,-4.0,-3.9,-3.8,-3.7):
            w=[q for q in v if abs(q.x-x)<.05]
            if w: print(x,"z",round(min([q.z for q in w]),2),round(max([q.z for q in w]),2),"y",round(max([q.y for q in w]),2))
    bv=None
    for (cx,nm) in((-4.16,"D"),(-3.9,"L")):
        w=[f for f in rl.data.polygons if abs(f.center.x-cx)<.09]
        zm=(min([f.center.z for f in w])+max([f.center.z for f in w]))/2
        I=rl.matrix_world.inverted();r=rl.ray_cast(I@Vector((cx,2.4*g,zm)),Vector((0,-g,0)))
        if not r[0]: print("rate",cx,zm);continue
        bm=bmesh.new()
        if nm=="D":
            M=rep(r[1],r[2],(0,0,1));tour(bm,M,[(.078,-.02),(.075,.03),(.062,.045),(.037,.045),(.035,.035),(0,.04)],28,[0,1,1,2,3]);fin(bm,"DETECTEUR_BAS_"+s,["GE_PEINTURE","GE_BLANC","GE_NOIR","GE_PHARE"],"CAPTEURS")
        else:
            M=rep(r[1],r[2],(1,0,0));boite(bm,M,(0,0,.002),(.20,.12,.03),0)
            for i in range(4):
                for j in(0,1): tour(bm,M@Matrix.Translation(Vector((-.069+.046*i,-.026+.052*j,.0172))),[(.0185,0),(.0185,.0045),(.015,.0045),(.0145,.0015),(0,.0015)],14,[0,0,1,1])
            fin(bm,"LANCE_LEURRES_"+s,["GE_BLANC","GE_NOIR"],"CAPTEURS")
src=O["ANTENNE_DOS_5"];w=[src.matrix_world@q.co for q in src.data.vertices];c=Vector(((min([q.x for q in w])+max([q.x for q in w]))/2,0,min([q.z for q in w])))
for nm,x,e in(("ANTENNE_DOS_6",-2.2,.62),("ANTENNE_DOS_7",-4.15,.62),("ANTENNE_DOS_8",8.35,.7)):
    o=O.get(nm)
    if o is None: o=O.new(nm,src.data.copy());CO["ANTENNES"].objects.link(o)
    for i,q in enumerate(o.data.vertices): q.co=(w[i]-c)*e
    o.location=(x,0,1.325)
bpy.context.view_layer.update()
