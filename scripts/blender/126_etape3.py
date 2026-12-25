# etape 3, 2026-12-24T11:59:58.421Z
import bpy,bmesh
from math import sin,cos,pi
from mathutils import Vector,Matrix
O=bpy.data.objects;MT=bpy.data.materials;CO=bpy.data.collections
MA=["INT_NOIR","INT_METAL","INT_ROUGE"]
def retire(me,mw,boites):
    bm=bmesh.new();bm.from_mesh(me);seen=set();S=[];n=0
    for v in bm.verts:
        if v.index in seen: continue
        pile=[v];il=[];seen.add(v.index)
        while pile:
            a=pile.pop();il.append(a)
            for e in a.link_edges:
                b=e.other_vert(a)
                if b.index not in seen: seen.add(b.index);pile.append(b)
        w=[mw@q.co for q in il];B=[(min([q[i] for q in w]),max([q[i] for q in w])) for i in range(3)]
        for b in boites:
            if len(il)==b[0] and all([abs(B[i][0]-b[1][i])<.006 for i in range(3)]): S+=il;n+=1
    bmesh.ops.delete(bm,geom=S,context='VERTS');bm.to_mesh(me);bm.free();return n
def ray(o,p,d):
    I=o.matrix_world.inverted();r=o.ray_cast(I@Vector(p),(I.to_3x3()@Vector(d)).normalized())
    return (o.matrix_world@r[1],(o.matrix_world.to_3x3()@r[2]).normalized()) if r[0] else None
def sangle(bm,P,N,l,e,m):
    an=[]
    for i,p in enumerate(P):
        d=(P[min(i+1,len(P)-1)]-P[max(i-1,0)]).normalized();n=(N[i]-d*N[i].dot(d)).normalized();b=d.cross(n)
        an.append([bm.verts.new(p+b*x*l/2+n*y) for x,y in((-1,0),(1,0),(1,e),(-1,e))])
    for i in range(len(P)-1):
        for k in range(4): bm.faces.new((an[i][k],an[i][(k+1)%4],an[i+1][(k+1)%4],an[i+1][k])).material_index=m
    bm.faces.new(an[0]).material_index=m;bm.faces.new(an[-1]).material_index=m
def boucle(bm,p,n,r=1.):
    n=Vector(n).normalized();a=n.orthogonal().normalized();M=Matrix((a,n.cross(a),n)).transposed().to_4x4();M.translation=p;s=24;an=[]
    for q,h in((.034,0),(.036,.006),(.033,.013),(.022,.013),(.020,.018)): an.append([bm.verts.new(M@Vector((q*r*cos(2*pi*i/s),q*r*sin(2*pi*i/s),h))) for i in range(s)])
    for k in range(4):
        for i in range(s): f=bm.faces.new((an[k][i],an[k][(i+1)%s],an[k+1][(i+1)%s],an[k+1][i]));f.material_index=1 if k<3 else 2;f.smooth=True
    bm.faces.new(an[-1]).material_index=2
def mail(bm,nom):
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new(nom);bm.to_mesh(me);bm.free()
    for m in MA: me.materials.append(MT[m])
    return me
def pose(nom,me,col,par,dec=Vector()):
    o=O.get(nom)
    if o is not None: O.remove(o,do_unlink=True)
    o=O.new(nom,me);CO[col].objects.link(o);o.location=dec;o.parent=par;o.matrix_parent_inverse=par.matrix_world.inverted()
# operateurs
fa=O["CB_FAUTEUIL_1"];print("op",fa.data.users,retire(fa.data,fa.matrix_world,[(56,(4.097,-.233,-.336)),(120,(4.196,.026,-.353))]));bpy.context.view_layer.update()
cx=4.22;bm=bmesh.new();zb=ray(fa,(cx,-.07,-.25),(0,0,-1))[0]
for g in(-1,1):
    P=[];N=[]
    for i in range(9):
        t=i/8;r=ray(fa,(cx+g*(.205-.18*t),-.125+.055*t,-.28),(0,0,-1))
        if r: P.append(r[0]+Vector((0,0,.005)));N.append(Vector((0,0,1)))
    sangle(bm,P,N,.045,.003,0)
    P=[Vector((cx+g*.085,-.30,.232))];N=[Vector((0,0,1))]
    for i in range(13):
        t=i/12;r=ray(fa,(cx+g*(.085-.055*t),.4,.205-.50*t),(0,-1,0));P.append(r[0]+Vector((0,.006,0)));N.append(Vector((0,1,.15)).normalized())
    P.append(zb+Vector((g*.018,-.02,.012)));N.append(Vector((0,.4,1)).normalized());sangle(bm,P,N,.042,.003,0)
boucle(bm,zb+Vector((0,0,.006)),(0,.1,1));mc=mail(bm,"CB_CEINTURE")
for i in range(5): pose("CB_CEINTURE_"+str(i+1),mc,"CB_CONSOLES",O["CB_FAUTEUIL_"+str(i+1)],Vector((-1.05*i,0,0)))
# pilotes
for s,g in(("G",1),("D",-1)):
    o=O["SIEGE_PILOTE_"+s];c=.548*g
    mir=[(56,(10.864,.583,-.034)),(56,(11.028,.579,-.149)),(56,(10.864,.433,-.034)),(56,(11.028,.319,-.149)),(144,(11.034,.522,-.136)),(120,(11.043,.531,-.121))]
    lar=[.08,.198,.08,.198,.052,.034]
    L=mir if g>0 else [(n,(b[0],-(b[1]+l),b[2])) for (n,b),l in zip(mir,lar)]
    print(s,"retire",retire(o.data,o.matrix_world,L));bpy.context.view_layer.update()
    bm=bmesh.new();zb=ray(o,(11.06,c,0),(0,0,-1))[0]
    for k in(-1,1):
        P=[];N=[]
        for i in range(10):
            t=i/9;r=ray(o,(10.985+.075*t,c+k*(.205-.18*t),-.03),(0,0,-1))
            if r: P.append(r[0]+Vector((0,0,.005)));N.append(Vector((0,0,1)))
        sangle(bm,P,N,.048,.003,0)
        P=[];N=[]
        for x in(10.76,10.80): P.append(Vector((x,c+k*.085,.474)));N.append(Vector((0,0,1)))
        for i in range(15):
            t=i/14;r=ray(o,(11.4,c+k*(.085-.05*t),.455-.55*t),(-1,0,0))
            if r and r[0].x<11.02: P.append(r[0]+Vector((.006,0,0)));N.append(Vector((1,0,.2)).normalized())
        P.append(zb+Vector((-.03,k*.02,.014)));N.append(Vector((.4,0,1)).normalized());sangle(bm,P,N,.045,.003,0)
    boucle(bm,zb+Vector((0,0,.007)),(.1,0,1));pose("CEINTURE_PILOTE_"+s,mail(bm,"CEINTURE_PILOTE_"+s),"CK_SIEGES",o)
# trappes de masques : descendre de 5 mm sous le plafond courbe
me=O["CB_EQUIPEMENT_PLAFOND"].data
for v in me.vertices:
    if v.co.z>.8 and abs(v.co.y-.22)<.07: v.co.z-=.007
for q in bpy.context.selected_objects: q.select_set(False)
for q in("CB_FAUTEUIL_1","SIEGE_PILOTE_G"): print(q,O[q].name in bpy.context.view_layer.objects)
bpy.ops.wm.save_mainfile()
