"""Reusable joinery and soft furnishings. Positive Z is the road side."""
from model import *

WOOD='oak:bc824f'
DARK='walnut:805234'
PAINT='plaster:e6dcc2'
SAGE='plaster:67817a'
TRIM='oak:ffedc8'
BRASS='metal:d59b50'
IRON='metal:302e2b'
MILK='ceramic:faf2d9'
CREAM='linen:ffeed2'


def wall(m,x,z,w,d,mat=PAINT,y=0,h=3.1,trim=True):
    m.box((x,y+h/2,z),(w,h,d),mat,0,block='wall',tile=2.3,resolution=.12)
    if y==0 and trim:
        for height,thick,extra in [(.075,.15,.042),(.16,.026,.057),(3.0,.14,.055),(2.912,.045,.072)]:
            m.box((x,height,z),(w+extra,thick,d+extra),TRIM,.005,steps=1)


def window(m,p,width,angle=0):
    r=rotate(angle)
    def bar(x,y,z,w,h,d,mat=TRIM):
        m.box(p+r@[x,y,z],(w,h,d),mat,.004,r,steps=1)
    for x in [-width/2,0,width/2]:
        bar(x,1.8,0,.082,1.94,.154)
    for y in [.86,2.74]:
        bar(0,y,0,width+.18,.09,.25)
    for x in [-.25,.25]:
        bar(x*width,1.8,0,.023,1.82,.044,IRON)
    for y in [1.58,2.25]:
        bar(0,y,0,width,.026,.058,IRON)
    bar(0,.8,0,width+.28,.08,.39,WOOD)
    m.solid(p+r@[0,1.8,0],np.abs(r@np.array([width,2,.09])),'window')


def plant(m,p,scale=1):
    p=np.array(p)
    profile=[(0,0),(.13,0),(.14,.012),(.17,.27),(.18,.28),(.18,.305),(.15,.31),(.15,.27),(0,.27)]
    m.lathe(p,np.array(profile)*scale,'ceramic:ad6741',36)
    for k in range(24):
        a=m.rng.uniform(0,TAU)
        length=m.rng.uniform(.35,.72)
        bend=k/24
        u,v=surface_grid(6,12)
        w=(u-.5)*np.sin(v*np.pi)**.72*.17
        y=.28+v*length*(1.18-.7*bend)-bend*.31*v**3+abs(w)*.6
        z=.02+v*(.14+.39*bend)
        leaf=np.stack([w,y,z],-1)@rotate(a).T*scale+p
        m.surface(leaf,m.rng.choice(['leaf:466640','leaf:60813b','leaf:87974d']),shade=.45+v*.55)


def curtain(m,x,z):
    u,v=surface_grid(96,56)
    a=TAU*(u*6+.03*np.sin(v*5+u*3))
    w=(u-.5)*(.52+.27*v+.09*np.cos(6*v))
    points=np.stack([x+.075*np.sin(a)+.022*np.sin(3*a)+.04*v,
                     2.88-2.8*v+.018*np.cos(a),z+w],-1)
    m.surface(points,'fabric:dfd5b9',np.stack([u*1.8,v*4],-1),shade=.82+.18*np.sin(a))


def lamp(m,p):
    m.lathe(p,[(0,0),(.128,0),(.13,.024),(.12,.035),(.044,.045),(.024,.12),(.019,.36),(.04,.39),(0,.39)],BRASS,48)
    m.lathe(p,[(.181,.26),(.185,.27),(.134,.48),(.128,.49)],'glow:ffd08a',96,flute=.025)
    for r,y in [(.185,.26),(.132,.49)]:
        m.lathe(p,[(r,y),(r,y+.008)],BRASS,48)
    m.light(np.array(p)+[0,.34,.07],'ffbc70',1.15,2.35)


