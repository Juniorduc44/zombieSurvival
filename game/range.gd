extends Node3D
# v0.8.0c | game controller
const Store=preload("res://core/store.gd")
var s=Store.new()
var recorder=preload("res://core/recorder.gd").new()
var room=preload("res://game/facility.gd").new()
var hud=preload("res://game/hud.gd").new()
var player=CharacterBody3D.new()
var cam=Camera3D.new()
var actor
var rig
var folder="user://"
var ready_for_play=false
var selected=""
var focus=""
var station=-1
var yaw=0.0
var pitch=-.038
var aiming=false
var gait=0.0
var crawl_gait=0.0
var unflushed=0.0
var interval=0.0
var pose_interval=0.0
var last_pose=[]
var first_person=false
var orbiting=false
var orbit_yaw=0.0
var orbit_pitch=0.0
var view_prop
var held_prop
@export var start_home=false
@export var legacy_overlay=false
var environment = null
var house
const Site=preload("res://game/alder/site.gd")

func at_home():
	return s.scene_id=="house"

func change_site():
	var rid=recorder.begin(self,"change_site")
	var reason=""
	if outside() or hud.page!="":
		reason="return_to_range" if outside() else "menu_open"
	elif not handling.interrupt("transfer") or not checkpoint():
		reason="checkpoint_failed"
	if reason!="":
		recorder.decision(rid,"rejected",reason)
		recorder.finish_request(rid,"rejected",reason)
		hud.note("L   Return to range first" if outside() else "Close the menu or check storage")
		return false
	recorder.decision(rid,"executed","range" if at_home() else "house")
	handling.held=false
	handling.fx.preview([])
	orbiting=false
	s.orbit_mode=false
	if at_home():
		remove_child(house)
		cam.far=135
		add_child(calibration)
		s.scene_id="range"
		first_person=false
		place_player(Vector3.ZERO)
	else:
		enter_home()
	recorder.line("site",{"scene":s.scene_id,"spawn":player.position})
	recorder.finish_request(rid,"completed",s.scene_id)
	return true

func enter_home():
	remove_child(calibration)
	if house==null:
		house=Site.new()
		house.build()
	add_child(house)
	cam.far=340
	s.scene_id="house"
	first_person=true
	place_player(Site.SPAWN)
	yaw=.565
	pitch=-.178
	if house.sidearm_ready(s):
		house.show_sidearm(true)
	camera()
	refresh()
	hud.note("Nightstand sidearm      /      E restocks by the door",5)

func visible_weapon():
	return view_prop if first_person and not orbiting and is_instance_valid(view_prop) else held_prop

func knife_active():
	return s.d.active!="" and s.d.items[s.d.active].kind==3

func orbit(on):
	if not checkpoint():
		return
	travel.stop()
	orbiting=on
	s.orbit_mode=on
	handling.held=false
	aiming=false
	handling.fx.preview([])
	if on:
		orbit_yaw=yaw+PI
		orbit_pitch=-.12
	recorder.line("orbit",{"enabled":on})
	camera()
	find_focus()
	refresh()

static func warning_limit(kind,mode):
	if mode=="auto":
		return 5
	return 3 if kind in [0,1] else 0

var equipped=""
var last_export=""
var previous_drive=Vector2.ZERO
var was_running=false
var indicators=true
var handling=preload("res://game/handling.gd").new()

const BLANK={"air_seconds":0.0,"meters":0.0,"walking":0.0,"sprinting":0.0,"crouching":0.0,"crawling":0.0,"prone_entries":0,"air":0.0,"seconds":0.0,"crouches":0,"jumps":0}
var movement=BLANK.duplicate()
var travel=preload("res://core/directions.gd").new()
var crouched=false
var prone=false
var rising=false
var capsule
var show_perf=false
var screen_pending=false

func eye_height():
	return .465 if prone else 1.10 if crouched else 1.45

func _process(dt):
	if ready_for_play:
		recorder.location=s.scene_id
		recorder.frame(dt)

func capture():
	if DisplayServer.get_name()=="headless":
		hud.note("Screenshots need a graphical window")
		return
	if screen_pending:
		return
	screen_pending=true
	await RenderingServer.frame_post_draw
	var ok=recorder.save_image(get_viewport().get_texture().get_image())
	screen_pending=false
	hud.note("PNG saved    /    F9   Open folder" if ok else "Screenshot failed")

# Orient the actual capsule along the crawl, checking space before changing it.
func stance_basis(low,angle):
	return Basis(Vector3.UP,angle)*Basis(Vector3.RIGHT,-PI/2) if low else Basis.IDENTITY

func clear_pose(low,bent,angle):
	var q=PhysicsShapeQueryParameters3D.new()
	var check=CapsuleShape3D.new()
	check.radius=.33
	check.height=1.92 if low else 1.51 if bent else 1.86
	q.shape=check
	q.collision_mask=11
	var y=check.radius if low else check.height*.5
	q.transform=Transform3D(stance_basis(low,angle),player.global_position+Vector3.UP*(y+.013))
	return get_world_3d().direct_space_state.intersect_shape(q,1).is_empty()

func stance(low,bent):
	if rising or not player.is_on_floor():
		return
	if not clear_pose(low,bent,yaw):
		hud.note("Move clear of the obstacle to change stance")
		return
	prone=low
	crouched=bent
	capsule.shape.height=1.92 if prone else 1.51 if crouched else 1.86
	capsule.basis=stance_basis(prone,yaw)
	capsule.position.y=(capsule.shape.radius if prone else capsule.shape.height*.5)+.005
	movement.prone_entries+=int(prone)
	movement.crouches+=int(crouched)
	recorder.line("stance",{"stance":"prone" if prone else "crouch" if crouched else "standing"})
	camera()
	refresh()

func orient(angle):
	if prone:
		if not clear_pose(true,false,angle):
			return
		capsule.basis=stance_basis(true,angle)
	yaw=angle

func jump():
	if not prone and not crouched and not rising and player.is_on_floor():
		rising=true
		movement.jumps+=1
		recorder.line("jump")

