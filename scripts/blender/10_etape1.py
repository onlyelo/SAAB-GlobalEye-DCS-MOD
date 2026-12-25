import bpy
from mathutils import Vector
F={"v2":"4dbcf544","v4":"e371ba9d","v6":"dda2a00d"}
def hit(v,u,w,n,k):
    o=bpy.data.objects["CMP_"+v];M=o.matrix_world;f=o.data.lens/36*1920;p=M.translation;d=M.to_3x3()@Vector(((u-960)/f,(540-w)/f,-1));n=Vector(n);t=(k-n.dot(p))/n.dot(d);return p+d*t
P={}
for k,h in F.items():
    im=next(i for i in bpy.data.images if h in i.filepath);P[k]=(list(im.pixels),im.size[0],im.size[1])
def lum(k,u,w):
    a,W,H=P[k];i=((H-1-w)*W+u)*4;return a[i]*255
def scan(k,u,w,du,dw,th,n=400,run=3):
    for i in range(n):
        if all(lum(k,u+du*(i+j),w+dw*(i+j))<th for j in range(run)): return u+du*i,w+dw*i
def show(t,k,L,s):
    r=[]
    for q in L:
        if q:
            p=hit(k,q[0],q[1],(0,s*.087,1),4.94);r.append("%.2f:%.2f"%(abs(p.y),p.x))
    print(t," ".join(r))
show("v6 BA D","v6",[scan("v6",u,350,0,-1,225,120) for u in range(110,420,20)],-1)
show("v6 BF D","v6",[scan("v6",u,120,0,1,225,170) for u in range(90,350,20)],-1)
show("v6 BA G","v6",[scan("v6",600,w,-1,0,225,200) for w in range(40,200,15)],1)
show("v6 BF G","v6",[scan("v6",370,w,1,0,225,80) for w in range(35,130,15)],1)
show("v2 BA D","v2",[scan("v2",u,390,0,1,225,150) for u in range(180,540,20)],-1)
show("v2 BF D","v2",[scan("v2",u,560,0,-1,225,150) for u in range(170,400,20)],-1)
show("v2 BA G","v2",[scan("v2",600,w,-1,0,225,100) for w in range(685,740,8)],1)
show("v4 BF G","v4",[scan("v4",1540,w,-1,0,225,100) for w in range(280,460,20)],1)
show("v4 BA D","v4",[scan("v4",u,130,0,1,225,100) for u in range(1580,1860,30)],-1)