def cushion(m,p,size,mat,rot,phase):
    # Superellipsoid with creased edges and an independent piped seam.
    u,v=surface_grid(88,44)
    a,b=-TAU*u,(v-.5)*3.1414
    def soft(q):return np.sign(q)*abs(q)**.52
    x=soft(np.cos(a)*np.cos(b))
    z=soft(np.sin(a)*np.cos(b))
    y=soft(np.sin(b))
    wrinkles=.055*np.sin(x*26+phase+z*6)*abs(z)**6+.043*np.sin(z*23+x*7)*abs(x)**5
    y*=1+wrinkles-.09*np.exp(-12*(x*x+z*z))
    m.surface(np.stack([x,y,z],-1)*size@rot.T+p,mat,np.stack([u*3,v*1.6],-1))
    a,b=surface_grid(96,6)
    loop=-TAU*a
    x,z=soft(np.cos(loop)),soft(np.sin(loop))
    tube=np.stack([x*(size[0]+.006*np.cos(TAU*b)),.006*np.sin(TAU*b),z*(size[2]+.006*np.cos(TAU*b))],-1)
    m.surface(tube@rot.T+p,mat,flip=True)


def duvet(m,xc,start,depth,top,drop,mat,throw=False):
    u,v=surface_grid(144,108 if not throw else 60)
    x0=(u-.5)*((2.04 if throw else 1.9)+2*drop)
    over=np.maximum(abs(x0)-(.96 if throw else .89),0)
    edge=np.maximum(v*depth-depth+.09+drop,0)
    x=x0-np.sign(x0)*(over-.082*np.tanh(over/.082))
    z=start+v*depth-(edge-.082*np.tanh(edge/.082))
    ripples=np.sin(u*84+np.sin(v*16)*1.7)+.38*np.cos(u*149-v*4)+.7*np.sin(v*32+np.sin(u*23))
    y=top-.96*(over+edge-.076*np.tanh((over+edge)/.076))
    y+=.007*ripples+.014*np.cos(17*u+7*v)
    x+=over*.035*ripples
    z+=edge*.03*np.sin(77*u)
    z+=.023*np.sin(12*u)*(1-v)
    fabric=np.ones_like(u)
    if not throw:
        seams=np.cos(TAU*10*u)+np.cos(TAU*v*7)
        y-=.012*seams
        fabric-=np.maximum(seams,0)*.07
    else:
        fabric-=.47*((v<.08)|((v>.12)&(v<.16))|(v>.87))
    m.surface(np.stack([xc+x,y,z],-1),mat,np.stack([u*3,v*depth],-1),flip=True,shade=fabric)


def picture(m,p,w,h):
    for depth,shrink,mat in [(0,0,DARK),(.027,.06,'paint:ead7b7')]:
        m.box(np.array(p)+[0,0,depth],(w-shrink,h-shrink,.044),mat)
    u,v=surface_grid(2,2)
    pts=np.stack([(u-.5)*(w-.19),(.5-v)*(h-.19),u*0+.055],-1)+p
    m.surface(pts,'print',np.stack([u,v],-1),flip=True)


