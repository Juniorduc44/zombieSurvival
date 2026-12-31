extends "res://tests/play.gd"
func run():
	await launch()
	g.set_physics_process(false)
	var s=g.s
	var a=s.original(0)
	var b=s.original(5)
	test("Spawn at booth 02 downrange",g.player.position==Vector3.ZERO and -g.cam.basis.z.dot(Vector3.FORWARD)>.99 and g.actor.visible)
	test("Calibration is separate from the house",g.environment==null and not g.at_home() and g.calibration.is_inside_tree())
	for i in 30:
		g.drive(Vector2.ZERO,false,1.0/60)
	press(KEY_Q)
	g.camera()
	g.checkpoint()
	test("Turn and idle add zero",s.d.stats.meters==0 and s.d.stats.steps==0)
	var start=g.player.position
	for i in 30:
		g.drive(Vector2.UP,false,1.0/60)
	var walk=g.player.position.z-start.z
	for i in 30:
		g.drive(Vector2.UP,true,1.0/60)
	var run=g.player.position.z-start.z-walk
	g.checkpoint()
	var m=s.d.stats.meters
	test("Walk 1.360 sprint 2.675 within 0.02 m and 5 steps",absf(walk-1.36)<.02 and absf(run-2.675)<.02 and absf(m-4.035)<.02 and s.d.stats.steps==5 and absf(s.d.stats.fraction-(m/.75-5))<.001,[walk,run,m,s.d.stats.steps])
	g.camera()
	g.find_focus()
	test("Reach rack under movement",g.station>=0 and g.station<5,g.station)
	for i in 46:
		g.drive(Vector2.LEFT,true,1.0/60)
	g.camera()
	g.find_focus()
	test("Reach supply table under movement",g.station>=5,g.station)
	for i in 105:
		g.drive(Vector2.UP,true,1.0/60)
	test("Table collision holds",g.player.position.z<5.1 and g.player.position.z>4.7,g.player.position)
	for i in 100:
		g.drive(Vector2.LEFT,true,1.0/60)
	test("Boundary collision holds",g.player.position.x<6.71 and g.player.position.x>6.55,g.player.position)
	g.yaw=0
	g.player.position=Vector3.ZERO
	for i in 55:
		g.drive(Vector2.UP,true,1.0/60)
	test("Bench collision holds",g.player.position.z>-.51 and g.player.position.z<-.29,g.player.position)
	g.checkpoint()
	m=s.d.stats.meters
	visit(0)
	g.checkpoint()
	test("Reposition adds zero",m==s.d.stats.meters)
	var counts=[]
	var hashes={}
	for i in 13:
		counts.append(0)
	for item in s.d.items.values():
		counts[item.kind]+=1
		hashes[item.model]=true
	test("Manifest 23 unique IDs in proper slots, 13 model hashes",counts==[2,1,1,2,2,3,3,2,2,2,1,1,1] and hashes.size()==13 and verify_registry(),counts)
	for i in 23:
		visit(i)
		var key=s.original(i)
		var x=s.d.items[key]
		var slot=x.origin
		var focus=g.focus
		press(KEY_F)
		g.hud.ids.select_all()
		var text=g.hud.ids.get_selected_text()
		var inspected=g.hud.page=="inspect" and g.hud.picked==key and text.contains(key) and text.contains(x.model) and text.contains(slot)
		if g.hud.page!="":
			press(KEY_ESCAPE)
		press(KEY_E)
		test("Slot %02d F IDs selectable + E moves same ID, slot cleared"%i,focus==key and inspected and s.d.stats.inspections==i+1 and s.at(slot)=="" and s.held().has(key) and verify_registry(),[s.held().size(),g.station])
	test("All collected once",s.held().size()==23 and s.d.stats.distinct.size()==23 and s.d.stats.models.size()==13 and s.d.stats.pickups==23)
	var data=var_to_bytes(s.d)
	press(KEY_TAB)
	var stats=g.hud.info.text.contains("PICKUPS    23") and g.hud.info.text.contains("23 / 23")
	press(KEY_F3)
	g.hud.ids.select_all()
	var diagnostic=g.hud.ids.get_selected_text().contains(s.d.player) and g.hud.info.text.contains(s.last_event) and g.hud.info.text.contains("23 / 23") and g.hud.info.text.contains("Pickups 1")
	press(KEY_I)
	var bag=g.hud.list.item_count
	press(KEY_I)
	test("TAB, F3, inventory read committed records only",stats and diagnostic and bag==23 and var_to_bytes(s.d)==data,[stats,diagnostic,bag])
	g.choose(a)
	visit(5)
	press(KEY_Z)
	g.choose(b)
	visit(0)
	press(KEY_Z)
	var slot_a=s.d.slots[0].id
	var slot_b=s.d.slots[5].id
	test("Exchanged pistols retain origins, zero returns",s.at(slot_a)==b and s.at(slot_b)==a and s.d.items[a].model==s.d.items[b].model and s.original(0)==a and s.original(5)==b and s.d.stats.returns==0 and s.d.stats.placements==2 and verify_registry())
	visit(0)
	press(KEY_E)
	data=var_to_bytes(s.d)
	test("Occupied, stale source, incompatible, unknown & invalid drop rejected",not s.act("place",b,slot_b) and not s.act("collect",b) and not s.act("collect",a,slot_a) and not s.act("place",b,s.d.slots[1].id) and not s.act("place",b,"missing") and not s.act("drop",b,Vector3(12,0,0)) and var_to_bytes(s.d)==data)
	visit(5)
	press(KEY_E)
	visit(0)
	g.choose(a)
	press(KEY_Z)
	test("Original return once",s.at(slot_a)==a and s.d.stats.returns==1)
	visit(0)
	press(KEY_E)
	g.player.position=Vector3(0,0,2.8)
	g.yaw=0
	press(KEY_G)
	test("Drop on floor once",s.d.items[a].world!=null and not s.held().has(a) and s.d.stats.drops==1 and verify_registry(),s.d.items[a].world)
	data=var_to_bytes(s.d)
	g.free()
	await launch()
	s=g.s
	test("Reload all fields and visuals identical",var_to_bytes(s.d)==data and verify_registry())
	if s.d.items[a].world!=null:
		g.player.position=Vector3(0,0,3.42)
		look_at_point(s.d.items[a].world+Vector3.UP*.07)
		press(KEY_E)
	test("Recover same floor item after restart",s.held().has(a) and s.d.stats.recoveries==1 and s.d.stats.pickups==27 and s.d.items[a].pickups==4 and verify_registry(),[s.d.stats.pickups,s.d.items[a].pickups,s.d.stats.recoveries])
	press(KEY_F8)
	var zip=ZIPReader.new()
	var exported=zip.open(g.last_export)==OK and zip.file_exists("session.jsonl") and zip.file_exists("profile.json") and zip.file_exists("summary.txt") and JSON.parse_string(zip.read_file("profile.json").get_string_from_utf8()).seq==s.d.seq
	test("F8 readable ZIP with session, stats and audit",exported)
	zip.close()
	g.free()
	mandatory()
	finish()

