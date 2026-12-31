extends RefCounted
# The sculpt's long axis is +X, muzzle toward Front crown, grip toward -Y.
# Measured from the imported glTF bounds, not from a guessed rotation.
const SCENE="res://game/alder/avigora.glb"
const LENGTH=.187

static func mount(parent:Node) -> Node3D:
	var root=Node3D.new()
	root.name="Sidearm"
	parent.add_child(root)
	var model=load(SCENE).instantiate()
	root.add_child(model)
	for mesh in model.find_children("*","MeshInstance3D",true,false):
		var label=mesh.name.to_lower()
		if label.contains("editable") or label.contains("outline") or label.contains("control"):
			mesh.visible=false
	var bounds=_bounds(model)
	var grip=bounds.position+Vector3(bounds.size.x*.22,bounds.size.y*.18,bounds.size.z*.5)
	var scale=LENGTH/bounds.size.x
	model.scale=Vector3.ONE*scale
	model.position=-grip*scale
	var tip=Node3D.new()
	tip.name="Muzzle"
	var muzzle=Vector3(bounds.position.x+bounds.size.x,bounds.position.y+bounds.size.y*.78,bounds.position.z+bounds.size.z*.5)
	tip.position=(muzzle-grip)*scale
	root.add_child(tip)
	root.set_meta("bottom",(bounds.position.y-grip.y)*scale)
	return root

static func _bounds(model:Node3D) -> AABB:
	var box=AABB()
	var started=false
	for mesh in model.find_children("*","MeshInstance3D",true,false):
		if not mesh.visible:
			continue
		var local=mesh.get_aabb()
		var frame=mesh.transform
		var cursor=mesh.get_parent()
		while cursor!=model and cursor!=null:
			frame=cursor.transform*frame
			cursor=cursor.get_parent()
		local=frame*local
		if not started:
			box=local
			started=true
		else:
			box=box.merge(local)
	return box

# Camera-only glove. Coordinates are relative to the grip in metres, muzzle +X.
static func add_glove(root,props):
	var hand=props.group(root)
	hand.name="GripHand"
	var leather="383731"
	var panel="545345"
	var seam="202322"
	# Palm, wrist and fatigue sleeve follow the view model through recoil.
	props.box(hand,Vector3(-.019,.023,.023),Vector3(.09,.093,.055),leather,true)
	props.box(hand,Vector3(-.042,.029,.002),Vector3(.054,.087,.067),leather,true)
	props.box(hand,Vector3(-.084,.001,.023),Vector3(.129,.078,.081),seam,true).rotation.z=.41
	var sleeve=props.group(hand,Vector3(-.101,-.008,.03))
	sleeve.rotation=Vector3(0,.33,.46)
	props.box(sleeve,Vector3(-.132,0,0),Vector3(.344,.135,.136),"515643",true)
	for i in 4:
		props.box(sleeve,Vector3(-.032-i*.024,0,0),Vector3(.067,.115+i*.006,.114+i*.006),"424939",true).rotation.z=.14 if i%2 else -.12
	props.box(sleeve,Vector3.ZERO,Vector3(.047,.102,.103),seam,true)
	props.box(sleeve,Vector3(.001,.044,0),Vector3(.036,.008,.053),panel)
	# Three fingers wrap around the front strap. The index rests along the frame.
	for i in 3:
		var p=Vector3(.008-i*.004,.034-.02*i,0)
		props.box(hand,p+Vector3(0,0,.027),Vector3(.055,.023,.028),panel,true)
		props.box(hand,p+Vector3(.018,0,0),Vector3(.026,.023,.066),leather,true)
		props.box(hand,p+Vector3(.004,0,-.023),Vector3(.043,.021,.024),panel,true)
	props.box(hand,Vector3(.031,.055,.024),Vector3(.098,.022,.022),panel,true)
	props.box(hand,Vector3(-.04,.041,-.022),Vector3(.06,.043,.04),leather,true)
	props.box(hand,Vector3(-.008,.057,-.027),Vector3(.071,.026,.028),panel,true).rotation.z=.24
	for part in hand.get_children():
		for node in [part]+part.get_children():
			if node is MeshInstance3D:
				node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
