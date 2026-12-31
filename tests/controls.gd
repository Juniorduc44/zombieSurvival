extends "res://tests/play.gd"
const Score=preload("res://core/scoring.gd")
const Stats=preload("res://core/stats.gd")

func ctrl(location,echo=false):
	var e=InputEventKey.new()
	e.keycode=KEY_CTRL
	e.physical_keycode=KEY_CTRL
	e.location=location
	e.pressed=true
	e.ctrl_pressed=true
	e.echo=echo
	g._input(e)

func drive_frames(dir,frames,fast=false):
	for i in frames:
		g.drive(dir,fast,1.0/60)
	g.camera()
	g.refresh()

func run():
	var old=Store.new()
	var prev=folder+"range_072.bin"
	assert(DirAccess.copy_absolute("res://tests/fixtures/test072.bin",prev)==OK)
	assert(old.open(prev))
	var r=old.original(1)
	var old_hash=FileAccess.get_sha256(prev)
	await launch()
	var s=g.s
	var h=g.handling
	test("0.7.2 fork preserves empty rifle, 48 spare, events",s.path.ends_with(s.BUILD.replace(".","")+".bin") and s.d.active==r and var_to_bytes(s.d)==var_to_bytes(old.d) and s.d.items[r].reserve==48 and s.d.items[r].ammo==0)
	test("No implicit reserve",not h.reload_mag())
	assert(s.act("collect",s.original(16)))
	press(KEY_R)
	test("R buffers reload on initial draw",h.queued and s.d.items[r].ammo==0)
	h.advance(.6)
	test("R launches timed reload after draw",h.loading>0 and not h.queued)
	h.advance(2)
	test("R moves 24 rounds from box",s.d.items[r].ammo==24 and s.Training.available(s.d,1)==48 and s.d.events[s.last_event].type=="reload")
	test("Earlier hits excluded from experimental score",Stats.compute(s.d,0).lifetime.total.scored_hits==0)
	press(KEY_I)
	test("Inventory and prompt agree on Z for storage",g.hud.controls.text.contains("Z   Place") and g.hud.info.text.contains("press Z to place"))
	press(KEY_I)
	press(KEY_ESCAPE)
	test("Controls list R reload and prone",g.hud.info.text.contains("R   Reload") and g.hud.info.text.contains("LEFT CTRL   Prone"))
	press(KEY_ESCAPE)
	press(KEY_Z)
	test("Z requests storage, no accidental reload",s.d.active==r and g.hud.toast.contains("slot") and h.loading==0)
	press(KEY_T)
	test("T no longer supplies ammo",s.Training.available(s.d,1)==48)
	drive_frames(Vector2.ZERO,3)
	press(KEY_J)
	ctrl(KEY_LOCATION_LEFT)
	test("Typing control in menu does not change stance",not g.prone)
	press(KEY_J)
	ctrl(KEY_LOCATION_RIGHT)
	ctrl(KEY_LOCATION_LEFT,true)
	test("Right Ctrl and key-repeat ignored",not g.prone)
	var standing=g.cam.position.y
	ctrl(KEY_LOCATION_LEFT)
	drive_frames(Vector2.ZERO,2)
	test("Left Ctrl puts actual capsule horizontal",g.prone and not g.crouched and absf(g.capsule.basis.y.z)>.99 and g.cam.position.y<standing-.85 and g.rig.torso.rotation.x< -1.3,g.cam.position)
	press(KEY_SPACE)
	test("Cannot jump prone",not g.rising)
	drive_frames(Vector2.UP,82,true)
	test("Slow crawl under bench with shift held",g.player.position.z< -.93 and g.player.position.z> -1.17 and g.movement.crawling>1.0 and g.movement.sprinting==0,g.player.position)
	ctrl(KEY_LOCATION_LEFT)
	press(KEY_C)
	test("Capsule clearance prevents rising through bench",g.prone and not g.crouched)
	drive_frames(Vector2.DOWN,85)
	press(KEY_C)
	test("C moves from prone to crouch",g.crouched and not g.prone and absf(g.capsule.basis.y.y)>.99)
	press(KEY_C)
	test("C returns to standing",not g.crouched and not g.prone)
	ctrl(KEY_LOCATION_LEFT)
	drive_frames(Vector2.ZERO,2)
	g.pitch=0.0
	g.yaw=0
	g.camera()
	g.aiming=true
	g.camera()
	test("Prone firearm can trigger",g.use_active())
	press(KEY_R)
	h.advance(2.0)
	test("Prone reload transfers exactly one round",s.d.items[r].ammo==24 and s.Training.available(s.d,1)==47)
	ctrl(KEY_LOCATION_LEFT)
	drive_frames(Vector2.ZERO,2)
	g.aiming=false
	look_at_point(g.room.targets.lane3)
	var fired=g.use_active()
	var o=s.d.events[s.last_event].outcome
	test("Shot displays distinct DMG and projected XP",fired and o.damage==32 and o.has("xp_preview") and g.hud.toast.contains("XP preview") and g.hud.toast.contains("DMG"),g.hud.toast)
	press(KEY_J)
	var stats=Stats.compute(s.d,g.recorder.start_seq)
	var result=stats.session.total
	test("Journal reports crawling, XP and scoped totals",g.hud.info.text.contains("XP PREVIEW") and result.preview_total>10 and result.preview_total==stats.session.instances[r].preview_total and result.prone_entries==2 and result.crawling>2 and result.sprinting==0)
	test("Lifetime preview excludes pre-upgrade history",stats.lifetime.total.preview_total==result.preview_total)
	press(KEY_J)
	g.free()
	await launch()
	test("History retained after reopen, no change to older save",FileAccess.get_sha256(prev)==old_hash and Stats.compute(g.s.d,g.recorder.start_seq).lifetime.total.preview_total==result.preview_total and Stats.compute(g.s.d,g.recorder.start_seq).session.total.preview_total==0)
	g.free()
	test("100 m body +10 percent, head +100 percent",Score.preview("abdomen",100).total==11 and Score.preview("head",100).total==20)
	test("Tenfold is on bonus only",Score.preview("head",0).total==10 and Score.preview("head",25).total==12.5 and Score.preview("left_hand",25).total==10.25)
	test("No area bonus or invalid range",Score.preview("area",20).is_empty() and Score.preview("head",-1).is_empty())
	test("Optional 20 percent skill increases distance portion only",is_equal_approx(Score.preview("head",100,20).total,22.0))
	var life=Score.new()
	test("Damage attribution validates positive unique events",life.credit_damage("1","A",30) and not life.credit_damage("1","A",30) and not life.credit_damage("2","C",0) and life.credit_damage("3","A",16) and life.credit_damage("4","B",54))
	test("Uninvolved player cannot claim finish",life.finish("C").is_empty())
	var awards=life.finish("B")
	test("Only finisher gets kill and contributor gets one assist",awards.size()==2 and awards.B.role=="kill" and awards.B.xp==50 and awards.A.role=="assist" and awards.A.xp==20)
	test("Settled kill cannot pay out again",life.finish("B").is_empty() and not life.credit_damage("5","D",10))
	test("Skill and supported equipment bonuses stack with ceiling",is_equal_approx(Score.simulated_spread(1,15,25,true),.6) and is_equal_approx(Score.simulated_spread(1,15,25,false),.85) and is_equal_approx(Score.simulated_spread(1,70,50,true),.25))
	finish()
