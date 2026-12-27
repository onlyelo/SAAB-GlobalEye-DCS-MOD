# Commandes des deux viseurs tete haute, sous le petit ecran de chaque panneau lateral, a la suite des touches 1 a 4 (meme pas de 30 mm) :
# luminosite et contraste des symboles, luminosite et contraste de l'image camera, marche/arret de l'image. Boutons du poste reutilises tels quels.
# Blender 4.5, sur les deux fichiers : blender.exe -b blender/globaleye.blend --python scripts/blender/233_commandes_vth.py ; pareil avec globaleye_edm.blend (anime) ;
# puis 222_glb.py sur le premier, generer_cockpit.mjs, zones_mesurer.py, zones_clic.mjs, exporter.py -- cockpit, et encore generer_cockpit.mjs.
import bpy,bmesh
from math import sin,cos,pi,radians
from mathutils import Vector,Matrix
D=bpy.data;O=D.objects;EDM="edm" in bpy.path.basename(D.filepath)
a=radians(10);Y,YNOM,YTITRE,ZG=-.1145,-.1003,-.0955,.0042
def suppr(n):
    if n in O: O.remove(O[n])
def panneau(droit):   # meme ordre de lecture des deux cotes ; a droite la rangee part du bord exterieur gauche et finit contre les touches 1 a 4
  s0=-1 if droit else 1;P="VTH_D_" if droit else "VTH_";QUI="VTH copilote : " if droit else "VTH : ";A0=9125 if droit else 9120;DX=-.130 if droit else 0.;MAT="PL_VTH_D" if droit else "PL_VTH";GRAV="VTH_GRAVURES_D" if droit else "VTH_GRAVURES"
  F=Matrix.Translation((11.815,s0*.815,.115))@Matrix.Rotation(radians(s0*37),4,'Z')@Matrix(((0,sin(a),-cos(a)),(-1,0,0),(0,cos(a),sin(a)))).to_4x4()   # plan du panneau (60_etape3.py)
  ROT,TOG="LAT_%s_ECLAIRAGE_ECRANS"%("D" if droit else "G"),"LAT_%s_HAUT_PARLEUR"%("D" if droit else "G")
  # nom, place, modele copie, argument, valeur au demarrage, bulle d'aide
  CDES=((P+"LUM",.005,ROT,A0,1.,QUI+"luminosité des symboles"),(P+"CTR",.035,ROT,A0+1,0.,QUI+"contraste des symboles"),
      (P+"ST_LUM",.065,ROT,A0+2,.6,QUI+"luminosité de l'image caméra"),(P+"ST_CTR",.095,ROT,A0+3,.5,QUI+"contraste de l'image caméra"),
      (P+"ST_ON",.125,TOG,A0+4,0.,QUI+"image caméra (see through)"))
  G=F;F=F@Matrix.Translation((DX,0,0))   # G : panneau, F : rangee
  for nom,x,mod,arg,defaut,titre in CDES:
      suppr("PTR_"+nom);suppr("CK_"+nom);M=O["CK_"+mod];p=F@Vector((x,Y,0))
      o=O.new("CK_"+nom,M.data);D.collections["CK_COMMANDES"].objects.link(o);o.location=p;o.rotation_mode="QUATERNION"
      for s,t in zip(o.material_slots,M.material_slots):
          if t.link=="OBJECT": s.link="OBJECT";s.material=t.material
      for k,v in M.items(): o[k]=v
      for k,v in dict(clic="PTR_"+nom,arg=arg,titre=titre,systeme="ECLAIRAGE",defaut=defaut).items(): o[k]=v
      q=O["PTR_"+mod];e=O.new("PTR_"+nom,None);D.collections["CONNECTEURS_COCKPIT"].objects.link(e);e.empty_display_type=q.empty_display_type;e.empty_display_size=q.empty_display_size
      e.parent=o;e["edm_type"]="Connector";REPERES.append((e,F@Matrix.Translation((x,Y,.009))))
      if EDM:
          n="%d_CK_%s"%(arg,nom)
          if n in D.actions: D.actions.remove(D.actions[n])
          c=M.animation_data.action.copy();c.name=n;c.use_fake_user=False;o.animation_data_create();o.animation_data.action=c
          if not o.animation_data.action_slot: o.animation_data.action_slot=c.slots[0]
  # ---- gravures (geometrie, eclairees la nuit comme les autres : matiere PL_) et embase de la bascule
  m=D.materials.get(MAT) or D.materials["INT_GRAVURE"].copy();m.name=MAT
  b=next(n for n in m.node_tree.nodes if n.type=="BSDF_PRINCIPLED");b.inputs["Emission Color"].default_value=(1,.8,.51,1);b.inputs["Emission Strength"].default_value=.35
  bm=bmesh.new()
  police=D.fonts.load("C:/Windows/Fonts/framd.ttf",check_existing=True)   # etroitisee, elle ressemble a celle des planches (Bahnschrift : lettres mal remplies par Blender)
  CAP=.530   # hauteur des capitales de la police
  def texte(t,x,y,h):
      c=D.curves.new("_t","FONT");c.font=police;c.body=t;c.size=1;c.align_x="CENTER";c.space_character=1.08;c.offset=.010;c.resolution_u=3
      o=O.new("_t",c);bpy.context.scene.collection.objects.link(o);bpy.context.view_layer.update();me=o.to_mesh()
      k=h/CAP
      lo,hi=min(v.co.x for v in me.vertices),max(v.co.x for v in me.vertices);ech=k*.76
      me.transform(F@Matrix.Translation((x-(lo+hi)/2*ech,y-h/2,ZG))@Matrix.Diagonal((ech,k,1,1)));bm.from_mesh(me);o.to_mesh_clear();O.remove(o);D.curves.remove(c)
      return (hi-lo)*ech/2
  def plat(P):
      f=bm.faces.new([bm.verts.new(F@Vector((x,y,ZG))) for x,y in P]);return f
  def trait(x0,x1,y,e=.00035): plat([(x0,y-e/2),(x1,y-e/2),(x1,y+e/2),(x0,y+e/2)])
  def section(t,x,l):
      w=texte(t,x,YTITRE,.0026)+.0022
      for s in(-1,1): trait(*sorted((x+s*w,x+s*l)),YTITRE)
  section("HUD",.020,.0265);section("SEE THRU",.095,.0415)
  for x,t in((.005,"BRT"),(.035,"CTRST"),(.065,"BRT"),(.095,"CTRST"),(.125,"VIDEO")): texte(t,x,YNOM,.0025)
  for t,d in(("ON",.0052),("OFF",-.0052)): texte(t,.1385,Y+d,.0023)   # a droite, sinon le levier les cache
  for x in(.005,.035,.065,.095):   # arc qui s'epaissit du mini au maxi, comme sur LIGHTING
      R=.0106;n=36;L=[]
      for i in range(n+1):
          g=radians(225-270*i/n);e=.00015+.00085*i/n;L.append([bm.verts.new(F@Vector((x+cos(g)*r,Y+sin(g)*r,ZG))) for r in(R,R+e)])
      for p,q in zip(L,L[1:]): bm.faces.new((p[0],q[0],q[1],p[1]))
  nz=F.to_3x3()@Vector((0,0,1))
  for f in bm.faces:
      f.normal_update();f.material_index=0
      if f.normal.dot(nz)<0: f.normal_flip()
  def tour(pr,s,mi,lis=True):   # meme embase et meme ecrou que les autres bascules (164_etape3.py)
      M=F@Matrix.Translation((.125,Y,0));an=[[bm.verts.new(M@Vector((r*cos(2*pi*(i+.5)/s),r*sin(2*pi*(i+.5)/s),h))) for i in range(s)] if r>1e-6 else [bm.verts.new(M@Vector((0,0,h)))] for r,h in pr]
      for k,(A,B) in enumerate(zip(an,an[1:])):
          for i in range(s):
              j=(i+1)%s;f=bm.faces.new((A[i],A[j],B[0]) if len(B)==1 else (A[i],A[j],B[j],B[i]));f.material_index=mi[k] if isinstance(mi,list) else mi;f.smooth=lis
  tour([(.0080,.0038),(.0080,.0045),(.0076,.0048),(.0060,.0048)],28,1)
  tour([(.0070,.0046),(.0070,.0068),(.0064,.0073),(.0050,.0073)],6,1,False)
  tour([(.0059,.0060),(.0059,.0084),(.0056,.0088),(.0052,.0088),(.0049,.0076),(0,.0072)],24,[1,1,1,2,2])
  bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
  for l in list(bm.loops.layers.uv): bm.loops.layers.uv.remove(l)
  uv=bm.loops.layers.uv.new("Float2")
  inv=F.inverted()
  for f in bm.faces:
      for l in f.loops: p=inv@l.vert.co;l[uv].uv=(p.x/.05,p.y/.05)
  suppr(GRAV)
  if GRAV in D.meshes: D.meshes.remove(D.meshes[GRAV])
  me=D.meshes.new(GRAV);bm.to_mesh(me);bm.free()
  for k in(MAT,"INT_METAL","INT_NOIR"): me.materials.append(D.materials[k])
  D.collections["CK_STRUCTURE"].objects.link(O.new(GRAV,me))
  bpy.context.view_layer.update();g=G.inverted()
  r=O["CK_"+ROT].matrix_world.translation;print(GRAV,EDM,len(me.polygons),"faces ; modele dans le plan du panneau",[round(v,5) for v in g@r],"touches",[round((g@O["CK_LAT_%s_%d"%("D" if droit else "G",i)].matrix_world.translation).x,4) for i in(1,2,3,4)])
REPERES=[];panneau(False);panneau(True)
# reperes de clic droits sur le panneau quand la commande est au repos (image 100) : la zone de clic serre la piece au lieu de l'entourer de biais
S=D.scenes["Scene"];avant=bpy.context.window.scene,S.frame_current;bpy.context.window.scene=S;S.frame_set(100);bpy.context.view_layer.update()
for e,m in REPERES: e.matrix_world=m
S.frame_set(avant[1]);bpy.context.window.scene=avant[0]
bpy.ops.wm.save_mainfile()
