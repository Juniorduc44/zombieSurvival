extends "res://tests/play.gd"
const hz=1.0/60
var d

func begin(n):
	d.start(n)
	for i in 179:
		d.tick(hz)
	test("Countdown keeps targets inactive",d.phase=="countdown" and g.s.live=="")
	d.tick(hz)
	test("Live "+d.ROUTES[n][0],d.phase=="running" and g.s.live==d.kind)

func probe(body):
	var ok=body.audit()
	for zone in preload("res://core/anatomy.gd").parts():
		test("Physics probe %d %s"%[body.layer,zone],zone in ok)

func run():
	await launch()
	d=g.drill
	var id=g.s.original(0)
	g.s.act("collect",id,g.s.d.items[id].location)
	g.selected=id
	g.action("equip")
	g.handling.advance(1)
	g.handling.settings().hip=0.0
	press(KEY_L)
	await physics_frame
	g.drive(Vector2.ZERO,false,hz)
	press(KEY_N)
	press(KEY_M)
	test("Selector",g.hud.page=="drills")
	press(KEY_1)
	for i in 180:
		d.tick(hz)
	await physics_frame
	probe(g.body)
	probe(d.enemy)
	var head=g.body.zones.head.b.global_position
	var z=g.s.d.seq
	var hand=d.npc.to_local(d.enemy.zones.left_hand.b.global_position)
	var foot=d.npc.to_local(d.enemy.zones.right_foot.b.global_position)
	for i in 16:
		d.tick(hz)
	test("Hand and foot follow stride",hand.distance_to(d.npc.to_local(d.enemy.zones.left_hand.b.global_position))>.20 and foot.distance_to(d.npc.to_local(d.enemy.zones.right_foot.b.global_position))>.3 and d.enemy.audit().size()==19)
	test("Left and right belong to actor",d.npc.to_local(d.enemy.zones.left_foot.b.global_position).x<0)
	press(KEY_X)
	g.drive(Vector2.ZERO,false,hz)
	test("FPS hidden body still queryable",not g.actor.visible and g.body.audit().size()==19)
	for i in 8:
		g.drive(Vector2.ZERO,false,hz)
	g.stance(false,true)
	g.drive(Vector2.ZERO,false,hz)
	test("Crouch and lower leg fit",g.crouched and g.body.audit().size()==19 and g.body.zones.left_lower_leg.cs.shape.size.y<.25)
	g.stance(true,false)
	g.drive(Vector2.ZERO,false,hz)
	test("Prone clears old head",g.prone and g.ray(head+Vector3.BACK,head+Vector3.FORWARD,16).is_empty() and g.body.zones.head.b.global_position.y<.55 and g.body.audit().size()==19)
	g.stance(false,false)
	g.drive(Vector2.ZERO,false,hz)
	test("Probes produce no stats",g.s.d.seq==z)
	g.jump()
	g.orient(1.0)
	g.drive(Vector2.UP,true,hz)
	test("Jump and turn",g.body.audit().size()==19 and g.body.zones.head.b.global_position.y>head.y)
	press(KEY_O)
	press(KEY_U)
	test("Toggle volumes and guides",d.debug and not is_instance_valid(d.guide))
	press(KEY_ESCAPE)
	var pos=d.npc.position
	g._physics_process(hz)
	test("Pause freezes drill",pos==d.npc.position)
	press(KEY_BACKSPACE)
	test("Return to safety",d.phase=="idle" and g.s.live=="" and g.player.position.z== -5)
	begin(1)
	for i in 280:
		d.tick(hz)
	var aim=d.enemy.zones.upper_torso.b.global_position
	look(aim)
	test("Covered target behind solid vehicle",g.ray(g.cam.position,aim,33).collider.collision_layer==1)
	test("Physical blocked shot spent",g.use_active() and not g.s.d.events[g.s.last_event].outcome.hit and g.s.d.events[g.s.last_event].outcome.attack.result=="blocked")
	for i in 212:
		d.tick(hz)
	g.handling.advance(1)
	look(d.enemy.zones.upper_torso.b.global_position)
	test("Registry accepts moving contact",g.use_active() and g.s.d.events[g.s.last_event].outcome.hit and g.s.d.events[g.s.last_event].outcome.contacts[0].target==d.kind,g.s.error)
	test("No phantom damage on fixed targets",g.s.d.damage.values().all(func(n): return n==0))
	test("No repeated request",not g.use_active(g.s.last_event))
	begin(0)
	g.player.position=Vector3(9,0,-18)
	g.player.force_update_transform()
	await physics_frame
	await physics_frame
	for i in 60:
		d.tick(hz)
	test("Obstructed path stops",d.result=="obstruction")
	g.player.position=Vector3(24,0,-10)
	g.player.force_update_transform()
	await physics_frame
	await physics_frame
	for fps in [30,60,120]:
		for n in 4:
			begin(n)
			var frames=0
			var ticks=0
			while d.phase=="running" and ticks<3000:
				frames+=1
				while ticks*fps<frames*60:
					d.tick(hz)
					ticks+=1
			var meters=d.ROUTES[n][1].distance_to(d.ROUTES[n][2])*(2 if n==0 else 1)
			test("%d Hz frame schedule, %s distance & time"%[fps,d.ROUTES[n][0]],d.result=="complete" and abs(d.distance-meters)<.01 and abs(d.elapsed-meters/d.ROUTES[n][3])<.04,[d.result,d.elapsed,d.distance])
	press(KEY_T)
	test("Repeat issues new life",d.phase=="countdown")
	press(KEY_J)
	press(KEY_Y)
	test("Range filter excludes drills",g.hud.journal.session.total.uses==0)
	press(KEY_Y)
	test("Trainer filter isolates shots",g.hud.journal.session.total.uses==2)
	press(KEY_J)
	press(KEY_F8)
	var zip=ZIPReader.new()
	zip.open(g.last_export)
	var data=JSON.parse_string(zip.read_file("drills.json").get_string_from_utf8())
	zip.close()
	test("Report includes routes, probes and events",data.events.size()>20 and data.probe.player.size()==19 and data.probe.opponent.size()==19 and data.routes.size()==5)
	g.free()
	finish()

func look(p):
	g.handling.kick=0
	g.yaw=0
	g.pitch=0
	g.camera()
	var v=p-g.cam.position
	g.yaw=atan2(-v.x,-v.z)
	g.pitch=atan2(v.y,Vector2(v.x,v.z).length())
	g.camera()
