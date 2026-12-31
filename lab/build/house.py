"""Open plan with one shared bedroom wall, two clear interior routes and a porch."""
from interior import *

JUNIPER='oak:43615a'
SLATE='metal:383f43'
STONE='marble:f3e9cd'
CHROME='metal:d2d1c7'
WHITE='ceramic:fff9e9'


def pendant(m,x,z,y):
    m.rod((x,y+.18,z),(x,3.07,z),.007,IRON)
    m.lathe([x,y,z],[(.195,0),(.194,.04),(.155,.14),(.086,.19),(.04,.207),(.04,.27),(0,.27)],JUNIPER,48)
    m.lathe([x,y,z],[(.199,0),(.199,.015),(.193,.022)],BRASS,48)
    m.ball([x,y,z],[.065,.058,.065],'light',count=24)
    m.light([x,y-.12,z],'ffd698',.78,2.95)


def front(m,x,y,z,w,h,mat=JUNIPER):
    m.box((x,y,z),(w,h,.044),mat)
    for i in [-1,1]:
        m.box((x+i*(w/2-.026),y,z+.028),(.049,h,.021),mat,.004)
        m.box((x,y+i*(h/2-.025),z+.028),(w-.101,.048,.021),mat,.004)
    m.rod((x-.085,y+h*.26,z+.079),(x+.085,y+h*.26,z+.079),.01,BRASS)
    for i in [-1,1]:
        m.rod((x+i*.07,y+h*.26,z+.032),(x+i*.07,y+h*.26,z+.08),.009,BRASS)


def tap(m,p):
    x,y,z=p
    path=[[x,y,z],[x,y+.29,z]]
    for a in np.linspace(.1,np.pi,16):
        path.append([x,y+.29+.10*np.sin(a),z+.10*(1-np.cos(a))])
    path.append([x,y+.219,z+.20])
    for a,b in zip(path,path[1:]):m.rod(a,b,.016,BRASS)
    m.lathe(p,[(.04,0),(.04,.035),(.028,.05),(.028,.13)],BRASS)


