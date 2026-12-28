"""Matieres mecaniques exterieures : GE_JANTE, GE_TRAIN, GE_FLEXIBLE, GE_CONE (spirale). A passer apres 239 ; relancable. VUE=1 : sans enregistrer."""
import bpy,os,re
IMG=os.environ.get('IMAGES') or bpy.path.abspath('//../textures/finales')
def matiere(nom,source):
    m=bpy.data.materials.get(nom)
    if m: return m
    m=bpy.data.materials[source].copy();m.name=nom
    for n in m.node_tree.nodes:
        if n.type=='TEX_IMAGE' and n.image:
            s=re.search(r'_(col|nrm|roughmet)(?:\.png)?$',n.image.name)
            if s:
                e=n.image.colorspace_settings.name;f=f'{nom}_{s[1]}.png';n.image=bpy.data.images.load(IMG+'/'+f,check_existing=True);n.image.name=f;n.image.colorspace_settings.name=e
    return m
REGLES=[('GE_JANTE','GE_BLANC',r'ROUE_'),('GE_TRAIN','GE_BLANC',r'(JAMBE|TIGE|COMPAS|VERIN)_|PHARE_TRAIN'),
        ('GE_FLEXIBLE','GE_NOIR',r'(JAMBE|TIGE)_PRINC|COMPAS_|VERIN_'),('GE_CONE','GE_NOIR',r'SOUFFLANTE_[GD]$')]
vus=set();nb={}
for o in bpy.data.objects:
    if o.type!='MESH' or o.data in vus: continue
    vus.add(o.data)
    for neuf,vieux,noms in REGLES:
        if not re.match(noms,o.name): continue
        for i,m in enumerate(o.data.materials):
            if m and m.name==vieux: o.data.materials[i]=matiere(neuf,vieux);nb[neuf]=nb.get(neuf,0)+1
            else: continue
            me=o.data;uv=me.uv_layers[0].data
            for f in me.polygons:   # vue dans l'axe de la roue (y) ou du moteur (x) : l'image reste centree, sans couture sur les cotes
                if f.material_index!=i or neuf not in ('GE_JANTE','GE_CONE'): continue
                for l in f.loop_indices:
                    c=me.vertices[me.loops[l].vertex_index].co;uv[l].uv=(-c.x/.6,c.z/.6) if neuf=='GE_JANTE' else (c.y/.5,c.z/.5)
print('EXTRA',nb)
SRC=bpy.data.filepath;manque=[i.name for i in bpy.data.images if i.name.startswith(('GE_JANTE','GE_TRAIN','GE_FLEXIBLE','GE_CONE')) and not os.path.exists(bpy.path.abspath(i.filepath))];print('IMAGES ABSENTES',manque)
if not os.environ.get('VUE'):bpy.ops.wm.save_as_mainfile(filepath=SRC.replace('_avant_lanceurs',''),copy=True);print('ECRIT',SRC)
