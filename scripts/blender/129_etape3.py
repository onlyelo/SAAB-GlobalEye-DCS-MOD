# etape 3, 2026-12-24T11:30:22.192Z
import bpy,bmesh,math
from mathutils import Vector,Matrix,Quaternion
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
bpy.context.view_layer.update()
for n in("G1","G2","D1","D2"):
    m=O["DETECTEUR_AR_"+n].data
    f=[p for p in m.polygons if p.material_index==0 and len(p.vertices)>20]
    A=[p.center.copy() for p in f];ax=None
    # face de base = celle la plus proche de l'origine
    f.sort(key=None) if False else None
    b=f[0] if A[0].length<A[1].length else f[1];e=f[1] if b is f[0] else f[0];ax=(e.center-b.center).normalized()
    for i in b.vertices: m.vertices[i].co-=ax*.11
    m.update()
def val(C,t):
    if t<=C[0]: 
        i=0
    else:
        i=0
        while i<len(C)//2-2 and t>C[2*i+2]: i+=1
    a,x,b,y=C[2*i:2*i+4];return x+(y-x)*(t-a)/(b-a) if b>a else y
obs=list(D.collections["TRAPPES"].objects)+list(D.collections["TRAIN"].objects)
def pose(t,am):
    W={};reste=list(obs)
    while reste:
        for o in list(reste):
            if o.parent and o.parent in reste: continue
            L=o.matrix_local.copy();c=o.get("cmd");x={"train":t,"amortisseurs":am if t<.05 else 0}.get(c,0)
            v=val(list(o["cles"]),x) if "cles" in o else x
            if "glisse" in o:
                g=o["glisse"];L=L@Matrix.Translation(Vector(g)*v) 
            elif "axe" in o and "deg" in o: L=L@Matrix.Rotation(math.radians(o["deg"]*v),4,Vector(o["axe"]))
            W[o.name]=(W[o.parent.name] if o.parent and o.parent.name in W else Matrix())@L;reste.remove(o)
    return W
G={o.name:([v.co.copy() for v in o.data.vertices],[tuple(p.vertices) for p in o.data.polygons]) for o in obs if o.type=="MESH"}
fix={}
for n in("KARMAN","AILE_G_INT","AILE_D_INT","CABINE_PILOTAGE","LOGEMENT_AV","LOGEMENT_PRINC_G","LOGEMENT_PRINC_D","CAISSON_PUITS_AV","CARENAGE_EO","RADOME_VENTRAL"):
    if n in O: o=O[n];fix[n]=BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[p.vertices for p in o.data.polygons])
R={}
def base(n): return n.replace("TIGE_VERIN","VERIN")
for t,am in [(0,-.4),(0,0),(0,1)]+[(i/20,0) for i in range(1,21)]:
    W=pose(t,am);T={n:BVHTree.FromPolygons([W[n]@v for v in G[n][0]],G[n][1]) for n in G};N=sorted(T)
    for i,a in enumerate(N):
        for b in N[i+1:]:
            if a[-1]!=b[-1] and a[-1] in "GD" and b[-1] in "GD" and "AV" not in a: continue
            if a.startswith("TRAPPE")==b.startswith("TRAPPE") and "VERIN" not in a+b: continue
            if base(a)==base(b) or ("VERIN" in a+b and a.split("VERIN_")[-1]==b.split("TRAPPE_")[-1]) or ("VERIN" in b and b.split("VERIN_")[-1]==a.split("TRAPPE_")[-1]): continue
            if O[a].parent==O[b] or O[b].parent==O[a]: continue
            h=T[a].overlap(T[b])
            if h: R.setdefault((a,b),[]).append((t,am,len(h)))
        for b in fix:
            if "CONTREFICHE" in a or "VERIN" in a and "LOGEMENT" in b or a.startswith("JAMBE") and "LOGEMENT" in b: continue
            h=T[a].overlap(fix[b])
            if h: R.setdefault((a,b),[]).append((t,am,len(h)))
for k in sorted(R): print(k,[x for x in R[k]][:7],len(R[k]))
# extension reelle des amortisseurs
for am in(-.4,0,1):
    W=pose(0,am);print(am,{n:round(min((W[n]@v).z for v in G[n][0]),3) for n in("ROUE_PRINC_G_EXT","ROUE_AV_G")})
bpy.ops.wm.save_mainfile()
