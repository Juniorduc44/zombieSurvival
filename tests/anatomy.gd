extends "res://tests/play.gd"
func run():
	var old=folder+"range_v1.bin"
	test("Install synthetic 0.6 fixture",DirAccess.copy_absolute("res://tests/fixtures/legacy.bin",old)==OK)
	var before=FileAccess.get_sha256(old)
	var src=Store.new()
	test("Read original four events",src.open(old) and src.d.seq==4)
	await launch()
	var s=g.s
	test("Older save forked once with IDs, charges and events intact",s.path!=old and var_to_bytes(src.d)==var_to_bytes(s.d) and s.d.items[s.d.active].ammo==23)
	for key in g.room.zones:
		var zones=g.room.zones[key]
		var good=0
		for z in zones:
			var p=zones[z].global_position
			var hit=g.ray(p+Vector3.BACK*.45,p+Vector3.FORWARD*.45,2)
			if hit.get("collider")==zones[z]:
				good+=1
		test(key+" / all 19 collision volumes match",good==19,good)
	g.player.position=Vector3(-4.98,0,2.8)
	for z in g.room.zones.near:
		g.handling.advance(3)
		look_at_point(g.room.zones.near[z].global_position)
		var ok=g.use_active()
		var e=s.d.events[s.last_event]
		var c=e.outcome.get("contacts",[])
		test("Camera hit "+z,ok and c.size()==1 and c[0].zone==z and c[0].target=="near" and c[0].damage==32 and c[0].meters>2 and e.actor==s.d.player and e.item==s.d.active and e.model==s.d.items[e.item].model and not e.outcome.aimed and e.utc.ends_with("Z") and e.id==s.last_event,c)
	press(KEY_F4)
	test("Anatomy page receives recent hits",g.hud.page=="anatomy" and g.hud.info.text.contains("Right Foot"))
	press(KEY_F4)
	var seq=s.d.seq
	g.free()
	await launch()
	test("Existing fork wins on restart, original untouched",g.s.d.seq==seq and FileAccess.get_sha256(old)==before)
	g.free()
	var dir=folder+"corrupt/"
	DirAccess.make_dir_recursive_absolute(dir)
	var f=FileAccess.open(dir+"range_v1.bin",FileAccess.WRITE)
	f.store_string("bad")
	f.close()
	test("Damaged source never silently reset",not Store.new().open_revision(dir))
	finish()