def kitchen(m):
    wall(m,1.0,-4.6,2,.2)
    wall(m,4.8,-4.6,1.6,.2)
    wall(m,3,-4.6,2,.2,y=0,h=1.04,trim=False)
    wall(m,3,-4.6,2,.2,y=2.75,h=.35)
    window(m,[3,0,-4.6],2)
    # The sink drops into an opening between two stone slabs.
    m.box((2.28,.43,-4.13),(4.34,.86,.69),DARK,.01,block='cabinets')
    for i in range(7):
        x=.422+.62*i
        front(m,x,.489,-3.763,.607,.74)
    for x,w in [(1.314,2.45),(4.008,.913)]:
        m.box((x,.917,-4.1),(w,.103,.795),STONE,.013)
    for z in [-4.407,-3.796]:
        m.box((3.046,.917,z),(1.026,.103,.19),STONE)
    m.box((3.046,.858,-4.11),(1.028,.015,.447),SLATE)
    for z in [-4.31,-3.89]:
        m.box((3.046,.902,z),(1.024,.103,.014),CHROME)
    tap(m,(3.04,.968,-4.42))
    for x,w in [(1.05,1.84),(4.23,.45)]:
        m.box((x,1.343,-4.47),(w,.739,.037),'tile:c8dcd2',0,tile=1.3)
    m.box((1.06,.988,-4.101),(.939,.045,.653),SLATE,.014)
    for x in [.82,1.29]:
        for z in [-4.25,-3.986]:
            m.lathe([x,1.014,z],[(.108,0),(.108,.013),(.093,.02),(.085,.005),(0,.005)],IRON,28)
            for k in range(4):
                m.box((x,1.039,z),(.265,.015,.013),IRON,.002,rotate(k*np.pi/4))
    m.box((1.056,.506,-3.702),(.903,.677,.076),SLATE,.028)
    m.box((1.056,.45,-3.654),(.765,.39,.034),'ceramic:191f25',.014)
    for i in range(5):
        m.rod((.77+i*.143,.767,-3.67),(.77+i*.143,.767,-3.6),.028,CHROME,24)
    m.rod((.72,.678,-3.58),(1.395,.678,-3.58),.019,BRASS)
    m.box((1.06,2.535,-4.285),(.46,1.07,.422),SLATE)
    m.box((1.06,1.989,-4.192),(1.065,.206,.63),SLATE,.045)
    m.box((1.06,1.88,-4.02),(.815,.023,.106),'light')
    for x in [.329,1.776,4.25]:
        m.box((x,2.18,-4.313),(.423,1.12,.34),DARK)
        front(m,x,2.18,-4.131,.416,1.115)
    # Ribbed steel refrigerator with an upper freezer.
    m.box((4.994,1.07,-4.1),(.953,2.137,.786),SLATE,.062,block='fridge')
    for y,h in [(.702,1.29),(1.75,.773)]:
        m.box((4.994,y,-3.697),(.942,h,.198),CHROME,.06,steps=5)
        m.rod((4.638,y-h*.21,-3.533),(4.638,y+h*.21,-3.533),.02,IRON)
        for side in [-1,1]:
            m.rod((4.638,y+h*.21*side,-3.631),(4.638,y+h*.21*side,-3.533),.022,IRON)
    m.box((5.157,1.699,-3.589),(.21,.281,.008),CREAM,0,rotate(.17,2))
    m.rod((5.135,1.8,-3.588),(5.135,1.8,-3.566),.027,'paint:aa301a',24)
    m.box((3.48,.459,-1.53),(2.22,.918,.98),DARK,.026,block='island')
    for i in range(4):
        front(m,2.657+i*.55,.493,-1.007,.544,.785)
    m.box((3.48,.963,-1.465),(2.39,.112,1.22),STONE,.026,block='counter')
    for x in [2.92,4.07]:
        pendant(m,x,-1.42,2.17)
        m.lathe((x,.655,-.44),[(0,0),(.197,0),(.217,.027),(.22,.05),(.21,.062),(0,.059)],WOOD,40)
        m.solid([x,.34,-.44],[.39,.68,.39],'stool')
        for i in [-1,1]:
            for j in [-1,1]:
                m.rod((x+i*.182,0,-.44+j*.182),(x+i*.105,.66,-.44+j*.105),.02,IRON)
            m.rod((x-.16,.236,-.44+i*.16),(x+.16,.236,-.44+i*.16),.014,BRASS)
    m.lathe([3.9,1.02,-1.42],[(0,0),(.13,0),(.227,.11),(.23,.14),(.214,.14),(.114,.03),(0,.03)],WOOD,48)
    for k in range(7):
        a=k*TAU/6
        pt=[3.9+.122*np.cos(a),1.167,-1.42+.122*np.sin(a)] if k<6 else [3.9,1.256,-1.42]
        m.ball(pt,[.067,.062,.067],['paint:ce4623','paint:d99a30','paint:84a34c'][k%3])
    m.box((2.964,1.035,-1.387),(.57,.037,.36),WOOD,.01,rotate(.16))
    plant(m,[3.95,.969,-4.12],.46)
    m.light([2.85,2.33,-3.22],'ffeecc',1.1,4.45,True)


