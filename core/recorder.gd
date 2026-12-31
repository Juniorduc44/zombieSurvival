extends RefCounted
const BUILD=preload("res://core/version.gd").BUILD
const Stats=preload("res://core/stats.gd")
var file:FileAccess
var folder:String
var path:String
var session:String
var start_seq=0
var gpu=""
var location="range"
var perf_file:FileAccess
var frames=0
var elapsed=0.0
var samples=0
var slowest=0.0
var peak=0.0
var last={}
var marker=""
var recovered=""
var screenshots=[]
var final_export=""
var hardware={}
var include_engine_log=false

func start(s,dir:String):
	folder=dir
	start_seq=s.d.seq
	session=s.ID.uuid()
	include_engine_log=dir=="user://"
	var name="session_"+session+".jsonl"
	if include_engine_log and FileAccess.file_exists("res://logs/.gdignore"):
		var local=ProjectSettings.globalize_path("res://logs/")
		file=FileAccess.open(local+name,FileAccess.WRITE)
		if file:
			folder=local
		else:
			push_warning("Local logs unavailable. Using the profile folder.")
	else:
		file=null
	path=folder+name
	if not file:
		file=FileAccess.open(path,FileAccess.WRITE)
	perf_file=FileAccess.open(path+".csv",FileAccess.WRITE)
	if perf_file:
		perf_file.store_line("uptime_ms,fps,mean_frame_ms,worst_frame_ms,engine_static_mib,video_mib,physics_objects,scene")
		perf_file.flush()
	gpu=RenderingServer.get_video_adapter_name() if DisplayServer.get_name()!="headless" else "Headless"
	hardware={"gpu":gpu,"os":OS.get_name(),"display":DisplayServer.get_name(),"engine":Engine.get_version_info().string,"build":BUILD}
	line("start",{"version":BUILD,"hardware":hardware,"player":s.d.player,"start_seq":start_seq})
	marker=folder+"open_"+BUILD+".txt"
	if FileAccess.file_exists(marker):
		var old=FileAccess.get_file_as_string(marker).strip_edges()
		if old.is_valid_filename() and old.begins_with("session_") and old.ends_with(".jsonl") and FileAccess.file_exists(folder+old):
			recovered=old
			var previous=FileAccess.open(folder+old,FileAccess.READ)
			var unfinished={}
			while previous and not previous.eof_reached():
				var parsed=JSON.new()
				if parsed.parse(previous.get_line())!=OK or not parsed.data is Dictionary:
					continue
				var event=parsed.data
				if event.get("action")=="intent":
					unfinished[event.data.request]=true
				elif event.get("action")=="outcome":
					unfinished.erase(event.data.request)
			interrupted=unfinished.keys()
			line("previous_session_unclosed",{"trace":old,"resumed_at_seq":start_seq})
	if file:
		var f=FileAccess.open(marker,FileAccess.WRITE)
		if f:
			f.store_string(path.get_file())
			f.close()

func line(action:String,details:Dictionary={}):
	if not file or trace_error:
		counts.dropped+=1
		trace_error=true
		return
	if file:
		file.store_line(JSON.stringify({"ms":Time.get_ticks_msec(),"action":action,"data":details}))
		file.flush()
		if file.get_error()!=OK:
			trace_error=true
			counts.dropped+=1

func frame(dt):
	frames+=1
	elapsed+=dt
	slowest=maxf(slowest,dt)
	if elapsed>=1:
		sample()

func sample():
	if elapsed<=0 or frames<=0:
		return
	var mem=Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.0
	var video=Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.0
	var active=Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS)
	last={"fps":frames/elapsed,"mean_ms":1000*elapsed/frames,"max_ms":1000*slowest,"memory":mem,"video":video}
	peak=maxf(mem,peak)
	samples+=1
	if perf_file:
		perf_file.store_line("%d,%.2f,%.3f,%.3f,%.2f,%.2f,%d,%s"%[Time.get_ticks_msec(),last.fps,last.mean_ms,last.max_ms,mem,video,active,location])
		perf_file.flush()
	frames=0
	elapsed=0
	slowest=0

