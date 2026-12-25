# consoles et train avant, 2026-12-24T15:57:01.346Z
import bpy,bmesh,math
from mathutils import Vector,Quaternion,Matrix
D=bpy.data;O=D.objects
U=Vector((1,0,0));V=Vector((0,.66437,.74740));N=Vector((0,-.74740,.66437));B0=Vector((0,.778,-.0557))
def P(u,v,n=0): return B0+U*u+V*v+N*n
C1=O["CONSOLE_1"];src=C1.data
if "CONSOLE_AVANT" not in D.meshes:
    k=src.copy();k.name="CONSOLE_AVANT";k.use_fake_user=True
ref=D.meshes["CONSOLE_AVANT"];MN=[m.name for m in ref.materials]
bm=bmesh.new();bm.from_mesh(ref);bm.faces.ensure_lookup_table();vu=set();IL=[]
for f in bm.faces:
    if f.index in vu: continue
    pile=[f];vu.add(f.index);il=[]
    while pile:
        a=pile.pop();il.append(a.index)
        for e in a.edges:
            for g in e.link_faces:
                if g.index not in vu: vu.add(g.index);pile.append(g)
    vs=[v.co for i in il for v in bm.faces[i].verts];lo=[min(v[q] for v in vs) for q in range(3)];hi=[max(v[q] for v in vs) for q in range(3)]
    IL.append((il,Vector([(a+b)/2 for a,b in zip(lo,hi)]),[b-a for a,b in zip(lo,hi)],{MN[bm.faces[i].material_index] for i in il}))
bm.free()
def trouve(c,n,tol=.004): 
    r=[x for x in IL if len(x[0])==n and (x[1]-Vector(c)).length<tol]
    if len(r)!=1: print("??",c,n,len(r))
    return r[0]
ote=set();PIECES={}
def extrait(nom,ils,org,ajout=None):
    g=set(i for x in ils for i in x[0]);b=bmesh.new();b.from_mesh(ref);b.faces.ensure_lookup_table();bmesh.ops.delete(b,geom=[f for f in b.faces if f.index not in g],context="FACES")
    if ajout: ajout(b)
    for v in b.verts: v.co-=org
    m=D.meshes.get(nom) or D.meshes.new(nom);b.to_mesh(m);b.free();m.materials.clear();us=[]
    for p in m.polygons:
        if p.material_index not in us: us.append(p.material_index)
    idx=[us.index(p.material_index) for p in m.polygons]
    for i in us: m.materials.append(ref.materials[i])
    m.polygons.foreach_set("material_index",idx);m.update();return m
def moyenne(x):
    vs={v for i in x[0] for v in ref.polygons[i].vertices};s=Vector((0,0,0))
    for v in vs: s+=ref.vertices[v].co
    return s/len(vs)
CMD=[] # (suffixe, titre, mesh, origine, props)
def bouton(suf,titre,c,mark,axe,**p):
    a=trouve(c,102);m=trouve(mark,6,.005);ote.update(a[0]);ote.update(m[0]);org=moyenne(a);me=extrait("OP_"+suf,[a,m],org)
    q=dict(genre="ROT",typ="AXE",axe=axe,deg=-270.0,cles=[0.,-.5,1.,.5],vmin=0.,vmax=1.,pas=.05,noms="",defaut=.6);q.update(p);CMD.append((suf,titre,me,org,q))