def bath(m):
    m.box((-3.83,.012,2.7),(3.38,.022,3.61),'tile:d5e6dd',0,tile=1.45)
    wall(m,-5.6,2.7,.2,3.8,'tile:cee1db')
    wall(m,-3.8,4.6,3.6,.18,SAGE)
    wall(m,-2.04,1.11,.16,.62)
    wall(m,-2.04,3.64,.16,1.92)
    wall(m,-2.04,2.05,.16,1.26,y=2.4,h=.7)
    for z in [1.42,2.68]:
        m.box((-2.04,1.21,z),(.24,2.42,.101),WOOD)
    m.box((-2.04,2.406,2.05),(.24,.092,1.42),WOOD)
    # Freestanding oval tub with inner surface, rounded lip and shower rail.
    a,v=surface_grid(72,28)
    profile=np.array([[.1,.04],[.7,.04],[.84,.106],[.98,.54],[1,.616],[.996,.645],[.96,.66],[.896,.652],[.898,.609],[.764,.21],[.683,.166],[.01,.166]])
    r,y=[np.interp(v,np.linspace(0,1,len(profile)),val) for val in profile.T]
    m.surface(np.stack([-4.877+.47*r*np.cos(TAU*a),y,2.614-1.01*r*np.sin(TAU*a)],-1),WHITE)
    m.solid([-4.877,.322,2.614],[.905,.646,1.96],'tub')
    m.rod((-4.93,.562,1.48),(-4.93,2.29,1.48),.019,BRASS)
    m.rod((-4.93,2.29,1.48),(-4.93,2.29,1.923),.019,BRASS)
    m.lathe([-4.93,2.25,1.923],[(0,-.04),(.156,-.04),(.154,0),(.018,.04)],CHROME)
    for x in [-5.08,-4.78]:
        m.rod((x,.839,1.48),(x,.839,1.598),.04,BRASS)
    # Toilet and cistern
    m.box((-3.32,.549,1.051),(.578,1.02,.292),WHITE,.09,steps=5,block='cistern')
    m.ball([-3.32,.289,1.42],[.251,.227,.342],WHITE)
    m.solid([-3.32,.243,1.414],[.493,.491,.687],'toilet')
    m.box((-3.32,.122,1.37),(.31,.23,.406),MILK,.094)
    m.ball([-3.32,.487,1.42],[.26,.058,.352],WHITE)
    m.box((-3.32,1.063,1.051),(.60,.049,.315),WHITE,.023)
    # Sink and framed mirror
    m.box((-3.186,.48,4.183),(1.45,.947,.611),WOOD,.024,block='vanity')
    for x in [-3.54,-2.84]:
        m.box((x,.5,3.875),(.672,.72,.057),DARK,.016)
        m.ball((x,.74,3.816),[.037,.032,.032],BRASS)
    m.box((-3.186,.959,4.184),(1.55,.085,.716),STONE,.014)
    m.lathe((-3.18,1,4.123),[(0,0),(.14,0),(.25,.12),(.255,.15),(.24,.15),(.117,.037),(0,.037)],WHITE,64)
    tap(m,(-3.18,1,3.865))
    m.rod((-3.18,1.904,4.466),(-3.18,1.904,4.428),.55,BRASS,80)
    m.rod((-3.18,1.904,4.417),(-3.18,1.904,4.409),.522,'metal:819d9e',80)
    for x in [-3.875,-2.467]:
        m.box((x,1.94,4.367),(.09,.663,.098),'glow',.039)
    plant(m,[-4.98,.023,4.07],1.25)
    # Rail, towels and toiletries.
    m.rod((-4.52,1.66,1.01),(-3.71,1.66,1.01),.017,BRASS)
    for x in [-4.52,-3.71]:
        m.rod((x,1.66,.87),(x,1.66,1.01),.023,BRASS)
    for x,mat in [(-4.31,CREAM),(-3.94,'linen:d28d55')]:
        u,v=surface_grid(32,28)
        m.surface(np.stack([x+(u-.5)*.32,1.67-v*.592,1.043+.022*np.sin(24*u+.6*v)],-1),
                  mat,flip=True,shade=1-.44*((v>.82)&(v<.89)))
    for i in range(3):
        m.lathe([-3.81+i*.104,1.01,4.19],[(0,0),(.043,0),(.043,.14+i*.024),(.022,.16+i*.024),(.022,.2+i*.024),(0,.2+i*.024)],
                [JUNIPER,BRASS,WHITE][i],24)
    m.box((-3.446,.032,3.26),(1.27,.02,.61),'linen:b6a589',.009,tile=.44)
    m.light([-3.5,2.48,2.94],'ffefdc',.76,4.23,True)


