# etape 3, 2026-12-24T11:30:53.078Z
import bpy,math
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
bpy.context.view_layer.update()
def val(C,t):
    i=0
    while i<len(C)//2-2 and t>C[2*i+2]: i+=1
    a,x,b,y=C[2*i:2*i+4];return x+(y-x)*(t-a)/(b-a) if b>a else y
for l in "GD":
    P=O["JAMBE_PRINC_"+l].matrix_world.translation;rm=max(math.hypot(1.40-abs(P.y),-1.78-P.z),math.hypot(1.64-abs(P.y),-1.78-P.z))+.02
    for n in("JAMBE_PRINC_","TIGE_PRINC_"):
        o=O[n+l];W=o.matrix_world;I=W.inverted();k=0;mn=0
        for v in o.data.vertices:
            p=W@v.co
            if p.x<-1.138 and math.hypot(p.y-P.y,p.z-P.z)<rm: mn=min(mn,p.x);p.x=-1.138+(p.x+1.138)*.12;v.co=I@p;k+=1
        o.data.update();print(o.name,"pivot",[round(q,2) for q in P],"r",round(rm,2),"sommets",k,"x mini",round(mn,3))
    for a,dep in(("JAMBE_PRINC_",None),("TIGE_PRINC_",None)):
        for b in("KARMAN","LOGEMENT_PRINC_"+l,"AILE_%s_INT"%l):
            o=O[a+l];T=BVHTree.FromPolygons([O[b].matrix_world@v.co for v in O[b].data.vertices],[tuple(p.vertices) for p in O[b].data.polygons]);J=O["JAMBE_PRINC_"+l];r=[]
            for i in range(41):
                t=i/40;R=J.matrix_world@Matrix.Rotation(math.radians(J["deg"]*val(list(J["cles"]),t)),4,Vector(J["axe"]))@J.matrix_world.inverted()@o.matrix_world
                h=BVHTree.FromPolygons([R@v.co for v in o.data.vertices],[tuple(p.vertices) for p in o.data.polygons]).overlap(T)
                if h: r.append((t,len(h)))
            print(a+l,b,r[:8],len(r))