H=Vector((0,-.99,.1411))
bouton("RAD_VOL","radio volume",(-.456,.801,-.014),(-.456,.797,-.007),N)
bouton("RAD_SQL","radio silencieux",(-.315,.801,-.014),(-.315,.797,-.007),N,defaut=.4)
bouton("RAD_CANAL","radio canal",(-.456,.735,-.089),(-.456,.731,-.081),N,typ="MOLETTE_P",deg=-360.0,cles=None,noms="VALIDER",defaut=0.)
bouton("RAD_LUM","radio luminosité",(-.315,.735,-.089),(-.315,.731,-.081),N,defaut=.8)
bouton("INT_VOL","interphone volume",(-.268,.801,-.014),(-.268,.797,-.007),N)
bouton("INT_MICRO","interphone micro",(-.162,.801,-.014),(-.162,.797,-.007),N)
bouton("INT_SONNERIE","interphone sonnerie",(-.268,.735,-.089),(-.268,.731,-.081),N)
bouton("INT_LUM","interphone luminosité",(-.162,.735,-.089),(-.162,.731,-.081),N,defaut=.8)
bouton("AUD_VOL","audio volume",(.18,.738,-.086),(.18,.735,-.077),N)
bouton("AUD_SQL","audio silencieux",(.23,.738,-.086),(.23,.735,-.077),N,defaut=.4)
bouton("AUD_ECLAIR","rétroéclairage",(.28,.738,-.086),(.28,.735,-.077),N,defaut=.7)
bouton("HAUT_VOL","prises volume",(.36,.886,.302),(.36,.878,.307),H)
bouton("HAUT_LUM","lampe intensité",(.42,.886,.302),(.42,.878,.307),H,defaut=1.)
# oxygene
x=trouve((.405,.772,-.042),54);ote.update(x[0]);org=moyenne(x);iG=MN.index("INT_GRAVURE")
def repere(b):
    top=max((v.co-B0).dot(N) for v in b.verts);c=(org-B0)
    hv=max((v.co-org).dot(V) for v in b.verts);q=[b.verts.new(P(org.x+a*.0014,c.dot(V)+hv-.004-(0 if e>0 else .014),top+.0003)) for a,e in((-1,-1),(1,-1),(1,1),(-1,1))];f=b.faces.new(q);f.material_index=iG
me=extrait("OP_OXYGENE",[x],org,repere)
CMD.append(("OXYGENE","oxygène",me,org,dict(genre="SEL",typ="SELECTEUR",axe=N,deg=-100.0,cles=[0.,-.5,.2,.5],vmin=0.,vmax=.2,pas=.1,noms="NORMAL|100 %|SECOURS",defaut=0.)))
# touches
for z in IL:
    if len(z[0])==26 and max(z[2])<.019 and z[3]&{"INT_BOUTON","INT_VERT","INT_JAUNE"}: ote.update(z[0])
MT=["INT_BOUTON","INT_TOUCHES","INT_GRAVURE"]
def touche(w,h,led):
    n="OP_TOUCHE_%d_%d%s"%(round(w*1e4),round(h*1e4),"_L" if led else "")
    b=bmesh.new();uv=b.loops.layers.uv.new("Float2");R=[]
    for z,e in((-.0015,0),(.0040,0),(.0052,.0009),(.0056,.0018)):
        R.append([b.verts.new(U*a*(w/2-e)+V*c*(h/2-e)+N*z) for a,c in((-1,-1),(1,-1),(1,1),(-1,1))])
    for a,c in zip(R,R[1:]):
        for i in range(4): b.faces.new((a[i],a[(i+1)%4],c[(i+1)%4],c[i]))
    f=b.faces.new(R[-1]);f.material_index=1
    if led:
        l=min(.0085,w*.42)/2;c=h/2-.0036;Z=[[b.verts.new(U*a*l+V*(c+d*.00075)+N*z) for a,d in((-1,-1),(1,-1),(1,1),(-1,1))] for z in(.0054,.0061)]
        for i in range(4):
            f=b.faces.new((Z[0][i],Z[0][(i+1)%4],Z[1][(i+1)%4],Z[1][i]));f.material_index=2
        f=b.faces.new(Z[1]);f.material_index=2
    for f in b.faces:
        for q in f.loops: q[uv].uv=(q.vert.co.dot(U)/.05,q.vert.co.dot(V)/.05)
    return b
def cle(suf,titre,u,v,w,h,led=True,**p):
    b=touche(w,h,led);m=D.meshes.get("OP_"+suf) or D.meshes.new("OP_"+suf);b.to_mesh(m);b.free();m.materials.clear()
    for k in MT[:3 if led else 2]: m.materials.append(D.materials[k])
    q=dict(genre="PB",typ="POUSSOIR",glisse=[float(a) for a in -N*.0022],vmin=0.,vmax=1.,pas=1.,noms="ARRET|MARCHE",defaut=0.);q.update(p)
    if q["typ"]=="BOUTON": q["noms"]=""
    CMD.append((suf,titre,m,P(u,v),q))
