# etape 3, 2026-12-24T14:19:58.268Z
import bpy,math
D=bpy.data
F="D:/DEVELOPPEMENT/GLOBALEYE-DCS/textures/finales/"
EC={"ECRAN_1":[0.000244,0.751221,0.331787,0.999756],"ECRAN_2":[0.333252,0.751221,0.664795,0.999756],"ECRAN_3":[0.66626,0.751221,0.997803,0.999756],"ECRAN_4":[0.000244,0.501221,0.331787,0.749756],"ECRAN_OP_1":[0.333252,0.532471,0.664795,0.749756],"ECRAN_OP_2":[0.66626,0.532471,0.997803,0.749756],"ECRAN_OP_3":[0.000244,0.282471,0.331787,0.499756],"ECRAN_OP_4":[0.333252,0.282471,0.664795,0.499756],"ECRAN_OP_5":[0.66626,0.282471,0.997803,0.499756],"ECRAN_TABLETTE_G":[0.000244,0.070313,0.243896,0.249756],"ECRAN_TABLETTE_D":[0.245361,0.070313,0.489014,0.249756],"ECRAN_SECOURS":[0.490967,0.125244,0.615479,0.249756],"ECRAN_LAT_G":[0.61792,0.154785,0.773682,0.249756],"ECRAN_LAT_D":[0.775635,0.154785,0.931396,0.249756],"AFF_PA_1":[0.61792,0.121338,0.729736,0.152588],"AFF_PA_2":[0.731689,0.121338,0.843506,0.152588],"AFF_PA_3":[0.845459,0.121338,0.957275,0.152588],"AFF_PA_4":[0.61792,0.088135,0.729736,0.119385],"AFF_RADIO_G":[0.731689,0.033936,0.832764,0.119385],"AFF_RADIO_D":[0.834717,0.033936,0.935791,0.119385]}
me=D.materials.get("INT_ECRANS") or D.materials["INT_ECRAN"].copy();me.name="INT_ECRANS"
for n,(a,b,c,d) in EC.items():
    o=D.objects[n];ix=[i for i,m in enumerate(o.data.materials) if m and m.name=="INT_ECRAN"]
    if not ix: continue
    L=o.data.uv_layers[0].data;S=set()
    for p in o.data.polygons:
        if p.material_index in ix:
            for i in p.loop_indices: S.add(i)
    for i in S: u=L[i].uv;L[i].uv=(a+(c-a)*u.x,b+(d-b)*u.y)
    for i in ix: o.data.materials[i]=me
o=D.objects["ECHAPPEMENT_APU"];L=o.data.uv_layers[0].data
for p in o.data.polygons:
    for i,v in zip(p.loop_indices,p.vertices):
        q=o.matrix_world@o.data.vertices[v].co;L[i].uv=((-11.146-q.x)/.258,math.atan2(q.y+.167,q.z-.241)/(2*math.pi))
SANS=("GE_LUEUR_VERTE","INT_GRAVURE","INT_VERT","INT_LUMIERE","INT_ECRANS")
EM={"GE_FEU_ROUGE":((1,.03,.02),3),"GE_FEU_VERT":((.05,1,.42),3),"GE_FEU_BLANC":((1,.97,.9),3),"GE_ECLAT":((.86,.93,1),3),"GE_ANTICOLLISION":((1,.03,.02),3),"GE_LUEUR_VERTE":((.25,.9,.4),.4),"INT_GRAVURE":((1,.8,.55),.12),"INT_VERT":((.1,1,.25),1.2),"INT_LUMIERE":((1,.9,.76),5)}
RU={"GE_LUEUR_VERTE":.4,"INT_GRAVURE":.5,"INT_VERT":.35,"INT_LUMIERE":.4,"INT_ECRANS":.12}
AL=("GE_VERRE","GE_VERRE_POSTE","GE_VERRE_HUBLOT","GE_VERRE_OPTIQUE","GE_VERRE_PHARE","INT_VERRE")
def img(f,nc):
    n=f.replace("/","_");i=D.images.get(n)
    if not i: i=D.images.load(F+f,check_existing=True);i.name=n
    i.filepath="//../textures/finales/"+f
    if nc: i.colorspace_settings.name="Non-Color"
    return i
k=0;manq=[]
for m in list(D.materials):
    n=m.name
    if n[:3] not in("GE_","INT","PL_","PEA") or m.users==0 or n in("GE_PEINTURE","GE_RADOME","GE_METAL_POLI"): continue
    b=n
    if n.startswith("PEAU_"): b=n.replace("_RADOME","").replace("_POLI","")
    m.use_nodes=True;T=m.node_tree;T.nodes.clear();out=T.nodes.new("ShaderNodeOutputMaterial");out.location=(600,0);P=T.nodes.new("ShaderNodeBsdfPrincipled");P.location=(250,0);T.links.new(P.outputs[0],out.inputs[0])
    def tex(f,nc,y):
        t=T.nodes.new("ShaderNodeTexImage");t.image=img(f,nc);t.location=(-450,y);return t
    pe=b.startswith("PEAU_");col=("web/"+b+"_col_4k.webp") if pe else b+"_col.png"
    if n not in SANS or n!="INT_ECRANS":
        t=tex(col,False,300);T.links.new(t.outputs[0],P.inputs["Base Color"])
        if n in AL: T.links.new(t.outputs[1],P.inputs["Alpha"]);m.blend_method="BLEND";m.show_transparent_back=False
    else: P.inputs["Base Color"].default_value=(.004,.006,.01,1)
    if n not in SANS:
        t=tex(("web/"+b+"_roughmet_4k.webp") if pe else b+"_roughmet.png",True,0);s=T.nodes.new("ShaderNodeSeparateColor");s.location=(-150,0);T.links.new(t.outputs[0],s.inputs[0]);T.links.new(s.outputs[1],P.inputs["Roughness"]);T.links.new(s.outputs[2],P.inputs["Metallic"])
        t=tex(("web/"+b+"_nrm_4k.webp") if pe else b+"_nrm.png",True,-300);s=T.nodes.new("ShaderNodeNormalMap");s.location=(-150,-300);T.links.new(t.outputs[0],s.inputs["Color"]);T.links.new(s.outputs[0],P.inputs["Normal"])
    else: P.inputs["Roughness"].default_value=RU[n]
    if n in EM: c,f=EM[n];P.inputs["Emission Color"].default_value=(*c,1);P.inputs["Emission Strength"].default_value=f
    if n.startswith("PL_") or n in("INT_TOUCHES","INT_POUSSOIRS","INT_ECRANS","GE_FORMATION"):
        t=tex(b.replace("_GRIS","")+"_emi.png" if n.startswith("PL_") else b+"_emi.png",False,-600);T.links.new(t.outputs[0],P.inputs["Emission Color"]);P.inputs["Emission Strength"].default_value=1.4 if n=="INT_ECRANS" else .35
    k+=1
print("matieres",k,"images",len([i for i in D.images if "finales" in i.filepath]),"vides",[i.name for i in D.images if "finales" in i.filepath and i.size[0]==0])
bpy.ops.wm.save_mainfile()
