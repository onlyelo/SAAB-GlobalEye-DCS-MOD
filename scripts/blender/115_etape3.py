# etape 3, 2026-12-24T11:54:24.463Z
import bpy,bmesh
from math import sin,cos,pi
from mathutils import Vector,Matrix
O=bpy.data.objects;MT=bpy.data.materials;CO=bpy.data.collections
def tir(o,p,d):
    M=o.matrix_world;I=M.inverted();d=Vector(d).normalized()
    r=o.ray_cast(I@Vector(p),(I.to_3x3()@d).normalized())
    if not r[0]: raise ValueError("rien "+o.name+str(p))
    return M@r[1],(M.to_3x3()@r[2]).normalized()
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
rv=O["RADOME_VENTRAL"]
for s,g in(("G",1),("D",-1)):
    # boitier 4 cases a l'avant du radome ventral : barillet pointe vers l'avant-exterieur
    p,n=tir(rv,(6.55,1.6*g,-1.72),(0,-g,0));ax=(Vector((.62,.75*g,-.05))).normalized()
    M=rep(p-ax*.10,ax,(0,0,1));bm=bmesh.new()
    tour(bm,M,[(.105,-.12),(.105,.17),(.098,.185),(.086,.187),(.084,.176),(0,.176)],32,[0,0,1,1,1])
    boite(bm,M,(0,0,.180),(.10,.10,.012),1)
    for a in(-.022,.022):
        for b in(-.022,.022): boite(bm,M,(a,b,.187),(.034,.034,.004),2)
    fin(bm,"DETECTEUR_RADAR_"+s,["GE_PEINTURE","GE_BLANC","GE_NOIR"],"CAPTEURS")
    # prise d'air triangulaire affleurante, juste au-dessus
    p,n=tir(rv,(6.42,1.6*g,-1.42),(0,-g,0));M=rep(p,n,(1,0,0));bm=bmesh.new()
    P=[(.17,0,.002),(-.10,.075,.002),(-.10,-.075,.002),(-.10,.075,.055),(-.10,-.075,.055),(-.10,.066,.047),(-.10,-.066,.047),(-.10,.066,.004),(-.10,-.066,.004)]
    v=[bm.verts.new(M@Vector((-x,y,z))) for x,y,z in P]
    for q,m in(((0,3,4),0),((0,1,3),0),((0,4,2),0),((3,5,6,4),0),((1,7,5,3),0),((2,4,6,8),0),((5,7,8,6),1)):
        bm.faces.new([v[i] for i in q]).material_index=m
    fin(bm,"PRISE_RADAR_"+s,["GE_PEINTURE","GE_NOIR"],"CAPTEURS")
    # detecteur rond devant le bord d'attaque
    best=None
    for nm in("KARMAN","AILE_RACINE_"+s,"PHARE_BOITE_"+s):
        o=O.get(nm)
        if o is None: continue
        I=o.matrix_world.inverted();r=o.ray_cast(I@Vector((5.6,2.6*g,-1.42)),(I.to_3x3()@Vector((-.55,-.55*g,.02))).normalized())
        if r[0]:
            q=o.matrix_world@r[1]
            if best is None or q.x>best[0].x: best=(q,r[2],nm)
    print(s,"detecteur aile",best[2],[round(x,2) for x in best[0]],[round(x,2) for x in best[1]])
    ax=Vector((.75,.62*g,-.12)).normalized();M=rep(best[0],ax,(0,0,1));bm=bmesh.new()
    tour(bm,M,[(.105,-.10),(.10,.03),(.088,.05),(.05,.05),(.05,.062),(.034,.062),(.032,.052),(0,.056)],32,[0,1,1,1,1,2,3]);fin(bm,"DETECTEUR_AILE_"+s,["GE_PEINTURE","GE_BLANC","GE_NOIR","GE_PHARE"],"CAPTEURS")
    # grille a deux volets sous le premier bec
    bc=O["BEC_"+s+"1"];p,n=tir(bc,(3.45,2.42*g,-2.2),(0,0,1));M=rep(p,n,(-.6,.8*g,0));bm=bmesh.new()
    boite(bm,M,(0,0,.001),(.34,.075,.004),1)
    for q in((0,.043,.37,.012),(0,-.043,.37,.012),(.18,0,.012,.098),(-.18,0,.012,.098),(0,0,.02,.08)): boite(bm,M,(q[0],q[1],.003),(q[2],q[3],.008),0)
    fin(bm,"GRILLE_BEC_"+s,["GE_METAL_POLI","GE_NOIR"],"AILES",bc)
    # bossage arriere bas : detecteur rond et lance-leurres 8 cases
    rl=O["RADOME_LATERAL_"+s]
    p,n=tir(rl,(-4.15,2.2*g,-1.40),(0,-g,.1));M=rep(p,n,(0,0,1));bm=bmesh.new()
    tour(bm,M,[(.075,-.02),(.072,.03),(.06,.045),(.036,.045),(.034,.035),(0,.04)],28,[0,1,1,2,3]);fin(bm,"DETECTEUR_BAS_"+s,["GE_PEINTURE","GE_BLANC","GE_NOIR","GE_PHARE"],"CAPTEURS")
    p,n=tir(rl,(-3.84,2.2*g,-1.47),(0,-g,.25));M=rep(p,n,(1,0,0));bm=bmesh.new()
    boite(bm,M,(0,0,.006),(.20,.12,.022),0)
    for i in range(4):
        for j in(0,1): tour(bm,M@Matrix.Translation(Vector((-.069+.046*i,-.026+.052*j,.0172))),[(.0185,0),(.0185,.0045),(.015,.0045),(.0145,.0015),(0,.0015)],14,[0,0,1,1])
    fin(bm,"LANCE_LEURRES_"+s,["GE_BLANC","GE_NOIR"],"CAPTEURS")
ra=O["RADAR_AR"];p,n=tir(ra,(-4,0,3.62),(1,0,0));print("face ar radar",[round(x,3) for x in p],[round(x,2) for x in n])
v=[ra.matrix_world@x.co for x in ra.data.vertices];zt=max([q.z for q in v if q.x<p.x+.06]);print("haut",round(zt,3))
bm=bmesh.new();M=rep(Vector((p.x-.02,0,zt-.075)),(-1,0,0),(0,1,0))
boite(bm,M,(0,0,.0),(.30,.11,.05),0);boite(bm,M,(0,0,.045),(.26,.085,.06),1);fin(bm,"FEU_ANTICOLLISION_RADAR",["GE_PEINTURE","GE_FEU_ROUGE"],"FEUX")
src=O["ANTENNE_DOS_5"]
for nm,x,e in(("ANTENNE_DOS_6",-2.2,.62),("ANTENNE_DOS_7",-4.15,.62),("ANTENNE_DOS_8",8.35,.7)):
    o=O.get(nm)
    if o is None: o=O.new(nm,src.data.copy());CO["ANTENNES"].objects.link(o)
    w=[src.matrix_world@q.co for q in src.data.vertices];c=Vector(((min([q.x for q in w])+max([q.x for q in w]))/2,0,min([q.z for q in w])))
    for i,q in enumerate(o.data.vertices): q.co=(w[i]-c)*e
    o.location=(x,0,1.33)
bpy.context.view_layer.update()
