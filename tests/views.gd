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
	g.player.position=Vector3(0,0,-18)
	press(KEY_B)
	test("Front view and safe trigger",g.orbiting and g.cam.position.z< -18 and not g.use_active())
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
	test("Release restores FPS",not g.orbiting and g.first_person and g.view_prop.visible)
	press(KEY_1)
	g.handling.advance(1)
	g.camera()
	test("FPS firearm and effects",g.use_active() and g.visible_weapon()==g.view_prop)
	test("Mode-specific limits",g.warning_limit(0,"semi")==3 and g.warning_limit(1,"semi")==3 and g.warning_limit(1,"auto")==5 and g.warning_limit(2,"semi")==0 and g.warning_limit(2,"auto")==5)
	g.free()
	finish()
