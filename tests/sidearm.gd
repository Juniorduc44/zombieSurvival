extends "res://tests/play.gd"

const DT=1.0/60

func aim(point):
	var eye=g.player.position+Vector3.UP*g.eye_height()
	var vec=point-eye
	g.yaw=atan2(-vec.x,-vec.z)
	g.pitch=atan2(vec.y,Vector2(vec.x,vec.z).length())
	g.aiming=true
	g.camera()
	g.find_focus()
	g.refresh()

func click():
	var button=InputEventMouseButton.new()
	button.button_index=MOUSE_BUTTON_LEFT
	button.pressed=true
	g._input(button)
	button.pressed=false
	g._input(button)

func run():
	g=load("res://game/alder/home.tscn").instantiate()
	g.folder=folder
	g.handling.rng.seed=947
	root.add_child(g)
	g.set_physics_process(false)
	await physics_frame
	await physics_frame
	var s=g.s
	var pistol=s.original(0)
	var before=s.d.damage.duplicate()
	test("Sidearm waiting on the nightstand",g.house.sidearm_ready(s) and g.house.desk_gun.visible and g.house.desk_gun.get_node("Muzzle")!=null)
	var mounted=preload("res://game/alder/sidearm.gd").mount(g)
	mounted.basis=Basis(Vector3.UP,PI*.5)
	await physics_frame
	var crown=mounted.find_child("Front crown",true,false)
	var back=mounted.find_child("Back panel",true,false)
	var barrel=Vector3.ZERO
	if crown and back:
		var a=crown.global_transform*(crown.get_aabb().position+crown.get_aabb().size*.5)
		var b=back.global_transform*(back.get_aabb().position+back.get_aabb().size*.5)
		barrel=a-b
	# Front crown is the muzzle cue. The mount rotation is the same Basis the camera applies to every firearm.
	test("Barrel faces the camera forward",crown!=null and back!=null and barrel.z< -0.05 and absf(barrel.z)>absf(barrel.x),barrel)
	mounted.free()
	test("Spawn restocks without a pickup",g.at_crate() and g.action("collect") and s.d.events[s.last_event].type=="resupply" and s.d.stats.pickups==0 and s.Training.available(s.d,0)==72)
	test("Restock guidance at spawn",g.hud.hint.contains("Restock"))
	var seq=s.d.seq
	press(KEY_E)
	test("Full station rejects another restock",s.d.seq==seq and g.recorder.recent[0].status=="rejected")
	g.place_player(Vector3(-1.4,.008,1.5))
	press(KEY_E)
	test("Cannot restock through bedroom wall",not g.at_crate() and g.recorder.recent[0].status=="rejected" and not g.recorder.recent[0].reason.contains("F6"))
	g.place_player(Vector3(-1.2,.008,-2.55))
	aim(Vector3(-1.2,0,-2.7))
	press(KEY_E)
	test("Floor press leaves gun on stand",g.house.sidearm_ready(s) and g.recorder.recent[0].reason.contains("Floor"),g.recorder.recent[0].reason)
	aim(g.house.DESK)
	test("Looking at the sidearm",g.focus==pistol and g.in_reach(g.house.DESK))
	test("Pickup prompt",g.hud.hint.contains("Pick up"))
	var intents=g.recorder.counts.intent
	press(KEY_E)
	test("Collect and equip",g.hud.active_text=="Avigora pistol" and s.d.items[pistol].location==s.d.bag and s.d.active==pistol and not g.house.desk_gun.visible and g.recorder.counts.intent==intents+1)
	test("Glove only on first-person model",g.view_prop.has_node("GripHand") and not g.held_prop.has_node("GripHand") and not g.house.desk_gun.has_node("GripHand"))
	test("Second press is not another collect",not g.action("collect") and g.recorder.recent[0].status=="rejected" and s.d.stats.pickups==1)
	test("Repeat explains equipped sidearm",g.recorder.recent[0].reason.contains("already equipped"),g.recorder.recent[0].reason)
	g.handling.advance(1)
	var aim_button=InputEventMouseButton.new()
	aim_button.button_index=MOUSE_BUTTON_RIGHT
	aim_button.pressed=true
	g._input(aim_button)
	var sight=g.view_prop.transform*g.view_prop.get_meta("sight")
	test("Front sight meets aim line",g.aiming and g.cam.fov==48 and absf(sight.x)<.0001 and absf(sight.y)<.001 and sight.z<0,sight)
	aim_button.pressed=false
	g._input(aim_button)
	test("Releasing aim restores hip view",not g.aiming and g.cam.fov==78 and g.view_prop.position.x>.1)
	aim_button.pressed=true
	g._input(aim_button)
	g.menu("pause")
	g._input(aim_button)
	test("Pause breaks aim and rejects repeats",not g.aiming and g.recorder.recent[0].reason=="menu_open" and g.recorder.pending.is_empty())
	g.menu("")
	g._input(aim_button)
	test("Aim retry completes after pause",g.aiming and g.recorder.recent[0].status=="completed" and s.d.stats.pickups==1)
	aim(g.house.DESK)
	var parts=g.view_prop.get_meta("mechanism")
	var trigger=InputEventMouseButton.new()
	trigger.button_index=MOUSE_BUTTON_LEFT
	trigger.pressed=true
	g._input(trigger)
	g.handling.advance(.04)
	g.camera()
	test("Slide recoils and trigger moves after a committed shot",parts.slide.position.x<0 and parts.trigger.rotation.z<0 and g.handling.kick>0)
	g.handling.advance(.4)
	g.handling.trigger()
	g.camera()
	test("Held pistol stays semi-auto and returns to battery",s.d.items[pistol].ammo==11 and is_zero_approx(parts.slide.position.x) and is_zero_approx(g.handling.kick))
	trigger.pressed=false
	g._input(trigger)
	for i in 11:
		g.handling.advance(.3)
		click()
	test("Twelve shots spend the magazine",s.d.items[pistol].ammo==0 and g.handling.fx.clips.pistol is AudioStreamWAV and g.handling.fx.clips.pistol.data.size()>1000,s.d.items[pistol].ammo)
	g.handling.advance(.35)
	g.camera()
	var serial=s.d.seq
	var played=g.handling.fx.sounds_played
	var effects=g.handling.fx.transient.size()
	click()
	test("Empty click leaves slide open without a shot or casing",parts.slide.position.x<0 and g.recorder.recent[0].reason=="empty" and s.d.seq==serial and g.handling.fx.sounds_played==played+1 and g.handling.fx.transient.size()==effects)
	press(KEY_R)
	g.handling.advance(.56)
	g.refresh()
	test("No reload prompt during active reload",not g.hud.hint.contains("R   Reload") and g.hud.rounds.contains("RELOADING"))
	g.camera()
	test("Magazine leaves grip before reload commits",not parts.mag.visible and s.d.items[pistol].ammo==0)
	click()
	g.camera()
	test("Interrupted reload restores empty magazine",parts.mag.visible and parts.mag.position.is_zero_approx() and parts.slide.position.x<0 and s.d.items[pistol].ammo==0)
	test("Trigger cancels the reload",g.recorder.recent[0].reason=="reload_cancelled" and g.handling.loading==0)
	press(KEY_R)
	g.handling.advance(2)
	g.camera()
	test("Reload seats magazine and releases slide",parts.mag.visible and parts.mag.position.is_zero_approx() and is_zero_approx(parts.slide.position.x))
	test("Reload retry fills twelve",s.d.items[pistol].ammo==12 and g.recorder.pending.is_empty())
	g.handling.advance(.3)
	click()
	g.handling.advance(.05)
	click()
	test("Cooldown rejects the repeat",g.recorder.recent[0].reason=="cooldown" and s.d.items[pistol].ammo==11)
	var damage=s.d.damage.duplicate()
	test("Practice shots do not score range targets",damage==before)
	g.open_land()
	test("Twenty infected stand off the driveway",g.house.horde.living().size()==20)
	var synced=true
	for member in g.house.horde.living():
		var rig=member.rig
		var arm=rig.skeleton.get_bone_pose(rig.indices[2])
		synced=synced and member.enemy.zones.size()==19 and arm.is_equal_approx(rig.torso.transform*rig.arms[1].transform)
	test("Every skin follows the strike arm with 19 active regions",synced)
	var blocked=0
	for member in g.house.horde.living():
		if absf(member.npc.position.x-1)<6 and member.npc.position.z>4:
			blocked+=1
	test("Driveway stays clear",blocked==0,blocked)
	var near=g.house.horde.living()[0]
	var far=g.house.horde.living()[1]
	var porch=Vector3(1,.008,5.6)
	var spawn=near.npc.position
	var torso=spawn+Vector3.UP*1.4
	test("Porch sightline",spawn.distance_to(porch)<18 and g.ray(porch+Vector3.UP*1.55,torso,1).is_empty(),spawn)
	g.place_player(g.Site.SPAWN)
	press(KEY_E)
	test("Repeated restock replenishes spent ammo",s.Training.available(s.d,0)==72 and s.d.stats.pickups==1)
	g.place_player(porch)
	var witness=g.house.horde.living()[3]
	witness.npc.position=Vector3(4,0,14)
	witness.npc.force_update_transform()
	near.animate(0)
	g.handling.advance(1)
	aim(near.enemy.zones.upper_torso.b.global_position)
	var prior_hp=near.fight.hp
	click()
	test("Porch shot damages original spawn",near.fight.hp<prior_hp and s.d.damage==before,spawn)
	test("Sidearm cue at firing position",witness.mind.source=="Pistol" and witness.mind.audio_pos.distance_to(porch)<2,witness.mind.source)
	near=g.house.horde.living()[4]
	near.npc.position=Vector3(12,0,24)
	far.npc.position=Vector3(12,0,54)
	near.npc.force_update_transform()
	far.npc.force_update_transform()
	g.place_player(Vector3(12,.008,20.5))
	g.body.sync(0)
	near.face_player()
	near.animate(0)
	near.mind.seen=false
	near.mind.sense(near,DT)
	test("Open contact inside standing range",near.mind.seen and near.mind.exposed!="" and near.mind.distance_m<18,[near.mind.seen,near.mind.exposed,near.mind.distance_m])
	far.face_player()
	far.mind.seen=false
	far.mind.sense(far,DT)
	test("No contact past standing range",not far.mind.seen and far.mind.distance_m>18,far.mind.distance_m)
	g.place_player(Vector3(-1.1,.008,-1.2))
	g.body.sync(0)
	near.face_player()
	near.mind.seen=false
	near.mind.sense(near,DT)
	test("House blocks sight",not near.mind.seen and near.mind.exposed=="",near.mind.exposed)
	var heard=near.mind
	heard.sound(near,"Pistol",Vector3(8,.8,18),"burst-test")
	heard.sense(near,DT)
	test("Gunshot is investigated at the burst",heard.memory.distance_to(Vector3(8,0,18))<.2 and heard.memory.distance_to(g.player.position)>8)
	heard.hearing_delay=0
	heard.memory=Vector3.ZERO
	heard.sound(near,"Pistol",Vector3(-40,.8,40),"far-shot")
	heard.sense(near,DT)
	test("Shot beyond the pistol radius is ignored",heard.memory==Vector3.ZERO)
	g.place_player(Vector3(12,.008,20.5))
	g.body.sync(0)
	near.npc.position=Vector3(12,0,24)
	near.npc.force_update_transform()
	near.animate(0)
	g.handling.advance(.3)
	aim(near.enemy.zones.upper_torso.b.global_position)
	var hp=near.fight.hp
	click()
	test("Aimed shot lands and stays off the scoreboard",near.fight.hp<hp and s.d.damage==before and g.recorder.recent[0].status=="completed",[near.fight.hp,g.recorder.recent[0].reason])
	var mover=g.house.horde.living()[2]
	g.place_player(Vector3(-30,.008,30))
	# Use a known clear lane for the movement assertion regardless of spawn seed.
	mover.npc.position=Vector3(1,0,24)
	mover.npc.force_update_transform()
	var origin=mover.npc.position
	mover.mind.hearing_delay=0
	mover.mind.state="alert"
	mover.mind.active_alert=true
	mover.mind.seen=false
	mover.mind.memory=origin+Vector3(0,0,4)
	for i in 40:
		mover.mind.tick(mover,DT)
	var stepped=mover.npc.position-origin
	test("Alerted infected steps toward the remembered point",stepped.z>0.2 and absf(stepped.x)<1.2,stepped)
	# The old depot guard rejected valid negative X cells, even on land.
	var nav=mover.mind.nav
	mover.npc.position=Vector3(-8,0,0)
	mover.npc.force_update_transform()
	nav.cooldown=0
	nav.follow(mover,Vector3(8,0,0),DT,1)
	var detour=false
	for point in nav.points:
		if absf(point.z)>4.6:detour=true
	test("West route goes around house",detour and nav.root_override==g.house)
	test("Beyond grid has no cell",not nav.grid.is_in_boundsv(nav.cell(Vector3(-200,0,0))))
	test("Requests reconciled",g.recorder.report_inputs().reconciled and g.recorder.pending.is_empty())
	g.free()
	finish()
