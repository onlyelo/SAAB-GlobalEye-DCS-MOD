# etape 3, 2026-12-24T12:01:20.431Z
import bpy,re
from math import radians,ceil
from mathutils import Vector,Quaternion
O=bpy.data.objects
def cote(n,g,d): return d if re.search(r"_D(\d|_|$)",n) else g
def ext(n,c):
    av=bool(re.search(r"_AV(_|$)",n))
    if c=="train": return 0 if av else cote(n,5,3)
    if c=="amortisseurs": return 1 if av else cote(n,6,4)
    if c=="roues": return 101 if av else cote(n,103,102)
    if c=="portes_interieures": return 1704 if n=="PORTE_POSTE" else 1705
    T={"volets":(10,9),"becs":(14,13),"ailerons":(12,11),"profondeur":(16,15),"spoilers":(123,120),"soufflantes":(1700,1701)}
    if c in T: return cote(n,T[c][0],T[c][1])
    return {"orientation_roue":2,"direction":17,"porte":38,"boule_azimut":1702,"boule_site":1703}[c]
def suivre(c,t):
    for i in range(0,len(c)-2,2):
        if t<=c[i+2]: return c[i+1]+(c[i+3]-c[i+1])*(t-c[i])/max(1e-9,c[i+2]-c[i])
    return c[-1]
SIG=("ailerons","profondeur","direction","boule_azimut","boule_site","orientation_roue")
sauve={};sc=bpy.context.scene;f0,f1,fc=sc.frame_start,sc.frame_end,sc.frame_current;args={};err=0;pire=""
for o in list(O):
    c=o.get("cmd")
    if not c: continue
    ax=Vector(o["axe"]) if "axe" in o.keys() else Vector((1,0,0));d=float(o.get("deg",0));g=Vector(o["glisse"]) if "glisse" in o.keys() else None
    k=list(o["cles"]) if "cles" in o.keys() else None;poste="arg" in o.keys()
    if poste: a=int(o["arg"]);lo=max(-1.,float(o.get("vmin",0)));hi=min(1.,float(o.get("vmax",1)));mode=0
    else: a=ext(o.name,c);lo=0.;hi=1.;mode={"train":1,"amortisseurs":2}.get(c,0)
    if c in SIG: lo=-1.
    n=max(1,int(ceil(abs(d)*(hi-lo)/6.)));U={round(lo+(hi-lo)*i/n,5) for i in range(n+1)}
    if lo<0<hi: U.add(0.)
    if k:
        for q in k[::2]:
            u=1-q if mode==1 else ((q+.4)/1.4 if mode==2 else q)
            if lo<=u<=hi: U.add(round(u,5))
    if mode==2: U.add(round(.4/1.4,5))
    U=sorted(U);q0=o.rotation_euler.to_quaternion() if o.rotation_mode!="QUATERNION" else o.rotation_quaternion.copy();p0=o.location.copy()
    sauve[o.name]=(o.rotation_mode,o.rotation_euler.copy(),o.rotation_quaternion.copy(),p0)
    act=bpy.data.actions.new(str(a)+"_"+o.name);o.animation_data_create();o.animation_data.action=act;o.rotation_mode="QUATERNION";args.setdefault(a,[]).append(o.name)
    R=[];L=[];prev=None
    for u in U:
        t=1-u if mode==1 else (1.4*u-.4 if mode==2 else u);m=suivre(k,t) if k else t;q=Quaternion(ax.normalized(),radians(d*m))@q0
        if prev is not None and q.dot(prev)<0: q=-q
        prev=q.copy();R.append(q);L.append(p0+(g*m if g is not None else Vector()))
    S=[]
    if d: S+=[("rotation_quaternion",i,[q[i] for q in R]) for i in range(4)]
    if g is not None: S+=[("location",i,[q[i] for q in L]) for i in range(3)]
    for ch,i,vals in S:
        fk=act.fcurves.new(ch,index=i);fk.keyframe_points.add(len(U))
        for j,u in enumerate(U): kp=fk.keyframe_points[j];kp.co=(100+100*u,vals[j]);kp.interpolation="LINEAR"
        fk.update()
    # controle de l'animation hors des images cles
    for i in range(8):
        u=lo+(hi-lo)*(i+.37)/8;t=1-u if mode==1 else (1.4*u-.4 if mode==2 else u);m=suivre(k,t) if k else t
        if d:
            q=Quaternion([act.fcurves.find("rotation_quaternion",index=j).evaluate(100+100*u) for j in range(4)]).normalized();x=(q.rotation_difference((Quaternion(ax.normalized(),radians(d*m))@q0).normalized())).angle*57.3
            x=min(x,abs(360-x))
            if x>err: err=x;pire=o.name
sc.frame_start=0;sc.frame_end=200;sc.frame_set(100)
bpy.ops.wm.save_as_mainfile(filepath="D:\\DEVELOPPEMENT\\GLOBALEYE-DCS\\blender\\globaleye_edm.blend",copy=True)
print(len(sauve),"pieces animees,",len(args),"arguments, ecart max",round(err,3),"deg sur",pire)
print("arguments partages",{a:len(v) for a,v in args.items() if len(v)>1 and a>=1000})
for n,s in sauve.items():
    o=O[n];a=o.animation_data.action;o.animation_data_clear();bpy.data.actions.remove(a);o.rotation_mode=s[0];o.rotation_euler=s[1];o.rotation_quaternion=s[2];o.location=s[3]
sc.frame_start,sc.frame_end=f0,f1;sc.frame_set(fc)
vl=bpy.context.view_layer;n=0
for q in bpy.context.selected_objects: q.select_set(False)
for c in("COCKPIT_0","CABINE_0","LOD_0_300"):
    for q in bpy.data.collections[c].all_objects:
        if q.type=="MESH" and q.name in vl.objects: q.select_set(True);n+=1
print("restaure",len(bpy.data.actions),"selection",n);bpy.ops.wm.save_mainfile()
