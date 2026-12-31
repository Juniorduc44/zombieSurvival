"""Fit Polyy.AI CC0 skins to the five animated pivots of the land combat rig."""
import io
import json
from pathlib import Path
import struct
import sys
import zipfile

import numpy as np
from PIL import Image, ImageEnhance, ImageFilter
from scipy.ndimage import gaussian_filter
from scipy.spatial.transform import Rotation

OUT = Path(__file__).resolve().parents[2] / 'game/alder'
PIVOTS = np.array([[0,1.02,0],[-.252,1.402,0],[.252,1.402,0],
                   [-.114,.933,0],[.114,.933,0]])
NAMES = ['Chest','ArmL','ArmR','LegL','LegR']


def refine(pos, normal, uv, faces, influence):
    # Project new samples onto the average of both tangent planes. Retain
    # separate UV islands, sharing the same displacement in object space.
    for level in range(2):
        edges = np.stack([faces, np.roll(faces,-1,axis=1)],axis=-1)
        unique, index = np.unique(np.sort(edges.reshape(-1,2),axis=1),axis=0,return_inverse=True)
        a,b = unique.T
        i,j,k = faces.T
        u,v,w = index.reshape(-1,3).T+len(pos)
        faces = np.vstack([np.stack(t,axis=1) for t in
                           [(i,u,w),(j,v,u),(k,w,v),(u,v,w)]])
        def split(x):
            return np.vstack([x,(x[a]+x[b])*.5])
        delta = pos[b]-pos[a]
        correction = sum((delta*n).sum(1,keepdims=True)*n*sign
                         for n,sign in [(normal[b],1),(normal[a],-1)])
        pos = split(pos)
        pos[-len(a):] += correction*.105
        normal = split(normal)
        normal /= np.maximum(1e-6,np.linalg.norm(normal,axis=1,keepdims=True))
        uv = split(uv)
        influence = split(influence)
    # Break up overly smooth skin and fabric with a fine, continuous relief.
    x,y,z = pos.T
    grain = np.sin(168*x+91*z)*np.sin(226*y-76*x)*np.cos(142*z+107*y)
    pos += normal*(grain*.00092)[:,None]
    return pos,normal,uv,faces,influence


def fit(src, name, distant=False):
    size = struct.unpack_from('<I',src,12)[0]
    doc = json.loads(src[20:20+size])
    data = bytearray(src[28+size:])
    views = doc['bufferViews']
    def array(index, cols, dtype='<f'):
        a = doc['accessors'][index]
        offset = views[a['bufferView']]['byteOffset'] + a.get('byteOffset',0)
        return np.frombuffer(data,dtype,count=a['count']*cols,offset=offset).reshape(-1,cols)
    skin = doc['skins'][0]
    joints = [doc['nodes'][i]['name'].split(':')[-1] for i in skin['joints']]
    bind = array(skin['inverseBindMatrices'],16).reshape(-1,4,4).transpose(0,2,1)
    centers = np.linalg.inv(bind)[:,:3,3]
    pos, normal = array(0,3), array(2,3)
    ids, weights = array(4,4,'<H'), array(5,4)
    # Turn +Z into Godot forward. Retarget each chain about the artist's joint.
    for points in (pos,normal,centers):
        points *= [-1,1,-1]
    influence = np.zeros((len(pos),5))
    out, normals = np.zeros_like(pos), np.zeros_like(pos)
    for i,bone in enumerate(joints):
        w = np.sum((ids==i)*weights,axis=1)
        rows = w>0
        side = 'Left' if bone.startswith('Left') else 'Right'
        part = bone.removeprefix(side)
        j = int(side=='Right')
        slot = 0
        p,n = pos[rows].copy(),normal[rows].copy()
        if part in ('UpLeg','Leg','Foot','ToeBase'):
            slot = 3+j
            hip = centers[joints.index(side+'UpLeg')]
            foot = centers[joints.index(side+'Foot')]
            p[:,0] += PIVOTS[slot,0]-np.interp(p[:,1],[foot[1],hip[1]],[foot[0],hip[0]])
            p[:,1] *= .933/hip[1]
        elif bone.startswith(side) and part!='Shoulder':
            slot = 1+j
            shoulder,elbow,wrist = [centers[joints.index(side+k)] for k in ('Arm','ForeArm','Hand')]
            upper = part=='Arm'
            a,b = (shoulder,elbow) if upper else (elbow,wrist)
            delta = np.array([0,-.252,0]) if upper else np.array([0,-.21,-.129])
            rot,_ = Rotation.align_vectors(delta,b-a)
            p = rot.apply(p-a) + PIVOTS[slot] + (0 if upper else [0,-.252,0])
            n = rot.apply(n)
        else:
            p[:,1] += (.933-centers[0,1])*np.clip((1.8-p[:,1])/(1.8-centers[0,1]),0,1)
        influence[:,slot] += w
        out[rows] += w[rows,None]*p
        normals[rows] += w[rows,None]*n
    pos[:] = out
    normal[:] = normals/np.maximum(1e-7,np.linalg.norm(normals,axis=1,keepdims=True))
    faces = array(3,1,{5123:'<u2',5125:'<u4'}[doc['accessors'][3]['componentType']]).reshape(-1,3).astype(int)
    doc['accessors'][3].update(componentType=5125)
    uv = array(1,2)
    if not distant:
        pos,normal,uv,faces,influence = refine(pos,normal,uv,faces,influence)
    ids = np.argsort(-influence,axis=1)[:,:4]
    weights = np.take_along_axis(influence,ids,axis=1)
    weights /= weights.sum(axis=1,keepdims=True)
    doc['accessors'][0].update(min=pos.min(0).tolist(),max=pos.max(0).tolist())
    for k,channel in enumerate([] if distant else ['orm','color']):
        v = views[doc['images'][doc['textures'][k]['source']]['bufferView']]
        img = Image.open(io.BytesIO(data[v['byteOffset']:][:v['byteLength']]))
        img = img.convert('RGB')
        if channel=='color':
            img = ImageEnhance.Color(img).enhance(.62)
            img = img.filter(ImageFilter.UnsharpMask(2,135,3))
            luma = np.asarray(img.convert('L'),float)/255
            relief = luma-gaussian_filter(luma,3)
            dy,dx = np.gradient(gaussian_filter(relief,.65))
            norm = np.stack([-dx*4,dy*4,np.ones_like(dx)],axis=2)
            norm /= np.linalg.norm(norm,axis=2,keepdims=True)
            Image.fromarray(((norm+1)*127.5).astype('uint8')).save(
                OUT/'maps'/f'{name}_normal.webp',quality=93)
        img.save(OUT/'maps'/f'{name}_{channel}.webp',quality=93)
    write_skin(name,pos,normal,uv,faces,ids,weights,doc['asset'])


