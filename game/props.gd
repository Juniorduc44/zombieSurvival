extends RefCounted
# v0.2 | all dimensions are metres. Local +X follows the long axis of display props.
const STEEL="333d42"
const MATTE="20282a"
const OLIVE="6e7158"
const WHITE="d3d4c7"
const AMBER="eead46"
var materials={}
var cube=BoxMesh.new()
var sphere=SphereMesh.new()
func mat(color:String) -> StandardMaterial3D:
	if materials.has(color):
		return materials[color]
	var m=StandardMaterial3D.new()
	m.albedo_color=Color(color.trim_prefix("+"))
	if color.begins_with("+"):
		m.emission_enabled=true
		m.emission=m.albedo_color
		m.emission_energy_multiplier=1.1
	m.roughness=0.82
	if color in [STEEL,MATTE]:
		m.metallic=0.32
		m.roughness=0.55
	materials[color]=m
	return m

func group(parent:Node,pos:Vector3=Vector3.ZERO) -> Node3D:
	var g=Node3D.new()
	parent.add_child(g)
	g.position=pos
	return g

func box(parent:Node,pos:Vector3,dims:Vector3,color:String,round_shape=false) -> MeshInstance3D:
	var b=MeshInstance3D.new()
	b.mesh=sphere if round_shape else cube
	b.material_override=mat(color)
	b.scale=dims
	b.position=pos
	parent.add_child(b)
	return b

func tag(parent:Node,caption:String,pos:Vector3,height:float,angle:=0.0) -> Label3D:
	var l=Label3D.new()
	l.text=caption
	l.font_size=64
	l.pixel_size=height/48
	l.outline_size=0
	l.modulate=Color("e1dfcd")
	l.position=pos
	l.rotation.y=angle
	parent.add_child(l)
	return l

func solid(parent:Node,pos:Vector3,dims:Vector3,color:String,layer:=1) -> StaticBody3D:
	var body=StaticBody3D.new()
	body.position=pos
	body.collision_layer=layer
	parent.add_child(body)
	var cs=CollisionShape3D.new()
	cs.shape=BoxShape3D.new()
	cs.shape.size=dims
	body.add_child(cs)
	box(body,Vector3.ZERO,dims,color)
	return body

func prop(parent:Node,kind:int) -> Node3D:
	var g=group(parent)
	match kind:
		0,1,2:
			var long=kind!=0
			var tone=OLIVE if kind==1 else ("80543e" if kind==2 else STEEL)
			box(g,Vector3(0,.045,0),Vector3(.36 if long else .215,.075,.05),STEEL)
			box(g,Vector3(-.07,-.035,0),Vector3(.06,.125,.044),MATTE).rotation.z=-.22
			box(g,Vector3(-.005,-.006,0),Vector3(.068,.019,.026),tone)
			box(g,Vector3(-.072,.093,0),Vector3(.036,.021,.04),MATTE)
			if long:
				box(g,Vector3(-.295,.039,0),Vector3(.26,.099,.057),tone)
				box(g,Vector3(-.417,.01,0),Vector3(.031,.149,.066),MATTE)
				box(g,Vector3(.31,.049,0),Vector3(.37,.039,.033),MATTE)
				box(g,Vector3(.206,.018,0),Vector3(.205,.081,.064),tone)
				for j in 6:
					box(g,Vector3(.126+.027*j,.018,0),Vector3(.009,.084,.067),STEEL)
				if kind==1:
					box(g,Vector3(.044,-.046,0),Vector3(.072,.154,.046),MATTE).rotation.z=.12
					box(g,Vector3(.0,.114,0),Vector3(.108,.057,.046),MATTE)
				else:
					box(g,Vector3(.37,.001,0),Vector3(.18,.029,.032),STEEL)
		3:
			box(g,Vector3(-.085,0,0),Vector3(.143,.048,.037),OLIVE)
			box(g,Vector3(.095,0,0),Vector3(.196,.035,.012),"a4acad")
			box(g,Vector3(-.01,0,0),Vector3(.014,.08,.048),MATTE)
		4:
			box(g,Vector3.ZERO,Vector3(.116,.14,.116),OLIVE,true)
			box(g,Vector3(0,.06,0),Vector3(.053,.042,.055),MATTE)
			box(g,Vector3(.025,.078,0),Vector3(.103,.016,.026),AMBER)
		5,6:
			var size=Vector3(.06,.04,.16) if kind==5 else Vector3(.086,.054,.205)
			box(g,Vector3.ZERO,size,STEEL)
			box(g,Vector3(0,0,size.z*.47),Vector3(size.x+.01,size.y+.01,.025),MATTE)
			for i in 3:
				box(g,Vector3(0,size.y*.5,i*.028-.035),Vector3(size.x*.8,.005,.006),MATTE)
		7,8,9,11,12:
			var shade={7:"a38558",8:"697656",9:"995746",11:"87392c",12:"455456"}[kind]
			box(g,Vector3.ZERO,Vector3(.254,.106,.162),shade)
			if kind==11:
				box(g,Vector3(0,.054,0),Vector3(.10,.005,.034),WHITE)
				box(g,Vector3(0,.055,0),Vector3(.034,.005,.10),WHITE)
			else:
				box(g,Vector3(.038,.054,0),Vector3(.12,.004,.069),WHITE)
				box(g,Vector3(-.071,0,0),Vector3(.027,.112,.165),MATTE)
		10:
			box(g,Vector3.ZERO,Vector3(.226,.053,.053),MATTE)
			box(g,Vector3(.081,0,0),Vector3(.069,.074,.074),STEEL)
			box(g,Vector3(.117,0,0),Vector3(.003,.058,.058),WHITE)
	return g

