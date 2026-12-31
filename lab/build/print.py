"""An original, layered ridge-line print for the bedroom."""
import random, math
from model import OUT
random.seed(11)
s=['<svg width="1536" height="660" xmlns="http://www.w3.org/2000/svg"><rect width="1536" height="660" fill="#f4d594"/><circle cx="1010" cy="200" r="125" fill="#e77e47"/>']
for i,c in enumerate(['c07b57','93615b','456367','244449','112c32']):
    y=0
    pts=[]
    for x in range(0,1540,4):
        y=.96*y+random.uniform(-6,6)
        z=252+i*93+math.cos(x*.009+i*2.8)*43+math.sin(x*.015+i)*18-abs(x-830)*.14+y
        pts.append(f'{x},{z:.0f}')
        if i>1 and random.random()<i*.053:
            h=random.uniform(10,80)*(i-1)
            s.append(f'<path d="M{x} {z-h}l{-h*.14} {h+12}h{h*.28}Z" fill="#{c}"/>')
    s.append(f'<polygon points="0,660 {" ".join(pts)} 1536,660" fill="#{c}"/>')
(OUT/'maps/ridges.svg').write_text(''.join(s)+'</svg>\n')
