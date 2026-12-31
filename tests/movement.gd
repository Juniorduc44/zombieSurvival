extends "res://tests/play.gd"
const Stats=preload("res://core/stats.gd")
const Directions=preload("res://core/directions.gd")
const HZ=1.0/60.0

func walk(v,n,sprint=false):
	for i in n:
		g.drive(v,sprint,HZ)

func reset_pos(angle=0.0):
	g.player.position=Vector3(0,0,-18)
	g.orient(angle)
	walk(Vector2.ZERO,3)

func total():
	assert(g.checkpoint())
	return Stats.compute(g.s.d,g.recorder.start_seq).session.total

func ctrl():
	var e=InputEventKey.new()
	e.keycode=KEY_CTRL
	e.location=KEY_LOCATION_LEFT
	e.pressed=true
	e.ctrl_pressed=true
	g._input(e)

func run():
	var old=Store.new()
	assert(old.open(folder+"range_073.bin"))
	var rifle=old.original(1)
	assert(old.act("collect",rifle) and old.act("equip",rifle))
	assert(old.act("move","",1.5))
	var hash_before=FileAccess.get_sha256(old.path)
	await launch()
	var s=g.s
	reset_pos()
	var stats=Stats.compute(s.d,g.recorder.start_seq)
	test("Legacy counts remain separate",stats.lifetime.total.steps==2 and stats.lifetime.total.unclassified_steps==2 and stats.session.total.steps==0)
	var inputs=[Vector2.UP,Vector2(1,-1),Vector2.RIGHT,Vector2(1,1),Vector2.DOWN,Vector2(-1,1),Vector2.LEFT,Vector2(-1,-1)]
	for i in 8:
		reset_pos(i*.41)
		walk(inputs[i],22 if inputs[i].y>0 else 17)
		var t=total()
		var row=t.directions[Directions.NAMES[i]]
		test("Player-relative "+Directions.NAMES[i]+" after turning",row.steps==1 and row.walking.steps==1 and row.starts==1 and absf(row.meters-(.78467 if inputs[i].y>0 else .77067))<.002 and t.steps==i+1,[row.steps,row.meters])
	var m=total()
	test("Diagonal pace normalized, no extra steps",absf(m.meters-(5*.77067+3*.78467))<.003 and m.steps==8 and Directions.subtotal(m.directions,Directions.NAMES).steps==8)
	reset_pos()
	walk(Vector2.DOWN,12,true)
	g.checkpoint()
	walk(Vector2.DOWN,14,true)
	m=total()
	var back=m.directions.backward
	test("Backward sprint spans checkpoints without phantom start",back.sprinting.starts==1 and back.sprinting.steps==1 and absf(back.sprinting.meters-1.15917)<.001 and absf(back.sprinting.seconds-26.0/60)<.0001)
	walk(Vector2.ZERO,3)
	walk(Vector2.DOWN,12,true)
	test("Stopping then restarting counts distinct sprint",total().directions.backward.sprinting.starts==2)
	var before=total()
	g.player.position=Vector3(-6.64,0,-18)
	walk(Vector2.LEFT,10)
	walk(Vector2.ZERO,1)
	before=total()
	walk(Vector2.LEFT,90,true)
	m=total()
	test("Holding into a wall gives no travel or steps",absf(m.meters-before.meters)<.00001 and m.steps==before.steps,[m.meters-before.meters,m.steps-before.steps])
	before=m
	walk(Vector2(-1,-1),32)
	m=total()
	var advance=m.directions.forward.meters-before.directions.forward.meters
	test("Wall slide credits physical direction only",advance>.9 and is_equal_approx(m.directions.forward_left.meters,before.directions.forward_left.meters) and is_equal_approx(m.directions.left.meters,before.directions.left.meters),advance)
	reset_pos()
	before=total()
	for j in 60:
		g.orient(j*.1)
		walk(Vector2.ZERO,1)
	test("Turning and relocation awards zero",is_equal_approx(total().meters,before.meters) and total().steps==before.steps)
	reset_pos()
	press(KEY_C)
	walk(Vector2(-1,1),60,true)
	press(KEY_C)
	m=total()
	var crouch=m.directions.backward_left.crouching
	test("Crouch-diagonal counts grounded steps without sprint",crouch.steps>=1 and absf(crouch.meters-1.32)<.002 and m.directions.backward_left.sprinting.steps==0,crouch.steps)
	reset_pos()
	before=total()
	ctrl()
	walk(Vector2.RIGHT,40)
	g.checkpoint()
	walk(Vector2.RIGHT,30)
	ctrl()
	m=total()
	test("Crawl distance and strokes, zero footsteps",m.steps==before.steps and m.crawl_strokes==1 and m.directions.right.crawling.strokes==1 and m.directions.right.crawling.steps==0 and m.directions.right.crawling.meters>.90)
	reset_pos()
	before=total()
	press(KEY_SPACE)
	walk(Vector2.ZERO,60)
	m=total()
	test("Vertical jump earns airtime without distance",m.air_seconds>.5 and m.air_seconds<.9 and m.tracked_jumps==1 and m.steps==before.steps and is_equal_approx(m.meters,before.meters),m.air_seconds)
	before=m
	press(KEY_SPACE)
	walk(Vector2(1,1),28,true)
	walk(Vector2.ZERO,35)
	m=total()
	test("Airborne diagonal sprint earns no steps",m.directions.backward_right.air.meters>1 and m.steps==before.steps and m.air_seconds>1.0 and m.tracked_jumps==2)
	var family=Directions.subtotal(m.directions,Directions.NAMES)
	test("All directions reconcile with actual total",absf(family.meters-m.meters)<.0001 and family.steps==m.steps and family.strokes==m.crawl_strokes and family.air.steps==0 and family.crawling.steps==0,[family.meters,m.steps])
	var candidate=g.BLANK.duplicate()
	candidate.directions={"right":Directions.row()}
	candidate.directions.right.steps=10
	candidate.directions.right.air.steps=10
	test("Invented steps refused at commit",not s.act("move","",candidate))
	press(KEY_K)
	test("K shows eight directions and separate crawl and air",g.hud.page=="travel" and g.hud.info.text.contains("Backward Right") and g.hud.info.text.contains("CRAWL AND AIR"))
	press(KEY_DOWN)
	press(KEY_DOWN)
	var eye=g.hud.journal.session
	test("Model and individual records agree with journal",g.hud.title.text.contains("MODEL") and eye.models[s.d.items[rifle].model].directions==m.directions and eye.instances[rifle].directions==m.directions)
	press(KEY_K)
	press(KEY_F8)
	var z=ZIPReader.new()
	assert(z.open(g.last_export)==OK)
	var csv=z.read_file("movement.csv").get_string_from_utf8()
	test("Readable CSV captures movement modes and direction",csv.contains("session,total,all,backward,sprinting,") and csv.contains("lifetime,instances,"+rifle+",right,crawling,") and csv.contains("session,total,all,backward_right,air,"))
	z.close()
	var carry=g.travel.carry
	var crawl_carry=g.travel.crawl_carry
	var legacy=s.d.stats.steps
	g.free()
	await launch()
	stats=Stats.compute(g.s.d,g.recorder.start_seq)
	test("Step fractions persist and earlier profile intact",absf(g.travel.carry-carry)<.00001 and absf(g.travel.crawl_carry-crawl_carry)<.00001 and FileAccess.get_sha256(old.path)==hash_before)
	test("Reopen preserves lifetime directions and resets session",stats.session.total.steps==0 and stats.lifetime.total.directions==m.directions and stats.lifetime.total.steps==legacy and legacy==m.steps+2)
	g.free()
	finish()
