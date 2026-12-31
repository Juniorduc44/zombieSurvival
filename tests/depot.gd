extends "res://tests/play.gd"
func run():
	var prev=fixture("range_077a")
	var key=prev.original(0)
	prev.act("collect",key,prev.d.items[key].location)
	prev.act("equip",key)
	var orig=FileAccess.get_sha256(prev.path)
	await launch()
	test("077a full record migrated",var_to_bytes(g.s.d)==var_to_bytes(prev.d))
	var session=g.recorder.session
	var actor=g.player
	var gear=var_to_bytes(g.s.d.items)
	var old=g.s.d.stats.duplicate(true)
	for i in 5:
		g.player.position=Vector3(5.9,0,3.2)
		g.find_focus()
		press(KEY_E)
		await physics_frame
		await physics_frame
		test("Detached range / unique depot %d"%i,g.outside() and not g.calibration.is_inside_tree() and g.yard.is_inside_tree() and g.player==actor and g.recorder.session==session)
		test("Solid ambulance and no invisible fixed trainer",g.ray(Vector3(24,1,-10),Vector3(24,1,-35)).get("position",Vector3.ZERO).is_equal_approx(Vector3(24,1,-28)) and g.ray(Vector3(24,1,-10),Vector3(24,1,-35),2).is_empty())
		test("No station or item leakage",g.focus=="" and g.station==-1 and not g.action("drop") and not g.action("place") and verify_registry())
		test("Garage gate and bypass open",g.ray(Vector3(17,1,-35),Vector3(38,1,-35)).is_empty() and g.ray(Vector3(18,1,-55),Vector3(18,1,-10)).is_empty())
		g.player.position=Vector3(24,0,-27)
		g.orbit(true)
		g.camera()
		test("Orbit stops at vehicle",g.cam.position.z> -28 and g.cam.position.z< -27)
		g.orbit(false)
		g.player.position=Vector3(24,0,-1.5)
		press(KEY_E)
		await physics_frame
		test("One range, original actor & unchanged inventory",not g.outside() and verify_registry() and g.player==actor and g.recorder.session==session and var_to_bytes(g.s.d.items)==gear)
	test("Placement earns zero distance and steps",g.s.d.stats.meters==old.meters and g.s.d.stats.steps==old.steps)
	press(KEY_L)
	g.drive(Vector2.UP,true,1.0/60)
	press(KEY_L)
	test("Flush travel before changing scene",g.s.d.events[g.s.last_event].scene=="depot" and g.unflushed==0)
	test("Original profile untouched",orig==FileAccess.get_sha256(prev.path))
	g.free()
	finish()
