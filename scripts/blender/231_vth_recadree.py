# VTH recadrée sur la tête du pilote (œil réel en jeu : 11.16, 0.53, 0.60) : verre bombe sans cadre, bras noir en haut et a droite, platine d'articulation. Usage : blender -b x.blend --python ce_fichier -- essai|ecrire
import bpy,bmesh,math,sys,re
from mathutils import Vector,Matrix,Quaternion
from mathutils.bvhtree import BVHTree
MODE=sys.argv[sys.argv.index('--')+1]
RAC="D:/DEVELOPPEMENT/GLOBALEYE-DCS/"
src=open(RAC+"scripts/blender/167_etape3.py",encoding="utf8").read()
exec(src[:src.index("def bvh(o)")])   # outils de modelage communs
bpy.context.view_layer.update()
YP=.53;PIV=Vector((11.47,YP,.865));a=math.radians(18)
SX,SY=.712,.835
F=Matrix.Translation((11.435,YP,.606))@Matrix(((0,math.sin(a),-math.cos(a)),(-1,0,0),(0,math.cos(a),math.sin(a)))).to_4x4()
# contour, d'apres la photo de reference : dessus plat, flancs larges, bas bombe
G=[(-.105,.095),(-.1325,.086),(-.152,.066),(-.1645,.0354),(-.170,0),(-.167,-.029),(-.158,-.054),(-.141,-.0725),(-.113,-.084),(-.057,-.0945),(0,-.097)]
P=[(0,.097),(-.055,.0968)]+G+[(-x,y) for x,y in G[-2::-1]]+[(.055,.0968)]
P=[(x*SX,y*SY) for x,y in P]
N=len(P);C=[]
for i in range(N):
    p=[Vector((*P[(i+k)%N],0)) for k in(-1,0,1,2)]
    for k in range(8):
        t=k/8;C.append((.5*((2*p[1])+(p[2]-p[0])*t+(2*p[0]-5*p[1]+4*p[2]-p[3])*t*t+(3*p[1]-p[0]-3*p[2]+p[3])*t**3)).to_2d())
W2=max(p.x for p in C);H2=(max(p.y for p in C)-min(p.y for p in C))/2;RS=.50
def zz(u,v): return (u*u+v*v)/(2*RS)-.012
def pt(u,v,dz=0): return F@Vector((u,v,zz(u,v)+dz))-PIV
print("verre",round(W2*2,4),round(H2*2,4))
n=len(C)
nor=[]
for i in range(n):
    d=(C[(i+1)%n]-C[i-1]).normalized();q=Vector((d.y,-d.x));nor.append(q if q.dot(C[i])>0 else -q)
# ---- verre
bm=bmesh.new();uv=bm.loops.layers.uv.new("Float2");GU={}
def nap(dz,sg,ret):
    c=bm.verts.new(pt(0,0,dz));GU[c]=(0,0);rows=[]
    for k in range(1,11):
        r=[]
        for p,q in zip(C,nor):
            e=p*(k/10)-(q*ret if k==10 else q*0);w=bm.verts.new(pt(e.x,e.y,dz));GU[w]=(e.x,e.y);r.append(w)
        rows.append(r)
    for i in range(n): bm.faces.new((c,rows[0][i],rows[0][(i+1)%n])[::sg])
    for A,B in zip(rows,rows[1:]):
        for i in range(n): bm.faces.new((A[i],B[i],B[(i+1)%n],A[(i+1)%n])[::sg])
    return rows[-1]
A=nap(.0022,1,.0007);B=nap(-.0022,-1,.0007)
M_=[]
for p in C: w=bm.verts.new(pt(p.x,p.y,0));GU[w]=(p.x,p.y);M_.append(w)
for i in range(n):
    j=(i+1)%n;bm.faces.new((A[i],M_[i],M_[j],A[j]));bm.faces.new((M_[i],B[i],B[j],M_[j]))
bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
for f in bm.faces:
    f.smooth=True
    for l in f.loops: u,v=GU[l.vert];l[uv].uv=(.5-u/(2*W2),.5+v/(2*H2))
for e in bm.edges: e.smooth=e.calc_face_angle(0)<.5
mv=D.meshes.new("VERRE_VISEUR");bm.to_mesh(mv);bm.free()
mat=D.materials.get("INT_VERRE_VTH")
if not mat: mat=D.materials["INT_VERRE"].copy();mat.name="INT_VERRE_VTH"
mv.materials.append(mat)
# ---- bras : suit le dessus puis le flanc droit (vu du pilote)
bm=bmesh.new();ID=Matrix.Translation(-PIV)
top=max(range(n),key=lambda i:-abs(C[i].x+.092*SX)+(9 if C[i].y>.05*SY else 0))
sens=1 if C[(top+4)%n].x>C[top].x else -1
I=[];i=top
while True:
    I.append(i)
    if C[i].x>.10*SX and C[i].y<.004: break
    i=(i+sens)%n