func _ready():
	if not s.open_revision(folder):
		var err=Label.new()
		err.text="  PROFILE ERROR    "+s.error+"\n  "+ProjectSettings.globalize_path(s.path)
		add_child(err)
		push_error(err.text)
		return
	travel.begin(s.d.stats)
	crawl_gait=travel.crawl_carry*PI/travel.stride
	recorder.start(s,folder)
	s.session_id=recorder.session
	add_child(calibration)
	var floor=room.build(calibration,s)
	# Retain the previous experiment for side-by-side inspection only.
	if legacy_overlay:
		environment=_setup_environment()
		if environment!=null:
			for child in floor.get_children():
				if child is MeshInstance3D:
					child.visible=false
	depot.portal(calibration)
	crate(calibration,RACK,PI/2)
	add_child(player)
	player.collision_layer=4
	player.collision_mask=11
	var shape=CollisionShape3D.new()
	shape.shape=CapsuleShape3D.new()
	shape.shape.radius=.33
	shape.shape.height=1.86
	shape.position.y=.935
	player.add_child(shape)
	capsule=shape
	actor=room.group(player)
	rig=room.operator_body(actor)
	body.build(self,s.d.player,16,rig,room)
	add_child(cam)
	cam.current=true
	cam.near=.045
	cam.far=135
	var layer=CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.setup(self)
	handling.setup(self)
	selected=s.d.active if s.d.active!="" else s.held().front() if not s.held().is_empty() else ""
	ready_for_play=true
	drill.setup(self)
	if start_home and not outside():
		enter_home()
	camera()
	refresh()
	if folder=="user://":
		Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
		get_tree().auto_accept_quit=false
		if at_home():
			recorder.line("site",{"scene":"house","spawn":player.position})
		elif outside():
			hud.note("Recovered interrupted drill    /    N   Choose a route",6)
		elif recorder.recovered!="":
			hud.note("Recovered session trace   /   F8 includes the previous log",6)
		elif s.d.active!="":
			hud.note("Resumed   /   "+item_label(s.d.active)+"      R   Reload      J   Combat record      ESC   Controls",6)
		else:
			hud.note("Q   Turn to equipment      /      WASD   Move      /      E   Collect",6)
		print("Range 01 v",Store.BUILD,"  •  Local records ",ProjectSettings.globalize_path(recorder.folder))

# Phase 3: house, grass yard, backyard forest and driveway.
# Instantiated inside calibration so it rides the range transfer and
# depot round-trips unchanged. Loads the imported scene cache, so a fresh
# release extract needs no re-import; degrades to calibration-only when
# the cache is absent.
func _setup_environment() -> Node3D:
	var res=load("res://game/assets/phase3/environment.glb")
	if res==null:
		push_error("Phase 3 environment unavailable: import cache missing; calibration range only.")
		return null
	var env=res.instantiate()
	if env==null:
		push_error("Phase 3 environment failed to instance.")
		return null
	env.position=Vector3(0,0.03,0)
	calibration.add_child(env)
	return env

func _notification(what):
	if not ready_for_play:
		return
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		exit_range()
	elif what==NOTIFICATION_APPLICATION_FOCUS_OUT and folder=="user://" and hud.page=="":
		menu("pause")

func exit_range():
	if handling.interrupt("quit") and checkpoint():
		recorder.line("quit",{"seq":s.d.seq})
		get_tree().quit()
	else:
		hud.note("Cannot save distance. Check available disk space.")

func _exit_tree():
	if ready_for_play:
		handling.interrupt("exit")
		checkpoint()
		drill.close()
		recorder.close_session(s)
	if is_instance_valid(house) and house.get_parent()==null:
		house.free()
	if is_instance_valid(calibration) and calibration.get_parent()==null:
		calibration.free()
	if is_instance_valid(yard) and yard.get_parent()==null:
		yard.free()

func commit(op:String,key="",arg=null,uid=""):
	var ok=s.act(op,key,arg,uid)
	recorder.line(op,{"committed":ok,"id":s.last_event if ok else uid,"item":key,"seq":s.d.seq,"reason":s.error,"position":player.position,"yaw":yaw,"pitch":pitch})
	if not ok:
		hud.note(s.error)
	return ok

func checkpoint():
	if drill.mind!=null and drill.phase=="running" and not drill.mind.flush(drill):
		return false
	if unflushed>0 or movement.seconds>0 or movement.air_seconds>0 or movement.prone_entries or movement.crouches or movement.jumps:
		movement.meters=unflushed
		if not commit("move","",movement):
			return false
		unflushed=0.0
		movement=BLANK.duplicate()
	interval=0.0
	return true

func item_label(key):
	if not s.d.items.has(key):
		return "Empty"
	var x=s.d.items[key]
	return s.d.catalog[x.model].name+"  /  "+s.slot_name(x.origin)

func menu(which,key=""):
	if not handling.interrupt("menu"):
		return
	checkpoint()
	travel.stop()
	aiming=false
	hud.show_page(which,key)
	recorder.line("panel",{"page":which,"item":key})
	if folder=="user://":
		Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if which=="" else Input.MOUSE_MODE_VISIBLE
	refresh()

func choose(iid):
	if s.held().has(iid):
		selected=iid
		recorder.line("select",{"item":iid})
		if hud.page=="inventory":
			hud.render_page()
		refresh()

