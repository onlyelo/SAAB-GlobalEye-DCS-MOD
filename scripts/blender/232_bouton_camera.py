# Bouton CAM des cinq pupitres (sous CALL) : voyant vert = j'ai la camera, voyant orange = je l'attends.
# Blender 4.5 (logiciels/), sur les deux fichiers : blender.exe -b blender/globaleye.blend --python scripts/blender/232_bouton_camera.py ; pareil avec globaleye_edm.blend (anime) ; puis 222_glb.py sur le premier.
import bpy,bmesh
from mathutils import Vector
D=bpy.data;O=D.objects;EDM="edm" in bpy.path.basename(D.filepath)
U=Vector((1,0,0));V=Vector((0,.66437,.74740));N=Vector((0,-.74740,.66437));B0=Vector((0,.778,-.0557))
W,H=.0235,.0155;ORG=B0+U*-.094+V*-.0125;GL=-N*.0022
UV=(520/4096,1-(2360.2+143.5)/4096,760/4096,1-2360.2/4096)   # case 146 de l'atlas des touches : "CAM"
def barre(b,x,mat):
    l,c=.0036,H/2-.0036;Z=[[b.verts.new(U*(x+a*l)+V*(c+d*.00075)+N*z) for a,d in((-1,-1),(1,-1),(1,1),(-1,1))] for z in(.0054,.0061)]
    for i in range(4): b.faces.new((Z[0][i],Z[0][(i+1)%4],Z[1][(i+1)%4],Z[1][i])).material_index=mat
    b.faces.new(Z[1]).material_index=mat
def fin(b,nom,mats):
    uv=b.loops.layers.uv.verify()
    for f in b.faces:
        for q in f.loops:
            p=q.vert.co;x,y=p.dot(U),p.dot(V)
            q[uv].uv=(UV[0]+(UV[2]-UV[0])*(x/(W-.0036)+.5),UV[1]+(UV[3]-UV[1])*(y/(H-.0036)+.5)) if mats[f.material_index]=="INT_TOUCHES" else (x/.05,y/.05)
    m=D.meshes.get(nom) or D.meshes.new(nom);m.materials.clear()   # avant to_mesh : vider la liste remet les numeros de matiere a zero
    for k in mats: m.materials.append(D.materials[k])
    b.to_mesh(m);b.free()
    return m
nuv=D.meshes["OP_APPEL"].uv_layers[0].name
b=bmesh.new();b.loops.layers.uv.new(nuv);R=[]
for z,e in((-.0015,0),(.0040,0),(.0052,.0009),(.0056,.0018)): R.append([b.verts.new(U*a*(W/2-e)+V*c*(H/2-e)+N*z) for a,c in((-1,-1),(1,-1),(1,1),(-1,1))])
for a,c in zip(R,R[1:]):
    for i in range(4): b.faces.new((a[i],a[(i+1)%4],c[(i+1)%4],c[i]))
b.faces.new(R[-1]).material_index=1
barre(b,-.0045,2);touche=fin(b,"OP_CAMERA",["INT_BOUTON","INT_TOUCHES","INT_VERT"])
b=bmesh.new();b.loops.layers.uv.new(nuv);barre(b,.0045,0);orange=fin(b,"OP_CAMERA_ATT",["INT_JAUNE"])
col=D.collections["CB_CONSOLES"];cc=D.collections["CONNECTEURS_COCKPIT"]
for o in list(O):
    if o.name.startswith(("CB_OP","PTR_OP")) and "_CAMERA" in o.name: O.remove(o)
for i in range(1,6):
    org=ORG+U*O["CONSOLE_%d"%i].location.x;arg=5051+100*i
    o=O.new("CB_OP%d_CAMERA"%i,touche);col.objects.link(o);o.location=org;o.rotation_mode="QUATERNION"
    for k,v in dict(clic="PTR_OP%d_CAMERA"%i,cmd="clic",arg=arg,titre="Poste %d caméra : la prendre, la demander ou la rendre"%i,systeme="OPERATEURS",genre="CAUT",typ="BOUTON",glisse=[float(x) for x in GL],vmin=0.,vmax=1.,pas=1.,noms="",defaut=0.,lampe=arg+2000).items(): o[k]=v
    a=O.new("CB_OP%d_CAMERA_ATT"%i,orange);col.objects.link(a);a.parent=o;a["lampe"]=arg+3000
    e=O.new("PTR_OP%d_CAMERA"%i,None);cc.objects.link(e);e.empty_display_type="CUBE";e.parent=o;e["edm_type"]="Connector";e.location=N*.004;e.empty_display_size=.01175
    if EDM:
        old=D.actions.get("%d_%s"%(arg,o.name))
        if old: D.actions.remove(old)
        act=D.actions.new("%d_%s"%(arg,o.name));act.use_fake_user=False;o.animation_data_create();o.animation_data.action=act
        for ax in range(3):
            f=act.fcurves.new("location",index=ax);f.keyframe_points.add(2)
            for q,t in enumerate((0.,1.)): f.keyframe_points[q].co=(100+100*t,org[ax]+GL[ax]*t);f.keyframe_points[q].interpolation="LINEAR"
            f.update()
bpy.context.view_layer.update();print("CAMERA",EDM,[tuple(round(x,4) for x in O["CB_OP%d_CAMERA"%i].matrix_world.translation) for i in(1,2,5)],len(touche.polygons))
bpy.ops.wm.save_mainfile()
