extends "res://tests/check.gd"
const Scene=preload("res://game/range.tscn")
var g
func launch():
	g=Scene.instantiate()
	g.folder=folder
	root.add_child(g)
	g.set_physics_process(false)
	g.handling.rng.seed=947
	await physics_frame
	await physics_frame
	test("Scene ready, 23 floor/slot visuals",g.ready_for_play and g.room.visuals.size()==23 and g.room.targets.size()==6)
func press(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._input(e)

func look_at_point(point:Vector3):
	var vec=point-g.player.position-Vector3.UP*1.635
	if g.knife_active():
		g.yaw=atan2(-vec.x,-vec.z)
		g.pitch=atan2(vec.y,Vector2(vec.x,vec.z).length())
		g.camera()
		g.find_focus()
		g.refresh()
		return
	var h=Vector2(vec.x,vec.z).length()
	g.yaw=atan2(-vec.x,-vec.z)+asin(clampf(.60/h,-1,1))
	g.pitch=atan2(vec.y,sqrt(maxf(.001,h*h-.36)))
	g.camera()
	g.find_focus()
	g.refresh()

func visit(n):
	var p=g.room.stations[n]
	g.player.position=Vector3(p.x,0,p.z-1.81)
	look_at_point(p)

func verify_registry():
	for iid in g.s.d.items:
		var x=g.s.d.items[iid]
		var v=g.room.visuals[iid]
		if v.visible!=(x.location!=g.s.d.bag) or v.get_meta("id")!=iid:
			return false
		if x.world!=null and v.position.distance_to(x.world)>.11:
			return false
		if g.s.slot(x.location)>=0 and v.position!=g.room.stations[g.s.slot(x.location)]:
			return false
	return g.s.audit(g.s.d)=="" and g.s.d.items.size()==23