func _input(event):
	if not ready_for_play:
		return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_RIGHT:
		mouse_action(event)
		return
	if event is InputEventKey and event.keycode==KEY_B and not event.echo:
		if event.pressed and hud.page=="":
			orbit(not orbiting)
		elif event.pressed and hud.page in ["travel","journal"]:
			hud.mode_index=(hud.mode_index+1)%3
			hud.rebuild()
			hud.render_page()
		return
	if orbiting and event is InputEventMouseMotion and hud.page=="":
		if aiming:
			var old=yaw
			orient(yaw-event.relative.x*.00165)
			orbit_yaw+=yaw-old
			pitch=clampf(pitch-event.relative.y*.00165,-1.15,.89)
		else:
			orbit_yaw-=event.relative.x*.004
			orbit_pitch=clampf(orbit_pitch-event.relative.y*.004,-1.25,1.1)
		camera()
		return
	if event is InputEventMouseMotion and hud.page=="":
		var sensitivity=.00165 if aiming else .0031
		orient(yaw-event.relative.x*sensitivity)
		pitch=clampf(pitch-event.relative.y*sensitivity,-1.15,.89)
		return
	if event is InputEventMouseButton and hud.page=="":
		mouse_action(event)
		return
	if event is not InputEventKey or not event.pressed or event.echo or event.alt_pressed:
		return
	var k=event.keycode
	if k==KEY_F6:
		change_site()
		return
	if k==KEY_CTRL:
		if hud.page=="" and event.location!=KEY_LOCATION_RIGHT:
			stance(not prone,false)
			get_viewport().set_input_as_handled()
		return
	if event.ctrl_pressed:
		return
	if k in [KEY_J,KEY_K] and hud.page=="":
		hud.mode_index=1 if orbiting else 0
	if hud.page=="drills" and k in [KEY_M,KEY_Y]:
		if k==KEY_M:
			drill.selected_kind="infected" if drill.selected_kind=="mannequin" else "mannequin"
		else:
			drill.shield_next=not drill.shield_next
		hud.render_page()
	elif hud.page=="journal" and k==KEY_Y:
		hud.group_index=(hud.group_index+1)%hud.GROUPS.size()
		hud.rebuild()
		hud.render_page()
	elif hud.page=="drills" and k>=KEY_1 and k<=KEY_5:
		menu("")
		request_drill(k-KEY_1)
	elif k==KEY_N and outside() and hud.page in ["","drills"]:
		menu("drills" if hud.page=="" else "")
	elif k==KEY_T and outside() and hud.page=="":
		drill.selected_kind=drill.kind
		request_drill(drill.index)
	elif k==KEY_BACKSPACE and outside() and hud.page in ["","pause"]:
		menu("")
		drill.abort()
	elif k==KEY_U and outside() and hud.page=="":
		drill.guide_on=not drill.guide_on
		drill.draw_path()
	elif k==KEY_O and hud.page=="":
		drill.debug=not drill.debug
		hud.note("Region overlay   /   "+("ON" if drill.debug else "OFF"))
	elif k==KEY_L and hud.page=="" and not at_home():
		transfer()
	elif k==KEY_X and hud.page=="":
		if orbiting:
			orbit(false)
		first_person=not first_person
		recorder.line("perspective",{"first_person":first_person})
		camera()
		find_focus()
		refresh()
	elif k==KEY_ESCAPE:
		menu("pause" if hud.page=="" else "")
	elif k==KEY_F10:
		exit_range()
	elif k==KEY_F8:
		checkpoint()
		last_export=recorder.export_zip(s)
		hud.note("Export failed" if last_export=="" else last_export.get_file()+"    /    F9  Open folder",6)
		print("Playtest: ",last_export)
	elif k==KEY_F9:
		if folder=="user://":
			OS.shell_open(ProjectSettings.globalize_path(recorder.folder))
	elif k==KEY_P:
		capture()
	elif k==KEY_F2:
		show_perf=not show_perf
	elif k==KEY_J:
		menu("" if hud.page=="journal" else "journal")
	elif k==KEY_K:
		menu("" if hud.page=="travel" else "travel")
	elif hud.page in ["journal","travel"] and k in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
		hud.cycle(k)
	elif k==KEY_F7:
		menu("" if hud.page=="interactions" else "interactions")
	elif k==KEY_F4:
		menu("" if hud.page=="anatomy" else "anatomy")
	elif k==KEY_H and hud.page=="":
		indicators=not indicators
		hud.note("Damage labels on" if indicators else "Damage labels off")
	elif k in [KEY_TAB,KEY_F3,KEY_I]:
		var which={KEY_TAB:"stats",KEY_I:"inventory",KEY_F3:"diagnostics"}[k]
		var key=hud.picked if hud.page=="inspect" else focus if focus!="" and hud.page=="" else selected
		menu("" if hud.page==which else which,key)
	elif hud.page=="" or hud.page=="inventory":
		match k:
			KEY_C:
				if hud.page=="":
					stance(false,not crouched)
			KEY_SPACE:
				if hud.page=="":
					jump()
			KEY_Q:
				if hud.page=="":
					orient(yaw+PI)
					pitch=-.06
					recorder.line("turn")
			KEY_E:
				if hud.page=="":
					action("collect")
			KEY_F: action("inspect")
			KEY_G: action("drop")
			KEY_Z: action("place")
			KEY_ENTER: action("equip")
			_: weapons_key(k)
	else:
		return
	get_viewport().set_input_as_handled()

func request_drill(index,source="player"):
	var id=recorder.begin(self,"drill_"+str(index+1),source)
	var ok=drill.start(index)
	var why=drill.ROUTES[index][0] if ok else "start_rejected"
	recorder.decision(id,"executed" if ok else "rejected",why)
	recorder.finish_request(id,"completed" if ok else "rejected",why,s.last_event if ok else "")
	return ok

func _physics_process(dt):
	if not ready_for_play or hud.page!="":
		return
	if recorder.trace_error:
		hud.note("Diagnostic log unavailable. Check storage.")
	if outside() and drill.phase=="collapse" and drill.result=="death":
		drill.tick(dt)
		refresh()
		return
	if at_home() and house.stage==3 and house.horde==null:
		open_land()
	if at_home() and house.horde!=null and house.horde.down:
		house.horde.tick(dt)
		refresh()
		return
	room.recover(dt)
	handling.advance(dt)
	var dir=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	drive(dir,Input.is_key_pressed(KEY_SHIFT),dt)
	if outside():
		drill.tick(dt)
	elif at_home() and house.horde!=null:
		house.horde.tick(dt)
	camera()
	handling.trigger()
	find_focus()
	refresh()
	pose_interval+=dt
	if pose_interval>=.25:
		var pose=[player.position,yaw,pitch,aiming]
		if last_pose!=pose:
			recorder.line("pose",{"values":pose})
			last_pose=pose
		pose_interval=0