L=[C[i]+nor[i]*.0045 for i in I]
S=[0]
for p,q in zip(L,L[1:]): S.append(S[-1]+(q-p).length)
an=[]
for k,(i,p) in enumerate(zip(I,L)):
    s=S[k];r=S[-1]-s;f=min(1,(.35+.65*math.sqrt(min(1,s/.010))),(.45+.55*math.sqrt(min(1,r/.030))))
    q=nor[i];gros=1+.25*math.exp(-((p.x-.105*SX)/(.05*SX))**2)*(1 if p.y>.03 else .3)
    ring=[]
    for m in range(16):
        w=2*pi*m/16;ca,sa=cos(w),sin(w);e=abs(ca)**.75*(1 if ca>0 else -1);g=abs(sa)**.75*(1 if sa>0 else -1)
        b=p+q*(e*.0078*f*gros+.0015*gros);ring.append(bm.verts.new(pt(b.x,b.y,g*.0095*f*gros)))
    an.append(ring)
for A_,B_ in zip(an,an[1:]):
    for m in range(16): f=bm.faces.new((A_[m],A_[(m+1)%16],B_[(m+1)%16],B_[m]));f.material_index=NOI;f.smooth=True
for q in(an[0],an[-1]): bm.faces.new(q).material_index=NOI
# pinces du verre
def rep2(u,v,h):
    o=pt(u,v,h);nz=(F.to_3x3()@Vector((-u/RS,-v/RS,1))).normalized();return rep(o,nz,F.to_3x3()@Vector((0,1,0)))
for u in(-.062*SX,.030*SX):
    v=min((abs(p.x-u),p.y) for p in C if p.y>.05*SY)[1]
    boite(bm,rep2(u,v-.0035,.0034),(0,0,0),(.011,.024,.0030),PLA,.0011,2);vis(bm,rep2(u-.006,v-.0035,.0050),.0024);vis(bm,rep2(u+.006,v-.0035,.0050),.0024)
j=min(range(n),key=lambda i:abs(C[i].y-.030*SY)+(9 if C[i].x<0 else 0));p=C[j]-nor[j]*.0035
boite(bm,rep2(p.x,p.y,.0034),(0,0,0),(.024,.011,.0030),PLA,.0011,2);vis(bm,rep2(p.x,p.y+.006,.0050),.0024);vis(bm,rep2(p.x,p.y-.006,.0050),.0024)
# montant : du bras (cote droit) a la platine d'articulation
U=.102*SX;v0=min((abs(p.x-U),p.y) for p in C if p.y>.05*SY)[1]
bas=pt(U,v0+.004,0);yb=bas.y
haut=Vector((0,yb+.004,-.020));mil=(bas+haut)/2+Vector((.004,0,0));SEC=[]
for t in range(9):
    s=t/8;p=(bas*(1-s)**2+mil*2*s*(1-s)+haut*s*s);d=((mil-bas)*(1-s)+(haut-mil)*s).normalized();y=Vector((0,1,0));x=y.cross(d).normalized()
    hw=.030-.006*sin(pi*s);ep=.0085+.004*s;SEC.append([p+y*b+x*c for b,c in rrect(hw,ep,min(ep*.8,.006),4)])
loft(bm,SEC,PLA,PLA,PLA)
Mm=rep(SEC and (bas+haut)/2+Vector((-.0115,0,.002)),Vector((-1,0,.12)),(0,0,1))
cadre(bm,Mm,[(.022,.016,.003,-.003),(.022,.016,.003,.0004),(.0208,.0148,.0025,.0010),(.0195,.0135,.002,.0002)],[NOI]*3,None,NOI)
for sx in(-.018,.018):
    for sy in(-.012,.012): vis(bm,Mm@T(sx,sy,.0010),.0020)
# axe et platine d'articulation
def cyl(y0,y1,r,mi,s=36,b=.0012):
    tour(bm,rep((0,y0,0),(0,1,0),(1,0,0)),[(0,0),(r-b,0),(r,b),(r,y1-y0-b),(r-b,y1-y0),(0,y1-y0)],s,mi)
cyl(-.139,.070,.0072,MET)
cyl(yb-.030,yb+.032,.0165,PLA)
cyl(yb-.0330,yb-.0302,.0140,MET);cyl(-.054,.054,.0125,NOI)
boite(bm,ID@Matrix.Translation(PIV),(0,yb+.003,-.013),(.026,.058,.026),PLA,.005,3)
# loquet de deverrouillage
boite(bm,rep((-.0165,yb+.003,.001),(-1,0,0),(0,0,1)),(0,0,0),(.016,.030,.006),NOI,.0018,2)
for k in range(5): boite(bm,rep((-.0198,yb+.003,.001),(-1,0,0),(0,0,1)),(-.005+k*.0025,0,0),(.0011,.024,.0012),NOI,.0003,1)
mb=mail(bm,"CK_VISEUR_BRAS",.55)
# textures : projection par faces, a l'echelle des autres pieces du poste
ECH={PLA:8.33,NOI:2.,MET:4.,PAN:5.};ua=mb.uv_layers.new(name="Float2")
for f in mb.polygons:
    k=max(range(3),key=lambda i:abs(f.normal[i]));e=ECH.get(f.material_index,4.)
    for l in f.loop_indices: c=mb.vertices[mb.loops[l].vertex_index].co;ua.uv[l].vector=(c[(k+1)%3]*e,c[(k+2)%3]*e)
