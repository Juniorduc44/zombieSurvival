extends "res://tests/play.gd"
const dt=1.0/60
func run():
	await launch()
	var d=g.drill
	test("Range rejects depot drill",not g.request_drill(4) and g.recorder.recent[0].status=="rejected")
	var pistol=g.s.original(0)
	g.s.act("collect",pistol)
	g.s.act("equip",pistol)
	g.refresh()
	press(KEY_L)
	press(KEY_N)
	press(KEY_5)
	await physics_frame
	await physics_frame
	test("Fifth route and countdown",d.phase=="countdown" and d.index==4 and d.mind!=null)
	for i in 181:
		d.tick(dt)
	var m=d.mind
	m.following=false # Isolate stationary sensing. Moving search is tested in pursuit.gd.
	test("Start outside sight",not m.seen and m.state=="quiet")
	g.player.position=Vector3(19,0,-25)
	test("Open lane",m.sight(d))
	g.crouched=true
	test("Crouch below detection",not m.sight(d))
	g.crouched=false
	g.prone=true
	g.player.position.z=-29
	test("Prone below detection",not m.sight(d))
	g.prone=false
	g.player.position=Vector3(19,0,-43)
	test("Behind observer",not m.sight(d))
	g.player.position=Vector3(26,0,-25)
	test("Ambulance blocks sight",not m.sight(d))
	g.player.position=Vector3(19,0,-30)
	m.foot(d,0,"sprinting")
	m.foot(d,.76,"walking")
	test("Silence at ten metres",m.hearing_delay==0)
	m.foot(d,.76,"sprinting")
	m.sense(d,dt)
	test("Sprint arouses suspicion",m.state=="suspicious" and m.stimulus=="sprinting")
	for i in 38:
		m.sense(d,dt)
	test("Confirmed sight",m.state=="alert" and m.memory.z== -30)
	g.player.position=Vector3(26,0,-25)
	for i in 40:
		m.sense(d,dt)
	test("No tracking behind cover",m.state=="search" and m.memory.x==19)
	for i in 280:
		m.sense(d,dt)
	test("Search expires",m.state=="quiet")
	g.handling.advance(2)
	g.camera()
	press(KEY_B)
	test("Gunshot executes",g.use_active())
	m.sense(d,dt)
	test("Gunshot behind cover",m.state=="alert" and m.last_detection=="Pistol",m.state)
	var service=d.Contact
	var a=service.totals(g.s.d,0,"A")
	var b=service.totals(g.s.d,0,"B")
	var all=service.totals(g.s.d,0,"All")
	test("A+B awareness",a.alerts==1 and b.alerts==1 and all.alerts==2 and all.escapes==1)
	press(KEY_BACKSPACE)
	test("Exit cleans up",d.mind==null and g.recorder.pending.is_empty())
	g.free()
	finish()
