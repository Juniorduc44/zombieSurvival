extends "res://tests/play.gd"
const hz=1.0/60
var d
var id
func run():
	await launch()
	d=g.drill
	id=g.s.original(0)
	g.s.act("collect",id,g.s.d.items[id].location)
	g.selected=id
	g.action("equip")
	g.handling.advance(1)
	g.handling.settings().hip=0
	press(KEY_L)
	press(KEY_X)
	await physics_frame
	await begin(3)
	test("Default infected",d.kind=="infected" and d.fight.hp==100)
	test("Re-skinned rig identities",d.enemy.audit().size()==19 and g.body.audit().size()==19)
	wait_attack()
	test("Telegraph at rest",d.fight.stage=="windup" and d.fight.player_hp==100)
	for i in 38:
		d.tick(hz)
	test("Safe until .65 seconds",d.fight.player_hp==100 and d.fight.stage=="windup")
	press(KEY_B)
	for i in 18:
		d.tick(hz)
	var a=g.s.d.events[g.s.last_event].outcome.get("attack",{})
	test("One hit and one real region",d.fight.player_hp==85 and a.get("zone","") in g.body.zones and d.fight.counter==1)
	test("B received at contact",a.get("view")=="B")
	test("No late duplicate",not d.fight.apply_strike(d,"hit","head",Vector3.ZERO))
	press(KEY_B)
	for i in 1150:
		d.tick(hz)
		if d.phase=="collapse":
			break
	test("Lethal hit capped",d.phase=="collapse" and d.fight.player_hp==0 and d.fight.counter==7)
	test("Death blocks new score",not g.use_active())
	for i in 50:
		d.tick(hz)
	test("Returned to bay",d.result=="death" and d.phase=="finished" and g.player.position.z== -5)
	var life=a.get("victim","")
	var old_id=g.s.d.events[g.s.last_event].drill.life
	press(KEY_T)
	test("Fresh life",g.s.context.life!=old_id and g.s.d.player==life and d.fight.player_hp==100 and d.fight.hp==100)
	await begin(3)
	wait_attack()
	for i in 62:
		g.drive(Vector2.RIGHT,false,hz)
		d.tick(hz)
	test("Dodge during wind-up",d.fight.player_hp==100 and d.fight.counter==1 and d.last.contains("EVADED"),d.last)
	for i in 93:
		d.tick(hz)
	test("Exit reach completes",d.result=="complete")
	test("Survivor removed and labelled",not d.npc.visible and d.last.contains("Survived") and d.fight.hp>0)
	press(KEY_N)
	press(KEY_Y)
	press(KEY_4)
	await ready()
	wait_attack()
	for i in 60:
		d.tick(hz)
	test("Physical barrier blocks swing",d.fight.player_hp==100 and d.last.contains("BLOCKED"),d.last)
	d.shield_next=false
	await begin(2)
	var foot=d.enemy.zones.left_lower_leg.b.global_position
	shoot(foot)
	test("First limb hit",d.fight.hp==83.75 and d.speed_scale==1)
	shoot(foot)
	test("Threshold reduces speed once",d.fight.hp==67.5 and d.speed_scale==.65)
	shoot(foot)
	var old=d.npc.position
	for i in 60:
		d.tick(hz)
	test("Measured 1.3 m/s slowed approach",abs(d.npc.position.distance_to(old)-1.3)<.002)
	shoot(d.enemy.zones.head.b.global_position)
	test("Effective damage clamps to HP",d.fight.hp==0 and d.result=="defeat" and d.phase=="collapse" and g.s.d.events[d.fight.final_id].outcome.damage==51.25)
	var previous=g.s.d.items[id].ammo
	test("Cooldown immediately after lethal shot",not g.use_active() and g.s.d.items[id].ammo==previous)
	for i in 50:
		d.tick(hz)
	g.handling.advance(1)
	test("Post-drill fire spends ammo without overkill",g.use_active() and g.s.d.items[id].ammo==previous-1 and d.fight.hp==0 and not g.s.d.events[g.s.last_event].outcome.has("attack"))
	previous-=1
	test("Fallen once",d.phase=="finished" and abs(d.npc.rotation.x)>1)
	await begin(2)
	test("Reset keeps magazine",g.s.d.items[id].ammo==previous)
	shoot(d.enemy.zones.head.b.global_position)
	test("Fresh one shot pistol head hit",d.result=="defeat" and d.fight.hp==0)
	var A=d.Contact.totals(g.s.d,0,"A")
	var B=d.Contact.totals(g.s.d,0,"B")
	var all=d.Contact.totals(g.s.d,0,"All")
	test("A + B received and dealt",A.received==85 and B.received==15 and all.received==100 and all.dealt==200 and all.outgoing==5)
	test("Individual outcomes",all.slowed==1 and all.death==1 and all.defeat==2 and all.evaded==1 and all.shielded==1)
	test("Distinct attack arcs contact distinct regions",all.to_player.size()>=2)
	press(KEY_J)
	test("Readable journal",g.hud.info.text.contains("Received") and g.hud.info.text.contains("Dealt"))
	press(KEY_J)
	press(KEY_F8)
	var z=ZIPReader.new()
	z.open(g.last_export)
	var report=JSON.parse_string(z.read_file("drills.json").get_string_from_utf8())
	test("Report verifies damage and rule settings",report.totals.All.received==100 and report.settings.strike==15)
	z.close()
	g.free()
	finish()

func shoot(p):
	g.handling.advance(1)
	g.handling.kick=0
	g.yaw=0
	g.pitch=0
	g.camera()
	var v=p-g.cam.position
	g.yaw=atan2(-v.x,-v.z)
	g.pitch=atan2(v.y,Vector2(v.x,v.z).length())
	g.camera()
	test("Use pistol",g.use_active(),g.s.error)

func wait_attack():
	for i in 490:
		if d.fight.stage=="windup" or d.phase!="running":
			break
		d.tick(hz)

func begin(i):
	d.start(i)
	await ready()

func ready():
	await physics_frame
	await physics_frame
	for i in 12:
		g.drive(Vector2.ZERO,false,hz)
	for i in 180:
		d.tick(hz)
	await physics_frame