func drive(dir:Vector2,sprint:bool,dt:float):
	if dir!=previous_drive or sprint!=was_running:
		recorder.line("movement_input",{"direction":dir,"shift":sprint})
		previous_drive=dir
		was_running=sprint
	if s.d.active!="":
		movement.seconds+=dt
	var motion=Vector3(dir.x,0,dir.y).normalized().rotated(Vector3.UP,yaw)
	var airborne=rising or not player.is_on_floor()
	var vertical=4.65 if rising else -1.7 if player.is_on_floor() else maxf(-19,player.velocity.y-14.0*dt)
	rising=false
	var sprint_speed=5.35*(.50 if dir.y>0 else 1.0)
	player.velocity=motion*(.78 if prone else 1.32 if crouched else 1.78 if aiming else sprint_speed if sprint else 2.14 if dir.y>0 else 2.72)
	player.velocity.y=vertical
	var start=player.position
	player.move_and_slide()
	if not player.is_on_floor() and (vertical>0 or player.position.y>.025):
		movement.air_seconds+=dt
	var meters=Vector2(player.position.x-start.x,player.position.z-start.z).length()
	# Ignore vertical motion, idle correction and physics separation. Keep the true slide.
	if dir!=Vector2.ZERO and meters>.00001 and meters<=5.4*dt+.002:
		var delta=player.position-start
		var category="air" if not player.is_on_floor() or (airborne and vertical< -1.7) else "crawling" if prone else "crouching" if crouched else "sprinting" if sprint and not aiming else "walking"
		if drill.mind!=null and drill.phase=="running":
			drill.mind.foot(drill,meters,category)
		if at_home() and house.horde!=null:
			house.horde.hear_steps(meters,category)
		unflushed+=meters
		movement[category]+=meters
		var earned=travel.record(movement,delta,yaw,category,dt)
		if category=="crawling":
			crawl_gait+=meters*PI/travel.stride
		elif category!="air":
			gait+=meters*PI/travel.stride
		if earned>0:
			handling.fx.sound("step")
	else:
		travel.stop()
	interval+=dt
	if interval>=2.0:
		checkpoint()
	var stride=sin(crawl_gait if prone else gait)*.44 if meters>.00001 and dir!=Vector2.ZERO else 0.0
	rig.torso.rotation.x=-1.41 if prone else 0.0
	rig.torso.position=Vector3(0,.268+abs(stride)*.026,-.046) if prone else Vector3(0,(.67 if crouched else 1.02)+abs(stride)*.051,0)
	for j in 2:
		var step=stride if j==0 else -stride
		rig.legs[j].position.y=.23 if prone else .583 if crouched else .933
		rig.legs[j].rotation.y=((-1 if j==0 else 1)*.115+step*.16) if prone else 0.0
		rig.legs[j].scale.y=.63 if crouched else 1.0
		rig.legs[j].rotation.x=(-PI/2-.09+step*.075) if prone else step if player.is_on_floor() else .32 if j==0 else -.35
		rig.arms[j].rotation.z=0.0
		rig.arms[j].rotation.x=-step*.7 if s.d.active=="" else 1.045+(pitch*.72)
		rig.arms[j].rotation.y=0 if s.d.active=="" else (-.64 if j==0 else .033)
		if prone:
			var tilt=clampf(pitch*.55,-.19,.52)
			var reach=1.40+tilt if equipped!="" else 1.13+step*.27
			rig.arms[j].basis=rig.torso.basis.inverse()*Basis.from_euler(Vector3(reach,-.59 if j==0 else .03,0))
	if is_instance_valid(held_prop) and equipped!="":
		var grip=rig.arms[1]
		var pose=handling.pose()
		grip.rotation.x+=pose.x
		grip.rotation.y+=pose.y
		if knife_active() and not prone:
			grip.rotation.y=.35+.08*sin(PI*handling.swing/handling.settings().interval)
			grip.rotation.x=1.30+pitch*.65+.38*sin(PI*handling.swing/handling.settings().interval)
		rig.arms[0].rotation.x+=pose.x*.8
		if handling.loading>0:
			rig.arms[0].rotation.x-=.62*sin(2*PI*handling.loading/handling.settings().reload)
		var hand=(rig.torso.basis*grip.basis).inverse()
		held_prop.basis=hand*Basis.from_euler(Vector3(pitch,0,0)+pose)*Basis(Vector3.UP,PI*.5)
		var k=s.d.items[equipped].kind
		var offset=Vector3(.0,.07,-.068) if k<=2 else Vector3(0,0,-.079) if k==3 else Vector3.ZERO
		held_prop.position=Vector3(0,-.513,-.158)+hand*Basis(Vector3.RIGHT,pitch)*offset
	actor.rotation.y=yaw
	body.debug=drill.debug and actor.visible
	body.sync(dt)

func ray(start:Vector3,end:Vector3,layers=3):
	var q=PhysicsRayQueryParameters3D.create(start,end,layers)
	return get_world_3d().direct_space_state.intersect_ray(q)

func camera():
	if equipped!="" and equipped==s.d.active and is_instance_valid(view_prop) and view_prop.has_meta("mechanism"):
		var empty=s.d.items[equipped].ammo==0
		for weapon in [view_prop,held_prop]:
			preload("res://game/alder/sidearm.gd").animate(weapon,handling,empty)
	cam.rotation=Vector3(pitch+deg_to_rad(handling.kick),yaw,0)
	var pivot=player.position+Vector3.UP*(eye_height()+.185)
	if is_instance_valid(view_prop):
		view_prop.visible=first_person and not orbiting
	if orbiting:
		var center=player.position+Vector3.UP*(.42 if prone else .93 if crouched else 1.17)
		cam.rotation=Vector3(orbit_pitch,orbit_yaw,0)
		var dest=center+cam.basis.z*3.35
		var wall=ray(center,dest)
		cam.position=dest if wall.is_empty() else wall.position-cam.basis.z*.12
		cam.fov=68
		orbit_reticle()
		actor.visible=cam.position.distance_to(center)>.52
		return
	if first_person:
		cam.position=pivot
		actor.hide()
		cam.fov=55 if aiming else 78
		if is_instance_valid(view_prop) and equipped==s.d.active and equipped!="":
			var pose=handling.pose()
			var reach=sin(PI*handling.swing/handling.settings().interval) if knife_active() else 0.0
			view_prop.position=Vector3(.102 if aiming else .19,-.145 if aiming else -.18,-.39)+Vector3(-.145*reach,reach*.098-absf(pose.z)*.15,-.29*reach)
			view_prop.basis=Basis.from_euler(Vector3(pose.x*.45,pose.y*.33,pose.z))*Basis(Vector3.UP,PI*.5)
			if aiming and view_prop.has_meta("sight"):
				var sight=view_prop.get_meta("sight")
				cam.fov=48
				view_prop.position=Vector3(-sight.z,-sight.y-.0009,-.425)
			if handling.loading>0 and view_prop.has_meta("mechanism"):
				var lift=sin(PI*handling.loading/handling.settings().reload)
				view_prop.position=view_prop.position.lerp(Vector3(.105,-.06,-.405),lift)
				view_prop.basis=Basis.from_euler(Vector3(.21,.92,-.21)*lift)*Basis(Vector3.UP,PI*.5)
		return
	if knife_active():
		var forward_hit=ray(pivot,pivot-cam.basis.z*55,weapon_layers())
		var aim=forward_hit.get("position",pivot-cam.basis.z*4.0)
		var dest=pivot+cam.basis.y*.41+cam.basis.z*(1.28 if aiming else 2.32)
		var wall=ray(pivot,dest)
		cam.position=dest if wall.is_empty() else wall.position-pivot.direction_to(dest)*.12
		cam.look_at(aim)
		cam.fov=55 if aiming else 68
		actor.visible=cam.position.distance_to(pivot)>1.0
		return
	var offset=.41 if aiming else .60
	if outside() and drill.phase=="running" and drill.index==3 and is_instance_valid(drill.npc):
		var proximity=1.0-smoothstep(.95,3.4,player.position.distance_to(drill.npc.position))
		pivot.y+=.23*proximity
		offset+=.15*proximity
	var shoulder=pivot+cam.basis.x*offset
	var obstruction=ray(pivot,shoulder)
	if not obstruction.is_empty():
		shoulder=obstruction.position-cam.basis.x*.085
	var ideal=shoulder+cam.basis.z*(1.25 if aiming else 2.38)
	var hit=ray(shoulder,ideal)
	cam.position=ideal if hit.is_empty() else hit.position-cam.basis.z*.13
	cam.fov=46 if aiming else 68
	actor.visible=cam.position.distance_to(pivot)>.68

