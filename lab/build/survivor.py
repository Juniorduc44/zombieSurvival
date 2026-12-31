"""Rig Zombie Woman by samsikua (CC BY 4.0). See SOURCES.md."""
from walkers import OUT, refine, write_skin
from pathlib import Path
from PIL import Image
import io
import json
import numpy as np
import struct
import sys

source = Path(sys.argv[1]).read_bytes()
size = struct.unpack_from('<I',source,12)[0]
doc = json.loads(source[20:20+size])
assert doc['asset']['extras']['title']=='Zombie Woman'


def view(i):
    v = doc['bufferViews'][i]
    start = 28+size+v.get('byteOffset',0)
    return source[start:start+v['byteLength']]


def array(i,n,fmt='<f'):
    a = doc['accessors'][i]
    return np.frombuffer(view(a['bufferView']),fmt,count=a['count']*n,
                         offset=a.get('byteOffset',0)).reshape(-1,n)


for i,kind in [(0,'color'),(2,'normal')]:
    atlas = Image.new('RGB',(4096,2048))
    for j in range(2):
        image = Image.open(io.BytesIO(view(doc['images'][i+3*j]['bufferView'])))
        atlas.paste(image.convert('RGB').resize((2048,2048),Image.Resampling.LANCZOS),(2048*j,0))
    atlas.save(OUT/'maps'/f'zombie_woman_{kind}.webp',quality=96)

# Source is a Z-up T pose in centimetres. Map +Z to up and -Y to forward.
pos = np.vstack([array(i,3) for i in (0,5)])[:,[0,2,1]]*[-.011,.01061,.01061]
normal = np.vstack([array(i,3) for i in (1,6)])[:,[0,2,1]]*[-1,1,1]
uv = np.vstack([array(3,2),array(8,2)+[1,0]])*[.5,1]
faces = np.vstack([array(4,1,'<u4').reshape(-1,3),array(9,1,'<u4').reshape(-1,3)+len(array(0,3))]).astype(int)
x,y,z = pos.T.copy()
side = np.sign(x)
reach = np.abs(x)
arm = np.clip((reach-.126)/.109,0,1)*np.clip((y-1.30)/.12,0,1)
leg = np.clip((.99-y)/.22,0,1)
leg *= np.clip(reach/.042,0,1)
influence = np.stack([1-arm-leg,arm*(x<0),arm*(x>0),leg*(x<0),leg*(x>0)],axis=1)
# Lower each sleeve about the shoulder and bend the forearm toward the palm.
angle = -side*arm*1.57
bend = np.clip((reach-.43)/.12,0,1)*.52
for vectors in [pos,normal]:
    a,b,c = vectors.T.copy()
    if vectors is pos:
        a = side*(reach-.217)
        b -= 1.48
        c -= .061*arm
    u = np.cos(angle)*a-np.sin(angle)*b
    v = np.sin(angle)*a+np.cos(angle)*b
    if vectors is pos:
        u += side*(.217+.029*arm)
        v += 1.48-.072*arm
        v += (reach-.48).clip(0)*.17
        c -= np.maximum(reach-.48,0)*.31
        c -= .06*bend
        v -= np.clip((y-1.15)/.3,0,1)*.035*(1-arm)
        u += side*leg*.023
    else:
        v,c = np.cos(bend)*v-np.sin(bend)*c,np.sin(bend)*v+np.cos(bend)*c
    vectors[:] = np.stack([u,v,c],axis=1)

for distant in [True,False]:
    if not distant:
        pos,normal,uv,faces,influence = refine(pos,normal,uv,faces,influence)
    ids = np.argsort(-influence,axis=1)[:,:4]
    weights = np.take_along_axis(influence,ids,axis=1)
    write_skin('zombie_woman_far' if distant else 'zombie_woman',
               pos,normal,uv,faces,ids,weights,doc['asset'])
