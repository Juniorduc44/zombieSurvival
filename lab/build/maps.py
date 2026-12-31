"""Prepare neutral tintable, seamless colour and normal pairs. See SOURCES.md."""
from pathlib import Path
import sys
from PIL import Image,ImageOps,ImageEnhance
from model import OUT
import numpy as np

sources = {'oak':'oak_veneer_01','floor':'plank_flooring_02','linen':'rough_linen',
           'plaster':'plastered_wall_02','bark':'pine_bark','grass':'grass_ground',
           'gravel':'gravel_road','road':'asphalt_01','slate':'roof_slates_02',
           'brick':'red_brick_03','marble':'marble_01','tile':'blue_floor_tiles_01','walnut':'dark_wood'}
for style in sys.argv[2:]:
    for kind in ['diff','normal']:
        im=Image.open(Path(sys.argv[1])/(sources[style]+'_'+kind+'.jpg')).convert('RGB')
        if kind=='diff':
            im=ImageEnhance.Color(im).enhance(.16 if style not in ['brick','grass'] else .45)
            rgb=np.asarray(im,dtype=float)
            im=Image.fromarray(np.clip((rgb-rgb.mean())*1.13+184,0,255).astype('uint8'))
        im=im.resize((1024,1024),Image.Resampling.LANCZOS)
        im.save(OUT/'maps'/(style+'_'+kind+'.webp'),quality=89)