func in_reach(pos:Vector3) -> bool:
	return (player.position+Vector3.UP*1.12).distance_to(pos)<=2.56

func find_focus():
	var best=.955
	station=-1
	focus=""
	hud.marker=Vector2.ZERO
	if outside():
		return
	if at_home():
		var spot=house.DESK
		if house.sidearm_ready(s) and in_reach(spot):
			var score=-aim_basis().z.dot(aim_start().direction_to(spot))
			if score>=.955 and ray(aim_start(),spot,1).is_empty():
				focus=s.original(0)
				hud.marker=cam.unproject_position(spot) if not cam.is_position_behind(spot) else Vector2.ZERO
		return
	var points=room.stations.duplicate()
	var floor_ids=[]
	for x in s.d.items.values():
		if x.world!=null:
			floor_ids.append(x.id)
			points.append(x.world+Vector3.UP*.07)
	for n in points.size():
		var p=points[n]
		if not in_reach(p):
			continue
		var score=-aim_basis().z.dot(aim_start().direction_to(p))
		if score<best or not ray(aim_start(),p,1).is_empty():
			continue
		best=score
		station=n if n<23 else -1
		focus=s.at(s.d.slots[n].id) if n<23 else floor_ids[n-23]
		hud.marker=cam.unproject_position(p) if not cam.is_position_behind(p) else Vector2.ZERO

func decline(op,why):
	blocked_reason=why
	recorder.line(op,{"committed":false,"reason":why})
	hud.note(why)
	return false

var blocked_reason=""
var held_request=""
func action(op):
	var name=op if op!="collect" else "resupply" if at_crate() else "interact"
	var request=recorder.begin(self,name)
	var before=s.d.seq
	blocked_reason=""
	var ok=perform_action(op)
	var reason="" if ok else blocked_reason if blocked_reason!="" else s.error
	recorder.decision(request,"executed" if ok else "rejected",reason)
	recorder.finish_request(request,"completed" if ok else "rejected",reason,s.last_event if ok and s.d.seq>before else "")
	return ok

func perform_action(op):
	var key=selected
	var arg=null
	if not checkpoint():
		return false
	if at_home() and op in ["drop","place"]:
		return decline(op,"F6   Return to the range to store equipment")
	if at_home() and op=="collect":
		find_focus()
		if not at_crate() and focus=="":
			var eye=aim_start()
			var hit=ray(eye,eye-aim_basis().z*2.56,1)
			var surface=str(hit.collider.get_meta("structure","surface")) if hit else "out of reach"
			if surface=="nightstand" and s.original(0) in s.held():
				return decline(op,"Pistol already equipped    /    Hold right mouse to aim" if s.d.active==s.original(0) else "Pistol in pack    /    Press 1 to equip")
			return decline(op,surface.capitalize()+"    /    Aim at the nightstand pistol or approach the ammo box")
	if outside() and op in ["drop","place"]:
		return decline(op,"Return to the range with L to drop or place items")
	if op=="collect":
		if at_crate():
			if not handling.interrupt("resupply") or not commit("resupply","",s.scene_id):
				return false
			var added=s.d.events[s.last_event].outcome.added
			room.sync()
			hud.note("Pistol +%d    Rifle +%d    Shells +%d    /    R   Reload"%added,3)
			refresh()
			return true
		if outside() and in_reach(depot.PANEL):
			menu("drills")
			return true
		if in_reach(depot.RETURN if outside() else depot.ENTRY) and focus=="":
			return transfer()
		key=focus
		if key=="":
			return decline(op,"Face a nearby item")
		arg=s.d.items[key].location
	elif op=="inspect" and hud.page!="inventory" and focus!="":
		key=focus
	elif op=="drop":
		arg=player.position
		arg.y=0
		var base=arg
		for angle in [0,.62,-.62,1.17,-1.17,2.17,-2.17,PI]:
			var spot=base+Vector3.FORWARD.rotated(Vector3.UP,yaw+angle)*1.12
			if not s.legal_floor(spot) or not ray(base+Vector3.UP*.6,spot+Vector3.UP*.1).is_empty():
				continue
			var clear=true
			for x in s.d.items.values():
				if x.world!=null and x.world.distance_to(spot)<.6:
					clear=false
			for p in room.targets.values():
				if Vector2(p.x-spot.x,p.z-spot.z).length()<.85:
					clear=false
			if clear:
				arg=spot
				break
		if arg==base:
			return decline(op,"Step onto open floor")
	elif op=="place" and key!="":
		var n=station if station>=0 else s.slot(s.d.items[key].origin)
		if not in_reach(room.stations[n]):
			return decline(op,"Move closer to the storage slot")
		arg=s.d.slots[n].id
	if op!="inspect" and not handling.interrupt(op):
		return false
	if not commit(op,key,arg):
		return false
	if op=="inspect":
		menu("inspect",key)
		return true
	if op=="collect":
		selected=key
		if s.d.items[key].kind<=4:
			commit("equip",key)
		if at_home() and key==s.original(0):
			house.show_sidearm(false)
		hud.note("Collected    /    "+item_label(key))
	elif op in ["drop","place"]:
		selected=s.d.active if s.d.active!="" else s.held().front() if not s.held().is_empty() else ""
		hud.note(s.d.events[s.last_event].type.capitalize()+"    /    "+item_label(key))
		if op=="drop":
			var delta=arg-player.position
			orient(atan2(-delta.x,-delta.z)-.44)
			pitch=-.96
	elif op=="equip":
		hud.note("Equipped    /    "+item_label(key))
	room.sync()
	camera()
	find_focus()
	refresh()
	if hud.page=="inventory":
		hud.render_page()
	return true

