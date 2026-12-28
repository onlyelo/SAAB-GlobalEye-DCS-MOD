import bpy
from array import array
D="D:\\DEVELOPPEMENT\\GLOBALEYE-DCS\\docs\\references\\"
S="C:\\Users\\JOUEUR\\AppData\\Local\\Temp\\claude\\s\\752409464844\\scratchpad\\"
N={"ab":"image-ab729fdd6b30dd3eab0d101b979b49a93be45c35f13009e156bd0594a6377d29.webp",
"face":"image-5d281df5c2bff97abca3e5ab6298f1c175917557ac81c8291ded240705b35839.webp"}
def load(k):
    im=bpy.data.images.load(D+N[k],check_existing=True)
    w,h=im.size
    a=array('f',bytes(4*w*h*4)); im.pixels.foreach_get(a)
    return a,w,h
def crop(k,x0,y0,x1,y1,z,name,grid=50):
    a,w,h=load(k)
    W=(x1-x0)*z;H=(y1-y0)*z
    out=array('f')
    for Y in range(H-1,-1,-1):
        y=y0+Y//z
        gy=(y%grid==0 and Y%z==0)
        base=(h-1-y)*w*4
        row=array('f')
        for x in range(x0,x1):
            p=a[base+x*4:base+x*4+4]
            if gy: p=array('f',(0,0,1,1) if y%100==0 else (.5,.7,1,1))
            row.extend(p*z)
            if x%grid==0:
                c=(1,0,0) if x%100==0 else (1,.7,.5)
                q=len(row)-4*z
                row[q],row[q+1],row[q+2]=c
        out.extend(row)
    im=bpy.data.images.new(name,W,H); im.pixels.foreach_set(out)
    im.filepath_raw=S+name+".png"; im.file_format='PNG'; im.save(); bpy.data.images.remove(im)
crop("ab",520,0,1220,420,2,"prof_ar")
crop("ab",1210,80,1910,420,2,"prof_av")
crop("face",540,0,1380,1000,1,"face")
# contours
a,w,h=load("ab")
def px(x,y):
    i=((h-1-y)*w+x)*4; return a[i],a[i+1],a[i+2]
bg=px(5,5); print("bg",bg)
for x in range(536,1912,16):
    ylim=410 if x>870 else (270 if x>700 else 180)
    ys=[y for y in range(0,ylim) if max(abs(c-d) for c,d in zip(px(x,y),bg))>0.015]
    segs=[]
    for y in ys:
        if segs and y-segs[-1][1]<=2: segs[-1][1]=y
        else: segs.append([y,y])
    print(x,[tuple(s) for s in segs if s[1]-s[0]>=1])
