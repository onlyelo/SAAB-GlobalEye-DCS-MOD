# etape 3, 2026-12-24T11:16:20.313Z
import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
# abaisse le plafond des puits principaux sous l'extrados de l'aile (y > 1,45)
T={l:BVHTree.FromPolygons([v.co for v in D.objects["SAUV_AILE_%s_INT"%l].data.vertices],[p.vertices for p in D.objects["SAUV_AILE_%s_INT"%l].data.polygons]) for l in "GD"}
def up(l,x,y):
    z=[]
    for a in(-.05,0,.05):
        for b in(-.03,0,.014):
            h=T[l].ray_cast(Vector((x+a,(abs(y)+b)*(1 if l=="G" else -1),0)),Vector((0,0,-1)))
            if h[0]: z.append(h[0].z)
    return min(z)-.018
for l in "GD":
    m=O["LOGEMENT_PRINC_"+l].data;n=0
    ys=[1.45,1.66,1.985];xs=[-1.70,-1.15,-.58]
    pl=set()
    for p in m.polygons:
        if abs(p.normal.z)>.8 and p.area>.05:
            c=p.center
            if abs(c.y)>1.45: pl|=set(p.vertices)
    top=[(m.vertices[i].co.x,m.vertices[i].co.y,m.vertices[i].co.z) for i in pl]
    for v in m.vertices:
        c=v.co
        if abs(c.y)<1.4499: continue
        u=up(l,c.x,c.y)
        if c.z>u: 
            # le mur interieur a y=1,45 appartient a la cellule haute : on ne touche que les sommets relies au plafond bas
            if abs(abs(c.y)-1.45)<1e-4 and v.index not in pl: continue
            v.co.z=u;n+=1
    bm=bmesh.new();bm.from_mesh(m)
    # marche entre les deux plafonds a y=1,45
    s=1 if l=="G" else -1
    for i in(0,1):
        N=8;R=[]
        hi=[None,None]
        for f in bm.faces:
            if abs(f.normal.z)>.8 and f.calc_area()>.05:
                c=f.calc_center_median()
                if 1.1<abs(c.y)<1.45 and xs[i]<c.x<xs[i+1]:
                    for v in f.verts:
                        if abs(abs(v.co.y)-1.45)<1e-3: hi[0 if abs(v.co.x-xs[i])<1e-3 else 1]=v.co.z
        lo=[up(l,xs[i],1.45),up(l,xs[i+1],1.45)]
        q=[bm.verts.new((xs[i+a],1.45*s,z)) for a,z in((0,lo[0]),(1,lo[1]),(1,hi[1]),(0,hi[0]))];f=bm.faces.new(q);f.normal_update()
        if f.normal.y*s>0: f.normal_flip()
        print(l,i,[round(k,3) for k in lo+hi])
    bm.to_mesh(m);bm.free();m.update();print(l,n)
# verification : aucune peau ne traverse les puits
def tr(o): return BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[p.vertices for p in o.data.polygons])
def balaye(nm,x0,x1,y0,y1,z0):
    t=tr(O[nm]);R={}
    for c in("LOD_0_300","COCKPIT_0","CABINE_0"):
        for o in D.collections[c].all_objects:
            if o.type!="MESH" or o.name==nm or not len(o.data.polygons) or any(k in o.name for k in("JAMBE","TIGE","ROUE","CONTREF","COMPAS","TRAPPE","PHARE_TRAIN","DIRECTION")): continue
            w=[o.matrix_world@Vector(b) for b in o.bound_box]
            if min(p.x for p in w)>x1 or max(p.x for p in w)<x0 or min(p.y for p in w)>y1 or max(p.y for p in w)<y0: continue
            k=tr(o)
            for i in range(40):
                for j in range(40):
                    p=Vector((x0+(x1-x0)*(i+.5)/40,y0+(y1-y0)*(j+.5)/40,z0));h=t.ray_cast(p,Vector((0,0,1)));g=k.ray_cast(p,Vector((0,0,1)))
                    if g[0] and (not h[0] or g[0].z<h[0].z-.002): R.setdefault(o.name,[]).append((round(p.x,2),round(p.y,2),round(g[0].z,2),h[0] and round(h[0].z,2)))
    print(nm,{n:(len(v),v[0],v[-1]) for n,v in R.items()})
balaye("LOGEMENT_AV",11.79,12.71,-.24,.24,-1.7);balaye("LOGEMENT_AV",12.73,13.43,-.36,.36,-1.7)
for l,s in(("G",1),("D",-1)):
    a,b=sorted((.18*s,1.65*s));balaye("LOGEMENT_PRINC_"+l,-1.69,-.59,a,b,-2.3)
    a,b=sorted((1.67*s,1.975*s));balaye("LOGEMENT_PRINC_"+l,-1.14,-.59,a,b,-2.3)