func operator_body(p:Node3D) -> Dictionary:
	var legs=[]
	var arms=[]
	var cloth="51584a"
	var rig=group(p,Vector3(0,1.02,0))
	box(rig,Vector3(0,.224,0),Vector3(.49,.615,.323),cloth,true)
	box(rig,Vector3(0,.22,0),Vector3(.416,.475,.313),"394238")
	box(rig,Vector3(0,.23,.17),Vector3(.367,.4,.096),STEEL)
	for j in 6:
		box(rig,Vector3(0,.097+j*.05,.227),Vector3(.34,.023,.023),"444d45")
	box(rig,Vector3(0,.328,.241),Vector3(.184,.052,.008),MATTE)
	tag(rig,"R  0 1",Vector3(0,.328,.247),.028)
	box(rig,Vector3(0,-.048,0),Vector3(.428,.09,.333),MATTE)
	box(rig,Vector3(0,.514,0),Vector3(.185,.19,.18),"654835")
	box(rig,Vector3(0,.65,-.018),Vector3(.244,.306,.257),"74513f",true)
	box(rig,Vector3(0,.724,0),Vector3(.323,.238,.354),"333d33",true)
	box(rig,Vector3(0,.677,0),Vector3(.309,.066,.329),MATTE,true)
	box(rig,Vector3(0,.637,.14),Vector3(.147,.065,.028),STEEL)
	for side in [-1,1]:
		box(rig,Vector3(side*.149,.631,0),Vector3(.06,.129,.113),MATTE,true)
		box(rig,Vector3(side*.157,.401,.207),Vector3(.062,.166,.033),OLIVE)
		box(rig,Vector3(side*.21,-.071,.105),Vector3(.099,.178,.135),STEEL)
		var leg=group(p,Vector3(side*.114,.933,0))
		legs.append(leg)
		box(leg,Vector3(0,-.205,0),Vector3(.205,.555,.242),cloth,true)
		box(leg,Vector3(side*.076,-.238,.01),Vector3(.103,.195,.17),"434c40")
		box(leg,Vector3(0,-.594,0),Vector3(.17,.551,.20),cloth,true)
		box(leg,Vector3(0,-.443,-.064),Vector3(.17,.167,.123),STEEL,true)
		box(leg,Vector3(0,-.796,0),Vector3(.167,.185,.182),MATTE)
		box(leg,Vector3(0,-.865,-.046),Vector3(.172,.126,.288),MATTE)
		var arm=group(rig,Vector3(side*.252,.382,0))
		arms.append(arm)
		box(arm,Vector3(0,-.139,0),Vector3(.164,.392,.19),cloth,true)
		box(arm,Vector3(0,-.383,-.076),Vector3(.139,.312,.14),cloth,true).rotation.x=.46
		box(arm,Vector3(0,-.513,-.158),Vector3(.123,.155,.14),MATTE,true)
	return {"legs":legs,"arms":arms,"torso":rig}
