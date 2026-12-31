extends "res://game/props.gd"
# v0.2 | z = 0 is the firing line. +Z is the stores end.
const FLOOR="595f5f"
const CONCRETE="7a817d"
const DARK="2c3435"
var stations=[]
var targets={}
var visuals={}
var silhouettes={}
var store
var root
var rack_x=[-1.74,-.87,.27,1.13,1.75]
func build(parent,s):
	root=parent
	store=s
	var env=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("3e4849")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("dae5ee")
	env.environment.ambient_light_energy=.43
	parent.add_child(env)
	var sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-58,-23,0)
	sun.light_energy=.72
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=43
	parent.add_child(sun)
	var floor=solid(root,Vector3(0,-.1,-12.75),Vector3(14.4,.2,39.5),FLOOR)
	solid(root,Vector3(0,2.45,-32.1),Vector3(14,5,.2),DARK)
	solid(root,Vector3(0,2.45,6.6),Vector3(14,5,.2),CONCRETE)
	solid(root,Vector3(0,5.1,-12.75),Vector3(14,.2,39.5),DARK)
	for side in [-1,1]:
		solid(root,Vector3(side*7.1,2.5,-12.75),Vector3(.2,5,39.5),CONCRETE)
		box(root,Vector3(side*6.978,.8,-12.75),Vector3(.043,1.6,39.45),"414c4b")
		box(root,Vector3(side*6.96,1.62,-12.75),Vector3(.045,.085,39.45),"c38b3b")
		for z in range(-31,7,3):
			box(root,Vector3(side*6.94,2.5,z),Vector3(.11,5,.081),STEEL)
		for x in [1.42,3.79,6.13]:
			box(root,Vector3(side*x,.003,-16.5),Vector3(.032,.005,30),"aaa797")
		for x in [1.36,3.78]:
			solid(root,Vector3(side*x,1.02,-.54),Vector3(.105,2.04,1.91),DARK)
			box(root,Vector3(side*x,2.045,-.54),Vector3(.118,.038,1.92),"be8f42")
			box(root,Vector3(side*x,1.05,.43),Vector3(.112,1.88,.045),STEEL)
	for n in [-1,0,1]:
		var x=n*2.54
		solid(root,Vector3(x,.91,-1.09),Vector3(2.31,.115,.67),"836446")
		for dx in [-.94,.94]:
			solid(root,Vector3(x+dx,.44,-1.12),Vector3(.082,.87,.55),STEEL)
		box(root,Vector3(x,.976,-1.086),Vector3(1.73,.024,.5),DARK)
		box(root,Vector3(x,2.87,-1.18),Vector3(2.41,.54,.2),STEEL)
		tag(root,"0%d" % [n+2],Vector3(x,2.87,-1.072),.32)
		box(root,Vector3(x+.99,2.88,-1.066),Vector3(.151,.052,.03),"+94c291")
	for z in range(-30,6,5):
		box(root,Vector3(0,4.55,z),Vector3(14,.52,.25),STEEL)
		for x in [-4.4,0,4.4]:
			box(root,Vector3(x,4.23,z),Vector3(2.88,.14,.46),DARK)
			box(root,Vector3(x,4.154,z),Vector3(2.62,.027,.296),"+fff6dd")
		var light=OmniLight3D.new()
		light.position=Vector3(0,3.9,z)
		light.omni_range=8
		light.omni_attenuation=.8
		light.light_color=Color("fff1da")
		light.light_energy=1.35
		root.add_child(light)
	for m in range(5,31,5):
		box(root,Vector3(0,.002,-m),Vector3(13.98,.005,.045),"b68b4c")
		for side in [-1,1]:
			box(root,Vector3(side*6.918,2.18,-m),Vector3(.074,.67,1.43),DARK)
			tag(root,"%02d M"%m,Vector3(side*6.863,2.18,-m),.34,-side*PI/2)
	for n in 30:
		box(root,Vector3(0,1+n*.112,-31.8),Vector3(13.91,.092,.239),MATTE).rotation.x=.31
	tag(root,"R A N G E     /     0 1",Vector3(0,3.46,-31.59),.6)
	box(root,Vector3(0,.003,.98),Vector3(13.9,.005,.09),AMBER)
	for n in range(-14,15):
		box(root,Vector3(.47*n,.003,1.13),Vector3(.21,.005,.047),AMBER)
	var positions=[Vector3(-4.98,0,-.4),Vector3(-4.45,0,-15),Vector3(-2.59,0,-7),Vector3(.41,0,-10),Vector3(2.58,0,-16),Vector3(4.9,0,-24)]
	for n in positions.size():
		target(store.Catalog.TARGETS[n],positions[n])
	equipment()
	sync()
	return floor