def write_skin(name,pos,normal,uv,faces,ids,weights,asset):
    attributes = dict(POSITION=0,TEXCOORD_0=1,NORMAL=2,JOINTS_0=4,WEIGHTS_0=5)
    doc = dict(asset=asset,meshes=[dict(primitives=[dict(attributes=attributes,indices=3)])])
    bind = np.tile(np.eye(4),(5,1,1))
    bind[:5,:3,3] = -PIVOTS
    doc.update(nodes=[dict(mesh=0,skin=0),dict(name='Rig',children=list(range(2,7)))]+
               [dict(name=n,translation=p.tolist()) for n,p in zip(NAMES,PIVOTS)],
               scenes=[dict(nodes=[0,1])], scene=0,
               skins=[dict(joints=list(range(2,7)),inverseBindMatrices=6)])
    doc['accessors'] = [dict(type=kind,componentType=code) for kind,code in zip(
        ['VEC3','VEC2','VEC3','SCALAR','VEC4','VEC4','MAT4'],
        [5126,5126,5126,5125,5123,5126,5126])]
    doc['accessors'][0].update(min=pos.min(0).tolist(),max=pos.max(0).tolist())
    packed = bytearray()
    doc['bufferViews'] = []
    for i,(arr,fmt) in enumerate([(pos,'f'),(uv,'f'),(normal,'f'),(faces.flatten(),'I'),
                                  (ids,'H'),(weights,'f'),(bind[:5].transpose(0,2,1),'f')]):
        raw = arr.astype('<'+fmt).tobytes()
        doc['accessors'][i].update(bufferView=i,count=len(arr))
        doc['bufferViews'].append(dict(buffer=0,byteOffset=len(packed),byteLength=len(raw)))
        packed.extend(raw)
        packed.extend(bytes(-len(packed)%4))
    doc['buffers'] = [dict(byteLength=len(packed))]
    header = json.dumps(doc).encode()
    header += b' '*(-len(header)%4)
    (OUT/f'{name}.glb').write_bytes(struct.pack('<4sIII4s',b'glTF',2,28+len(header)+len(packed),
        len(header),b'JSON')+header+struct.pack('<I4s',len(packed),b'BIN\0')+packed)


if __name__=='__main__':
    with zipfile.ZipFile(sys.argv[1]) as pack:
        for style in ['ragged','rotten_suit']:
            name = 'zombie_'+style
            source = pack.read('3D Zombies Pack/rigged/'+name+'.glb')
            fit(source,name)
            fit(source,name+'_far',True)