for i,t in enumerate(("COM","NAV","DATA","MENU")): cle("RAD_"+t,"radio page "+t,-.3855+(i-1.5)*.0238,-.0505,.0215,.0145,groupe="RADIO",defaut=1. if i==0 else 0.)
for i in range(4): cle("INT_L%d"%(i+1),"interphone ligne %d"%(i+1),-.215+(i-1.5)*.0198,-.0505,.0178,.0145,groupe="LIGNE",defaut=1. if i==0 else 0.)
cle("APPEL","appel",-.094,.016,.0235,.0175,True,typ="BOUTON",genre="CAUT")
cle("CHRONO","chrono marche/arrêt",.0985,.0265,.0225,.0155,False,typ="BOUTON",lampe=0)
cle("CHRONO_RAZ","chrono remise à zéro",.0985,.0075,.0225,.0155,False,typ="BOUTON",lampe=0)
for i,(t,n) in enumerate((("AIR","situation aérienne"),("MER","situation maritime"),("ESM","écoute radar"),("OPTRO","optronique"),("LIAISON","liaisons"))): cle("PAGE_"+t,"page "+n,-.0525+i*.0262,-.0435,.0240,.0175,groupe="PAGE",page=i+1)
L=(("VHF1","VHF2","VHF3","UHF1","UHF2","HF"),("L16","SATCOM","INT1","INT2","CABINE","PILOTE"),("ECOUTE","EMISSION","VEILLE","ALERTE","ESSAI","LAMPE"))
TT=(("écoute VHF 1","écoute VHF 2","écoute VHF 3","écoute UHF 1","écoute UHF 2","écoute HF"),("écoute liaison 16","écoute satcom","écoute interphone 1","écoute interphone 2","écoute cabine","écoute pilotes"),("mode écoute","mode émission","mode veille","alerte générale","essai voyants","lampe de table"))
for j in range(3):
    for i in range(6):
        t=L[j][i];p={}
        if t in("VHF1","UHF1","INT1","VEILLE","LAMPE"): p["defaut"]=1.
        if j==2 and i<3: p["groupe"]="MODE"
        if t=="ALERTE": p["genre"]="CAUT"
        if t=="ESSAI": p["typ"]="BOUTON";p["lampe"]=0
        cle("AUD_"+t,TT[j][i],.230+(i-2.5)*.0262,.0395-j*.0205,.0240,.0178,t!="ESSAI",**p)
# interrupteur ALIM et molette ECRAN, embases dans la console
b=bmesh.new();uv=b.loops.layers.uv.new("Float2")
def tour(b,prof,m,n=12,o=Vector((0,0,0))):
    R=[[b.verts.new(o+N*z+(U*math.cos(2*math.pi*i/n)+V*math.sin(2*math.pi*i/n))*r) for i in range(n)] for z,r in prof]
    for a,c in zip(R,R[1:]):
        for i in range(n):
            f=b.faces.new((a[i],a[(i+1)%n],c[(i+1)%n],c[i]));f.material_index=m;f.smooth=True
    f=b.faces.new(R[-1]);f.material_index=m