func refresh():
	var d=s.d
	hud.scene_status="ISSUE AREA" if player.position.z>2 else "FIRING LINE" if player.position.z> -1 else "DOWNRANGE"
	if prone:
		hud.scene_status+="    /    PRONE"
	elif crouched:
		hud.scene_status+="    /    CROUCH"
	hud.numbers="PACK   %02d / 23       %.1f m       ~%d steps"%[s.held().size(),d.stats.meters+unflushed,d.stats.steps+movement.get("footsteps",0)]
	hud.active_text=item_label(d.active) if d.active!="" else "Hands free"
	hud.rounds="Q   Turn around"
	if d.active!="":
		var x=d.items[d.active]
		if x.kind<3:
			var mode="AUTO" if x.kind==1 and handling.auto_mode else "SEMI"
			var supply=s.Training.available(d,x.kind)
			var hint="FULL" if x.ammo==d.catalog[x.model].cap else "R Reload" if supply else "Find ammo"
			if x.kind==0 and x.ammo==0 and at_home():
				hint="R Reload" if supply else "E at ammo box"
			hud.rounds="%02d | %02d   %s   %s"%[x.ammo,supply,mode,hint]
		else:
			hud.rounds="Throw   /   Guided arc" if x.kind==4 else "Strike   /   %.2f m"%handling.settings().reach
		if handling.loading>0:
			hud.rounds="RELOADING     %.1f s"%handling.loading
		elif handling.queued:
			hud.rounds="RELOAD QUEUED"
		elif handling.draw>0:
			hud.rounds="DRAWING     %.1f s"%handling.draw
	if focus!="":
		hud.hint=item_label(focus)+"      E   Collect      F   Inspect"
	elif station>=0:
		hud.hint=s.d.slots[station].name+"   Empty     /     Z   Place   "+item_label(selected)
	elif selected!="":
		hud.hint="Selected    "+item_label(selected)+"      G   Drop      I   Pack" if not aiming else ""
	else:
		hud.hint="Find the equipment behind booth 02    /    Q   Turn around"
	if outside():
		hud.scene_status=("READY BAY" if player.position.z> -8 else "BAY 03" if player.position.z< -45 else "APRON")+"    /    DEPOT"
		hud.hint="E   Return to range" if in_reach(depot.RETURN) else "E   Drill console" if in_reach(depot.PANEL) else "N   Select drill       /       L   Return to range"
		if drill.phase!="idle":
			hud.hint=drill.hint()
	elif focus=="" and station<0 and in_reach(depot.ENTRY):
		hud.hint="E   Enter ambulance depot"
	if at_crate():
		hud.hint="E   Restock all ammunition      /      R   Reload"
	elif d.active!="" and d.items[d.active].kind<3 and d.items[d.active].ammo==0 and s.Training.available(d,d.items[d.active].kind)==0 and focus=="":
		hud.hint=ammo_hint()
	if at_home():
		hud.scene_status=house.location(player.position)
		var waiting=house.sidearm_ready(s)
		hud.active_text="Hands free"
		if d.active!="":
			var active=d.items[d.active]
			hud.active_text="Avigora pistol" if active.kind==0 else d.catalog[active.model].name
		hud.hint=""
		if focus==s.original(0):
			hud.hint="E   Pick up and equip Avigora pistol"
		elif at_crate():
			hud.hint="E   Restock ammo" + ("      /      Pistol on right nightstand" if waiting else "      /      R   Reload")
		elif handling.loading>0:
			hud.hint=""
		elif d.active!="" and d.items[d.active].kind<3 and d.items[d.active].ammo==0:
			hud.hint="R   Reload" if s.Training.available(d,d.items[d.active].kind)>0 else "Ammo box by bedroom door    /    E   Restock"
		elif not waiting and hud.scene_status=="BEDROOM" and s.original(0) in s.held():
			hud.hint="Right mouse   Aim down sights     /     Left mouse   Fire" if d.active==s.original(0) else "1   Equip Avigora pistol"
		elif waiting and hud.scene_status=="BEDROOM":
			hud.hint="Aim at the pistol on the right nightstand and press E"
	if equipped!=d.active:
		if is_instance_valid(view_prop):
			view_prop.hide()
			view_prop.queue_free()
			view_prop=null
		equipped=d.active
		handling.reset_draw()
		if is_instance_valid(held_prop):
			held_prop.hide()
			held_prop.queue_free()
		if equipped!="":
			var kind=d.items[equipped].kind
			if kind==0:
				view_prop=preload("res://game/alder/sidearm.gd").mount(cam)
				preload("res://game/alder/sidearm.gd").add_glove(view_prop,room)
				held_prop=preload("res://game/alder/sidearm.gd").mount(rig.arms[1])
			else:
				view_prop=room.prop(cam,kind)
				room.box(view_prop,Vector3(-.065,-.055,0),Vector3(.12,.13,.112),"242b29",true)
				room.box(view_prop,Vector3(-.225,-.105,.022),Vector3(.32,.145,.137),"414b42",true)
				held_prop=room.prop(rig.arms[1],kind)
			held_prop.position=Vector3(0,-.513,-.158)
			held_prop.basis=rig.arms[1].basis.inverse()*Basis(Vector3.RIGHT,pitch)*Basis(Vector3.UP,PI*.5)

		camera()

func mouse_action(e):
	if e.button_index==MOUSE_BUTTON_RIGHT:
		var request=recorder.begin(self,"aim_start" if e.pressed else "aim_end")
		if hud.page!="":
			recorder.decision(request,"rejected","menu_open")
			recorder.finish_request(request,"rejected","menu_open")
			return
		recorder.decision(request,"executed")
		aiming=e.pressed
		camera()
		recorder.line("aim",{"request":request,"on":aiming,"fov":cam.fov})
		recorder.finish_request(request,"completed" if aiming==e.pressed else "failed")
	elif e.button_index==MOUSE_BUTTON_LEFT:
		handling.held=false
		if not e.pressed:
			recorder.line("release",{"request":held_request})
			held_request=""
		if e.pressed:
			if use_active("","press"):
				handling.held=true
	elif e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		switch(-1,1 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1)

func weapons_key(k):
	if k>=KEY_1 and k<=KEY_5:
		switch(k-KEY_1,1)
	elif k==KEY_R and hud.page=="":
		handling.reload_mag()
	elif k==KEY_V and s.d.active!="" and s.d.items[s.d.active].kind==1:
		handling.held=false
		handling.auto_mode=not handling.auto_mode
		recorder.line("rifle_mode",{"auto":handling.auto_mode})
		refresh()

func switch(kind,step):
	var choices=[]
	for id in s.held():
		var k=s.d.items[id].kind
		if k<=4 and (kind==k or kind==-1):
			choices.append(id)
	if choices.is_empty():
		return decline("equip","Collect this weapon first")
	var n=choices.find(s.d.active)
	selected=choices[posmod(n+step,choices.size())] if n!=-1 else choices[0]
	return action("equip")

