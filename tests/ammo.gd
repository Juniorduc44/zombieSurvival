extends "res://tests/play.gd"
func run():
	await launch()
	var s=g.s
	var a=s.original(0)
	var b=s.original(5)
	var box=s.original(14)
	var wrong=s.original(16)
	for i in [a,b,wrong]:
		assert(s.act("collect",i))
	assert(s.act("equip",a))
	g.refresh()
	var fx=g.handling.fx
	for n in 12:
		g.handling.advance(2)
		g.camera()
		assert(g.use_active())
		var last=fx.pool[posmod(fx.pointer-1,fx.pool.size())]
		test("Warning timing at "+str(12-n)+" before shot",(last.stream==fx.clips.warning)==(n>=7))
	var played=fx.sounds_played
	g.handling.advance(1)
	test("No click on dry trigger",not g.use_active() and fx.sounds_played==played)
	test("Wrong ammunition cannot reload",not s.act("reload",a))
	assert(s.act("collect",box))
	for n in 2:
		assert(s.act("reload",a))
		for i in 12:
			assert(s.act("use",a,[]))
	assert(s.act("equip",b))
	for i in 9:
		assert(s.act("use",b,[]))
	assert(s.act("reload",b))
	test("Two pistols share one stack",s.Training.available(s.d,0)==3)
	assert(s.act("equip",a))
	assert(s.act("reload",a))
	test("Partial load only spends remaining three",s.d.items[a].ammo==3 and s.Training.available(s.d,0)==0 and s.Training.available(s.d,1)==72)
	assert(s.act("drop",box,Vector3(0,0,3)) and s.act("collect",box))
	test("Drop and recover cannot mint rounds",s.Training.available(s.d,0)==0)
	assert(s.act("place",box,s.d.items[box].origin) and s.act("collect",box))
	test("Exchange empty box at matching rack",s.Training.available(s.d,0)==36)
	g.player.position=Vector3(0,0,-17)
	g.drive(Vector2.ZERO,false,1.0/60)
	for v in [Vector2.UP,Vector2.DOWN,Vector2(-1,1),Vector2(1,1)]:
		g.drive(v,true,1.0/60)
		test("Sprint "+str(v),absf(g.player.velocity.length()-(2.675 if v.y>0 else 5.35))<.01)
	g.free()
	finish()
