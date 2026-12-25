# etape 3, 2026-12-24T12:33:34.946Z
import bpy,math
from mathutils import Vector,Quaternion
D=bpy.data;O=D.objects
def suivre(c,t):
    for i in range(0,len(c)-2,2):
        if t<=c[i+2]: return c[i+1]+(c[i+3]-c[i+1])*(t-c[i])/max(1e-9,c[i+2]-c[i])
    return c[-1]
rb=.013;rt=.009
lg=O["LOGEMENT_AV"]
for l,s in(("G",1),("D",-1)):
    T=O["TRAPPE_PIVOT_AV_"+l];V=O["VERIN_PIVOT_AV_"+l];R=O["TIGE_VERIN_PIVOT_AV_"+l]
    ax=Vector(T["axe"]);PB=V.location.copy();PA=PB+R.location;e=(PA-PB).normalized();U=Vector((0,-s,0));U=(U-ax*U.dot(ax)).normalized();W=ax.cross(U)
    if W.z<0: W=-W
    PN=PB+W*.062;Hx=T.location+ax*((PB-T.location).dot(ax));dg=T["deg"];cl=list(T["cles"]);e2=(PA-PN).normalized();f2=ax.cross(e2);ka=[];kl=[];LL=[]
    for t in [0,.82,.85,.88,.91,.94,.97,1]:
        d=Quaternion(ax,math.radians(dg*suivre(cl,t)))@(PA-Hx)+Hx-PN;ka+=[float(t),math.degrees(math.atan2(d.dot(f2),d.dot(e2)))];kl+=[float(t),d.length-(PA-PN).length];LL.append(d.length)
    l0,l1=min(LL),max(LL);Lb=l0-rt*3.4;Lr=l1-Lb+.022;print(l,round(l0,3),round(l1,3),"Lb",round(Lb,3),"Lr",round(Lr,3),"fond",round(l0-Lr,4),PN)
    q=e.rotation_difference(e2);Lb0=.144-rt*3.4;Lr0=max(-v.co.dot(e) for v in R.data.vertices)
    for v in V.data.vertices:
        h=v.co.dot(e)
        if h>rb*1.6: v.co+=e*(min(1,(h-rb*1.6)/(Lb0-rb*3.3))*(Lb-Lb0))
        v.co=q@v.co
    for v in R.data.vertices:
        h=-v.co.dot(e)
        if h>.05: v.co-=e*(Lr-Lr0)
        v.co=q@v.co
    V.location=PN;R.location=PA-PN;V["cles"]=ka;R["cles"]=kl;R["glisse"]=[float(k) for k in e2]
    V.data.update();R.data.update()
    k=0
    for v in lg.data.vertices:
        if abs(v.co.x-PB.x)<.04 and abs(v.co.y-PB.y)<.03 and -1.2<v.co.z<-1.025: v.co+=W*.062;k+=1
    print("ferrure",k)
lg.data.update()
# pose de controle : applique une valeur de train a tout ce qui a cmd=train
M0={}
def poser(t):
    for o in D.objects:
        if o.get("cmd")!="train" or o.type!="MESH": continue
        k=suivre(list(o["cles"]),t) if "cles" in o else t
        if "axe" in o: o.rotation_mode="QUATERNION";o.rotation_quaternion=Quaternion(Vector(o["axe"]),math.radians(o["deg"]*k))
print([ (o.name,o.rotation_mode,tuple(o.rotation_euler)) for o in D.objects if o.get("cmd")=="train" and "axe" in o][:30])
print([ (o.name,tuple(round(k,3) for k in o["glisse"])) for o in D.objects if o.get("cmd")=="train" and "glisse" in o])
