import bpy
from mathutils import Vector
sc=bpy.data.scenes["COMPARAISON"]
F={"v2":"4dbcf544","v4":"e371ba9d","v6":"dda2a00d"}
def hit(v,u,w,n,k):
    o=bpy.data.objects["CMP_"+v];M=o.matrix_world;f=o.data.lens/36*1920;p=M.translation;d=M.to_3x3()@Vector(((u-960)/f,(540-w)/f,-1));n=Vector(n);t=(k-n.dot(p))/n.dot(d);return p+d*t
P={}
for k,h in F.items():
    im=next(i for i in bpy.data.images if h in i.filepath);im.scale if 0 else None;P[k]=(list(im.pixels),im.size[0],im.size[1]);print(k,im.size[:])
def lum(k,u,w):
    a,W,H=P[k];i=((H-1-w)*W+u)*4;return a[i]*255
def scan(k,u,w,du,dw,th,n=400,run=4):
    for i in range(n):
        if all(lum(k,u+du*(i+j),w+dw*(i+j))<th for j in range(run)): return u+du*i,w+dw*i
def show(t,k,L,s,off=0):
    r=[]
    for q in L:
        if q:
            p=hit(k,q[0],q[1],(0,-s*.0407,1),-.51+off);r.append("%.2f:%.2f"%(abs(p.y),p.x))
    print(t," ".join(r))
show("v6 BF D","v6",[scan("v6",u,560+int((885-u)*.45),0,1,225) for u in range(300,880,30)],-1)
show("v6 BA G","v6",[scan("v6",1400,w,-1,0,225) for w in range(190,570,30)],1)
show("v6 BF G","v6",[scan("v6",960,w,1,0,225) for w in range(180,470,20)],1)
show("v2 BA D","v2",[scan("v2",u,20,0,1,225) for u in range(290,1100,50)],-1)
show("v2 BF D","v2",[scan("v2",u,420,0,-1,225) for u in range(270,740,30)],-1)
show("v2 BA G","v2",[scan("v2",1420,w,-1,0,225) for w in range(480,980,40)],1)
show("v4 BA G","v4",[scan("v4",150,w,1,0,238) for w in range(430,920,40)],1)