func mandatory():
	var s=fixture("mandatory")
	var a=s.original(0)
	var b=s.original(5)
	var r=s.original(1)
	var uid=ID.uuid()
	var raw=var_to_bytes(s.d)
	s.interrupt_before_publish=true
	var rollback=not s.act("collect",a)
	s=fixture("mandatory")
	test("Interrupted pickup reload exact",rollback and var_to_bytes(s.d)==raw)
	test("A B rifle drop A recover A accepted",s.act("collect",a) and s.act("collect",b) and s.act("collect",r) and s.act("drop",a,Vector3(0,0,3)) and s.act("collect",a,null,uid))
	var st=s.d.stats
	var metrics=[st.pickups,st.models.get(s.d.items[a].model,0),st.models.get(s.d.items[r].model,0),st.distinct.size(),st.models.size(),st.drops,st.recoveries]
	test("Mandatory [4,3,1,3,2,1,1]",metrics==[4,3,1,3,2,1,1] and s.held().size()==3 and s.held().has(a) and s.held().has(b) and s.held().has(r) and s.d.items.size()==23 and s.audit(s.d)=="" and a!=b and s.d.items[a].model==s.d.items[b].model,metrics)
	raw=var_to_bytes(s.d)
	test("Recovery UUID replay ignored",not s.act("collect",a,null,uid) and s.error=="Duplicate request" and var_to_bytes(s.d)==raw)
	s=fixture("mandatory")
	test("Mandatory full state exact after reopen",var_to_bytes(s.d)==raw and s.audit(s.d)=="")
