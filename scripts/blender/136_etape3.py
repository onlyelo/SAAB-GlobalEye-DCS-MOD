# etape 3, 2026-12-24T12:28:06.217Z
import bpy,bmesh,math
from mathutils import Vector
D=bpy.data;O=D.objects;pi=math.pi
def mat(n,src):
    m=D.materials.get(n)
    if not m: m=D.materials[src].copy();m.name=n
    return m
PL=[["PLAFOND_AVANT","PANNEAU_SUPERIEUR",[11.938926,0.3,0.786547],[0,-1,0],[-0.942057,0,0.335452],[0.6,0.6]],
["PLAFOND_ARRIERE","PANNEAU_SUPERIEUR",[11.562103,0.3,0.920727],[0,-1,0],[-0.942057,0,0.335452],[0.6,0.6]],
["BANDEAU_CENTRE","PLANCHE_BORD",[11.849268,0.168,0.280918],[0,-1,0],[0.207912,0,0.978148],[0.336,0.084]],
["BANDEAU_GAUCHE","PLANCHE_BORD",[11.849268,0.501,0.280918],[0,-1,0],[0.207912,0,0.978148],[0.336,0.084]],
["BANDEAU_DROITE","PLANCHE_BORD",[11.849268,-0.165,0.280918],[0,-1,0],[0.207912,0,0.978148],[0.336,0.084]],
["COLONNE_SECOURS","PLANCHE_BORD",[11.915689,0.2865,-0.022873],[0,-1,0],[0.173648,0,0.984808],[0.135,0.27]],
["COLONNE_TRAIN","PLANCHE_BORD",[11.915689,-0.1515,-0.022873],[0,-1,0],[0.173648,0,0.984808],[0.135,0.27]],
["LATERAL_GAUCHE","PLANCHE_BORD",[11.693747,0.923971,-0.062265],[0.601815,-0.798636,0],[0.138682,0.104504,0.984808],[0.32,0.32]],
["LATERAL_DROIT","PLANCHE_BORD",[11.886328,-0.668408,-0.062265],[-0.601815,-0.798636,0],[0.138682,-0.104504,0.984808],[0.32,0.32]],
["CONSOLE_LATERALE_GAUCHE","CONSOLE_LAT_G",[11.53,1.025,-0.02],[0,-1,0],[1,0,0],[0.26,0.26]],
["PYLONE_AVANT","PYLONE_CENTRAL",[11.250265,0.242,-0.289597],[0,-1,0],[0.993373,0,0.114937],[0.484,0.484]],
["PYLONE_ARRIERE","PYLONE_CENTRAL",[10.872783,0.242,-0.333274],[0,-1,0],[0.993373,0,0.114937],[0.484,0.484]],
["CONSOLE_RADIOS","CONSOLE_1",[3.771,0.721529,-0.119229],[1,0,0],[0,0.66437,0.7474],[0.34,0.17]],
["CONSOLE_AUDIO","CONSOLE_1",[4.127,0.728172,-0.111755],[1,0,0],[0,0.66437,0.7474],[0.6,0.15]],
["CONSOLE_HAUT","CONSOLE_1",[4.53,0.858458,0.0425],[1,0,0],[0,0.1411,0.99],[0.22,0.44]]]
SRC={"INT_PANNEAU":"","INT_PAROI_GRIS":"_GRIS","INT_PAROI_POSTE":"_GRIS"}
M1={"GE_METAL_BRUT":.5,"GE_TITANE":.5,"GE_PUITS":1,"GE_BLANC":.6,"GE_CONDUIT":.6,"GE_NOIR":.5,"GE_VERRE":1,"GE_VERRE_POSTE":1,"GE_VERRE_HUBLOT":1,"GE_VERRE_PHARE":.06,"GE_VERRE_OPTIQUE":1,"GE_PHARE":.06,"GE_REFLECTEUR":.1,"GE_CHROME":.1,"GE_FEU_ROUGE":.04,"GE_FEU_VERT":.04,"GE_FEU_BLANC":.04,"GE_ANTICOLLISION":.04,"GE_ECLAT":.04,
"INT_PANNEAU":.2,"INT_BOUTON":.04,"INT_PLASTIQUE":.12,"INT_NOIR":.5,"INT_PARE_SOLEIL":.35,"INT_ROUGE":.04,"INT_JAUNE":.04,"INT_METAL":.25,"INT_CHROME":.2,"INT_ALU":.25,"INT_CUIR":.25,"INT_CUIR_CLAIR":.25,"INT_MOQUETTE":.5,"INT_RIDEAU":.15,"INT_SANGLE":.15,"INT_TABLE":.4,"INT_PAROI":.4,"INT_PAROI_GRIS":.25,"INT_PAROI_POSTE":.3,"INT_GRAVURE":.1,"INT_VERT":.1,"INT_LUMIERE":.1}
PEAU={"GE_PEINTURE","GE_RADOME","GE_METAL_POLI"};GARDE={"INT_ECRAN","INT_VERRE","INT_TOUCHES","INT_POUSSOIRS"}
vus=set();manq={};st={}
for c in("COCKPIT_0","CABINE_0","LOD_0_300"):
    for o in D.collections[c].all_objects:
        if o.type!="MESH" or o.data.name in vus: continue
        vus.add(o.data.name);me=o.data;bm=bmesh.new();bm.from_mesh(me);uv=bm.loops.layers.uv.verify()
        ms=[m.name if m else "" for m in me.materials]
        pls=[a for a in PL if a[1]==o.name];Mw=o.matrix_world
        for a in pls:
            org=Vector(a[2]);u=Vector(a[3]);v=Vector(a[4]);n=u.cross(v)
            if a[0]=="CONSOLE_LATERALE_GAUCHE":
                for d,k in((u,0),(v,0),(u,a[5][0]),(v,a[5][1])):
                    g=[f for f in bm.faces if f.normal.dot(n)>.95 and abs((f.calc_center_median()-org).dot(n))<.003]
                    g=g+list({e for f in g for e in f.edges})+list({x for f in g for x in f.verts})
                    bmesh.ops.bisect_plane(bm,geom=g,plane_co=org+d*k,plane_no=d)
            for s in("","_GRIS"):
                if s and "CONSOLE_" not in a[0]: continue
                N="PL_"+a[0]+s
                if N not in ms: me.materials.append(mat(N,"INT_PAROI_GRIS" if s else "INT_PANNEAU"));ms.append(N)
        for tol in(.002,.03):
            for a in pls:
                org=Vector(a[2]);u=Vector(a[3]);v=Vector(a[4]);n=u.cross(v)
                for f in bm.faces:
                    q=ms[f.material_index]
                    if q not in SRC or f.normal.dot(n)<.95: continue
                    Q=[Mw@l.vert.co-org for l in f.loops];z=[k.dot(n) for k in Q]
                    if min(z)<-.03 or max(z)>.06: continue
                    U=[k.dot(u)/a[5][0] for k in Q];V=[k.dot(v)/a[5][1] for k in Q]
                    if min(U)<-tol or max(U)>1+tol or min(V)<-tol or max(V)>1+tol: continue
                    nn="PL_"+a[0]+SRC[q]
                    if nn not in ms: nn="PL_"+a[0]
                    f.material_index=ms.index(nn);st[nn]=st.get(nn,0)+1
                    for l,x,y in zip(f.loops,U,V): l[uv].uv=(x,y)
        # pneus : bande de roulement a part
        if "GE_PNEU" in ms:
            me.materials.append(mat("GE_PNEU_BANDE","GE_PNEU"));ms.append("GE_PNEU_BANDE");ip=ms.index("GE_PNEU");ib=len(ms)-1
            F=[f for f in bm.faces if f.material_index==ip];R=max([math.hypot(x.co.x,x.co.z) for f in F for x in f.verts])
            ys=[x.co.y for f in F for x in f.verts];y0,y1=min(ys),max(ys);tours=5 if R>.35 else 3
            for f in F:
                ce=f.calc_center_median();r=Vector((ce.x,0,ce.z)).normalized();b=abs(f.normal.dot(r))>.80 and math.hypot(ce.x,ce.z)>R*.85;t0=math.atan2(ce.z,ce.x)
                if b: f.material_index=ib
                for l in f.loops:
                    p=l.vert.co;t=math.atan2(p.z,p.x);t=t0+(t-t0+pi)%(2*pi)-pi
                    l[uv].uv=(t/2/pi*tours,(p.y-y0)/(y1-y0)) if b else(t/2/pi*tours,math.hypot(p.x,p.z)/.4)
        if "GE_TUYERE" in ms:
            it=ms.index("GE_TUYERE");F=[f for f in bm.faces if f.material_index==it];X=[x.co for f in F for x in f.verts]
            lo=[min([p[i] for p in X]) for i in range(3)];hi=[max([p[i] for p in X]) for i in range(3)];cy,cz=(lo[1]+hi[1])/2,(lo[2]+hi[2])/2;k=max(1,round(pi*(hi[1]-lo[1])))
            for f in F:
                ce=f.calc_center_median();t0=math.atan2(ce.z-cz,ce.y-cy)
                for l in f.loops:
                    p=l.vert.co;t=math.atan2(p.z-cz,p.y-cy);t=t0+(t-t0+pi)%(2*pi)-pi;l[uv].uv=((hi[0]-p.x)/max(.01,hi[0]-lo[0])*.98+.01,t/2/pi*k)
        for nm in("GE_FORMATION","GE_LUEUR_VERTE"):
            if nm not in ms: continue
            it=ms.index(nm);R=set([f for f in bm.faces if f.material_index==it])
            while R:
                p=[R.pop()];I=[]
                while p:
                    f=p.pop();I.append(f)
                    for e in f.edges:
                        for g in e.link_faces:
                            if g in R: R.discard(g);p.append(g)
                X=[x.co for f in I for x in f.verts];d=[max([p[i] for p in X])-min([p[i] for p in X]) for i in range(3)];m0=[min([p[i] for p in X]) for i in range(3)]
                ax=sorted(range(3),key=d.__getitem__,reverse=True);a,b=ax[0],ax[1];t=0 if nm=="GE_FORMATION" else .25
                for f in I:
                    for l in f.loops: l[uv].uv=(t+(1-2*t)*(l.vert.co[a]-m0[a])/max(d[a],1e-4),t+(1-2*t)*(l.vert.co[b]-m0[b])/max(d[b],1e-4))
        SPE={"GE_PNEU","GE_PNEU_BANDE","GE_TUYERE","GE_FORMATION","GE_LUEUR_VERTE"}
        for f in bm.faces:
            q=ms[f.material_index]
            if q in PEAU or q in GARDE or q in SPE or q.startswith("PL_"): continue
            if q not in M1: manq[q]=manq.get(q,0)+1;continue
            k=1/M1[q];n=f.normal;a=(abs(n.x),abs(n.y),abs(n.z))
            for l in f.loops:
                p=l.vert.co
                if a[2]>=a[0] and a[2]>=a[1]: l[uv].uv=(-p.x*k,p.y*k)
                elif a[1]>=a[0]: l[uv].uv=(-p.x*k,p.z*k)
                else: l[uv].uv=(p.y*k,p.z*k)
        bm.to_mesh(me);bm.free()
print(st);print("manque",manq)
