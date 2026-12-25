# etape 3, 2026-12-24T11:56:09.260Z
import bpy,bmesh
from math import sin,cos,pi
from mathutils import Vector,Matrix
O=bpy.data.objects
def tube(bm,P,r,s,mi):
    an=[]
    for i,p in enumerate(P):
        if 0<i<len(P)-1: d=((P[i+1]-p).normalized()+(p-P[i-1]).normalized()).normalized()
        elif i==0: d=(P[1]-p).normalized()
        else: d=(p-P[i-1]).normalized()
        a=d.cross(Vector((1,0,0))).normalized();c=d.cross(a)
        an.append([bm.verts.new(p+(a*cos(2*pi*k/s)+c*sin(2*pi*k/s))*r) for k in range(s)])
    for i in range(len(P)-1):
        for k in range(s):
            f=bm.faces.new((an[i][k],an[i][(k+1)%s],an[i+1][(k+1)%s],an[i+1][k]));f.material_index=mi;f.smooth=True
    bm.faces.new(an[0]).material_index=mi;bm.faces.new(an[-1]).material_index=mi
# meme trace que l'ancienne main courante : de l'articulation (0) a z=-1.38
P=[Vector(p) for p in((0,-.012,-.012),(0,.012,-.30),(0,.032,-.60),(0,.052,-.95),(0,.068,-1.28),(0,.066,-1.33),(0,.052,-1.38))]
for s in("AR","AV"):
    me=O["MAIN_COURANTE_"+s].data;bm=bmesh.new()
    tube(bm,P,.0125,14,0)
    e=Vector((0,.055,0))
    tube(bm,[P[0]+e+Vector((0,0,-.05)),P[1]+e,P[2]+e,P[3]+e,P[4]+e+Vector((0,0,.03))],.007,10,1)
    for i in(1,2,3): tube(bm,[P[i],P[i]+e],.0045,8,0)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);bm.to_mesh(me);bm.free()
    v=[q.co for q in me.vertices];print(s,"z",round(min([q.z for q in v]),3),round(max([q.z for q in v]),3),[m.name for m in me.materials])
# controle porte fermee : la main courante reste-t-elle dans l'epaisseur porte/escalier ?
bpy.context.view_layer.update()
for n in("PORTE_PRINCIPALE","ESCALIER_HAUT","ESCALIER_BAS","MAIN_COURANTE_AR","MAIN_COURANTE_AV"):
    o=O[n];w=[o.matrix_world@q.co for q in o.data.vertices];print(n,[(round(min([q[i] for q in w]),2),round(max([q[i] for q in w]),2)) for i in range(3)])
for s in("G","D"):
    for n in("PRISE_RADAR_","DETECTEUR_RADAR_","DETECTEUR_AILE_","GRILLE_BEC_","DETECTEUR_BAS_","LANCE_LEURRES_","CARENAGE_QUILLE_","GRILLE_AR_","SORTIE_RONDE_"): 
        if O.get(n+s) is None: print("MANQUE",n+s)
