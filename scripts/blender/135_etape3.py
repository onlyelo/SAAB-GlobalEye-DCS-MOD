# etape 3, 2026-12-24T12:27:12.908Z
import bpy,bmesh,re,math
from mathutils import Vector
D=bpy.data;O=D.objects
bpy.ops.wm.save_as_mainfile(filepath="D:\\DEVELOPPEMENT\\GLOBALEYE-DCS\\blender\\globaleye_avant_textures.blend",copy=True)
def mat(n,src):
    m=D.materials.get(n)
    if not m: m=D.materials[src].copy();m.name=n;m.use_fake_user=False
    return m
def scinde(rx,src,new):
    n=0;r=re.compile(rx);vus=set()
    for o in O:
        if o.type!="MESH" or not r.match(o.name) or o.data.name in vus: continue
        vus.add(o.data.name)
        for i,m in enumerate(o.data.materials):
            if m and m.name==src: o.data.materials[i]=mat(new,src);n+=1
    print(new,n)
E=set(D.collections["LOD_0_300"].all_objects);C=set(D.collections["COCKPIT_0"].all_objects)
scinde("PAREBRISE|VITRE_LAT","GE_VERRE","GE_VERRE_POSTE")
scinde("HUBLOT","GE_VERRE","GE_VERRE_HUBLOT")
scinde("VERRE_PHARE","GE_VERRE","GE_VERRE_PHARE")
scinde("EO_OPTIQUE","GE_VERRE","GE_VERRE_OPTIQUE")
scinde("DETECTEUR","GE_PHARE","GE_VERRE_OPTIQUE")
scinde("(?!PHARE)","GE_REFLECTEUR","GE_CHROME")
scinde("FEU_ANTICOLLISION","GE_FEU_ROUGE","GE_ANTICOLLISION")
scinde("FEU_ECLAT","GE_FEU_BLANC","GE_ECLAT")
scinde("CONDUIT","GE_BLANC","GE_CONDUIT")
scinde("SOUFFLANTE","GE_METAL_BRUT","GE_TITANE")
scinde("CASQUETTE_POSTE","INT_NOIR","INT_PARE_SOLEIL")
scinde("CEINTURE|CB_CEINTURE","INT_NOIR","INT_SANGLE")
v=set();n=0
for o in C:
    if o.type!="MESH" or o.data.name in v: continue
    v.add(o.data.name)
    for i,m in enumerate(o.data.materials):
        if not m: continue
        if m.name=="INT_PAROI_GRIS": o.data.materials[i]=mat("INT_PAROI_POSTE","INT_PAROI_GRIS");n+=1
        if m.name=="INT_METAL" and "BT_TOG" in o.data.name: o.data.materials[i]=mat("INT_CHROME","INT_METAL");n+=1
print("poste",n)
# touches et poussoirs
def fr(o,t):
    a=math.radians(t);s,c=math.sin(a),math.cos(a);return(Vector(o),Vector((0,-1,0)),Vector((s,0,c)),Vector((-c,0,s)))
F={"PLAF":fr((11.515,0,.9375),-70.4),"PYL":fr((11.29,0,-.285),83.4),"PLA":fr((11.94,0,.115),10),"BAN":fr((11.858,0,.322),12)};VOL=fr((11.559,0,.13),0)
T={"ALARME_ROUGE_G":0,"ALARME_AMBRE_G":1,"ALARME_ROUGE_D":0,"ALARME_AMBRE_D":1,"EXTINCTEUR_MOTEUR_G":108,"EXTINCTEUR_MOTEUR_D":109,"EXTINCTEUR_APU":110,"EXTINCTEUR_BOUTEILLE":111}
for c in "GD":
    T["VOLANT_%s_PA_COUPURE"%c]=105;T["VOLANT_%s_ALTERNAT"%c]=106;T["VOLANT_%s_SYNC"%c]=107
    for i in range(1,51): T["CLAVIER_%s_%02d"%(c,i)]=i+1
    for i in range(1,22): T["AUDIO_%s_%02d"%(c,i)]=i+51
