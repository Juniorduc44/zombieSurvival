"""A lightweight tree crown, wild grasses and CC0 undergrowth for instancing."""
import sys
from PIL import Image
from model import *


def crop(name, asset, index):
    # Poly Haven glTF separate, original UVs and local pivot. No scene transforms.
    data=json.loads((assets/(asset+'.gltf')).read_text())
    blob=(assets/(asset+'.bin')).read_bytes()
    def field(i):
        a=data['accessors'][i]
        v=data['bufferViews'][a['bufferView']]
        assert not v.get('byteStride') and not a.get('sparse')
        return np.frombuffer(blob, {5123:'<u2',5125:'<u4',5126:'<f4'}[a['componentType']],
                             count=a['count']*dict(SCALAR=1,VEC2=2,VEC3=3)[a['type']],
                             offset=v.get('byteOffset',0)+a.get('byteOffset',0)).reshape(a['count'],-1)
    p=data['meshes'][index]['primitives'][0]
    xyz,n,uv=[field(p['attributes'][k]) for k in ('POSITION','NORMAL','TEXCOORD_0')]
    print(name,xyz.min(0),xyz.max(0))
    m=Model()
    light=np.clip(.68+xyz[:,1:2],.55,1.0)
    m.batches[name]=[(np.hstack([xyz,n,uv,np.broadcast_to(light,xyz.shape)]),
                      field(p['indices']).reshape(-1,3).astype(int))]
    m.export(name,0,layout=False)
    atlas(name,asset)


def atlas(name,asset):
    im=Image.open(assets/(asset+'.jpg')).convert('RGBA')
    if name!='stone':
        im.putalpha(Image.open(assets/(asset+'.png')).convert('L'))
    im.save(OUT/'maps'/(name+'.webp'),quality=92)


def fir():
    m=Model()
    rng=m.rng
    m.lathe([0,0,0],[(.472,-.1),(.35,.36),(.259,2.2),(.235,3.7),(.169,6.3),
                     (.129,8.2),(.057,10.6),(.013,12)],'bark:a48667',24,tile=1.38)
    for i in range(7):
        d=rotate(i*2.4)[:,0]
        m.rod([0,.57,0],d*rng.uniform(.72,1.2),.177,'bark:977456',9,.031)
    # Alternating tiers of curved boughs with folded needle sprays on both sides.
    u,v=surface_grid(2,2)
    uv=np.stack([.316+.334*u,.775-.378*v],-1)
    def spray(p,dir,side,length,lift,shade):
        pos=p+length*(dir*v[...,None]+side*(u-.5)[...,None]*.91)
        pos[:,:,1]+=length*(lift*v+.25*v**3-.34*abs(u-.5))
        normals=unit((pos-p)+[0,length*.78,0])
        m.surface(pos,'needles:fffcdf',uv,normals,shade=shade*(.61+.39*v))
    for j in range(18):
        for k in range(6):
            y=1.65+.593*j+rng.uniform(-.19,.19)
            a=.56*j+k*TAU/6+rng.uniform(-.23,.23)
            d=rotate(a)[:,0]
            side=rotate(a)[:,2]
            span=(.16+2.65*(1-j/18)**.69)*rng.uniform(.71,1.14)
            lift=-.22+j*.037
            p=np.array([0,y,0])
            slope=d+[0,lift,0]
            m.rod(p,p+.82*span*slope,.048*(1-.031*j),'bark:85694d',6,.007)
            shade=rng.uniform(.64,1.12)*(.74+.26*j/18)
            for f in [.22,.47,.68]:
                for sign in [-1,1]:
                    spray(p+span*(f*slope-[0,.042,0]),.57*d+.83*sign*side,
                          .57*side-.83*sign*d,span*(.56-.176*f),lift+rng.uniform(-.42,0),shade)
            spray(p+span*.56*slope,d,side,.57*span,lift,shade)
    atlas('needles','fir_tree_01')
    m.export('fir',0,layout=False)


def meadow():
    m=Model()
    rng=m.rng
    u,v=surface_grid(1,2)
    for i in range(39):
        p=rng.normal(0,.171,3)*[1,0,1]
        r=rotate(rng.random()*TAU)
        pos=np.stack([(u-.5)*.029*(1.02-v**2),.224*v,.135*v*v],-1)
        pos=p+pos@r.T*rng.uniform(.52,1.52)
        m.surface(pos,'leaf:'+rng.choice(['849451','a8b265','bfad65','748643']),shade=.27+.73*v)
    for i in range(3):
        p=rng.normal(0,.16,3)*[1,0,1]
        q=p+[.024,rng.uniform(.189,.364),.096]
        m.rod(p,q,.004,'leaf:999646',4)
        for a in range(5):
            m.surface(q+np.stack([.018*(u-.5),v*.013,v*.035],-1)@rotate(a*1.2566).T,'leaf:ffe298')
    m.export('tuft',0,layout=False)


if __name__=='__main__':
    assets=Path(sys.argv[1])
    crop('fern','fern_02',0)
    crop('shrub','shrub_02',1)
    crop('stone','rock_moss_set_01',2)
    fir()
    meadow()
