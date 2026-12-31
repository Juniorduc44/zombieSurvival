"""Cedar siding, gables, masonry chimney and a shaded veranda."""
from interior import *

GREEN='oak:537069'
FASCIA='oak:e6cca0'
CEDAR='oak:ae6941'
SLATE='slate:59636b'
BRICK='brick:b9684a'


def joinery(m):
    # Windows and the entry go all the way through the cladding.
    for x,z,w,angle,openings in [
        (0,4.73,11.4,0,[(1,1.6,0,2.46),(3.75,2.4,.85,2.75)]),
        (0,-4.73,11.4,np.pi,[(-3,2,1.04,2.75)]),
        (5.74,0,9.46,np.pi/2,[(-1.395,2.61,.85,2.75)]),
        (-5.74,0,9.46,-np.pi/2,[(-1.9,3,.85,2.75)])]:
        r=rotate(angle)
        def plank(u,y,v,width,h,d,mat):
            m.box([x,y,z]+r@[u,0,v],(width,h,d),mat,.005,r,tile=2,resolution=.5,steps=1)
        for i in range(20):
            y=.08+.16*i
            begin=-w/2
            for u,width,b,t in openings:
                if b<y<t:
                    plank((begin+u-width/2)/2,y,0,u-width/2-begin,.158,.086,GREEN)
                    begin=u+width/2
            plank((begin+w/2)/2,y,0,w/2-begin,.158,.086,GREEN)
        for u,width,b,t in openings:
            for side in [-1,1]:
                plank(u+side*(width/2+.034),(t+b)/2,0,.14,t-b,.19,FASCIA)
            plank(u,t,.018,width+.36,.16,.19,FASCIA)
            if b:
                plank(u,b,.018,width+.38,.11,.3,FASCIA)
        for side in [-1,1]:
            plank(side*(w/2-.055),1.58,.036,.185,3.16,.127,FASCIA)
    m.box((0,3.25,0),(11.67,.24,9.66),DARK,.01)
    for s in [-1,1]:
        for i in range(15):
            y=3.45+i*.19
            m.box((0,y,4.708*s),(max(.15,(6.16-y)*4.16),.191,.15),GREEN,.006,tile=1.7,resolution=.42,steps=1)
        # Timber truss and recessed louvered gable vent.
        m.box((0,3.64,s*4.85),(10.52,.15,.14),CEDAR)
        for sign in [-1,1]:
            m.box((sign*2.93,4.368,s*4.865),(.157,2.1,.16),CEDAR,.008,rotate(.76*sign,2))
        m.rod((0,4.59,s*4.782),(0,4.59,s*4.88),.719,FASCIA,64)
        m.rod((0,4.59,s*4.88),(0,4.59,s*4.909),.596,IRON,64)
        for j in range(-5,6):
            m.box((0,4.59+j*.098,s*4.94),(2*np.sqrt(.35-(j*.098)**2),.049,.087),CEDAR,.005,rotate(.36*s,0))
        # Roof slope and bargeboards.
        r=rotate(-s*np.arctan(.48),2)
        m.box((s*3.19,4.664,0),(7.14,.19,10.95),SLATE,.015,r,tile=2.7)
        for z in [-5.49,5.49]:
            m.box((s*3.19,4.575,z),(7.2,.264,.149),FASCIA,.012,r)
            m.box((s*3.19,4.682,z*1.015),(7.23,.085,.102),DARK,.006,r)
        m.box((s*6.39,3.02,0),(.141,.235,11.1),FASCIA)
        for z in np.linspace(-5.23,5.23,16):
            m.box((s*5.96,3.154,z),(.95,.156,.127),DARK,.01,r,steps=1)
    m.rod((0,6.206,-5.63),(0,6.206,5.63),.137,IRON,20)
    m.box((-3.89,5.04,-1.69),(1.04,3.51,1.278),BRICK,.01,tile=1.9)
    for y,w,d,h,mat in [(6.47,1.13,1.37,.13,BRICK),(6.84,1.24,1.47,.16,'plaster:ab9177')]:
        m.box((-3.89,y,-1.69),(w,h,d),mat)
    for z in [-1.4,-1.98]:
        m.lathe([-3.89,6.91,z],[(.183,0),(.2,.32),(.245,.34),(.245,.4),(.162,.4),(.146,.02),(0,.02)],BRICK,28)


def porch(m):
    for i in range(14):
        m.box((0,-.071,4.69+.17*i),(11.63,.142,.167),WOOD,.004,tile=2.1,resolution=.49,steps=1)
    m.solid((0,-.075,5.79),(11.63,.15,2.4),'deck')
    m.box((0,2.996,5.99),(12.41,.144,3.361),SLATE,.01,rotate(.184,0),tile=2.35)
    m.box((0,2.676,7.61),(12.49,.189,.14),FASCIA)
    m.box((0,2.563,6.85),(11.85,.21,.21),CEDAR)
    for x in np.linspace(-5.71,5.71,15):
        m.box((x,2.84,6.1),(.102,.153,3.08),CEDAR,.01,rotate(.184,0))
    for x in [-5.54,-2.887,-.248,2.313,5.54]:
        m.box((x,1.27,6.85),(.192,2.54,.192),CEDAR,.009,block='post')
        for y,h,w,mat in [(.35,.7,.376,BRICK),(.71,.131,.42,FASCIA),(.84,.06,.245,DARK),(2.37,.115,.285,FASCIA)]:
            m.box((x,y,6.85),(w,h,w),mat)
        for s in [-1,1]:
            if abs(x+s)<6:
                m.box((x+s*.308,2.2,6.85),(.102,.816,.101),CEDAR,.005,rotate(-s*.785,2))
    for a,b in [(-5.54,-.248),(2.313,5.54)]:
        m.solid(((a+b)/2,.502,6.85),(b-a,1.004,.32),'railing')
        for y in [.193,.954]:
            m.box(((a+b)/2,y,6.85),(b-a,.099,.144),WOOD)
        for x in np.arange(a+.23,b-.2,.171):
            m.box((x,.575,6.85),(.048,.73,.049),FASCIA,.005,steps=1)
    for x in [-.19,2.19]:
        m.rod((x,2.168,4.77),(x,2.168,5.082),.024,IRON)
        m.lathe((x,1.809,5.047),[(.14,0),(.143,.038),(.095,.251),(.178,.258),(.04,.35),(0,.357)],IRON,8)
        m.lathe((x,1.849,5.047),[(.145,0),(.105,.215)],'glow',8)
        m.light([x,1.932,5.213],'ffb165',.83,2.64)
    for x in [-4.99,-1.87,4.9]:
        plant(m,[x,0,5.254],1.64)
        m.solid([x,.24,5.254],[.51,.48,.51],'pot')
    # Slat bench.
    for i in range(6):
        m.box((-3.44,.471,5.028+i*.085),(1.92,.062,.079),WOOD)
        m.box((-3.44,.573+i*.084,5.024-i*.008),(1.92,.08,.056),WOOD)
    for x in [-4.23,-2.65]:
        for z in [5.06,5.434]:
            m.box((x,.221,z),(.091,.442,.067),IRON)
        m.box((x,.731,4.942),(.067,.572,.057),IRON)
    m.solid([-3.44,.38,5.233],[1.92,.76,.498],'bench')


if __name__=='__main__':
    shell=Model()
    joinery(shell)
    porch(shell)
    shell.export('veranda',18)
