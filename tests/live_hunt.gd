extends "res://tests/play.gd"
func run():
	await launch()
	var d=g.drill
	press(KEY_L)
	press(KEY_N)
	press(KEY_5)
	g.set_physics_process(true)
	var frames=0
	var saw_alert=false
	while frames<1200 and d.fight.counter==0:
		await physics_frame
		frames+=1
		if d.phase=="running" and d.elapsed<.08:
			g.player.position=Vector3(19,0,-30)
		if d.mind.active_alert:saw_alert=true
	g.set_physics_process(false)
	test("Live Hunt chase and hit",d.fight.player_hp==85 and saw_alert and d.distance>8,[frames,d.fight.player_hp,d.distance])
	press(KEY_ESCAPE)
	var stamp=d.elapsed
	g._physics_process(1.0)
	test("Pause freezes encounter",d.elapsed==stamp)
	press(KEY_ESCAPE)
	press(KEY_BACKSPACE)
	test("Stopped",d.phase=="idle")
	g.free()
	finish()
