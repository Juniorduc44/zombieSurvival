"""A level hectare and an unplayable mountain backdrop beyond its fence."""
from interior import *
from PIL import Image

FENCE='walnut:996848'


def ground(m):
    m.solid([0,-.177,0],[100,.30,100],'ground')
    u,v=surface_grid(210,210)
    x,z=(u-.5)*100,(v-.5)*100
    f=.74+.09*np.cos(.98*x+.62*z)+.06*np.cos(2.46*z+x)+.13*np.sin(.44*x-.19*z)
    f+=m.rng.uniform(-.085,.085,size=x.shape)
    y=-.027+.007*np.sin(4*x+z)
    m.surface(np.stack((x,y,z),-1),'grass:9db059',np.stack((x,z),-1)/3.5,flip=True,shade=f)
    # Feather gravel into both shoulders by varying the edge and vertex tint.
    u,v=surface_grid(16,222)
    width=4.23+.18*np.cos(v*27)+.15*m.rng.uniform(-1,1,size=v.shape)
    x,z=1+(u-.5)*(width+2.4*np.maximum(0,v-.91)**2*100),6.946+35.29*v
    y=-.012-.005*(z-6.946)/35
    shade=.83-.31*(abs(u-.5)*2)**7+.10*np.cos(u*TAU*2)
    m.surface(np.stack((x,y,z),-1),'gravel:e1c699',np.stack((x,z),-1)/3,flip=True,shade=shade)
    m.box([0,-.081,46],[220,.147,8.1],'road:817e77',0,tile=3.3,resolution=2)
    for line in [-1,1]:
        m.box([0,-.005,46+3.57*line],[220,.003,.083],'paint:d8d0b4',0,resolution=6)
    for x in range(-108,111,6):
        m.box([x,-.005,46],[3,.003,.105],'paint:eec055',0,resolution=1)
    for s in [-1,1]:
        m.solid([50.11*s,2,0],[.22,4,100],'boundary')
        m.solid([0,2,50.11*s],[100,4,.22],'boundary')
    # Scenic skirt, uneven overlapping ridges and a distant verge.
    for z in [-81,81]:
        m.box([0,-.14,z],[232,.21,62],'grass:97a15a',0,tile=4,resolution=8)
    for x in [-81,81]:
        m.box([x,-.14,0],[62,.21,100],'grass:97a15a',0,tile=4,resolution=8)
    for i in range(3):
        u,v=surface_grid(320,24)
        t=u*TAU
        d=69+i*44+v*(41+i*17)+3*np.cos(13*t)
        h=13+i*12+6*np.sin(t*8+i*3)+2.8*np.sin(t*17)+2*np.sin(t*49)
        y=v**1.25*h-2+m.rng.uniform(-.54,.54,size=t.shape)
        pos=np.stack((d*np.sin(t),y,d*np.cos(t)),-1)
        pos[:,-1]=pos[:,0]
        m.surface(pos,['paint:506548','paint:52677a','paint:778492'][i],flip=True)


def fence(m,x,z,n,axis=0):
    r=rotate(axis)
    for i in range(n+1):
        p=np.array([x,0,z])+r[:,0]*i*2.5
        m.box(p+[0,.596,0],[.158,1.204,.155],FENCE,0,r,resolution=2)
        if i<n:
            for y in [.47,.978]:
                m.box(p+[0,y,0]+r@[1.25,0,.097],[2.522,.121,.058],WOOD,0,r,tile=2,resolution=3)
    m.solid(np.array([x,.607,z])+r[:,0]*n*1.25,np.abs(r@[n*2.5,1.22,.24]),'fence')


def street(m):
    fence(m,-49.75,-49.75,40)
    for x in [-49.75,49.75]:
        fence(m,x,40.6,36,np.pi/2)
    fence(m,-49.75,40.6,19)
    fence(m,4.25,40.6,18)
    fence(m,-50,50.32,40)
    for x in range(-65,92,26):
        m.rod([x,-.04,41.37],[x,9,41.37],.187,FENCE,12,.11)
        m.solid([x,4.5,41.37],[.32,9,.32],'pole')
        m.box([x,8.59,41.37],[.135,.19,2.6],FENCE)
        for z in [40.21,41.91,42.52]:
            m.lathe([x,8.66,z],[(.078,0),(.097,.11),(.059,.21),(.087,.23),(0,.25)],IRON,12)
            for i in range(12):
                def line(t):return [x+26*t,8.91-3.98*t*(1-t),z]
                m.rod(line(i/12),line((i+1)/12),.013,IRON,5)
    # Mailbox by the turnout.
    m.box([-1.84,.529,40.61],[.17,1.09,.17],WOOD,block='mailbox')
    m.box([-1.84,1.16,40.62],[.39,.226,.73],'metal:62706b',.05)
    m.rod([-1.84,1.225,40.269],[-1.84,1.225,40.991],.191,'metal:63726e',36)
    m.box([-1.633,1.385,40.847],[.018,.321,.038],'paint:bc3426')
    m.box([-1.633,1.538,40.81],[.02,.083,.134],'paint:bc3426')


def clouds():
    # Seamless equirectangular sky cover with a clear horizon.
    rng=np.random.default_rng(97)
    w,h=2048,512
    cover=np.zeros((h,w))
    for k in range(8):
        nx,ny=8<<k,5<<k
        noise=rng.uniform(-1,1,(ny,nx))
        padded=Image.fromarray(np.pad(noise,((0,0),(2,2)),mode="wrap").astype("f"))
        octave=padded.resize((w,h),Image.Resampling.BICUBIC,box=(2,0,nx+2,ny))
        cover+=np.asarray(octave)*.64**k
    alpha=np.clip((cover-.154)*1.27,0,.86)*np.sin(np.linspace(0,np.pi,h))[:,None]
    out=Image.new("RGBA",(w,2*h),(240,238,230,0))
    upper=Image.new("RGBA",(w,h),(255,251,237,0))
    upper.putalpha(Image.fromarray((alpha*255).astype("uint8")))
    out.paste(upper)
    out.save(OUT/'maps'/'clouds.webp',quality=92)


if __name__=='__main__':
    clouds()
    site=Model()
    ground(site)
    street(site)
    site.export('land',0)
