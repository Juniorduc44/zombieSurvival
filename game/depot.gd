extends "res://game/props.gd"
# v0.8.0a | North is -Z. All structural dimensions are metres.
const ENTRY=Vector3(6.68,1.18,3.2)
const RETURN=Vector3(24,1.18,-.35)
const PANEL=Vector3(21,1.13,-5)
const SEA="214749"
const FOG="cdcebd"
const INK="253340"
const LINE="d4cda8"
var root
var beacon
var glow
var sun:DirectionalLight3D

func portal(parent):
	for n in 14:
		box(parent,Vector3(6.89,.118+.23*n,3.2),Vector3(.1,.217,3.5),STEEL)
	box(parent,ENTRY,Vector3(.14,.62,1),SEA)
	tag(parent,"E   /   DEPOT",ENTRY+Vector3(-.09,0,0),.116,-PI/2)
	tag(parent,"MUNICIPAL    /    EMS",Vector3(6.79,3.64,3.2),.235,-PI/2)
	box(parent,Vector3(6.77,3.26,3.2),Vector3(.08,.055,3.57),"+ffb639")
	tag(parent,"DEPOT     →",Vector3(5.46,2.4,-1.1),.245)

func block(x,n,w,d,h,col=SEA):
	return solid(root,Vector3(x,h*.5,-n),Vector3(w,h,d),col)

func stripe(x,n,w,d,col=LINE):
	box(root,Vector3(x,.005,-n),Vector3(w,.008,d),col)
	
func signboard(x,n,y,w,message,ht):
	box(root,Vector3(x,y,-n),Vector3(w,ht*1.68,.1),INK)
	tag(root,message,Vector3(x,y,-n+.058),ht)

func build(parent):
	root=parent
	var world=WorldEnvironment.new()
	var env=Environment.new()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	var sky=ProceduralSkyMaterial.new()
	sky.sky_top_color=Color("42648a")
	sky.sky_horizon_color=Color("e6dccc")
	sky.ground_horizon_color=sky.sky_horizon_color
	env.sky.sky_material=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("c8dbec")
	env.ambient_light_energy=.54
	world.environment=env
	root.add_child(world)
	sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-42,-31,0)
	sun.light_color=Color("ffe8c5")
	sun.light_energy=1.1
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=72
	root.add_child(sun)
	solid(root,Vector3(24,-.12,-30),Vector3(49,.24,61),"63696a")
	for x in [-.15,48.15]:
		block(x,30,.3,60,3,"838c89")
		for n in range(0,61,5):
			box(root,Vector3(x,1.56,-n),Vector3(.39,3.12,.22),STEEL)
	for n in [-.15,60.15]:
		block(24,n,48,.3,3,"838c89")
	for i in 16:
		var h=4+((i*7)%11)
		box(root,Vector3(i*4-6,h*.5,-69-(i%4)),Vector3(3.95,h,6),"81909a" if i%2 else "697c85")
	for x in [16,32]:
		block(x,4,.24,8,3.7)
	for x in [18.5,29.5]:
		block(x,8,5,.27,3.7)
	solid(root,Vector3(24,3.82,-4),Vector3(16.3,.24,8.25),INK)
	for x in [20,24,28]:
		box(root,Vector3(x,3.67,-4),Vector3(.15,.04,5.3),"+fff9e1")
	signboard(24,8.2,3.43,6.3,"01     /     APRON",.43)
	for x in [21.12,26.88]:
		box(root,Vector3(x,1.6,-8),Vector3(.07,3.2,.28),"+ffc054")
	block(21,5,.87,.56,1.22,INK)
	box(root,PANEL+Vector3(0,.02,.29),Vector3(.76,.085,.04),"+91eed5")
	tag(root,"BAY   03",PANEL+Vector3(0,-.24,.30),.116)
	tag(root,"E   /   RETURN TO RANGE",RETURN,.29)
	box(root,RETURN-Vector3(0,0,.12),Vector3(5.7,2.3,.12),INK)
	block(12,35,8,18,5.5,"a7aca3")
	signboard(12,25.9,4.55,7.9,"02    /    DISPATCH",.57)
	for x in [10,14]:
		for i in 13:
			box(root,Vector3(x,.15+.28*i,-25.965),Vector3(3.57,.264,.07),SEA)
	block(44,35,.35,18,4.6)
	block(38,44,12,.35,4.6)
	block(32,30,.35,8,4.6)
	block(32,40.5,.35,7,4.6)
	solid(root,Vector3(38,4.72,-35),Vector3(12.47,.24,18.35),STEEL)
	signboard(38,25.87,4.35,12,"SERVICE    /    KEEP CLEAR",.54)
	for n in [34,37]:
		box(root,Vector3(32,2.3,-n),Vector3(.39,4.6,.12),AMBER)
	for x in [31.98,44]:
		stripe(x,17,.075,17)
	signboard(24,59.87,2.05,12,"03     /     RESPONSE",.89)
	beacon=box(root,Vector3(24,3.28,-59.84),Vector3(1.9,.24,.3),"+ffae34")
	glow=OmniLight3D.new()
	glow.light_color=Color("ff990f")
	glow.position=Vector3(24,3,-59)
	glow.omni_range=5
	root.add_child(glow)
	for i in range(0,46,5):
		stripe(17.1,10+i,.78,.065)
		var t=tag(root,"%02d"%i,Vector3(16.04,.017,-10-i),.42)
		t.rotation.x=-PI/2
	for x in [18,24]:
		stripe(x,10,1.3,.105,AMBER)
		for dx in [-.65,.65]:
			stripe(x+dx,9.61,.08,.83,AMBER)
	for x in [8,40]:
		for n in range(9,24,2):
			stripe(x,n,.09,1,AMBER)
	for x in range(9,43,3):
		stripe(x,24,1.65,.088)
	ambulance()

func ambulance():
	var v=block(24,29.5,6,3,2.8,"e4e2d2")
	for side in [-1,1]:
		var z=side*1.512
		box(v,Vector3(0,-.25,z),Vector3(6,.34,.031),"b6482c")
		box(v,Vector3(0,.015,z),Vector3(6,.10,.031),AMBER)
		for x in [-2.06,1.87]:
			box(v,Vector3(x,-.98,z),Vector3(.95,.95,.26),MATTE,true)
			box(v,Vector3(x,-.98,z+side*.12),Vector3(.48,.48,.04),"929c9c",true)
		for x in [-2.13,.75]:
			box(v,Vector3(x,.74,z),Vector3(1.37,.89,.035),INK)
		for i in [0,1]:
			box(v,Vector3(-.77,.75,z),Vector3(.22 if i else .85,.85 if i else .22,.043),"14837f")
		tag(v,"EMS",Vector3(2.13,.76,z+side*.02),.41,0 if side==1 else PI)
		box(v,Vector3(2.97,.63,.67*side),Vector3(.1,1.45,1.24),STEEL)
		box(v,Vector3(-2.98,.64,.67*side),Vector3(.09,1.01,1.28),INK)
		box(v,Vector3(-2.74,1.42,.81*side),Vector3(.48,.11,.91),"+a83b25" if side==1 else "+416dac")
