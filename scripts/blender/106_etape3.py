# etape 3, 2026-12-24T11:31:04.027Z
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
    J=O["JAMBE_PRINC_"+l];P=J.matrix_world.translation
    for n,rm,xc in(("JAMBE_PRINC_",.95,-1.120),("TIGE_PRINC_",0,-1.12)):
        o=O[n+l];W=o.matrix_world;I=W.inverted();k=0
        for v in o.data.vertices:
            p=W@v.co
            if p.x<xc and math.hypot(p.y-P.y,p.z-P.z)<rm: p.x=xc+(p.x-xc)*.2;v.co=I@p;k+=1
        o.data.update()
        if n[0]=="T":
            Q=[W@v.co for v in o.data.vertices];S=[(round(p.x,2),round(p.y,2),round(p.z,2)) for p in Q if p.x<-1.12 and math.hypot(p.y-P.y,p.z-P.z)<1.12];print("tige derriere",len(S),S[:12])
        for b in("KARMAN","LOGEMENT_PRINC_"+l):
            q=O[b];V=[q.matrix_world@v.co for v in q.data.vertices];F=[tuple(p.vertices) for p in q.data.polygons];T=BVHTree.FromPolygons(V,F);r=[]
            for i in range(41):
                t=i/40;R=J.matrix_world@Matrix.Rotation(math.radians(J["deg"]*val(list(J["cles"]),t)),4,Vector(J["axe"]))@J.matrix_world.inverted()@W
                A=[R@v.co for v in o.data.vertices];FA=[tuple(p.vertices) for p in o.data.polygons];h=BVHTree.FromPolygons(A,FA).overlap(T)
                if h:
                    c=[sum((A[i] for i in FA[x]),Vector())/len(FA[x]) for x,y in h];r.append((t,len(h),[(round(min(p[j] for p in c),2),round(max(p[j] for p in c),2)) for j in range(3)]))
            print(n+l,k,b,r[:3],len(r))
