"""Static models in Godot metres. Bake contact shadows into vertex colours."""
from pathlib import Path
import json
import struct
import numpy as np
from embreex import rtcore_scene, mesh_construction

OUT = Path(__file__).resolve().parents[2] / 'game/alder'
TAU = 2 * np.pi


def unit(a):
    return a / np.maximum(np.linalg.norm(a, axis=-1, keepdims=True), 1e-10)


def rotate(angle=0, axis=1):
    c, s = np.cos(angle), np.sin(angle)
    return np.roll([[1, 0, 0], [0, c, -s], [0, s, c]], (axis, axis), (0, 1))


def surface_grid(u, v):
    return np.meshgrid(np.linspace(0., 1., u + 1), np.linspace(0., 1., v + 1))


def lin(color):
    return (np.array(list(bytes.fromhex(color))) / 255.) ** 2.2


class Model:
    def __init__(self):
        self.batches = {}
        self.blocks = []
        self.lights = []
        self.rng = np.random.default_rng(14)

    def solid(self, p, size, tag='wall'):
        self.blocks.append([tag, *p, *size])

    def light(self, p, color, watts, radius, shadow=False):
        self.lights.append([*p, color, watts, radius, shadow])

    def surface(self, pos, mat, uv=None, normals=None, flip=False, shade=1.):
        # Topology follows the parameterization. Godot imports glTF with CCW winding.
        h, w = pos.shape[:2]
        if normals is None:
            normals = unit(np.cross(np.gradient(pos, axis=1), np.gradient(pos, axis=0)))
        if uv is None:
            uv = np.stack(surface_grid(w-1, h-1), -1)
        base = np.arange(h*w).reshape(h, w)[:-1, :-1].flatten()[:, None]
        idx = (base + [0, 1, w+1, 0, w+1, w]).reshape(-1, 3)
        if flip:
            idx = idx[:, ::-1]
            normals = -normals
        style, _, color = mat.partition(':')
        colors = np.ones_like(pos) * lin(color or 'ffffff') * np.array(shade)[..., None]
        self.batches.setdefault(style, []).append((np.concatenate([pos, normals, uv, colors], -1).reshape(-1, 11), idx))

    def box(self, p, size, mat, bevel=.006, rot=None, block='', tile=1., resolution=.20, steps=2):
        if block:
            assert rot is None
            self.solid(p, size, block)
        extent = np.array(size)*.5
        r = min(bevel, min(extent)*.82)
        core = extent-r
        axes = []
        for a, b in zip(core, extent):
            inner = np.linspace(-a, a, max(2, int(2*a/resolution)+1))
            edge = np.linspace(a, b, steps+1)[1:] if r else []
            axes.append(np.r_[-np.array(edge)[::-1], inner, edge])
        phase = self.rng.random(2)
        for face in range(3):
            i, j = (face+1)%3, (face+2)%3
            u, v = np.meshgrid(axes[i], axes[j])
            for sign in [-1,1]:
                local = np.zeros((*u.shape,3))
                local[..., i], local[..., j], local[..., face] = u*sign, v, extent[face]*sign
                if r:
                    nearest = np.clip(local,-core,core)
                    n = unit(local-nearest)
                    local = nearest + r*n
                else:
                    n = np.zeros_like(local)
                    n[...,face] = sign
                uv = local[..., [i,j] if extent[i]>=extent[j] else [j,i]] / tile + phase
                if rot is not None:
                    local, n = local@rot.T, n@rot.T
                self.surface(local+p, mat, uv, n)

    def lathe(self, p, profile, mat, count=32, rot=None, tile=1., flute=0.):
        """Turn a bottom-to-top radius/height profile around local Y."""
        a = np.linspace(0., -TAU, count+1)[None,:]
        radius, y = np.array(profile).T[...,None]
        r = np.maximum(radius, .0001)*(1+flute*np.cos(24*a))
        pts = np.stack(np.broadcast_arrays(r*np.cos(a), y, r*np.sin(a)), -1)
        if rot is not None:
            pts = pts@rot.T
        uv = np.stack(np.broadcast_arrays(a*r.max(),y), -1)/tile
        self.surface(pts+p, mat, uv)

    def rod(self, a, b, radius, mat, count=12, end=None):
        v = np.array(b)-a
        axis = unit(v)
        across = unit(np.cross(axis,[0,0,1] if abs(axis[2])<.9 else [1,0,0]))
        rot = np.stack([across,axis,np.cross(across,axis)],1)
        length = np.linalg.norm(v)
        self.lathe(a,[(0,0),(radius,0),(end or radius,length),(0,length)],mat,count,rot)

    def ball(self,p,size,mat,rot=None,count=24):
        u,v=surface_grid(count,count//2)
        a,b=-TAU*u,(v-.5)*3.14
        n=np.stack([np.cos(a)*np.cos(b),np.sin(b),np.sin(a)*np.cos(b)],-1)
        q=n*size
        if rot is not None:
            q=q@rot.T
        self.surface(q+p,mat)

    def export(self, name, samples=28, layout=True):
        # Share each material's draw call across props, retaining physical scale UVs.
        batches=[]
        for mat, chunks in self.batches.items():
            vertices, indices=zip(*chunks)
            offsets=np.cumsum([0]+[len(v) for v in vertices])
            batches.append((mat,np.concatenate(vertices).astype('f'),np.concatenate([ix+n for ix,n in zip(indices,offsets)])))
        tri=np.concatenate([v[ix,:3] for _,v,ix in batches])
        print(name, len(tri),'triangles',flush=True)
        scene=rtcore_scene.EmbreeScene()
        mesh=mesh_construction.TriangleMesh(scene,tri)
        data=bytearray()
        gltf=dict(asset=dict(version="2.0",generator="Alder House"),scene=0,scenes=[dict(nodes=[0])],
                  nodes=[dict(mesh=0,name=name)],meshes=[dict(primitives=[])],materials=[],accessors=[],bufferViews=[])
        def buffer(arr,kind,code):
            raw=arr.tobytes()
            i=len(gltf['accessors'])
            gltf['bufferViews'].append(dict(buffer=0,byteOffset=len(data),byteLength=len(raw)))
            acc=dict(bufferView=i,componentType=code,count=len(arr),type=kind)
            if kind=='VEC3':
                acc.update(min=arr.min(axis=0).tolist(),max=arr.max(axis=0).tolist())
            if code==5121:
                acc['normalized']=True
            gltf['accessors'].append(acc)
            data.extend(raw)
            return i
        for i,(mat,v,ix) in enumerate(batches):
            p,n,uv,color=np.split(v,[3,6,8],axis=1)
            start=(p+n*.003).copy()
            occlusion=np.zeros(len(p))
            for k in range(samples):
                rays=unit(n+unit(self.rng.standard_normal(p.shape,dtype='f')))
                distances=scene.run(start,rays,query='DISTANCE')
                occlusion+=np.exp(-distances/.47)
            if mat not in ('light','glow','glass','sky'):
                color*=np.clip(1-occlusion/max(samples,1),.12,1.)[:,None]**1.6
            rgba=np.clip(np.c_[color,np.ones(len(color))]*255+.5,0,255).astype('uint8')
            gltf['materials'].append(dict(name=mat))
            attrs=dict(POSITION=buffer(p,'VEC3',5126),NORMAL=buffer(n,'VEC3',5126),
                       TEXCOORD_0=buffer(uv,'VEC2',5126),COLOR_0=buffer(rgba,'VEC4',5121))
            gltf['meshes'][0]['primitives'].append(dict(attributes=attrs,material=i,indices=buffer(ix.flatten().astype('<u4'),'SCALAR',5125)))
        gltf['buffers']=[dict(byteLength=len(data))]
        txt=json.dumps(gltf,separators=(',',':')).encode()
        txt+=b' '*(-len(txt)%4)
        with (OUT/(name+'.glb')).open('wb') as f:
            f.write(struct.pack('<4sIIII',b'glTF',2,28+len(txt)+len(data),len(txt),0x4e4f534a))
            f.write(txt)
            f.write(struct.pack('<II',len(data),0x004e4942))
            f.write(data)
        if layout:
            (OUT/(name+'.json')).write_text(json.dumps(dict(blocks=self.blocks,lights=self.lights),default=float)+'\n')
