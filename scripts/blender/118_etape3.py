# etape 3, 2026-12-24T11:55:43.999Z
import bpy,bmesh
from math import sin,cos,pi
from mathutils import Vector,Matrix
O=bpy.data.objects;MT=bpy.data.materials;CO=bpy.data.collections
m=MT.get("GE_LUEUR_VERTE")
if m is None: m=MT.new("GE_LUEUR_VERTE");m.use_nodes=True
b=[n for n in m.node_tree.nodes if n.type=="BSDF_PRINCIPLED"][0]
b.inputs["Base Color"].default_value=(.25,.8,.4,1);b.inputs["Emission Color"].default_value=(.15,1,.35,1);b.inputs["Emission Strength"].default_value=1.2;b.inputs["Roughness"].default_value=.4
def tube(bm,P,r,s,mi):
    an=[]
    for i,p in enumerate(P):
        d=((P[i+1]-p) if i<len(P)-1 else (p-P[i-1])).normalized()
        if 0<i<len(P)-1: d=((P[i+1]-p).normalized()+(p-P[i-1]).normalized()).normalized()
        a=d.cross(Vector((1,0,0))).normalized();c=d.cross(a)
        an.append([bm.verts.new(p+(a*cos(2*pi*k/s)+c*sin(2*pi*k/s))*r) for k in range(s)])
    for i in range(len(P)-1):
        for k in range(s):
            f=bm.faces.new((an[i][k],an[i][(k+1)%s],an[i+1][(k+1)%s],an[i+1][k]));f.material_index=mi;f.smooth=True
    bm.faces.new(an[0]).material_index=mi;bm.faces.new(an[-1]).material_index=mi
for s in("AR","AV"):
    o=O["MAIN_COURANTE_"+s];me=o.data
    v=[q.co.copy() for q in me.vertices];print(s,len(v),[tuple(round(x,3) for x in q) for q in v[::6]])
    bm=bmesh.new()
    # tube metal avec retour arrondi en bas, ligne lumineuse verte dessous
    P=[Vector((0,-.055,-.78)),Vector((0,-.012,-.70)),Vector((0,0,-.60)),Vector((0,0,.0)),Vector((0,0,.52)),Vector((0,.02,.60)),Vector((0,.075,.645)),Vector((0,.13,.62)),Vector((0,.15,.55))]
    tube(bm,P,.0135,14,0)
    tube(bm,[Vector((0,.15,.55)),Vector((0,.15,0)),Vector((0,.15,-.62))],.007,10,1)
    for z in(-.6,): tube(bm,[Vector((0,.15,z)),Vector((0,.0,z-.02))],.006,8,0)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);bm.to_mesh(me);bm.free()
    if len(me.materials)<2: me.materials.append(m)
rv=O["RADOME_VENTRAL"]
for s,g in(("G",1),("D",-1)):
    r=rv.ray_cast(Vector((6.25,2.4*g,-1.54)),Vector((0,-g,0)));n=r[2].normalized();a=(Vector((1,0,0))-n*n.x).normalized();M=Matrix((a,n.cross(a),n)).transposed().to_4x4();M.translation=r[1];bm=bmesh.new()
    P=[(.17,0,.002),(-.10,.06,.002),(-.10,-.06,.002),(-.10,.06,.05),(-.10,-.06,.05),(-.10,.052,.043),(-.10,-.052,.043),(-.10,.052,.004),(-.10,-.052,.004)]
    v=[bm.verts.new(M@Vector((-x,y,z))) for x,y,z in P]
    for q,k in(((0,3,4),0),((0,1,3),0),((0,4,2),0),((3,5,6,4),0),((1,7,5,3),0),((2,4,6,8),0),((5,7,8,6),1)): bm.faces.new([v[i] for i in q]).material_index=k
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);nm="PRISE_RADAR_"+s;o=O.get(nm)
    if o: O.remove(o,do_unlink=True)
    me=bpy.data.meshes.new(nm);bm.to_mesh(me);bm.free();me.materials.append(MT["GE_PEINTURE"]);me.materials.append(MT["GE_NOIR"]);o=O.new(nm,me);CO["CAPTEURS"].objects.link(o)