var zones={}
var pulses={}
func target(key:String,pos:Vector3):
	targets[key]=pos+Vector3(0,1.38,0)
	var p=group(root,pos)
	solid(p,Vector3(0,.01,0),Vector3(.64,.02,.44),STEEL)
	zones[key]={}
	var specs=preload("res://core/anatomy.gd").parts()
	for zone in specs:
		var a=specs[zone]
		var body=StaticBody3D.new()
		body.position=Vector3(a[0],a[1],.041 if zone.ends_with("foot") else 0.0)
		body.collision_layer=2
		body.set_meta("target",key)
		body.set_meta("zone",zone)
		p.add_child(body)
		zones[key][zone]=body
		# The rendered shell and collision use the same beveled convex hull.
		var vertices=PackedVector3Array()
		for row in [[-.50,.77],[-.36,1.0],[.36,a[5]],[.5,.76*a[5]]]:
			for j in 10:
				var angle=TAU*(j+.5)/10.0
				vertices.append(Vector3(a[2]*.5*row[1]*sin(angle),a[3]*row[0],a[4]*.5*row[1]*cos(angle)))
		var volume=ConvexPolygonShape3D.new()
		volume.points=vertices
		volume.margin=.001
		var shape=CollisionShape3D.new()
		shape.shape=volume
		body.add_child(shape)
		var shell=MeshInstance3D.new()
		var surface=SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		surface.set_smooth_group(-1)
		for j in 10:
			var k=(j+1)%10
			for row in 3:
				for idx in [j,j+10,k,k,j+10,k+10]:
					surface.add_vertex(vertices[row*10+idx])
			if j>0 and j<9:
				for idx in [0,j,k,30,k+30,j+30]:
					surface.add_vertex(vertices[idx])
		surface.generate_normals()
		shell.mesh=surface.commit()
		shell.material_override=mat(a[6])
		body.add_child(shell)
		body.set_meta("plate",shell)
	box(p,Vector3(0,1.76,.102),Vector3(.163,.042,.014),MATTE)
	box(p,Vector3(0,1.76,.112),Vector3(.07,.008,.004),"+92dbd2")
	var dot=box(p,Vector3(0,1.38,.113),Vector3(.09,.09,.009),"ba6230",true)
	silhouettes[key]=dot
	tag(p,"CLOSE" if key=="near" else "%02d M"%roundi(-pos.z),Vector3(0,2.06,0),.114)

func flash(t,z):
	var plate=zones[t]["upper_torso" if z=="area" else z].get_meta("plate")
	if not pulses.has(plate):
		pulses[plate]=[plate.material_override,.0]
	pulses[plate][1]=.22
	plate.material_override=mat("+ffd592")

func recover(dt):
	for plate in pulses.keys():
		pulses[plate][1]-=dt
		if pulses[plate][1]<=0:
			plate.material_override=pulses[plate][0]
			pulses.erase(plate)

func equipment():
	box(root,Vector3(0,1.47,6.39),Vector3(4.32,1.96,.19),DARK)
	for i in 18:
		box(root,Vector3(0,.62+i*.102,6.269),Vector3(4.27,.032,.055),STEEL)
	tag(root,"E Q U I P M E N T      /      0 1",Vector3(0,2.84,6.33),.231,PI)
	for side in [1,-1]:
		var x=side*4.39
		solid(root,Vector3(x,.844,5.86),Vector3(4.02,.122,1.061),"80674f")
		for end in [1,-1]:
			solid(root,Vector3(x+end*1.81,.392,5.86),Vector3(.096,.78,.904),STEEL)
		box(root,Vector3(x,1.825,6.451),Vector3(3.975,1.232,.066),"48524f")
		tag(root,"A    /    ISSUE" if side==1 else "B    /    SUPPLY",Vector3(x,1.898,6.38),.22,PI)
	for i in 23:
		var pos:Vector3
		if i<5:
			pos=Vector3(rack_x[i],1.542,6.158)
			box(root,pos+Vector3(0,-.18,0),Vector3(.91 if i in [1,2] else .46,.037,.17),MATTE)
		else:
			pos=Vector3((4.39 if i<14 else -4.39)+.434*(4-(i-5)%9),1.001,5.62)
			box(root,Vector3(pos.x,.91,5.675),Vector3(.394,.01,.497),DARK)
		stations.append(pos)
		var plaque=pos+Vector3(0,-.32,-.036) if i<5 else Vector3(pos.x,.84,5.305)
		box(root,plaque,Vector3(.258,.103,.035),STEEL)
		tag(root,store.d.slots[i].name,plaque+Vector3(0,0,-.021),.062,PI)

func sync():
	for iid in store.d.items:
		var item=store.d.items[iid]
		if not visuals.has(iid):
			visuals[iid]=prop(root,item.kind)
			visuals[iid].set_meta("id",iid)
		var v=visuals[iid]
		v.visible=item.location!=store.d.bag
		if not v.visible:
			continue
		var i=store.slot(item.location)
		v.position=stations[i] if i>=0 else item.world+Vector3.UP*.081
		v.rotation=Vector3.ZERO
		if (i>=5 or i<0) and item.kind in [0,1,2,3]:
			v.rotation.x=PI*.5
			if i<0:
				v.rotation.y=PI*.5
		if i<0 and item.kind in [0,1,2,3,5,6,10]:
			v.position.y=.036
