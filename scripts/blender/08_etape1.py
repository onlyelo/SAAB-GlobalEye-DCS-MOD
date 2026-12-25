import bpy
D="D:\\DEVELOPPEMENT\\GLOBALEYE-DCS\\rendus\\"
def crop(name,rects,out,z=3):
    im=bpy.data.images.load(D+name,check_existing=False);W,H=im.size;px=list(im.pixels)
    w=rects[0][2];h=rects[0][3];n=len(rects);o=bpy.data.images.new("c",w*z*n,h*z);buf=[1.0]*(w*z*n*h*z*4)
    for k,(x0,y0,_,_) in enumerate(rects):
        for y in range(h*z):
            sy=H-1-(y0+h-1-y//z)
            for x in range(w*z):
                i=(sy*W+x0+x//z)*4;j=(y*w*z*n+k*w*z+x)*4;buf[j:j+4]=px[i:i+4]
    o.pixels=buf;o.filepath_raw=D+out;o.file_format='PNG';o.save();bpy.data.images.remove(o);bpy.data.images.remove(im)
crop("comparaison_v6.png",[(560,740,200,200),(700,860,200,200),(1130,160,200,200)],"z_v6.png")
crop("comparaison_v2.png",[(560,100,200,200),(1200,560,200,200),(460,190,200,200)],"z_v2.png")
crop("comparaison_v4.png",[(260,560,200,200),(340,340,200,200),(420,640,200,200)],"z_v4.png")
