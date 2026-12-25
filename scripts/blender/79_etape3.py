# etape 3, 2026-12-24T11:11:14.703Z
import bpy,bmesh,math
from mathutils import Vector,Matrix
D=bpy.data;O=D.objects
def rep(o,t):
    a=math.radians(t);s,c=math.sin(a),math.cos(a);return Matrix.Translation(o)@Matrix(((0,s,-c),(-1,0,0),(0,c,s))).to_4x4()
yp=.53;piv=Vector((11.47,yp,.865));F=rep((11.415,yp,.625),18)
def add(bm,t,M,mi):
    for f in t.faces: f.material_index=mi
    bmesh.ops.transform(t,matrix=M,verts=t.verts);bmesh.ops.recalc_face_normals(t,faces=t.faces);m=D.meshes.new("_t");t.to_mesh(m);t.free();bm.from_mesh(m);D.meshes.remove(m)
def box(bm,M,c,d,b,mi):
    t=bmesh.new();bmesh.ops.create_cube(t,size=1);bmesh.ops.scale(t,vec=d,verts=t.verts);bmesh.ops.bevel(t,geom=t.edges[:],offset=b,segments=2,affect='EDGES',profile=.5);add(bm,t,M@Matrix.Translation(c),mi)
def cyl(bm,M,c,r,h,n,mi,b,ax=(0,0,1)):
    t=bmesh.new();bmesh.ops.create_cone(t,cap_ends=True,segments=n,radius1=r,radius2=r,depth=h);bmesh.ops.bevel(t,geom=[e for e in t.edges if abs(e.verts[0].co.z-e.verts[1].co.z)<1e-5],offset=b,segments=2,affect='EDGES',profile=.5)
    add(bm,t,M@Matrix.Translation(c)@Vector(ax).to_track_quat('Z','Y').to_matrix().to_4x4(),mi)
W2=.104;V0=-.066;V1=.128;VC=(V0+V1)/2;H2=(V1-V0)/2;RC=.020;RS=.36
# contour arrondi (point, normale sortante), subdivise pour suivre la courbure
C=[]
co=[(W2-RC,H2-RC,0),(-(W2-RC),H2-RC,90),(-(W2-RC),-(H2-RC),180),(W2-RC,-(H2-RC),270)]
for i,(a,b,d) in enumerate(co):
    for k in range(9):
        q=math.radians(d+90*k/8);C.append((Vector((a+RC*math.cos(q),b+RC*math.sin(q))),Vector((math.cos(q),math.sin(q)))))
    a2,b2,d2=co[(i+1)%4];q=math.radians(d+90);n=Vector((math.cos(q),math.sin(q)));p0=Vector((a,b))+n*RC;p1=Vector((a2,b2))+n*RC
    for k in range(1,12): C.append((p0.lerp(p1,k/12),n.copy()))
def zz(u,v): return (u*u+v*v)/(2*RS)-.0137     # creux vers le pilote (z local = vers l'oeil)
def pt(u,v,dz): return F@Vector((u,v+VC,zz(u,v)+dz))-piv
# cadre
bm=bmesh.new()
PR=[(-.0035,-.0035),(-.0035,.0035),(-.0015,.0060),(.0060,.0060),(.0080,.0040),(.0080,-.0050),(.0060,-.0070),(-.0015,-.0070)]
R=[]
for p,n in C: R.append([bm.verts.new(pt(p.x+n.x*o,p.y+n.y*o,h)) for o,h in PR])
for a,b in zip(R,R[1:]+R[:1]):
    for j in range(8): bm.faces.new((a[j],a[(j+1)%8],b[(j+1)%8],b[j])).material_index=1
bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
T=Matrix.Translation(-piv)
# bras vers le pivot : deux longerons + platine
A=F@Vector((0,V1+.006,0));B=piv.copy();d=(B-A);L=d.length;Z=d.normalized();Y=Vector((0,1,0));X=Y.cross(Z)
Q=Matrix((X,Y,Z)).transposed().to_4x4()
for s in(-1,1): box(bm,T@Matrix.Translation(A+d*.5+Y*s*.046)@Q,(0,0,0),(.013,.012,L+.006),.0025,1)
box(bm,T@Matrix.Translation(A+d*.42)@Q,(0,0,0),(.007,.084,L*.62),.002,1)
box(bm,F.copy() and T@F,(0,V1+.0095,-.001),(.118,.011,.016),.003,1)
for s in(-1,1): cyl(bm,T,(11.47,yp+s*.085,.865),.012,.03,20,1,.002,(0,1,0))
cyl(bm,T,(11.47,yp,.865),.0075,.17,16,3,.001,(0,1,0))
for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(35)
for f in bm.faces: f.smooth=True
o=O["CK_VISEUR_BRAS"];mt=list(o.data.materials);old=o.data;m=D.meshes.new("CK_VISEUR_BRAS");bm.to_mesh(m);bm.free()
for k in mt: m.materials.append(k)
o.data=m;D.meshes.remove(old)
# verre : deux faces de 4 mm, bord pris dans la feuillure
bm=bmesh.new();uv=bm.loops.layers.uv.new("UVMap");n=len(C);G={}
def nap(dz,sg):
    c=bm.verts.new(pt(0,0,dz));G[c]=(0,0);rows=[]
    for k in range(1,9):
        r=[]
        for p,q in C:
            u,v=p.x*k/8,p.y*k/8;w=bm.verts.new(pt(u,v,dz));G[w]=(u,v);r.append(w)
        rows.append(r)
    for i in range(n): bm.faces.new((c,rows[0][i],rows[0][(i+1)%n])[::sg])
    for a,b in zip(rows,rows[1:]):
        for i in range(n): bm.faces.new((a[i],b[i],b[(i+1)%n],a[(i+1)%n])[::sg])
    return rows[-1]
a=nap(.002,1);b=nap(-.002,-1)
for i in range(n): bm.faces.new((a[i],b[i],b[(i+1)%n],a[(i+1)%n]))
bm.normal_update()
eye=(F.to_3x3()@Vector((0,0,1)))
for f in bm.faces:
    f.smooth=True
    for l in f.loops: u,v=G[l.vert];l[uv].uv=(.5-u/(2*W2),.5+v/(2*H2)) 
print("face avant vers l'oeil",bm.faces[0].normal.dot(eye) if not bm.faces.ensure_lookup_table() else 0)
g=O["VERRE_VISEUR"];old=g.data;m=D.meshes.new("VERRE_VISEUR");bm.to_mesh(m);bm.free();m.materials.append(D.materials["INT_VERRE"]);g.data=m;D.meshes.remove(old)
cx=[c for p,c in[(0,0)]]
print("bosse centre",[round(k,4) for k in F.inverted()@(pt(0,0,0)+piv)],"coin",[round(k,4) for k in F.inverted()@(pt(W2,H2,0)+piv)])
s=bpy.context.scene;print(s.name,D.materials["INT_VERRE"].blend_method)
