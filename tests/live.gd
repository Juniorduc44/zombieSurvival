extends "res://tests/play.gd"
func run():
	await launch()
	press(KEY_L)
	press(KEY_N)
	press(KEY_4)
	var d=g.drill
	var frames=0
	g.set_physics_process(true)
	while frames<875 and d.fight.counter==0:
		await physics_frame
		frames+=1
	g.set_physics_process(false)
	test("Engine loop reaches physical contact on fresh load",d.fight.player_hp==85 and d.fight.counter==1,[frames,d.fight.wound])
	test("Startup probes in live controller",g.recorder.audit_bodies.player.size()==19 and g.recorder.audit_bodies.opponent.size()==19)
	press(KEY_B)
	for i in 24:
		g.drive(Vector2.RIGHT,false,1.0/60)
		d.tick(1.0/60)
	g.checkpoint()
	var totals=d.Contact.totals(g.s.d,0,"B")
	test("Injured motion credited after contact",totals.hurt_m>1 and totals.hurt_steps>=1)
	press(KEY_BACKSPACE)
	test("Abort restores bay and removes opponent",g.s.context.is_empty() and not is_instance_valid(d.npc) and g.player.position.z== -5)
	press(KEY_L)
	test("Six original trainers after damage",g.room.targets.size()==6 and g.calibration.is_inside_tree() and g.body.active)
	g.free()
	finish()
