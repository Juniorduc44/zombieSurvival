extends "res://tests/play.gd"
const dt=1.0/60
func run():
	await launch()
	var d=g.drill
	var id=g.s.original(3)
	g.s.act("collect",id)
	g.s.act("equip",id)
	g.handling.advance(1)
	g.refresh()
	press(KEY_L)
	await physics_frame
	await physics_frame
	press(KEY_N)
	press(KEY_5)
	for i in 210:d.tick(dt)
	g.player.position=Vector3(19,0,-36)
	g.player.force_update_transform()
	g.drive(Vector2.ZERO,false,dt)
	await physics_frame
	await physics_frame
	for i in 300:
		d.tick(dt)
		if d.fight.stage=="windup":break
	test("Hunt telegraphs",d.fight.stage=="windup")
	var life=g.s.context.life
	for i in 72:
		g.drive(Vector2.RIGHT,false,dt)
		d.tick(dt)
	test("Sidestep avoids first attack",d.fight.player_hp==100 and d.fight.counter==1)
	press(KEY_B)
	for i in 330:
		d.tick(dt)
		if d.fight.counter>=2:break
	test("Same opponent turns and lands a second strike",d.phase=="running" and g.s.context.life==life and d.fight.player_hp==85,[d.fight.stage,d.fight.player_hp,d.npc.position,g.player.position])
	g.checkpoint()
	var a=d.Contact.totals(g.s.d,0,"A")
	var b=d.Contact.totals(g.s.d,0,"B")
	var t=d.Contact.totals(g.s.d,0,"All")
	test("Pursuit A+B",a.chase>0 and b.chase>0 and t.hidden>0 and absf(a.chase+b.chase-t.chase)<.001 and absf(a.chased_m+b.chased_m-t.chased_m)<.001)
	press(KEY_B)
	for i in 4:
		if d.phase!="running":break
		g.handling.advance(.51)
		look_at_point(d.enemy.zones.upper_torso.b.global_position)
		g.use_active()
		for j in 30:d.tick(dt)
	test("Knife kill ends Hunt and identifies attacker",d.result=="defeat" and d.fight.hp==0 and d.fight.last_source==g.s.d.player,[d.fight.hp,d.last])
	for i in 50:d.tick(dt)
	test("Opponent falls",d.phase=="finished" and absf(d.npc.rotation.x)>1)
	press(KEY_F8)
	var zip=ZIPReader.new()
	zip.open(g.last_export)
	var report=JSON.parse_string(zip.read_file("drills.json").get_string_from_utf8())
	test("Export includes one defeat and real distance",report.totals.All.defeat==1 and report.totals.All.chased_m>2)
	zip.close()
	for i in 310:d.tick(dt)
	test("Auto retry after win",d.phase=="countdown" and g.s.context.get("life")!=life and d.fight.hp==100)
	press(KEY_T)
	for i in 181:d.tick(dt)
	g.player.position=Vector3(19,0,-39.18)
	g.player.force_update_transform()
	g.drive(Vector2.ZERO,false,dt)
	await physics_frame
	await physics_frame
	for i in 1300:
		d.tick(dt)
		if d.result=="death":break
	test("Lethal incoming hit",d.result=="death" and d.fight.player_hp==0)
	for i in 356:d.tick(dt)
	test("Auto retry after death",d.phase=="countdown" and d.fight.player_hp==100)
	press(KEY_BACKSPACE)
	for i in 400:d.tick(dt)
	test("Exit stops repeats and reconciles requests",d.phase=="idle" and g.recorder.report_inputs().reconciled)
	g.free()
	finish()
