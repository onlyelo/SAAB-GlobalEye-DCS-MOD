# etape 3, 2026-12-24T12:38:08.733Z
import bpy,bmesh,math
from mathutils import Quaternion,Vector
D=bpy.data;O=D.objects
def key(c,t):
    if t<=c[0]: return c[1]
    for i in range(0,len(c)-2,2):
        if t<=c[i+2]: return c[i+1]+(c[i+3]-c[i+1])*(t-c[i])/max(1e-9,c[i+2]-c[i])
    return c[-1]
for o in D.objects:
    if o.get("cmd")=="porte": o.rotation_quaternion=Quaternion(Vector(o["axe"]),math.radians(o["deg"]*(key(list(o["cles"]),1) if "cles" in o.keys() else 1)))
bpy.context.view_layer.update()
F=O["FUSELAGE_AV"];b=bmesh.new();b.from_mesh(F.data);M=F.matrix_world
Q=[e for e in b.edges if e.is_boundary and all(9.1<(M@v.co).x<10.1 and (M@v.co).y>.7 for v in e.verts)]
V={v for e in Q for v in e.verts}
print(len(V),sorted((round((M@v.co).x,3),round((M@v.co).y,3),round((M@v.co).z,3)) for v in V if (M@v.co).z<-.8))
# faces fuselage dans l'epaisseur
print([ (len(f.verts),[round(k,3) for k in M@f.calc_center_median()]) for f in b.faces for c in[M@f.calc_center_median()] if 9.15<c.x<10.03 and c.y>.7 and -.95<c.z<-.8][:40])
S=O["ESCALIER_HAUT"];P=[S.matrix_world@v.co for v in S.data.vertices];print("esc haut",sorted((round(p.z,3),round(p.y,3),round(p.x,2)) for p in P)[-40:])
S=O["PORTE_PRINCIPALE"];P=[S.matrix_world@v.co for v in S.data.vertices];print("porte haut",sorted((round(p.z,3),round(p.y,3),round(p.x,2)) for p in P)[-20:])
