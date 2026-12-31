extends "res://tests/play.gd"
func click(button,pressed=true):
	if button==MOUSE_BUTTON_LEFT:
		g.handling.advance(3)
		g.camera()
	var e=InputEventMouseButton.new()
	e.button_index=button
	e.pressed=pressed
	g._input(e)

func line_up(target,miss=false):
	g.player.position=Vector3(-4.98,0,.89) if target=="near" else Vector3.ZERO
	click(MOUSE_BUTTON_RIGHT,false)
	look_at_point(g.room.targets[target])
	if miss:
		g.pitch=.49
		g.camera()

func run():
	await launch()
	var s=g.s
	var a=s.original(0)
	var b=s.original(5)
	var model=s.d.items[a].model
	visit(0)
	press(KEY_E)
	test("Pistol A acquired and auto equipped once",s.d.active==a and s.d.items[a].metrics.equips==1)
	line_up("lane3")
	var before=var_to_bytes(s.d)
	press(KEY_ENTER)
	test("Same selection does not count twice",before==var_to_bytes(s.d))
	click(MOUSE_BUTTON_RIGHT)
	test("Right mouse narrows view",g.cam.fov==46)
	click(MOUSE_BUTTON_RIGHT,false)
	click(MOUSE_BUTTON_LEFT)
	var after=var_to_bytes(s.d)
	var uid=s.last_event
	test("Real ray hit consumes 1, applies damage once",s.d.items[a].metrics.hits==1 and s.d.items[a].ammo==11 and s.d.damage.lane3==25 and s.d.events[uid].outcome.targets==["lane3"],s.d.events[uid].outcome)
	test("Duplicate use UUID ignored",not g.use_active(uid) and s.error=="Duplicate request" and var_to_bytes(s.d)==after)
	line_up("lane3",true)
	click(MOUSE_BUTTON_LEFT)
	visit(5)
	press(KEY_E)
	line_up("lane3")
	click(MOUSE_BUTTON_LEFT)
	var ma=s.d.items[a].metrics
	var mb=s.d.items[b].metrics
	var totals=s.model_stats(model)
	test("Distinct pistols and model totals",ma.shots==2 and ma.hits==1 and ma.misses==1 and mb.shots==1 and mb.hits==1 and mb.misses==0 and totals.shots==3 and totals.hits==2 and totals.misses==1 and totals.spent==3 and totals.strikes==2 and totals.damage==50,[ma,mb,totals])
	press(KEY_1)
	test("Number cycles same model, single active ID",s.d.active==a and s.d.items[a].metrics.equips==2 and s.d.items[b].metrics.equips==1)
	click(MOUSE_BUTTON_WHEEL_DOWN)
	test("Wheel switches without cloning",s.d.active==b and s.d.items[b].metrics.equips==2 and verify_registry())
	for n in [1,2,3,6]:
		var key=s.original(n)
		var item=s.d.items[key]
		visit(n)
		press(KEY_E)
		var target="near" if n==3 else "lane3"
		line_up(target)
		click(MOUSE_BUTTON_LEFT)
		var one=s.d.events[s.last_event].outcome
		line_up(target,true)
		click(MOUSE_BUTTON_LEFT)
		var m=s.d.items[key].metrics
		var shots=2 if n<3 else 0
		test("Hit and miss, equips, uses, shots, spent, damage and IDs "+g.item_label(key),s.d.active==key and s.d.items[key].model==item.model and m.equips==1 and m.hits==1 and m.misses==1 and m.uses==2 and m.shots==shots and m.spent==shots and m.strikes>=1 and m.damage==m.strikes*s.d.catalog[item.model].power and s.d.items[key].ammo==item.ammo-shots and verify_registry(),[m,one])
	var grenade=s.original(6)
	var old=s.d.items[grenade].metrics
	test("Distinct targets per use",s.act("use",grenade,["lane1","lane1","lane2"]) and s.d.items[grenade].metrics.strikes==old.strikes+2 and s.d.items[grenade].metrics.hits==old.hits+1 and s.d.items[grenade].metrics.damage==old.damage+40)
	press(KEY_3)
	var sg=s.original(2)
	line_up("lane3",true)
	for i in 4:
		click(MOUSE_BUTTON_LEFT)
	before=var_to_bytes(s.d)
	click(MOUSE_BUTTON_LEFT)
	test("Empty trigger has zero effects",s.d.items[sg].ammo==0 and s.d.items[sg].metrics.shots==6 and s.error.contains("Empty") and var_to_bytes(s.d)==before)
	test("Rejected inactive item has zero effects",not s.act("use",a,[]) and var_to_bytes(s.d)==before)
	var lifetime=s.d.items[sg].metrics.duplicate()
	assert(s.act("collect",s.original(18)))
	g.room.sync()
	press(KEY_R)
	g.handling.advance(4)
	test("Shell reload retains all lifetime values",s.d.items[sg].ammo==6 and s.d.items[sg].metrics==lifetime and s.d.items[sg].metrics.spent==6 and verify_registry(),[s.d.items[sg].ammo,g.handling.loading,s.error,g.hud.toast])
	g.player.position=Vector3(0,0,2.8)
	g.yaw=0
	press(KEY_G)
	test("Drop clears active ID and retains stats",s.d.active=="" and s.d.items[sg].world!=null and s.d.items[sg].metrics==lifetime and verify_registry())
	if s.d.items[sg].world!=null:
		look_at_point(s.d.items[sg].world+Vector3.UP*.07)
		press(KEY_E)
	lifetime.equips+=1
	test("Recovery re-equips normally, preserves use stats",s.d.active==sg and s.d.items[sg].metrics==lifetime and s.d.stats.recoveries==1 and verify_registry())
	before=var_to_bytes(s.d)
	g.free()
	await launch()
	test("All weapon and interaction data exact after reopen",var_to_bytes(g.s.d)==before and g.s.d.active==sg and g.s.model_stats(model).shots==3 and g.s.d.items[a].ammo==10 and verify_registry())
	g.free()
	finish()