func aim_basis():
	return Basis.from_euler(Vector3(pitch+deg_to_rad(handling.kick),yaw,0)) if orbiting else cam.basis

func aim_start():
	return player.position+Vector3.UP*eye_height() if orbiting else cam.position

var projected=null
func orbit_reticle():
	projected=null
	var start=aim_start()
	var end=start-aim_basis().z*55
	var p=ray(start,end,weapon_layers()).get("position",end)
	if not cam.is_position_behind(p):
		var pixel=cam.unproject_position(p)
		if get_viewport().get_visible_rect().has_point(pixel):
			projected=pixel

func use_active(uid="",source="player"):
	var knife=knife_active()
	var request=recorder.begin(self,"slash" if knife else "use",source,held_request if source=="auto" else "")
	if source=="press":
		held_request=request
	var reason=""
	var before=s.d.seq
	blocked_reason=""
	var ok=false
	if source=="press" and handling.loading>0:
		handling.interrupt("trigger")
		reason="reload_cancelled"
		hud.note("Reload cancelled",.7)
	else:
		ok=perform_use(uid)
		if not ok:
			reason=blocked_reason if blocked_reason!="" else s.error
			if reason=="Weapon settling":
				reason="cooldown" if handling.cooldown>0 else "draw" if handling.draw>0 else "reload"
			elif reason.begins_with("Drill ended"):
				reason="inactive_drill"
			elif reason.begins_with("Empty"):
				reason="empty"
				if source=="press" and s.d.active!="" and s.d.items[s.d.active].kind==0:
					handling.fx.sound("dry")
	var effect=""
	if ok:
		var events=s.d.events.values()
		for i in range(before,s.d.seq):
			var e=events[i]
			if e.type=="use":
				effect=e.id
				reason="hit" if e.outcome.hit else e.outcome.reason
				break
	recorder.decision(request,"executed" if ok else "rejected",reason)
	recorder.finish_request(request,"completed" if ok else "rejected",reason,effect)
	return ok

func perform_use(uid=""):
	if outside() and drill.phase=="collapse" and drill.result=="death":
		return decline("use","Respawning")
	var key=s.d.active
	if key=="":
		return decline("use","Collect a weapon at the rear wall")
	var x=s.d.items[key]
	if uid!="" and s.d.events.has(uid):
		return commit("use",key,[],uid)
	if handling.loading>0 or handling.draw>0 or handling.cooldown>.000001:
		return decline("use","Weapon settling")
	var cfg=handling.settings()
	var origin=player.position+Vector3.UP*eye_height()
	var start=aim_start()
	var path=[]
	var hit={}
	if x.kind==4:
		var arc=handling.arc()
		path=arc.points
		hit=arc.hit
	else:
		var direction=handling.direction() if x.kind<3 else -aim_basis().z
		hit=ray(start,start+direction*55,weapon_layers())
		if hit:
			var obstruction=ray(origin,hit.position,1)
			if obstruction and origin.distance_to(obstruction.position)+.01<origin.distance_to(hit.position):
				hit=obstruction
	var affected=[]
	var blast={}
	if x.kind==4 and outside() and drill.phase=="running" and drill.fight!=null:
		blast=drill.blast_contact(path.back(),hit,cfg.radius)
		if blast:
			affected.append({"target":drill.kind,"zone":"area","meters":origin.distance_to(path.back())})
	var reason="Miss"
	if not hit.is_empty():
		var p=hit.position
		var body=hit.collider
		var t=body.get_meta("target","") if body.has_meta("target") else ""
		# A visible point from the camera must also have a clear path from the character.
		var clear=ray(origin,p,1).is_empty()
		if x.kind==4 and not at_home() and (not outside() or drill.fight==null):
			var centers=drill.centers() if outside() else room.targets
			for name_key in centers:
				var center=centers[name_key]
				if p.distance_to(center)<=cfg.radius and ray(p+hit.normal*.05,center,1).is_empty():
					affected.append({"target":name_key,"zone":"area","meters":origin.distance_to(center)})
		elif x.kind!=4 and clear and t!="":
			if x.kind==3 and origin.distance_to(p)>cfg.reach:
				reason="Out of reach    /    %.1f m    ·    Move within %.2f m"%[origin.distance_to(p),cfg.reach]
			else:
				affected.append({"target":t,"zone":body.get_meta("zone"),"meters":origin.distance_to(p)})
		elif not clear and t!="":
			reason="Blocked"
	var mode="auto" if x.kind==1 and handling.auto_mode else "semi" if x.kind<3 else "strike" if x.kind==3 else "throw"
	var payload={"mode":mode,"contacts":affected,"aimed":aiming,"reason":reason if affected.is_empty() else ""}
	if outside() and drill.phase!="running":
		payload.contacts=[]
		payload.reason="Free practice"
	elif outside():
		if hit and x.kind!=4 and affected.is_empty() and hit.collider.collision_layer==1:
			payload.reason="Blocked"
		var impact={"position":path.back()} if x.kind==4 else hit
		payload.attack=drill.shot(payload,impact,origin,key,blast)
		if uid=="":
			uid=payload.attack.id
		else:
			payload.attack.id=uid
	var home_target=null
	if at_home():
		var kept=[]
		for c in affected:
			if house.horde!=null and house.horde.get_id(c.target)!=null:
				kept.append(c)
		if kept.is_empty():
			payload.contacts=[]
			payload.reason="Free practice"
		else:
			payload.contacts=kept
			home_target=house.horde.get_id(kept[0].target)
			var impact={"position":path.back()} if x.kind==4 else hit
			payload.attack=_home_shot(home_target,payload,impact,origin,key)
	var prior_context=s.context
	var prior_live=s.live
	if home_target!=null:
		s.context=home_target.context
		s.live=home_target.id
	if not commit("use",key,payload,uid):
		s.context=prior_context
		s.live=prior_live
		return false
	s.context=prior_context
	s.live=prior_live
	var out=s.d.events[s.last_event].outcome
	handling.cooldown=cfg.interval
	handling.fx.respond(x.kind,hit,path,out.hit)
	if x.kind<3 and out.remaining<warning_limit(x.kind,mode):
		handling.fx.sound("warning")
		recorder.line("low_ammo",{"remaining":out.remaining,"item":key})
	if x.kind<3:
		handling.kick=minf(7,handling.kick+cfg.kick*(.68 if aiming else 1.0))
	else:
		handling.swing=cfg.interval
	if out.hit:
		hud.hit_timer=.21
		for c in out.contacts:
			if outside():
				drill.enemy.flash(out.attack.zone)
			elif home_target!=null:
				home_target.enemy.flash(c.zone)
			else:
				room.flash(c.target,c.zone)
		var c0=out.contacts[0]
		if indicators:
			var line="%d area contacts"%out.contacts.size() if x.kind==4 else "%s    /    %s    ·    %.2f m"%[c0.target.to_upper(),c0.zone.capitalize(),c0.meters]
			if home_target!=null:
				line="Infected    /    %s    ·    %.2f m"%[c0.zone.capitalize(),c0.meters]
			line+="    ·    %.2f DMG"%out.damage
			if out.has("xp_preview"):
				line+="    ·    %.2f XP preview   (+%.2f%%)"%[out.xp_preview.total,out.xp_preview.bonus_percent]
			hud.note(line,1.35)
	elif not at_home() or payload.reason!="Free practice":
		hud.note(payload.reason,.92)
	if out.has("attack"):
		if drill.mind!=null:
			if out.hit and not out.attack.lethal:
				drill.mind.alert=1
			var sound_point=out.attack.position if x.kind==4 else origin
			drill.mind.sound(drill,s.d.catalog[x.model].name,sound_point,out.attack.id)
		if home_target!=null:
			home_target.fight.resolve(home_target,out.attack)
			var sound_point=out.attack.position if x.kind==4 else origin
			house.horde.hear(s.d.catalog[x.model].name,sound_point,out.attack.id)
		else:
			drill.resolve(out.attack)
	elif at_home() and house.horde!=null and x.kind<=4:
		house.horde.hear(s.d.catalog[x.model].name,origin,s.last_event)
	refresh()
	return true

