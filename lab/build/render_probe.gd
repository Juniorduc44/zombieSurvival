extends SceneTree
func _initialize():call_deferred("run")
func run():
	root.size=Vector2i(800,500)
	var g=load("res://game/alder/home.tscn").instantiate()
	g.folder="user://checks/"+preload("res://core/identity.gd").uuid()+"/"
	DirAccess.make_dir_recursive_absolute(g.folder)
	root.add_child(g)
	g.set_physics_process(false)
	await physics_frame
	g.open_land()
	for pos in [Vector3(-1.18,0,.025),Vector3(1,0,6),Vector3(-5,0,15)]:
		g.place_player(pos)
		g.yaw=.565 if pos.z<1 else PI+.36 if pos.z==6 else -.34
		g.pitch=-.178 if pos.z<1 else 0.
		g.camera()
		await RenderingServer.frame_post_draw
		var stamp=Time.get_ticks_msec()
		for i in 3: await RenderingServer.frame_post_draw
		print("BENCH ",pos," ms ",(Time.get_ticks_msec()-stamp)/3.0," primitives ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	g.free()
	quit()