func save_image(image):
	if not image or image.is_empty():
		return false
	var name="Range01_v%s_%s_%03d.png"%[BUILD,session.left(8),screenshots.size()+1]
	if image.save_png(folder+name)!=OK:
		return false
	screenshots.append(name)
	line("screenshot",{"file":name})
	return true

func close_session(s):
	if not file:
		return
	sample()
	line("end",{"seq":s.d.seq})
	final_export=export_zip(s,true)
	if final_export!="":
		DirAccess.remove_absolute(marker)
		print("Saved playtest   ",final_export)
	else:
		print("Report write failed. Session retained   ",path)
	file.close()
	file=null
	if perf_file:
		perf_file.close()
		perf_file=null

func export_zip(s,final=false) -> String:
	if not file:
		return ""
	if not final:
		line("export",{"seq":s.d.seq})
	var dst=folder+"Range01_v"+BUILD+"_"+session.left(8)+"_"+("exit" if final else str(Time.get_ticks_msec()))+".zip"
	var zip=ZIPPacker.new()
	if zip.open(dst+".part")!=OK:
		return ""
	var data=s.d.duplicate(true)
	for item in data.items.values():
		item.erase("seed_hex")
	var totals=Stats.compute(s.d,start_seq,"All")
	var normal=Stats.compute(s.d,start_seq,"A")
	var legacy=Stats.compute(s.d,start_seq,"legacy")
	var orbit_stats=Stats.compute(s.d,start_seq,"B")
	var a=totals.session.total
	var summary="Range 01 v%s   /   %s\nGodot %s   /   %s   /   %s\nAudit: %s\n"%[BUILD,session,hardware.engine,hardware.os,gpu,"OK" if s.audit(s.d)=="" else s.audit(s.d)]
	summary+="This session   %d uses   %d shots   %d connected   %s accuracy\n"%[a.uses,a.shots,a.gun_hits,Stats.pct(a.accuracy)]
	summary+="Damage %.2f   Hit XP preview %.2f   Distance portion %.2f   Scored hits %d\n"%[a.damage,a.preview_total,a.preview_distance,a.scored_hits]
	summary+="Crawled %.2f m   Prone entries %d\n"%[a.crawling,a.prone_entries]
	summary+="Travel %.2f m   %d jumps   %d reloads   %d interruptions\n"%[a.meters,a.jumps,a.reloads,a.interrupts]
	var back=Stats.Directions.subtotal(a.directions,["backward","backward_left","backward_right"])
	summary+="Back incl diagonals %d steps   %d of them sprinting   Crawl %d strokes   Air %.2f s\n"%[back.steps,back.sprinting.steps,a.crawl_strokes,a.air_seconds]
	summary+="Performance samples %d   Engine static peak %.2f MiB\n"%[samples,peak]
	summary+="Screenshots saved separately   %d\n"%screenshots.size()
	summary+="Mode         Shots    Hits    Steps    Metres\n"
	for group in [normal,orbit_stats,totals]:
		var m=group.session.total
		summary+="%-10s %7d %7d %7d %9.2f\n"%[group.filter,m.shots,m.gun_hits,m.steps,m.meters]
	var files={"normal_stats.json":JSON.stringify(normal).to_utf8_buffer(),"normal_movement.csv":Stats.Directions.export_csv(normal).to_utf8_buffer(),"legacy_stats.json":JSON.stringify(legacy).to_utf8_buffer(),"orbit_stats.json":JSON.stringify(orbit_stats).to_utf8_buffer(),"orbit_movement.csv":Stats.Directions.export_csv(orbit_stats).to_utf8_buffer(),"movement.csv":Stats.Directions.export_csv(totals).to_utf8_buffer(),"session.jsonl":FileAccess.get_file_as_bytes(path),"profile.json":JSON.stringify(data,"  ",false,true).to_utf8_buffer(),"summary.txt":summary.to_utf8_buffer(),"stats.json":JSON.stringify(totals,"  ",false,true).to_utf8_buffer(),"system.json":JSON.stringify(hardware,"  ").to_utf8_buffer()}
	files["interactions.json"]=JSON.stringify(report_inputs(),"  ").to_utf8_buffer()
	var history=[]
	for e in data.events.values():
		if e.has("drill") and e.seq>start_seq:
			history.append(e)
	var reports={}
	var service=preload("res://core/contact.gd")
	for tag in ["A","B","All"]:
		reports[tag]=service.totals(data,start_seq,tag)
	var count=reports.All
	summary+="Drills   %d starts   %d complete   %d defeated   %d deaths\n"%[count.runs,count.complete,count.defeat,count.death]
	summary+="Received %.2f   Dealt %.2f   Sidestepped %d   Shielded %d\n"%[count.received,count.dealt,count.evaded,count.shielded]
	files["summary.txt"]=summary.to_utf8_buffer()
	files["drills.json"]=JSON.stringify({"settings":service.RULES,"totals":reports,"events":history,"routes":routes,"probe":audit_bodies,"tick_hz":Engine.physics_ticks_per_second}, "  ").to_utf8_buffer()
	if perf_file:
		files["performance.csv"]=FileAccess.get_file_as_bytes(path+".csv")
	if recovered!="":
		files["previous_unclosed.jsonl"]=FileAccess.get_file_as_bytes(folder+recovered)
		if FileAccess.file_exists(folder+recovered+".csv"):
			files["previous_unclosed.csv"]=FileAccess.get_file_as_bytes(folder+recovered+".csv")
	if include_engine_log and FileAccess.file_exists("user://logs/godot.log"):
		files["engine.log"]=FileAccess.get_file_as_bytes("user://logs/godot.log")
	for k in files:
		if zip.start_file(k)!=OK or zip.write_file(files[k])!=OK or zip.close_file()!=OK:
			zip.close()
			return ""
	if zip.close()!=OK or DirAccess.rename_absolute(dst+".part",dst)!=OK:
		return ""
	return ProjectSettings.globalize_path(dst)

