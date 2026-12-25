# etape 3, 2026-12-24T14:20:26.527Z
import bpy,math
D=bpy.data;S=bpy.context.scene
W=S.world;T=W.node_tree;T.nodes.clear();o=T.nodes.new("ShaderNodeOutputWorld");b=T.nodes.new("ShaderNodeBackground");s=T.nodes.new("ShaderNodeTexSky");s.sky_type="NISHITA";s.sun_disc=False;s.sun_elevation=math.radians(38);s.sun_rotation=math.radians(60);s.air_density=1.1;s.dust_density=1.5;b.inputs[1].default_value=.16;T.links.new(s.outputs[0],b.inputs[0]);T.links.new(b.outputs[0],o.inputs[0])
c=D.collections.get("RENDU") or D.collections.new("RENDU")
if c.name not in [x.name for x in S.collection.children]: S.collection.children.link(c)
if not D.objects.get("SOLEIL"):
    l=D.lights.new("SOLEIL","SUN");l.energy=3.2;l.angle=.01;l.color=(1,.95,.87);q=D.objects.new("SOLEIL",l);c.objects.link(q);q.rotation_euler=(math.radians(48),0,math.radians(120))
S.eevee.use_gtao=True;S.eevee.gtao_distance=.4;S.eevee.use_ssr=True;S.eevee.shadow_cascade_size="4096";S.eevee.use_soft_shadows=True
I=[x.identifier for x in bpy.types.Material.bl_rna.properties["blend_method"].enum_items];print(I)
big=[(o.name,[round(x,1) for x in o.dimensions],[m.name for m in o.data.materials if m][:3]) for o in S.objects if o.type=="MESH" and o.visible_get() and max(o.dimensions)>31]
print(big);print([(o.name,o.type) for o in S.objects if o.visible_get() and o.type not in("MESH","EMPTY","CAMERA","LIGHT")][:20])
