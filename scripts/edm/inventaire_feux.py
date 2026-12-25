import bpy
def top(o):
    c=[c.name for c in o.users_collection]; return c
for m in bpy.data.materials:
    if any(k in m.name for k in("FEU","ECLAT","ANTICOL","FORMATION","LUEUR","LUMIERE","VERRE","GE_PEINTURE","GE_JAUNE","GE_ROUGE")):
        l=[(o.name,top(o)[0],o.animation_data.action.name if o.animation_data and o.animation_data.action else None,o.parent.name if o.parent else None) for o in bpy.data.objects if o.type=='MESH' and any(s.material==m for s in o.material_slots)]
        print("MAT",m.name,len(l),l[:14])
for o in bpy.data.objects:
    if o.type=='LIGHT':
        a=o.data.animation_data.action if o.data.animation_data else None
        print("LAMPE",o.name,o.users_collection[0].name,o.data.type,round(o.data.energy,2),[round(c,2) for c in o.data.color],a.name if a else None,[ (f.data_path,[tuple(round(x,2) for x in k.co) for k in f.keyframe_points]) for f in a.fcurves] if a else '',o.parent.name if o.parent else None,[round(x,2) for x in o.matrix_world.translation])
def walk(c,d=0):
    print("COL"," "*d,c.name,len(c.objects),len([o for o in c.objects if o.parent is None]),set(o.parent.name for o in c.objects if o.parent and o.parent.name not in c.objects) and list(set(o.parent.name for o in c.objects if o.parent and o.parent.name not in c.objects))[:5]);[walk(x,d+1) for x in c.children]
walk(bpy.context.scene.collection)
for o in bpy.data.objects:
    if o.type=='MESH' and (len(o.data.uv_layers)!=1 or not o.material_slots or any(s.material is None for s in o.material_slots)) and o.users_collection[0].name!='_CONSTRUCTION': print("PB",o.name,len(o.data.uv_layers),[s.material and s.material.name for s in o.material_slots],o.users_collection[0].name)
n=0
for o in bpy.data.objects:
    if o.animation_data and o.animation_data.action and o.users_collection[0].name in('AILES','EMPENNAGE','MOTEURS','TRAIN','TRAPPES','CAPTEURS','PORTES','RADAR','FUSELAGE','SONDES','ANTENNES','LOGEMENTS'):
        a=o.animation_data.action; print("ACT",a.name,o.name,{f.data_path for f in a.fcurves},[k.co[0] for k in a.fcurves[0].keyframe_points])
import mathutils
for n in('REPERE_OEIL','ROUE_AV_G','NEZ_RADOME'):
    if n in bpy.data.objects: print("POS",n,bpy.data.objects[n].matrix_world.translation)