b=O["CK_VISEUR_BRAS"];g=O["VERRE_VISEUR"]
b.data=mb;g.data=mv
print("bras",len(mb.polygons),"verre",len(mv.polygons))
# reperes : centre, bas, droite, zone de clic
def loc(nom,p):
    o=O.get(nom)
    if not o: return
    pa=o.parent;o.matrix_world=Matrix.Translation(PIV+p)@o.matrix_world.to_quaternion().to_matrix().to_4x4()@Matrix.Diagonal((*o.matrix_world.to_scale(),1))
g["demi_l"]=W2;g["demi_h"]=H2
if "VERRE_VISEUR_CENTER" in O:
    loc("VERRE_VISEUR_CENTER",pt(0,0));loc("VERRE_VISEUR_DOWN",pt(0,0)+F.to_3x3()@Vector((0,-H2,0)));loc("VERRE_VISEUR_RIGHT",pt(0,0)+F.to_3x3()@Vector((W2,0,0)))
    loc("PTR_VISEUR_BRAS",(bas+haut)/2);O["PTR_VISEUR_BRAS"].empty_display_size=.045
bpy.context.view_layer.update()
# ---- collisions, bras deploye puis replie
def tr(o,M): return BVHTree.FromPolygons([M@v.co for v in o.data.vertices],[p.vertices for p in o.data.polygons])
Tn={}
for o in O:
    if o.type!="MESH" or o in(b,g) or not len(o.data.polygons) or o.name.startswith(("CB_","CONSOLE_","REF_","REND")): continue
    bb=[o.matrix_world@Vector(c) for c in o.bound_box]
    d=sum(max(min(q[i] for q in bb)-PIV[i],0,PIV[i]-max(q[i] for q in bb))**2 for i in range(3))**.5
    if d<.45: Tn[o.name]=tr(o,o.matrix_world)
M0=Matrix.Translation(PIV)
DEG=64
for d in range(64,50,-1):
    M=M0@Quaternion((0,1,0),math.radians(d)).to_matrix().to_4x4()
    if not any(tr(q,M).overlap(k) for q in(b,g) for k in Tn.values()): DEG=d;break
print('repli',DEG);b['deg']=float(DEG)
ac=b.animation_data and b.animation_data.action
if ac:
    for fc in ac.fcurves:
        if fc.data_path=='rotation_quaternion':
            for p in fc.keyframe_points:
                x=Quaternion((0,1,0),math.radians(DEG)*(p.co.x-100)/100)[fc.array_index];p.co.y=x;p.handle_left.y=x;p.handle_right.y=x
            fc.update()
for d in(0,16,32,48,DEG):
    M=M0@Quaternion((0,1,0),math.radians(d)).to_matrix().to_4x4();R=[]
    for q in(b,g):
        t=tr(q,M);R+=[(q.name[:5],nm,len(t.overlap(k))) for nm,k in Tn.items() if t.overlap(k)]
    z=[M@v.co for v in mv.vertices];lo=min(z,key=lambda p:(p-Vector((11.16,.53,.60))).length)
    print(d,"deg",R,"plus pres de l'oeil",round((lo-Vector((11.16,.53,.60))).length,3),"zmin",round(min(p.z for p in z),3))
OE=Vector((11.16,.53,.60))
for nm,p in(("haut",pt(0,H2)),("bas",pt(0,-H2)),("gauche",pt(-W2,0)),("droite",pt(W2,0))):
    q=p+PIV-OE;print(nm,"site",round(math.degrees(math.atan2(q.z,q.x)),1),"azimut",round(math.degrees(math.atan2(-q.y,q.x)),1))
if MODE=="essai":
    cam=D.cameras.new("c");co=D.objects.new("c",cam);bpy.context.scene.collection.objects.link(co)
    sc=bpy.context.scene;sc.camera=co;cam.clip_start=.02
    sc.render.engine='BLENDER_WORKBENCH';sc.display.shading.light='STUDIO';sc.display.shading.color_type='MATERIAL';sc.display.shading.show_cavity=True;sc.display.shading.show_xray=False
    sc.render.resolution_x=1200;sc.render.resolution_y=800;sc.render.image_settings.file_format='PNG'
    mat.diffuse_color=(.4,.8,.5,.35)
    for o in O:
        if o.name.startswith(("REF_","REND")): o.hide_render=True
    for k,(p,v,fo) in enumerate([((11.16,.53,.60),(11.60,.53,.58),18),((10.95,.20,.70),(11.45,.50,.72),32)]):
        co.location=p;co.rotation_euler=(Vector(v)-Vector(p)).to_track_quat('-Z','Y').to_euler();cam.lens=fo
        sc.render.filepath=RAC+"export/vth_%d.png"%k;bpy.ops.render.render(write_still=True)
else: bpy.ops.wm.save_mainfile();print("ENREGISTRE")