for i in range(1,33): T["SYSTEME_%02d"%i]=i+72
K={"ALARME_TRAIN_MUTE":0,"TRAIN_SECOURS":1,"APPEL_CABINE":3,"APPEL_MISSION":4,"ENREGISTREUR":5,"RAT":6,"DEMARRAGE_G":8,"DEMARRAGE_D":8,"GPWS_TERRAIN":9,"GPWS_VOLETS":9,"GPWS_PENTE":9,"ELT":10,"CVR_ESSAI":11,"CVR_EFFACER":12,"SERVITUDE_EXT_AC":13,"SERVITUDE_EXT_DC":13,"DELESTAGE":14}
for q in "FD_REVERSION_G FD_REVERSION_D REV_ECRAN_G REV_ECRAN_D REV_ADC REV_IRS".split(): K[q]=2
for q in "GENERATEUR_SECOURS HYDRAULIQUE_SECOURS DEGIVRAGE_AILES DEGIVRAGE_CAPOT_G DEGIVRAGE_CAPOT_D DEGIVRAGE_PB_G DEGIVRAGE_PB_D DEGIVRAGE_SONDES OXYGENE_EQUIPAGE OXYGENE_PASSAGERS MASQUES RADIO_SECOURS ALLUMAGE VENTILATION_MOTEUR RADAR_MISSION OPTRONIQUE_MISSION AUTOPROTECTION SERVITUDE_MISSION REFROIDISSEMENT_MISSION BATTERIE_AV BATTERIE_AR BUS_LIAISON BUS_SECOURS GENERATEUR_APU LIAISON_16 GENERATEUR_1 GENERATEUR_2 GENERATEUR_3 GENERATEUR_4".split(): K[q]=7
print(len(T),len(K))
MT=mat("INT_TOUCHES","INT_BOUTON");MK=mat("INT_POUSSOIRS","INT_BOUTON");coul={};pb=[]
for tab,M,cols,W,H in((T,MT,16,4096,2048),(K,MK,8,2048,512)):
    for nom,cel in tab.items():
        o=O.get("CK_"+nom)
        if not o: pb.append(nom);continue
        if o.data.users>1: o.data=o.data.copy();o.data.name=o.name
        me=o.data;me.materials.append(M);mi=len(me.materials)-1;ms=[m.name if m else "" for m in me.materials]
        W4=o.matrix_world.copy();f=VOL if "VOLANT" in nom else None
        if not f:
            d=9
            for q in F.values():
                z=abs((W4.translation-q[0]).dot(q[3]))
                if z<d: d=z;f=q
            if d>.02: pb.append((nom,d))
        bm=bmesh.new();bm.from_mesh(me);uv=bm.loops.layers.uv.verify()
        bmesh.ops.delete(bm,geom=[p for p in bm.faces if ms[p.material_index] in("INT_GRAVURE","INT_VERT")],context='FACES')
        P={};zm=-9
        for x in bm.verts:
            q=W4@x.co-f[0];P[x.index]=(q.dot(f[1]),q.dot(f[2]),q.dot(f[3]))
        bm.verts.index_update();P={}
        for x in bm.verts:
            q=W4@x.co-f[0];P[x]=(q.dot(f[1]),q.dot(f[2]),q.dot(f[3]))
        S=[p for p in bm.faces if ms[p.material_index] in("INT_BOUTON","INT_ROUGE","INT_JAUNE")]
        zm=max([P[x][2] for p in S for x in p.verts]);S=[p for p in S if min([P[x][2] for x in p.verts])>zm-.0002]
        X=[P[x][0] for p in S for x in p.verts];Y=[P[x][1] for p in S for x in p.verts]
        cx,cy=(min(X)+max(X))/2,(min(Y)+max(Y))/2;px=240/max(max(X)-min(X),max(Y)-min(Y));col,lig=cel%cols,cel//cols
        for p in S:
            coul.setdefault((M.name,ms[p.material_index]),set()).add(cel);p.material_index=mi
            for l in p.loops: a=P[l.vert];l[uv].uv=((col*256+128+(a[0]-cx)*px)/W,1-(lig*256+128-(a[1]-cy)*px)/H)
        bm.to_mesh(me);bm.free()
print("pb",pb,{k:sorted(q) if len(q)<20 else len(q) for k,q in coul.items()})
