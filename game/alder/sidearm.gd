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