def house():
    m=Model()
    for x,z,w,d in [(2.8,-1.9,5.6,5.4),(0,2.7,11.2,3.8)]:
        m.box((x,-.065,z),(w,.13,d),'floor:c69b73',0,block='floor',tile=2.7,resolution=.125)
        m.box((x,3.17,z),(w,.14,d),PAINT,0,block='ceiling',resolution=.17)
    kitchen(m)
    bath(m)
    wall(m,5.6,-2.255,.2,4.69,SAGE)
    wall(m,5.6,3.65,.2,1.9,SAGE)
    for y,h in [(0,.85),(2.75,.35)]:
        wall(m,5.6,1.395,.2,2.61,SAGE,y,h,False)
    window(m,[5.6,0,1.395],2.61,np.pi/2)
    # Clear route at x = 1 through front entry.
    wall(m,-.90,4.6,2.2,.18)
    wall(m,1,4.6,1.6,.18,y=2.46,h=.64)
    wall(m,3.7,4.6,3.8,.18,SAGE)
    for x in [.20,1.8]:
        m.box((x,1.23,4.6),(.15,2.46,.3),WOOD)
    m.box((1,2.47,4.6),(1.81,.167,.3),WOOD)
    # Hinged front door held open against the interior.
    m.box((1.77,1.193,3.79),(.08,2.38,1.39),'oak:426260',.012,block='open door')
    for z in [3.48,4.10]:
        for y,h in [(.486,.696),(1.59,1.25)]:
            m.box((1.716,y,z),(.04,h,.548),JUNIPER)
    m.ball([1.64,1.09,3.272],[.063,.067,.068],BRASS)
    for z in [-3.96,-.32,3.19]:
        m.box((2.8,3.01,z),(5.6,.18,.165),WOOD)
    pendant(m,1,2.91,2.27)
    # Open shelving along the east kitchen wall.
    for y in [1.39,1.97]:
        m.box((5.331,y,-1.861),(.336,.054,2.42),WOOD,.012)
        for z in [-2.83,-.92]:
            m.rod((5.204,y-.024,z),(5.48,y-.27,z),.014,IRON)
        for i in range(5):
            m.lathe((5.332,y+.035,-2.88+i*.206),[(0,0),(.074,.012),(.085,.147),(.073,.16),(.065,.16),(.048,.05),(0,.05)],
                    [CREAM,WHITE,JUNIPER][i%3],28)
        for i in range(6):
            m.lathe((5.331,y+.035+i*.036,-1.494),[(0,0),(.09,0),(.142,.042),(.141,.054),(.07,.027),(0,.027)],MILK,32)
        plant(m,[5.338,y+.027,-.91],.52)
    m.solid([5.342,1.77,-1.86],[.34,1.23,2.42],'shelves')
    # Window seat and low table
    m.box((4.945,.281,2.56),(.989,.531,2.505),'linen:856249',.069,block='sofa')
    m.box((5.285,.741,2.56),(.245,.714,2.494),'linen:88694b',.087,block='sofa back')
    for z in [1.79,2.56,3.33]:
        cushion(m,[4.815,.554,z],[.437,.119,.383],'linen:c89260',rotate(0),z)
        cushion(m,[5.04,.854,z],[.159,.326,.37],'linen:cf9662',rotate(-.16,2),z)
    m.box((3.24,.013,2.54),(2.056,.02,2.79),'linen:4d6c69',.004,tile=.55)
    m.lathe([3.267,0,2.4],[(.42,0),(.43,.076),(.32,.141),(.28,.38),(.548,.416),(.559,.461),(.548,.485),(0,.485)],WOOD,60)
    m.solid([3.267,.241,2.4],[.984,.48,.985],'table')
    plant(m,[3.327,.486,2.57],.63)
    plant(m,[2.39,0,4.11],1.46)
    m.solid([2.39,.31,4.11],[.48,.62,.48],'planter')
    for k in range(3):
        m.box((3.135,.508+.037*k,2.16),(.349,.036,.22),[CREAM,JUNIPER,WOOD][k],.007,rotate(.23*k))
    for k in range(3):
        m.box((2.42+.83*k,1.953,4.442),(.688,.965,.072),DARK)
        m.box((2.42+.83*k,1.953,4.397),(.623,.91,.024),CREAM)
        m.rod((2.42+.83*k,1.953,4.372),(2.42+.83*k,1.953,4.39),.21,
              ['paint:b96634','paint:40716a','paint:cb9446'][k],48)
        for i in range(4):
            m.box((2.42+.83*k,1.731-i*.036,4.367),(.42-.053*i,.021,.019),JUNIPER,0)
    m.light([3.4,2.41,2.26],'ffe4cb',.76,4.66,True)
    return m


if __name__=='__main__':
    house().export('house')
