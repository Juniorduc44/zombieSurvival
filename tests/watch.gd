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
	g.drive(Vector2.ZERO,false,dt)
	test("Open lane",m.sight(d))
	var probe=d.Awareness.new()
	probe.seen=probe.sight(d)
	g.crouched=true
	g.drive(Vector2.ZERO,false,dt)
	test("Crouching preserves contact",probe.sight(d))
	g.crouched=false
	g.prone=true
	g.drive(Vector2.ZERO,false,dt)
	test("Going prone preserves contact",probe.sight(d))
	g.player.position.z=-20
	g.drive(Vector2.ZERO,false,dt)
	test("Open retreat beyond standing range",probe.sight(d))
	g.player.position=Vector3(19,0,-25)
	g.prone=false
	g.crouched=true
	g.drive(Vector2.ZERO,false,dt)
	test("New crouched target outside range",not m.sight(d))
	g.player.position.z=-27.01
	g.drive(Vector2.RIGHT,false,dt)
	test("Moving crouch at thirteen metres",m.sight(d) and m.reach==13)
	g.crouched=false
	g.prone=true
	g.player.position.z=-29
	g.drive(Vector2.ZERO,false,dt)
	test("Prone beyond daylight limit",not m.sight(d))
	g.player.position.z=-29.7
	g.drive(Vector2.ZERO,false,dt)
	test("Sunlit prone inside 10.4 m",m.sight(d))
	g.drive(Vector2.RIGHT,false,dt)
	test("Sunlit crawl uses eighty percent of crouch range",m.sight(d) and is_equal_approx(m.reach,13*.8))
	g.player.position.z=-29.5
	g.drive(Vector2.RIGHT,false,dt)
	test("Sunlit crawl outside 10.4 m",not m.sight(d))
	g.player.position=Vector3(17,0,-31)
	g.drive(Vector2.ZERO,false,dt)
	test("Still prone in building shade",not m.sight(d) and m.reach==8,m.reach)
	g.drive(Vector2.RIGHT,false,dt)
	test("Moving prone in daylight shade",m.sight(d) and is_equal_approx(m.reach,10.4),m.reach)
	g.depot.sun.hide()
	test("Dark crawl keeps short range",not m.sight(d) and m.reach==8)
	g.player.position=Vector3(19,0,-32.1)
	g.drive(Vector2.RIGHT,false,dt)
	test("Dark crawl visible inside eight metres",m.sight(d))
	g.depot.sun.show()
	g.prone=false
	g.player.position=Vector3(19,0,-43)
	g.drive(Vector2.ZERO,false,dt)
	test("Behind observer",not m.sight(d))
	g.player.position=Vector3(26,0,-25)
	g.drive(Vector2.ZERO,false,dt)
	test("Ambulance blocks sight",not m.sight(d))
	g.player.position.x=21.7
	g.drive(Vector2.ZERO,false,dt)
	var eye=d.npc.position+Vector3.UP*1.58
	test("Exposed limb beside ambulance",not g.ray(eye,g.player.position+Vector3.UP*g.eye_height(),1).is_empty() and m.sight(d),m.exposed)
	g.player.position=Vector3(19,0,-30)
	g.drive(Vector2.ZERO,false,dt)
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
	g.drive(Vector2.ZERO,false,dt)
	for i in 40:
		m.sense(d,dt)
	test("Close cover holds contact without tracking",m.seen and m.exposed=="" and m.state=="alert" and m.memory.x==19)
	g.player.position=Vector3(28,0,-21)
	g.drive(Vector2.ZERO,false,dt)
	for i in 40:
		m.sense(d,dt)
	test("Distance plus full cover breaks contact",not m.seen and m.state=="search" and m.memory.x==19)
	g.player.position=Vector3(19,0,-21)
	g.drive(Vector2.ZERO,false,dt)
	m.sense(d,dt)
	test("Distant emergence does not reacquire",not m.seen)
	g.player.position=Vector3(19,0,-22.1)
	g.drive(Vector2.ZERO,false,dt)
	test("Reacquire inside normal range",m.sight(d))
	g.player.position=Vector3(28,0,-21)
	g.drive(Vector2.ZERO,false,dt)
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
