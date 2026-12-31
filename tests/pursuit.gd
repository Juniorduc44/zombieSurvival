extends "res://tests/play.gd"
const dt=1.0/60
func run():
	await launch()
	press(KEY_L)
	await physics_frame
	await physics_frame
	var d=g.drill
	for trial in [0,1,2]:
		g.request_drill(4)
		for i in 180:d.tick(dt)
		var m=d.mind
		var p=Vector3(24,0,-26) if trial==0 else Vector3(38,0,-40) if trial==1 else Vector3(19,0,-32)
		g.player.position=p
		g.body.sync(0)
		g.player.force_update_transform()
		await physics_frame
		m.sound(d,"Rifle",p)
		var passed=true
		for frame in 1050:
			var start=d.npc.position
			d.tick(dt)
			var end=d.npc.position
			if start.distance_to(end)>2.71*dt or (abs(end.z+29.5)<1.80 and abs(end.x-24)<3.3):
				passed=false
			if p.distance_to(end)<.85:break
		test("Route %d reaches player without crossing a wall"%trial,passed and d.npc.position.distance_to(p)<.86,[d.npc.position,m.state,m.nav.retries])
		if trial==2:
			g.player.position=Vector3(19,0,-22)
			g.body.sync(0)
			g.player.force_update_transform()
			await physics_frame
			await physics_frame
			d.speed_scale=.65
			var old=d.distance
			for i in 60:d.tick(dt)
			test("Injury slows pursuit",d.distance-old<=1.76 and d.distance-old>1.5,d.distance-old)
	press(KEY_T)
	for i in 180:d.tick(dt)
	g.player.position=Vector3(19,0,-30)
	g.body.sync(0)
	g.player.force_update_transform()
	await physics_frame
	for i in 35:d.tick(dt)
	var last=d.mind.memory
	g.player.position=Vector3(2,0,-30)
	g.body.sync(0)
	g.player.force_update_transform()
	await physics_frame
	await physics_frame
	for i in 650:d.tick(dt)
	test("Hidden player doesn't broadcast position",d.mind.memory==last and d.mind.state=="quiet" and d.npc.position.distance_to(last)<1,d.npc.position)
	press(KEY_BACKSPACE)
	g.free()
	finish()
