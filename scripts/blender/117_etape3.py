# etape 3, 2026-12-24T11:55:22.894Z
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
            f.material_index=mi[k];f.smooth=True
def boite(bm,M,c,d,mi):
    v=[bm.verts.new(M@Vector((c[0]+x*d[0]/2,c[1]+y*d[1]/2,c[2]+z*d[2]/2))) for x in(-1,1) for y in(-1,1) for z in(-1,1)]
    for q in((0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)):
        f=bm.faces.new([v[i] for i in q]);f.material_index=mi
def fin(bm,nom,mats,col,par=None):
    o=O.get(nom)
    if o is not None: O.remove(o,do_unlink=True)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges:
        if len(e.link_faces)==2 and e.calc_face_angle(0)>.6: e.smooth=False
    if par is not None: bmesh.ops.translate(bm,verts=bm.verts,vec=-par.matrix_world.translation)
    me=bpy.data.meshes.new(nom);bm.to_mesh(me);bm.free()
    for m in mats: me.materials.append(MT[m])
    o=O.new(nom,me);CO[col].objects.link(o)
    if par is not None: o.parent=par;o.matrix_parent_inverse=Matrix()
    return o
def ray(o,p,d):
    I=o.matrix_world.inverted();r=o.ray_cast(I@Vector(p),(I.to_3x3()@Vector(d)).normalized())
    return (o.matrix_world@r[1],r[2]) if r[0] else None
rv=O["RADOME_VENTRAL"];ka=O["KARMAN"]
for z in(-1.45,-1.5,-1.55,-1.6): 
    for x in(6.0,6.2,6.4):
        a=ray(rv,(x,2.4,z),(0,-1,0));b=ray(ka,(x,2.4,z),(0,-1,0));print(x,z,"radome",round(a[0].y,2) if a else None,"karman",round(b[0].y,2) if b else None)
for s,g in(("G",1),("D",-1)):
    o=O["DETECTEUR_VENTRE_"+s];me=o.data;k=[i for i,m in enumerate(me.materials) if m.name=="GE_PHARE"][0]
    fs=[f for f in me.polygons if f.material_index==k];C=Vector();A=0
    for f in fs: C+=f.center*f.area;A+=f.area
    C/=A;N=Vector();vb=sum([q.co for q in me.vertices],Vector())/len(me.vertices)
    for f in fs: N+=f.normal*f.area*(1 if f.normal.dot(C-vb)>0 else -1)
    N.normalize();h=max([(q.co-C).dot(N) for q in me.vertices]);M=rep(o.matrix_world@C,N,(0,0,1));bm=bmesh.new()
    boite(bm,M,(0,0,h+.001),(.074,.074,.012),0)
    for a in(-.017,.017):
        for b in(-.017,.017): boite(bm,M,(a,b,h+.008),(.027,.027,.004),1)
    fin(bm,"DETECTEUR_RADAR_"+s,["GE_BLANC","GE_NOIR"],"CAPTEURS");print(s,[round(x,2) for x in N],round(h,3))
    r=ray(ka,(5.6,2.6*g,-1.42),(-.55,-.55*g,.02));ax=Vector((.75,.62*g,-.12)).normalized();M=rep(r[0]+ax*.045,ax,(0,0,1));bm=bmesh.new()
    tour(bm,M,[(.105,-.12),(.10,.03),(.088,.05),(.05,.05),(.05,.062),(.034,.062),(.032,.052),(0,.056)],32,[0,1,1,1,1,2,3]);fin(bm,"DETECTEUR_AILE_"+s,["GE_PEINTURE","GE_BLANC","GE_NOIR","GE_PHARE"],"CAPTEURS")
    bc=O["BEC_"+s+"1"];r=ray(bc,(3.45,2.42*g,-2.2),(0,0,1));M=rep(r[0],r[1],(-.6,.8*g,0));bm=bmesh.new()
    boite(bm,M,(0,0,.001),(.34,.075,.004),1)
    for q in((0,.043,.37,.012),(0,-.043,.37,.012),(.18,0,.012,.098),(-.18,0,.012,.098),(0,0,.02,.08)): boite(bm,M,(q[0],q[1],.003),(q[2],q[3],.008),0)
    fin(bm,"GRILLE_BEC_"+s,["GE_METAL_POLI","GE_NOIR"],"AILES",bc)
    rl=O["RADOME_LATERAL_"+s]
    for (cx,nm) in((-4.16,"D"),(-3.9,"L")):
        w=[f for f in rl.data.polygons if abs(f.center.x-cx)<.09]
        zm=(min([f.center.z for f in w])+max([f.center.z for f in w]))/2;r=ray(rl,(cx,2.4*g,zm),(0,-g,0));bm=bmesh.new()
        if nm=="D":
            M=rep(r[0],r[1],(0,0,1));tour(bm,M,[(.078,-.02),(.075,.03),(.062,.045),(.037,.045),(.035,.035),(0,.04)],28,[0,1,1,2,3]);fin(bm,"DETECTEUR_BAS_"+s,["GE_PEINTURE","GE_BLANC","GE_NOIR","GE_PHARE"],"CAPTEURS")
        else:
            M=rep(r[0],r[1],(1,0,0));boite(bm,M,(0,0,.002),(.20,.12,.03),0)
            for i in range(4):
                for j in(0,1): tour(bm,M@Matrix.Translation(Vector((-.069+.046*i,-.026+.052*j,.0172))),[(.0185,0),(.0185,.0045),(.015,.0045),(.0145,.0015),(0,.0015)],14,[0,0,1,1])
            fin(bm,"LANCE_LEURRES_"+s,["GE_BLANC","GE_NOIR"],"CAPTEURS")
src=O["ANTENNE_DOS_5"];w=[src.matrix_world@q.co for q in src.data.vertices];c=Vector(((min([q.x for q in w])+max([q.x for q in w]))/2,0,min([q.z for q in w])))
for nm,x,e in(("ANTENNE_DOS_6",-2.2,.62),("ANTENNE_DOS_7",-4.15,.62),("ANTENNE_DOS_8",8.35,.7)):
    o=O.get(nm)
    if o is None: o=O.new(nm,src.data.copy());CO["ANTENNES"].objects.link(o)
    for i,q in enumerate(o.data.vertices): q.co=(w[i]-c)*e
    o.location=(x,0,1.325)
for n in("PORTE_PRINCIPALE","ESCALIER_BAS","ESCALIER_HAUT","POTEAU_RAMPE_AR","MAIN_COURANTE_AR","MAIN_COURANTE_AV","POTEAU_RAMPE_AV"):
    o=O[n];print(n,{k:(o[k].to_list() if hasattr(o[k],"to_list") else o[k]) for k in o.keys()})
