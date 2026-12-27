# Second viseur tete haute, pour le copilote : bras et projecteur en miroir du premier, verre et reperes deplaces devant sa place (le verre est symetrique ;
# le repere RIGHT doit rester a droite). Relançable. Blender 4.5, sur les deux fichiers : blender.exe -b blender/globaleye.blend --python scripts/blender/234_vth_copilote.py ; pareil avec globaleye_edm.blend
import bpy
from mathutils import Matrix
D=bpy.data;O=D.objects;EDM="edm" in bpy.path.basename(D.filepath)
ARG_BRAS,ARG_VERRE=9130,9131
REPERES=("VERRE_VISEUR_CENTER","VERRE_VISEUR_DOWN","VERRE_VISEUR_RIGHT")
for n in ["CK_VISEUR_BRAS_D","PROJECTEUR_VISEUR_D","VERRE_VISEUR_D","PTR_VISEUR_BRAS_D"]+[r.replace("VISEUR_","VISEUR_D_") for r in REPERES]:
    if n in O: O.remove(O[n])
for n in ("CK_VISEUR_BRAS_D","PROJECTEUR_VISEUR_D"):
    if n in D.meshes: D.meshes.remove(D.meshes[n])
def copier(n,neuf,miroir,parent=None):
    s=O[n];o=s.copy();o.name=neuf
    for c in s.users_collection: c.objects.link(o)
    if miroir and s.type=="MESH":
        o.data=s.data.copy();o.data.name=neuf;o.data.transform(Matrix.Diagonal((1,-1,1,1)));o.data.flip_normals()
    o.animation_data_clear();o.parent=parent
    return o
bras=copier("CK_VISEUR_BRAS","CK_VISEUR_BRAS_D",True);bras.location.y*=-1
for k,v in dict(clic="PTR_VISEUR_BRAS_D",arg=ARG_BRAS,titre="Viseur bras copilote").items(): bras[k]=v
copier("PROJECTEUR_VISEUR","PROJECTEUR_VISEUR_D",True)
ptr=copier("PTR_VISEUR_BRAS","PTR_VISEUR_BRAS_D",True,bras);ptr.location.y*=-1
verre=copier("VERRE_VISEUR","VERRE_VISEUR_D",False,bras);verre["arg"]=ARG_VERRE
for r in REPERES: copier(r,r.replace("VISEUR_","VISEUR_D_"),False,verre)
if EDM:   # meme mouvement : l'axe du bras est en travers de l'avion
    n="%d_CK_VISEUR_BRAS_D"%ARG_BRAS
    if n in D.actions: D.actions.remove(D.actions[n])
    a=O["CK_VISEUR_BRAS"].animation_data.action.copy();a.name=n;a.use_fake_user=False
    bras.animation_data_create();bras.animation_data.action=a
    if not bras.animation_data.action_slot: bras.animation_data.action_slot=a.slots[0]
bpy.context.view_layer.update()
for n in ("VERRE_VISEUR_CENTER","VERRE_VISEUR_D_CENTER","VERRE_VISEUR_RIGHT","VERRE_VISEUR_D_RIGHT","PTR_VISEUR_BRAS","PTR_VISEUR_BRAS_D"): print(n,[round(v,4) for v in O[n].matrix_world.translation])
bpy.ops.wm.save_mainfile()
