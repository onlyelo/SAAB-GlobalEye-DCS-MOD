import bpy
from array import array
D="D:\\DEVELOPPEMENT\\GLOBALEYE-DCS\\docs\\references\\"
S="C:\\Users\\JOUEUR\\AppData\\Local\\Temp\\claude\\s\\752409464844\\scratchpad\\"
N={"v2":"image-4dbcf54414ffa513a8e53a87fee2b7879ccd2703fc31095dfb8e15a6ed5a98a6.webp",
"v3":"image-da3112ada0b02c368ed454158cfc5276e7089d52d90575eab57035c3bc278ca7.webp",
"v4":"image-e371ba9d9cbf8f5e3c041c96559838a7ef5bb4f9be132c9574fd1a3ea202f2ff.webp",
"v6":"image-dda2a00d695e0223868c6b6f0dd7b3604b262c82e3b61310ccf41f28d27ef510.webp"}
for k,f in N.items():
    im=bpy.data.images.load(D+f,check_existing=True)
    w,h=im.size
    a=array('f',bytes(4*w*h*4)); im.pixels.foreach_get(a)
    for x in range(0,w,50):
        c=(1,0,0) if x%100==0 else (1,.75,.6)
        for y in range(h):
            i=(y*w+x)*4; a[i],a[i+1],a[i+2]=c
    for y in range(0,h,50):
        c=(0,0,1) if y%100==0 else (.6,.75,1)
        b=(h-1-y)*w
        for x in range(w):
            i=(b+x)*4; a[i],a[i+1],a[i+2]=c
    o=bpy.data.images.new("g"+k,w,h); o.pixels.foreach_set(a)
    o.filepath_raw=S+"g"+k+".png"; o.file_format='PNG'; o.save(); bpy.data.images.remove(o)
    print(k,w,h)