var routes=[]
var audit_bodies={}

# v0.8.0d. Diagnostic records have no access to scoring.
var pending={}
var counts={"intent":0,"executed":0,"completed":0,"rejected":0,"cancelled":0,"failed":0,"dropped":0,"unmatched":0}
var prior_inputs={}
var recent=[]
var interrupted=[]
var trace_error=false

func begin(g,action,source="player",parent=""):
	var rid=session+"-"+str(counts.intent+1)
	var now=Time.get_ticks_msec()
	var item=g.s.d.active
	var row={"request":rid,"action":action,"source":source,"parent":parent,"ms":now,"interval_ms":now-prior_inputs.get(action,now),"tick":Engine.get_physics_frames(),"scene":g.s.scene_id,"phase":g.drill.phase,"drill":g.s.context.get("id",""),"life":g.s.context.get("life",""),"view":g.drill.view(),"item":item,"cooldown_ms":ceili(1000*g.handling.cooldown),"draw_ms":ceili(1000*g.handling.draw),"loading_ms":ceili(1000*g.handling.loading),"seq":g.s.d.seq}
	if item!="":
		var x=g.s.d.items[item]
		row.loaded=x.ammo
		row.kind=x.kind
		if x.kind<3:
			row.reserve=g.s.Training.available(g.s.d,x.kind)
	prior_inputs[action]=now
	pending[rid]=row
	counts.intent+=1
	line("intent",row)
	return rid

func decision(rid,state,reason=""):
	if state=="executed":
		counts.executed+=1
	line("decision",{"request":rid,"state":state,"reason":reason})

func finish_request(rid,status,reason="",effect=""):
	if not pending.has(rid):
		counts.unmatched+=1
		return
	var row=pending[rid]
	pending.erase(rid)
	counts[status]+=1
	var outcome={"request":rid,"action":row.action,"status":status,"reason":reason,"effect":effect,"duration_ms":Time.get_ticks_msec()-row.ms}
	line("outcome",outcome)
	recent.push_front(outcome)
	if recent.size()>32:
		recent.pop_back()

func report_inputs():
	var resolved=counts.completed+counts.rejected+counts.cancelled+counts.failed
	return {"build":BUILD,"schema":"0.8.0d","session":session,"counts":counts,"pending":pending,"last32":recent,"interrupted_previous":interrupted,"reconciled":counts.intent==resolved+pending.size() and counts.unmatched==0 and counts.dropped==0,"trace":"session.jsonl"}
