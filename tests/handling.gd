extends "res://tests/play.gd"
func mouse(pressed):
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=pressed
	g._input(e)

func tick(seconds):
	var h=g.handling
	h.advance(seconds)
	g.camera()
	h.trigger()
	g.refresh()

func run():
	await launch()
	var h=g.handling
	var s=g.s
	var rifle=s.original(1)
	var pistol=s.original(0)
	for i in [14,16,0,3,6,1]:
		visit(i)
		press(KEY_E)
	test("Draw blocks premature use",h.draw>0 and not g.use_active() and s.d.items[rifle].ammo==24)
	tick(1)
	g.player.position=Vector3.ZERO
	look_at_point(g.room.targets.lane3)
	mouse(true)
	test("Firing feedback and delay",s.d.items[rifle].ammo==23 and h.kick>0 and h.cooldown>0 and h.fx.transient.size()==2 and h.fx.marks.size()==1 and h.fx.light.light_energy>0)
	tick(.04)
	test("No fire above cadence",s.d.items[rifle].ammo==23)
	tick(.09)
	tick(.13)
	mouse(false)
	tick(1)
	test("Hold auto, release stops, kick settles",s.d.items[rifle].ammo==21 and h.kick==0 and not h.held)
	press(KEY_V)
	mouse(true)
	tick(.4)
	tick(.3)
	mouse(false)
	test("Semi fires once on held trigger",s.d.items[rifle].ammo==20 and s.d.events[s.last_event].outcome.mode=="semi")
	press(KEY_R)
	tick(.6)
	test("No early reload transfer, changing pose",h.loading>0 and h.pose().length()>.1 and s.d.items[rifle].ammo==20)
	press(KEY_1)
	var prev=s.d.events.values()[-2]
	test("Switch cancels reload without spending",prev.type=="cancel_reload" and s.d.active==pistol and h.loading==0 and s.d.items[rifle].ammo==20 and not s.d.items[rifle].has("reserve"))
	press(KEY_2)
	tick(1)
	press(KEY_R)
	tick(2)
	test("Top up only missing rounds",s.d.items[rifle].ammo==24 and s.Training.available(s.d,1)==68 and s.d.events[s.last_event].outcome.added==4)
	h.rng.seed=178
	var hip=0.0
	var ads=0.0
	for i in 100:
		hip+=h.direction().angle_to(-g.cam.basis.z)
	g.aiming=true
	h.rng.seed=178
	for i in 100:
		ads+=h.direction().angle_to(-g.cam.basis.z)
	g.camera()
	mouse(true)
	mouse(false)
	test("Aim narrows dispersion and records state",ads<hip*.3 and s.d.events[s.last_event].outcome.aimed,[hip,ads])
	press(KEY_R)
	press(KEY_ESCAPE)
	test("No pending fire or reload on pause",not h.held and h.loading==0 and s.Training.available(s.d,1)==68)
	press(KEY_ESCAPE)
	press(KEY_4)
	tick(2)
	look_at_point(g.room.targets.lane3)
	mouse(true)
	mouse(false)
	test("Knife reports out of reach",g.hud.toast.contains("Out of reach") and s.d.events[s.last_event].outcome.damage==0)
	press(KEY_5)
	tick(1)
	look_at_point(g.room.targets.lane3)
	h.trigger()
	var end=h.fx.marker.position
	mouse(true)
	mouse(false)
	var out=s.d.events[s.last_event].outcome
	test("Guide and throw use identical collision sample",h.fx.marker.visible and h.fx.guide[3].visible and h.fx.transient.back().path.back()==end and out.contacts.size()>0 and out.contacts[0].zone=="area",end)
	tick(.8)
	test("Arc transitions to training burst",h.fx.transient.size()>5)
	press(KEY_1)
	tick(1.7)
	test("Leaving grenade clears guide and effects",not h.fx.marker.visible and h.fx.transient.is_empty())
	test("Distinct sound buffers created and triggered",h.fx.clips.size()==15 and h.fx.clips.dry.data!=h.fx.clips.pistol.data and h.fx.clips.growl.data!=h.fx.clips.impact.data and h.fx.clips.rifle.data!=h.fx.clips.pistol.data and h.fx.sounds_played>10)
	for j in 4:
		for i in 12:
			assert(s.act("use",pistol,[]))
		var ok=s.act("reload",pistol)
		test("Reserve cycle "+str(j+1),ok==(j<3))
	test("Empty reserve persists after last reload",s.d.items[pistol].ammo==0 and s.Training.available(s.d,0)==0 and s.Training.available(s.d,1)==68)
	press(KEY_T)
	test("T cannot refill",s.d.items[pistol].ammo==0 and s.Training.available(s.d,0)==0 and s.Training.available(s.d,1)==68)
	g.free()
	await launch()
	test("Ammo retained on reopen",g.s.d.items[rifle].ammo==23 and g.s.Training.available(g.s.d,1)==68)
	g.free()
	finish()