def bedroom():
    m=Model()
    m.box((-2.8,-.065,-1.9),(5.6,.13,5.4),'floor:c69b73',0,block='floor',tile=2.7,resolution=.10)
    m.box((-2.8,3.17,-1.9),(5.6,.14,5.4),PAINT,0,block='ceiling',resolution=.13)
    wall(m,-2.8,-4.6,5.6,.18,SAGE)
    wall(m,-2.8,.8,5.6,.16,SAGE)
    wall(m,0,-2.95,.16,3.3)
    wall(m,0,.46,.16,.68)
    wall(m,0,-.59,.16,1.42,y=2.42,h=.68)
    for z in [-1.3,.12]:
        m.box((0,1.22,z),(.265,2.44,.112),WOOD)
    m.box((0,2.42,-.59),(.26,.12,1.64),WOOD)
    # Left window, sill and a pair of pleated curtains.
    for z,d in [(-4,1.2),(.2,1.2)]:
        wall(m,-5.6,z,.2,d)
    wall(m,-5.6,-1.9,.2,3,y=0,h=.85,trim=False)
    wall(m,-5.6,-1.9,.2,3,y=2.75,h=.35)
    window(m,[-5.6,0,-1.9],3,np.pi/2)
    m.rod((-5.3,2.87,-3.81),(-5.3,2.87,.01),.026,BRASS)
    for z in [-3.36,-.44]:
        curtain(m,-5.27,z)
        for k in range(7):
            m.rod((-5.31,2.82,z-.26+k*.087),(-5.31,2.905,z-.26+k*.087),.016,BRASS)
    for z in [-3.8,-1.9,.02]:
        m.box((-2.8,3.0,z),(5.5,.21,.15),WOOD)
    for i in range(22):
        m.box((-5.36+i*.246,.62,-4.476),(.233,1.2,.05),DARK,.004)
    m.box((-2.8,1.21,-4.43),(5.53,.055,.105),WOOD)
    x=-3.03
    picture(m,(x,1.97,-4.43),2.27,1.08)
    m.box((x,.315,-3.25),(2.04,.29,2.32),DARK,.03,block='bed')
    m.box((x,.255,-3.25),(1.88,.49,2.16),IRON,.02)
    m.box((x,.78,-4.34),(2.1,1.03,.15),WOOD,.06,block='headboard')
    for i in range(8):
        m.box((x-.875+i*.25,.96,-4.241),(.242,.54,.09),'linen:956043',.043,steps=4)
    m.box((x,.56,-3.2),(1.95,.28,2.2),CREAM,.095,steps=6,block='mattress')
    for i in [-1,1]:
        cushion(m,[x+i*.462,.844,-3.945],[.456,.17,.33],CREAM,rotate(-.32,0),i)
        cushion(m,[x+i*.395,.85,-3.59],[.352,.158,.225],'linen:c88a56',rotate(-.48,0),i*2)
        sx=x+i*1.474
        m.box((sx,.35,-4.011),(.743,.68,.66),DARK,.026,block='nightstand')
        m.box((sx,.72,-4.011),(.8,.07,.715),WOOD,.016)
        for y in [.22,.515]:
            m.box((sx,y,-3.68),(.674,.263,.047),WOOD,.013)
            m.ball([sx,y,-3.631],[.028,.026,.031],BRASS)
        lamp(m,[sx,.756,-4.022])
        for k,mat in enumerate(['paint:567366','paint:b98864','paint:e5d2a3']):
            m.box((sx+.195,.77+.033*k,-3.81),(.21,.031,.14),mat,.004,rotate(.11*k))
    duvet(m,x,-3.6,1.94,.748,.33,CREAM)
    duvet(m,x,-2.76,1.255,.813,.42,'linen:2f6968',True)
    # Flat-weave rug with woven borders, stripes and fringe.
    m.box((x,.008,-2.4),(3.42,.015,3.61),'linen:904731',.003,tile=.74)
    for inset,c in [(.08,CREAM),(.13,'linen:342f27'),(.25,'linen:c48d5d'),(.28,CREAM)]:
        for i in [-1,1]:
            m.box((x+i*(1.71-inset),.017,-2.4),(.027,.003,3.61-2*inset),c,0)
            m.box((x,.017,-2.4+i*(1.805-inset)),(3.42-2*inset,.003,.027),c,0)
    for k in range(100):
        m.box((x-1.65+k*.033,.009,-.55),(.012,.01,.105),CREAM,0,rotate(.08*np.sin(k)))
    for i in range(12):
        for side in [-1,1]:
            m.box((x-1.28+.23*i+.022*side,.019,-1.03),(.028,.003,.08),CREAM,0,rotate(.65*side))
    plant(m,[-4.92,0,.075],1.55)
    m.solid([-4.92,.35,.075],[.5,.7,.5],'planter')
    # Chest of drawers with inset pulls.
    m.box((-.44,.5,-3.21),(.67,.98,1.95),DARK,.024,block='chest')
    m.box((-.44,1.025,-3.21),(.74,.08,2.01),WOOD,.013)
    for y in [.22,.516,.812]:
        for z in [-3.68,-2.74]:
            m.box((-.792,y,z),(.048,.28,.89),WOOD,.012)
            m.rod((-.856,y,z-.12),(-.856,y,z+.12),.018,BRASS)
    plant(m,[-.43,1.065,-3.82],.7)
    m.light([-4.92,2.02,-1.95],'dfecff',.70,5.4,True)
    m.light([-2.0,2.66,-1.4],'ffe2b4',.42,5.)
    return m


if __name__=='__main__':
    bedroom().export('bedroom')
