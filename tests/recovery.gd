extends "res://tests/play.gd"
func run():
	for version in ["077","077a","080a","080b","080c","080d","080e","081a","081b","081c","081e","081f","081g","081h"]:
		var temp=folder+version+"/"
		DirAccess.make_dir_recursive_absolute(temp)
		var s=Store.new()
		s.open(temp+"range_"+version+".bin")
		var id=s.original(0)
		s.act("collect",id)
		s.act("equip",id)
		s.act("use",id,[])
		s.act("collect",s.original(14))
		s.act("reload",id)
		var before=FileAccess.get_sha256(s.path)
		var upgraded=Store.new()
		test("Direct fork from "+version+" with partially spent box",upgraded.open_revision(temp) and upgraded.path.ends_with("081i.bin") and var_to_bytes(upgraded.d)==var_to_bytes(s.d) and before==FileAccess.get_sha256(s.path))
	await launch()
	press(KEY_L)
	press(KEY_N)
	press(KEY_4)
	for i in 5:
		await physics_frame
		g._physics_process(1.0/60)
	var first=g.s.context.id
	var staged=FileAccess.get_file_as_bytes(g.s.path)
	var destination=g.s.path
	g.free()
	var check1=Store.new()
	check1.open(destination)
	test("Exit during drill records incomplete",check1.d.events[check1.last_event].outcome.result=="incomplete")
	folder+="unclosed/"
	DirAccess.make_dir_recursive_absolute(folder)
	var f=FileAccess.open(folder+"range_081i.bin",FileAccess.WRITE)
	f.store_buffer(staged)
	f.close()
	await launch()
	test("Unmatched start opens safe bay",g.outside() and g.drill.phase=="idle" and g.s.live=="" and g.player.position.z== -5)
	var last=g.s.d.events[g.s.last_event]
	test("Recovery linked to original attempt",last.outcome.result=="incomplete" and last.drill.id==first)
	var count=g.s.d.seq
	g.free()
	await launch()
	test("Recovery idempotent",g.s.d.seq==count and not g.outside())
	g.free()
	finish()