var body=preload("res://game/body.gd").new()
var drill=preload("res://game/drill.gd").new()

func weapon_layers():
	return 33 if outside() or at_home() else 3

func open_land():
	if not at_home() or house==null or house.stage<3 or house.horde!=null:
		return false
	house.horde=preload("res://game/alder/horde.gd").new()
	house.horde.setup(self)
	return true

func _home_shot(walker,payload,hit,origin,key):
	var point=hit.get("position",origin-aim_basis().z*55)
	var c=payload.contacts[0] if payload.contacts else {}
	var raw=s.d.catalog[s.d.items[key].model].power
	var attack={"id":s.ID.uuid(),"source":s.d.player,"victim":walker.id,"position":point,"origin":origin,"meters":c.get("meters",origin.distance_to(point)),"stance":drill.stance(),"view":drill.view(),"weapon":key,"model":s.d.items[key].model,"zone":c.get("zone",""),"result":"hit" if c else payload.reason.to_lower(),"raw":raw if c else 0,"effective":raw if c else 0,"mitigated":0,"before":null,"after":null,"elapsed":walker.elapsed}
	if walker.fight!=null:
		walker.fight.prepare(attack)
	return attack

var calibration=Node3D.new()
var depot=preload("res://game/depot.gd").new()
var yard

func outside():
	return s.scene_id=="depot"

func place_player(where):
	body.enable(true)
	travel.stop()
	prone=false
	crouched=false
	rising=false
	aiming=false
	capsule.basis=Basis.IDENTITY
	capsule.position.y=.935
	capsule.shape.height=1.86
	player.velocity=Vector3.ZERO
	player.position=where
	player.force_update_transform()
	yaw=0
	pitch=-.055
	orbit_yaw=PI
	orbit_pitch=-.12
	actor.rotation.y=0
	camera()
	find_focus()
	refresh()

func transfer():
	if at_home():
		return false
	if not handling.interrupt("transfer") or not checkpoint():
		return false
	handling.held=false
	handling.fx.preview([])
	for m in handling.fx.marks:
		m.queue_free()
	handling.fx.marks.clear()
	for t in handling.fx.transient:
		t.node.queue_free()
	handling.fx.transient.clear()
	if outside():
		if not drill.stop():
			return false
		remove_child(yard)
		add_child(calibration)
		s.scene_id="range"
		place_player(Vector3(4.8,.006,3.2))
	else:
		remove_child(calibration)
		if yard==null:
			yard=Node3D.new()
			add_child(yard)
			depot.build(yard)
			crate(yard,BAY,0)
		else:
			add_child(yard)
		s.scene_id="depot"
		place_player(Vector3(24,.006,-5))
	recorder.sample()
	recorder.location=s.scene_id
	recorder.line("transfer",{"scene":s.scene_id,"placement":player.position})
	hud.note("Municipal EMS   /   Bay 03     •     N   Select a drill" if outside() else "Calibration range     •     L returns to depot",3)
	return true

# v0.8.0d · training stock is separate from scavenged items.
const RACK=Vector3(-6.32,.47,2.35)
const BAY=Vector3(25.94,.47,-5)
func crate(parent,p,angle):
	var box=room.solid(parent,p,Vector3(1.22,.94,1.1),"394834")
	box.rotation.y=angle
	for side in [-1,1]:
		room.box(box,Vector3(side*.45,0,0),Vector3(.089,1.0,1.14),"202f29")
	room.box(box,Vector3(0,.33,0),Vector3(1.25,.09,1.14),"+d19c38")
	room.tag(box,"AMMO",Vector3(0,.04,.56),.152)
	room.tag(box,"E   /   RESUPPLY",Vector3(0,1.04,0),.142)
	room.box(box,Vector3(0,.73,0),Vector3(.06,.54,.06),"29302a")
	room.box(box,Vector3(0,1.04,-.05),Vector3(1.65,.32,.08),"29302a")

func at_crate():
	if at_home():
		if focus!="" or house==null or house.location(player.position)!="BEDROOM" or player.position.distance_to(house.SUPPLY)>=2.32:
			return false
		var hit=ray(player.position+Vector3.UP*eye_height(),house.SUPPLY,1)
		return hit.is_empty() or hit.collider==house.get_node("Supply")
	var p=BAY if outside() else RACK
	return focus=="" and station<0 and player.position.distance_to(p)<2.32

func ammo_hint():
	if outside() and drill.phase!="idle":
		return "Out of ammo    /    Backspace to bay, then E to restock"
	var diff=(BAY if outside() else RACK)-player.position
	diff.y=0
	var local=diff.rotated(Vector3.UP,-yaw)
	var sector=posmod(roundi(atan2(local.x,-local.z)*4/PI),8)
	return "Ammo crate    %.1f m    /    "%diff.length()+["ahead","ahead right","right","behind right","behind","behind left","left","ahead left"][sector]
