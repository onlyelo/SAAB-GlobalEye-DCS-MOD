# etape 2, 2026-12-24T10:32:08.347Z

import bpy,collections
D=bpy.data;s=D.scenes["RENDU"]
s.camera=D.objects["R_avant"];s.render.filepath="D:\\DEVELOPPEMENT\\GLOBALEYE-DCS\\rendus\\etape2_avant.png";bpy.ops.render.render(write_still=True,scene="RENDU")
bpy.ops.wm.save_mainfile()
c=collections.defaultdict(list)
for o in D.collections["LOD_0_300"].all_objects:
    if "cmd" in o: c[o["cmd"]].append(o.name+(":%g"%round(o["deg"],1) if "deg" in o else ""))
for k in c: print(k,len(c[k]),c[k][:8])

