extends "res://tests/play.gd"
const dt=1.0/60
func click():
	var button=InputEventMouseButton.new()
	button.button_index=MOUSE_BUTTON_LEFT
	button.pressed=true
	g._input(button)
	button.pressed=false
	g._input(button)
func run():
	await launch()
	var s=g.s
	var d=g.drill
	var r=g.recorder
	var pistol=s.original(0)
	var blade=s.original(3)
	for id in [pistol,blade]:
		s.act("collect",id)
	s.act("equip",pistol)
	for i in 12:
		s.act("use",pistol,[])
	g.refresh()
	press(KEY_L)
	await physics_frame
	press(KEY_E)
	test("Fresh depot stock without pickups",s.Training.available(s.d,0)==72 and s.Training.available(s.d,1)==144 and s.Training.available(s.d,2)==36 and s.d.stats.pickups==2)
	test("Manual reload still needed",s.d.items[pistol].ammo==0)
	var seq=s.d.seq
	press(KEY_E)
	test("Full crate no credit",s.d.seq==seq)
	press(KEY_R)
	g.handling.advance(1)
	g.handling.advance(2)
	test("Queued reload consumes twelve",s.d.items[pistol].ammo==12 and s.Training.available(s.d,0)==60 and r.pending.is_empty())
	press(KEY_E)
	test("Only missing rounds",s.d.events[s.last_event].outcome.get("added")==[12,0,0])
	press(KEY_L)
	g.place_player(Vector3(-5,0,2.35))
	s.act("use",pistol,[])
	press(KEY_R)
	g.handling.advance(2)
	press(KEY_E)
	test("Range top up",s.Training.available(s.d,0)==72 and s.d.events[s.last_event].scene=="range")
	press(KEY_L)
	g.selected=blade
	g.action("equip")
	g.handling.advance(1)
	d.start(0)
	g.handling.advance(1)
	click()
	var practice=s.d.events[s.last_event]
	test("Countdown swing without drill credit",practice.type=="use" and not practice.has("drill") and practice.outcome.reason=="Free practice" and d.fight.hp==100)
	g.handling.advance(1)
	g.player.position=Vector3(9,0,-18)
	g.player.force_update_transform()
	await physics_frame
	await physics_frame
	for i in 210:
		d.tick(dt)
	test("Crossing stops to engage",d.intercepted and d.phase=="running" and d.fight.stage=="windup")
	look_at_point(d.enemy.zones.upper_torso.b.global_position)
	var prev=r.counts.duplicate()
	click()
	g.handling.advance(.136)
	click()
	test("One real strike and one cooldown",d.fight.hp<100 and r.recent[0].reason=="cooldown",r.recent.slice(0,2))
	d.end("complete")
	for i in 3:
		g.handling.advance(.51)
		click()
	test("Five attempts, one hit, one cooldown, three practice swings",r.counts.intent-prev.intent==5 and r.counts.executed-prev.executed==4 and r.counts.rejected-prev.rejected==1 and r.recent[0].reason=="Free practice" and g.handling.swing>0)
	press(KEY_F7)
	test("Recent reasons visible",g.hud.info.text.contains("Free practice"))
	press(KEY_F7)
	d.start(0)
	g.player.position=Vector3(9,0,-18)
	g.player.force_update_transform()
	await physics_frame
	await physics_frame
	for i in 210:
		d.tick(dt)
	for j in 2:
		g.handling.advance(.51)
		look_at_point(d.enemy.zones.upper_torso.b.global_position)
		click()
		for k in 30:
			d.tick(dt)
	test("Continued melee registers multiple contacts",d.fight.hp<65,d.fight.hp)
	press(KEY_BACKSPACE)
	press(KEY_F8)
	var zip=ZIPReader.new()
	zip.open(g.last_export)
	var report=JSON.parse_string(zip.read_file("interactions.json").get_string_from_utf8())
	test("Intent reconciliation",report.reconciled and report.pending.is_empty() and report.counts.dropped==0)
	zip.close()
	g.free()
	finish()
