extends "res://tests/play.gd"
func run():
	await launch()
	var s=g.s
	for k in [0,3]:
		assert(s.act("collect",s.original(k)))
	assert(s.act("equip",s.original(3)))
	g.refresh()
	g.player.position=Vector3(-4.98,0,.89)
	g.yaw=0
	g.pitch=0
	for fp in [false,true]:
		if fp:
			press(KEY_X)
		g.handling.advance(1)
		g.camera()
		test("Centered camera and active view",absf(g.cam.position.x+4.98)<.001 and g.first_person==fp and g.view_prop.visible==fp and g.actor.visible!=fp)
		test("Knife centered without sideways adjustment",g.use_active() and s.d.events[s.last_event].outcome.hit)
	g.handling.advance(1)
	press(KEY_B)
	test("Front view knife hits forward",g.use_active() and s.d.events[s.last_event].outcome.hit)
	g.player.position=Vector3(0,0,-18)
	g.camera()
	test("Front view",g.orbiting and g.cam.position.z< -18)
	var e=InputEventMouseMotion.new()
	e.relative=Vector2(385,-60)
	g._input(e)
	test("Orbit independent from heading",g.yaw==0 and absf(g.cam.position.x)>2)
	g.drive(Vector2.UP,true,1.0/60)
	test("W still runs forward",g.player.position.z< -18 and absf(g.player.position.x)<.001)
	var up=InputEventKey.new()
	up.keycode=KEY_B
	up.pressed=false
	g._input(up)
	test("Release stays in orbit",g.orbiting)
	for i in 20:
		g.drive(Vector2.DOWN,true,1.0/60)
	press(KEY_SPACE)
	g.drive(Vector2.ZERO,false,1.0/60)
	test("Orbit jump",g.player.velocity.y>0)
	press(KEY_1)
	g.handling.advance(1)
	g.player.position=Vector3(-4.98,0,.89)
	g.orbit_yaw=PI
	g.camera()
	test("Fire forward while viewing face",g.use_active() and s.d.events[s.last_event].outcome.hit)
	press(KEY_K)
	var m=g.hud.journal.session.total
	test("Orbit movement and combat isolated",g.orbiting and g.hud.orbit_filter and m.hits==2 and m.shots==1 and m.jumps==1 and m.directions.backward.sprinting.steps==1 and m.directions.forward.meters>0)
	press(KEY_B)
	test("All includes both camera modes once",g.hud.journal.session.total.hits==4 and g.orbiting)
	press(KEY_K)
	press(KEY_F8)
	var z=ZIPReader.new()
	assert(z.open(g.last_export)==OK)
	test("Two separate orbit reports",z.file_exists("orbit_movement.csv") and JSON.parse_string(z.read_file("orbit_stats.json").get_string_from_utf8()).session.total.hits==2)
	z.close()
	press(KEY_B)
	test("Second press restores FPS",not g.orbiting and g.first_person and g.view_prop.visible)
	press(KEY_1)
	g.handling.advance(1)
	g.camera()
	test("FPS firearm and effects",g.use_active() and g.visible_weapon()==g.view_prop)
	test("Mode-specific limits",g.warning_limit(0,"semi")==3 and g.warning_limit(1,"semi")==3 and g.warning_limit(1,"auto")==5 and g.warning_limit(2,"semi")==0 and g.warning_limit(2,"auto")==5)
	g.free()
	finish()