tour(b,[(-.003,.0017),(.004,.0020),(.012,.0029),(.0165,.0034),(.0180,.0030),(.0186,.0018)],0)
m=D.meshes.get("OP_ALIM") or D.meshes.new("OP_ALIM");b.to_mesh(m);b.free();m.materials.clear();m.materials.append(D.materials["INT_CHROME"])
CMD.append(("ALIM","alimentation écrans",m,P(-.094,-.0435,.0035),dict(genre="TOG",typ="BASCULE2",axe=U,deg=-36.0,cles=[0.,-.5,1.,.5],vmin=0.,vmax=1.,pas=1.,noms="ARRET|MARCHE",defaut=1.)))
aud=[c for c in CMD if c[0]=="AUD_VOL"][0];emb=trouve((.18,.744,-.091),22)
CMD.append(("LUM_ECRAN","luminosité écrans",aud[2],aud[3]+U*(.0985-.18)+V*(-.0435-(aud[3]-B0).dot(V)),dict(genre="ROT",typ="AXE",axe=N,deg=-270.0,cles=[0.,-.5,1.,.5],vmin=0.,vmax=1.,pas=.05,noms="",defaut=.85)))
dec=U*(.0985-.18)+V*(-.0435-(aud[3]-B0).dot(V))
# afficheurs isoles
AFF=[]
iE=MN.index("INT_ECRANS")
for n,c,k in(("RADIO",(-.385,.784,-.042),6),("INTER",(-.215,.784,-.042),6),("CHRONO",(.02,.788,-.043),54),("HAUT",(.39,.901,.35),54)):
    z=trouve(c,k,.006);fs=[i for i in z[0] if ref.polygons[i].material_index==iE];ote.update(fs);org=moyenne((fs,));AFF.append((n,extrait("OP_AFF_"+n,[(fs,)],org),org));print(n,len(fs))
# console sans ses boutons
b=bmesh.new();b.from_mesh(ref);b.faces.ensure_lookup_table()
geo=[b.faces[i] for i in emb[0]];du=bmesh.ops.duplicate(b,geom=list({v for f in geo for v in f.verts})+list({e for f in geo for e in f.edges})+geo)["geom"]
for v in du:
    if isinstance(v,bmesh.types.BMVert): v.co+=dec
b.faces.ensure_lookup_table();bmesh.ops.delete(b,geom=[b.faces[i] for i in ote],context="FACES");bmesh.ops.delete(b,geom=[v for v in b.verts if not v.link_faces],context="VERTS")
iM=MN.index("INT_METAL");o0=P(-.094,-.0435);n0=len(b.faces);uvl=b.loops.layers.uv.active
for prof,nn in(([(-.001,.0075),(.0022,.0075),(.0030,.0066)],6),([(.0028,.0052),(.0048,.0050),(.0054,.0040)],16)): tour(b,prof,iM,nn,o0)
b.to_mesh(src);b.free();src.update()
print(len(CMD),"commandes par poste",len(src.polygons),"faces console")
# ---- objets
col=D.collections["CB_CONSOLES"];cc=D.collections["CONNECTEURS_COCKPIT"]
for o in list(O):
    if o.name.startswith(("CB_OP","PTR_OP","AFF_OP")): D.objects.remove(o)
for i in range(1,6):
    X=O["CONSOLE_%d"%i].location.x
    for n,me,org in AFF:
        o=O.new("AFF_OP_%s_%d"%(n,i),me);col.objects.link(o);o.location=org+U*X
    for k,(suf,titre,me,org,p) in enumerate(CMD):
        o=O.new("CB_OP%d_%s"%(i,suf),me);col.objects.link(o);o.location=org+U*X;o.rotation_mode="QUATERNION";arg=5000+100*i+k+1
        o["clic"]="PTR_OP%d_%s"%(i,suf);o["cmd"]="clic";o["arg"]=arg;o["titre"]="Poste %d "%i+titre;o["systeme"]="OPERATEURS"
        for a,v in p.items():
            if v is None or a=="lampe": continue
            if a=="groupe": v="OP%d_%s"%(i,v)
            if a=="page": o["page"]=v;o["defaut"]=1. if v==i else 0.;continue
            o[a]=[float(q) for q in v] if isinstance(v,(Vector,list)) else v
        if p["genre"] in("PB","CAUT") and "lampe" not in p: o["lampe"]=arg+2000
        if p["typ"]=="MOLETTE_P": o["arg2"]=arg+3000
        e=O.new("PTR_OP%d_%s"%(i,suf),None);cc.objects.link(e);e.empty_display_type="CUBE";e.empty_display_size=max(.006,max(o.dimensions)/2);e.parent=o;e["edm_type"]="Connector";e.location=N*.004 if "HAUT" not in suf else H*.004
bpy.context.view_layer.update()
print(len([o for o in O if o.name.startswith("CB_OP")]),"objets",[ (o.name,o["arg"],o.get("lampe"),o.get("arg2")) for o in O if o.name.startswith("CB_OP1_")][:60])
