extends "res://tests/play.gd"
const dt=1.0/60

func run():
	await launch()
	var d=g.drill
	var grenade=g.s.original(6)
	g.s.act("collect",grenade)
	g.s.act("equip",grenade)
	g.refresh()
	press(KEY_L)
	await physics_frame
	await physics_frame
	g.request_drill(4)
	for i in 185:d.tick(dt)
	g.handling.advance(2)
	g.drive(Vector2.ZERO,false,dt)
	g.yaw=0
	g.pitch=.15
	g.camera()
	var endpoint=g.handling.arc().points.back()
	test("Open throw committed",g.use_active())
	var attack=g.s.d.events[g.s.last_event].outcome.attack
	test("Blast matches guide even without impact",attack.position.is_equal_approx(endpoint),[attack.position,endpoint])
	var m=d.mind
	test("Sound originates at burst",m.audio_pos.is_equal_approx(endpoint),[m.audio_pos,endpoint])
	g.player.position.x+=1
	g.drive(Vector2.ZERO,false,dt)
	m.sense(d,dt)
	test("Investigation stays at burst",m.memory.distance_to(Vector3(endpoint.x,0,endpoint.z))<.01 and not m.seen,m.memory)
	test("Cooldown cannot emit a second cue",not g.use_active() and g.recorder.recent[0].status=="rejected" and m.audio_pos==endpoint)
	g.player.position=Vector3(19,0,-30)
	g.drive(Vector2.ZERO,false,dt)
	var screen=g.room.solid(g.yard,Vector3(19,1.2,-35),Vector3(.65,2.4,.12),"223344")
	await physics_frame
	await physics_frame
	var watcher=d.Awareness.new()
	watcher.sense(d,dt)
	test("Only a shadow prompts investigation",not watcher.seen and watcher.stimulus=="shadow" and watcher.state=="suspicious" and watcher.memory.distance_to(g.player.position)>.4,watcher.state)
	for i in 65:watcher.sense(d,dt)
	test("Shadow alone cannot confirm a target",not watcher.ever_alerted and watcher.alert==0 and not watcher.seen)
	g.depot.sun.hide()
	test("No sunlight produces no shadow",watcher.shadow_point(d)==null)
	g.depot.sun.show()
	g.player.position.z=-21
	g.drive(Vector2.ZERO,false,dt)
	watcher.sense(d,dt)
	test("Beyond standing range no shadow cue",watcher.shadow_point(d)==null and watcher.blind>0)
	g.player.position.z=-30
	g.drive(Vector2.ZERO,false,dt)
	screen.scale.x=6
	await physics_frame
	await physics_frame
	watcher.sense(d,dt)
	test("Obstructed shadow stays hidden",watcher.shadow_point(d)==null)
	var radius=g.handling.settings().radius
	var head=d.enemy.zones.head.b.global_position
	var foot=d.enemy.zones.left_foot.b.global_position
	var leg=d.blast_contact(foot+Vector3(0,-foot.y,2),{"normal":Vector3.UP},radius)
	var near=d.blast_contact(head+Vector3.FORWARD*.8,{},radius)
	test("Nearby head splash lethal",near.get("zone")=="head" and d.Contact.blast_damage(near)==100,near)
	test("Foot splash damages leg",d.Contact.side(leg.get("zone",""))!="" and d.Contact.blast_damage(leg)>25 and d.Contact.blast_damage(leg)<95,leg)
	var edge=d.blast_contact(foot+Vector3(0,-foot.y,4.35),{"normal":Vector3.UP},radius)
	test("Foot inside fringe takes reduced damage",d.Contact.side(edge.get("zone",""))!="" and d.Contact.blast_damage(edge)<10,edge)
	test("Outside all regions misses",d.blast_contact(foot+Vector3.BACK*4.9,{},radius).is_empty())
	screen.position.z=-38
	await physics_frame
	await physics_frame
	test("Solid cover absorbs blast",d.blast_contact(head+Vector3.BACK*3,{},radius).is_empty())
	screen.free()
	await physics_frame
	g.player.position=Vector3(19,0,-25)
	g.crouched=true
	g.drive(Vector2.ZERO,false,dt)
	var fresh=d.Awareness.new()
	fresh.sense(d,dt)
	test("Shadow cannot bypass crouch in open lane",fresh.state=="quiet")
	g.crouched=false
	g.player.position=Vector3(19,0,-34)
	g.drive(Vector2.ZERO,false,dt)
	g.handling.advance(2)
	g.orbiting=true
	g.yaw=0
	g.pitch=0
	g.camera()
	var direct=g.handling.arc().hit
	test("Aim intersects infected",direct and direct.collider.has_meta("zone"))
	test("Direct throw commits",g.use_active(),g.s.error)
	test("Direct hit defeats full HP infected",d.fight.hp==0 and d.result=="defeat",d.fight.hp)
	var totals=d.Contact.totals(g.s.d,0,"All")
	test("Single damage credit and kill",totals.dealt==100 and totals.defeat==1 and totals.hits==1,totals.dealt)
	press(KEY_F8)
	var zip=ZIPReader.new()
	zip.open(g.last_export)
	var report=JSON.parse_string(zip.read_file("drills.json").get_string_from_utf8())
	var trace=zip.read_file("session.jsonl").get_string_from_utf8()
	zip.close()
	test("Blast and cue recorded in export",report.totals.All.dealt==100 and trace.contains('"action":"sound"') and trace.contains(attack.id))
	press(KEY_T)
	for i in 185:d.tick(dt)
	g.player.position=Vector3(19,0,-34)
	g.drive(Vector2.ZERO,false,dt)
	g.orbiting=true
	g.yaw=0
	g.pitch=-atan(g.eye_height()/4.0)
	g.camera()
	g.handling.advance(2)
	test("Ground burst commits",g.use_active(),g.s.error)
	var splash=g.s.d.events[g.s.last_event].outcome.attack
	test("Splash applies a single leg injury",splash.new_slow and d.speed_scale<1 and d.fight.hp>0 and d.fight.hp<75,[splash.zone,d.fight.hp])
	test("Attack requests reconciled",g.recorder.pending.is_empty() and g.recorder.counts.unmatched==0)
	press(KEY_BACKSPACE)
	g.free()
	finish()
