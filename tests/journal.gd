extends "res://tests/play.gd"
const Stats=preload("res://core/stats.gd")
const Trace=preload("res://core/recorder.gd")
func shot(s,key,z="",dist=0.0,aim=false):
	var payload={"contacts":[],"mode":"semi","aimed":aim}
	if z!="":
		payload.contacts.append({"target":"lane3","zone":z,"meters":dist})
	return s.act("use",key,payload)

func run():
	var source=folder+"range_071.bin"
	var old=Store.new()
	assert(old.open(source))
	var a=old.original(0)
	var b=old.original(5)
	var model=old.d.items[a].model
	assert(old.act("collect",a) and old.act("equip",a) and old.act("use",a,["lane2"]))
	var original=FileAccess.get_sha256(source)
	var t=Trace.new()
	t.start(old,folder)
	t.line("checkpoint_probe",{"seq":old.d.seq})
	t.file.close()
	t.perf_file.close()
	await launch()
	var s=g.s
	var rec=g.recorder
	test("Unclosed trace discovered on next start",rec.recovered==t.path.get_file() and rec.start_seq==3 and s.d.player==old.d.player)
	test("Prior unknown hit has no invented mode or location",Stats.compute(s.d,3).lifetime.total.unknown_aim==1 and Stats.compute(s.d,3).lifetime.total.unknown_contacts==1)
	assert(s.act("collect",s.original(14)))
	test("Events bridge aim, hip, misses, two copies",shot(s,a,"head",8,true) and shot(s,a) and s.act("reload",a) and s.act("collect",b) and s.act("equip",b) and shot(s,b,"left_hand",5) and shot(s,b,"right_thigh",11,true))
	g.refresh()
	g.handling.advance(1.0)
	press(KEY_R)
	press(KEY_TAB)
	press(KEY_ESCAPE)
	var stats=Stats.compute(s.d,rec.start_seq)
	var m=stats.session.total
	test("Accuracy separates hip and aimed by shot",m.shots==4 and m.hip_accuracy==.5 and m.aim_accuracy==1 and m.accuracy==.75 and m.wasted==1)
	test("Lifetime scoped separately from session",stats.lifetime.total.shots==5 and stats.lifetime.total.hits==4 and m.hits==3 and stats.session.models[model].shots==4 and stats.session.instances[a].shots==2 and stats.session.instances[b].shots==2)
	test("Anatomy and distance mean",m.heads==1 and m.hands==1 and m.legs==1 and m.longest==11 and m.mean_m==8 and m.regions.left_hand==1)
	test("Loaded rounds, interruptions, switches and usage share",m.reloads==1 and m.reloaded==3 and m.interrupts==1 and m.switches==1 and stats.session.instances[a].use_share==.5)
	g.drive(Vector2.ZERO,false,1.0/60)
	for i in 10:
		g.drive(Vector2.DOWN,false,1.0/60)
	for i in 10:
		g.drive(Vector2.DOWN,true,1.0/60)
	press(KEY_C)
	press(KEY_SPACE)
	test("Crouch lowers capsule, prevents jump",g.crouched and not g.rising and g.capsule.shape.height<1.6)
	for i in 10:
		g.drive(Vector2.DOWN,true,1.0/60)
	press(KEY_C)
	press(KEY_SPACE)
	press(KEY_SPACE)
	var highest=0.0
	for i in 60:
		g.drive(Vector2.DOWN,false,1.0/60)
		highest=maxf(highest,g.player.position.y)
	g.checkpoint()
	test("One jump lands under gravity",highest>.5 and g.player.is_on_floor() and not g.crouched,highest)
	stats=Stats.compute(s.d,3)
	m=stats.session.total
	test("Post-collision movement broken down without double counting",absf(m.sprinting-.44583)<.002 and m.walking>.4 and m.crouching>.1 and m.air>.3 and m.crouches==1 and m.jumps==1 and absf(m.meters-m.walking-m.sprinting-m.crouching-m.air)<.001,[m.walking,m.sprinting,m.crouching,m.air])
	test("Equipment time and movement credited to correct item",stats.session.instances[b].seconds>1.5 and stats.session.instances[a].seconds==0 and stats.session.models[model].meters==m.meters)
	var bad=g.BLANK.duplicate()
	bad.meters=12
	test("Reject impossible movement sums",not s.act("move","",bad))
	press(KEY_J)
	test("Session journal displays calculated accuracy",g.hud.info.text.contains("75.0%") and g.hud.title.text.contains("SESSION"))
	var views={}
	for i in 6:
		views[g.hud.title.text]=true
		press(KEY_DOWN)
		press(KEY_RIGHT)
	test("All six views selectable",views.size()==6 and g.hud.scope_index==0)
	press(KEY_J)
	press(KEY_F2)
	for i in 61:
		rec.frame(1.0/60)
	test("FPS and frame time telemetry",g.show_perf and rec.samples>=1 and rec.last.mean_ms>0 and rec.gpu!="" and rec.last.memory>=0,rec.last)
	press(KEY_P)
	test("Headless window reports unavailable screenshot",g.hud.toast.contains("graphical window"))
	var sample=Image.create(8,8,false,Image.FORMAT_RGBA8)
	sample.fill(Color.AQUA)
	test("Synthetic image encoded in an independent PNG",rec.save_image(sample) and FileAccess.file_exists(folder+rec.screenshots[0]) and Image.load_from_file(folder+rec.screenshots[0]).get_width()==8)
	var n=s.d.seq
	g.free()
	var zip=ZIPReader.new()
	test("Automatic report exists after tree exit",rec.final_export.ends_with("_exit.zip") and zip.open(rec.final_export)==OK and not FileAccess.file_exists(rec.marker))
	test("Unclosed session retained in report",zip.file_exists("previous_unclosed.jsonl") and zip.read_file("previous_unclosed.jsonl").get_string_from_utf8().contains("checkpoint_probe"))
	var text=zip.read_file("profile.json").get_string_from_utf8()
	var parsed=JSON.parse_string(zip.read_file("stats.json").get_string_from_utf8())
	test("Exit report includes full stats without item seeds",not text.contains("seed_hex") and parsed.session.total.shots==4 and parsed.through_seq==n and parsed.session.instances[b].hits==2)
	test("CSV, system and session records",zip.read_file("performance.csv").get_string_from_utf8().count("\n")>=2 and zip.file_exists("system.json") and zip.read_file("session.jsonl").get_string_from_utf8().contains('"action":"end"'))
	zip.close()
	await launch()
	test("Clean restart resets session only",g.recorder.recovered=="" and Stats.compute(g.s.d,g.recorder.start_seq).session.total.shots==0 and g.s.d.seq==n and FileAccess.get_sha256(source)==original)
	g.free()
	finish()
