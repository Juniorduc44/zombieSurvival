extends RefCounted
# v0.8.0b | Routes use world metres, time in physics seconds.
const ROUTES=[
	["Crossing",Vector3(8,0,-18),Vector3(40,0,-18),1.5,Vector3(24,0,-10)],
	["Occlusion",Vector3(17,0,-35),Vector3(38,0,-35),1.5,Vector3(24,0,-10)],
	["Approach",Vector3(18,0,-55),Vector3(18,0,-12),2.0,Vector3(18,0,-10)],
	["Contact",Vector3(24,0,-22),Vector3(24,0,-12),1.4,Vector3(24,0,-10)]]
const Regions=preload("res://game/body.gd")
var g
var index=0
var phase="idle"
var timer=0.0
var elapsed=0.0
var npc
var rig
var enemy
var guide
var guide_on=true
var debug=false
var goal
var distance=0.0
var returning=false
var result=""
var last=""
var marker
var kind="mannequin"
var speed_scale=1.0

func setup(game):
	g=game
	g.recorder.routes=ROUTES
	var prior={}
	for e in g.s.d.events.values():
		if e.type=="encounter":
			prior=e.drill if e.outcome.result=="start" else {}
	if not prior.is_empty():
		g.transfer()
		g.s.context=prior
		record("incomplete")
		g.s.context={}
		g.hud.note("Interrupted drill closed    /    Ready bay",4)

func record(label,data={}):
	var payload=data.duplicate(true)
	payload.result=label
	payload.elapsed=elapsed
	payload.route_m=distance
	payload.player_position=g.player.position
	if is_instance_valid(npc):
		payload.position=npc.position
	return g.commit("encounter","",payload)

func centers():
	if phase=="running":
		return {kind:npc.position+Vector3.UP*1.25}
	return {}

func spawn():
	npc=CharacterBody3D.new()
	npc.collision_mask=5
	npc.collision_layer=8
	g.yard.add_child(npc)
	var shape=CollisionShape3D.new()
	shape.shape=CapsuleShape3D.new()
	shape.shape.radius=.32
	shape.shape.height=1.82
	shape.position.y=.93
	npc.add_child(shape)
	npc.position=ROUTES[index][1]
	goal=ROUTES[index][2]
	npc.look_at(goal)
	rig=g.room.operator_body(npc)
	dress()
	enemy=Regions.new()
	enemy.build(g.yard,kind,32,rig,g.room)
	enemy.enable(false)
	npc.force_update_transform()

func dress():
	for part in [rig.torso]+rig.legs+rig.arms:
		for child in part.get_children():
			if child is MeshInstance3D:
				child.material_override=g.room.mat("d9cdb1" if part==rig.torso else "b78951")
			if child is Label3D:
				child.text="03"
	for a in rig.arms:
		g.room.box(a,Vector3(0,-.15,0),Vector3(.169,.065,.194),"+eba332")
	g.room.box(rig.torso,Vector3(0,.661,-.146),Vector3(.19,.057,.047),"222a31")
	g.room.box(rig.torso,Vector3(0,.331,-.167),Vector3(.176,.176,.024),"be522e",true)

func draw_path():
	if is_instance_valid(guide):
		guide.free()
	if phase=="idle" or not guide_on:
		return
	var a=ROUTES[index][1]
	var b=ROUTES[index][2]
	guide=g.room.group(g.yard)
	for i in range(0,int(a.distance_to(b))+1,2):
		g.room.box(guide,a.move_toward(b,i)+Vector3.UP*.014,Vector3(.13,.012,.13),"+86d5ba")

func start(n):
	if not g.outside() or n<0 or n>3 or not g.handling.interrupt("start") or not g.checkpoint() or not stop():
		return false
	index=n
	result=""
	last=""
	distance=0
	returning=false
	speed_scale=1
	timer=3
	elapsed=0
	phase="countdown"
	g.s.context={"id":g.s.ID.uuid(),"route":ROUTES[index][0],"kind":kind,"life":g.s.ID.uuid(),"opponent":g.s.ID.uuid()}
	g.place_player(ROUTES[index][4]+Vector3.UP*.006)
	spawn()
	draw_path()
	g.depot.glow.light_energy=4.0
	if not record("start"):
		clear()
		return false
	g.hud.ttl=0
	g.refresh()
	return true

func clear():
	g.s.live=""
	g.s.context={}
	phase="idle"
	if enemy!=null and is_instance_valid(enemy.root):
		enemy.root.free()
	enemy=null
	for n in [npc,guide,marker]:
		if is_instance_valid(n):
			n.free()
	npc=null
	guide=null
	marker=null
	if is_instance_valid(g.depot.glow):
		g.depot.glow.light_energy=.5

func stop():
	if phase in ["running","countdown"] and not record("aborted"):
		return false
	clear()
	return true

func abort():
	if g.handling.interrupt("abort") and g.checkpoint() and stop():
		g.place_player(Vector3(24,.006,-5))
		g.hud.note("Ready bay    /    N   Choose a drill")

func close():
	if phase in ["running","countdown"]:
		record("incomplete")

func end(reason):
	if phase!="running":
		return
	phase="finished"
	g.handling.held=false
	g.s.live=""
	enemy.enable(false)
	npc.collision_layer=0
	result=reason
	if not record(reason):
		g.hud.note("Drill ended. Check space on disk.",5)
	g.depot.glow.light_energy=.5

func animate(dt):
	var beat=distance*PI/.72
	var swing=sin(beat)
	rig.torso.position.y=1.02+.028*abs(swing)
	for j in 2:
		var sign_side=1 if j==0 else -1
		rig.legs[j].rotation.x=.38*swing*sign_side
		rig.arms[j].rotation.x=-.43*swing*sign_side
		rig.arms[j].rotation.z=-.1*sign_side
	enemy.debug=debug
	enemy.sync(dt)

func tick(dt):
	if phase=="idle" or phase=="finished":
		return
	if phase=="countdown":
		timer-=dt
		g.depot.glow.light_energy=2.5+2*cos(timer*TAU)
		if timer>.00001:
			return
		phase="running"
		g.s.live=kind
		enemy.enable(true)
		animate(0)
		g.recorder.audit_bodies={"player":g.body.audit(),"opponent":enemy.audit(),"kind":kind,"route":ROUTES[index][0]}
		g.recorder.line("anatomy_probe",g.recorder.audit_bodies)
		return
	elapsed+=dt
	var motion=npc.position.move_toward(goal,ROUTES[index][3]*speed_scale*dt)-npc.position
	var from=npc.position
	var collision=npc.move_and_collide(motion)
	distance+=npc.position.distance_to(from)
	animate(dt)
	if collision:
		end("obstruction")
		return
	if npc.position.distance_to(goal)<.0001:
		if index==0 and not returning:
			returning=true
			goal=ROUTES[index][1]
			npc.look_at(goal)
			animate(0)
		else:
			end("complete")

func shot(payload,hit,origin,key):
	var point=hit.get("position",origin-g.aim_basis().z*55)
	var c=payload.contacts[0] if payload.contacts else {}
	var raw=g.s.d.catalog[g.s.d.items[key].model].power
	var attack={"id":g.s.ID.uuid(),"source":g.s.d.player,"victim":g.s.context.opponent,"position":point,"origin":origin,"meters":c.get("meters",origin.distance_to(point)),"stance":stance(),"view":view(),"weapon":key,"model":g.s.d.items[key].model,"zone":c.get("zone",""),"result":"hit" if c else payload.reason.to_lower(),"raw":raw if c else 0,"effective":raw if c else 0,"mitigated":0,"before":null,"after":null,"elapsed":elapsed}
	return attack

func resolve(a):
	if a.zone!="":
		last=a.zone.capitalize()+"   %.1f m"%a.meters
		if is_instance_valid(marker):
			marker.free()
		marker=g.room.box(g.yard,a.position,Vector3.ONE*.053,"+ff623b",true)
		marker.visible=debug

func view():
	return "B" if g.orbiting else "A1" if g.first_person else "A3"

func stance():
	return "prone" if g.prone else "crouched" if g.crouched else "standing" if g.player.is_on_floor() else "airborne"

func hint():
	if phase=="finished":
		return result.to_upper()+"     /     T   Repeat     N   Drills     Backspace   Bay"
	return "U   Path      O   Regions      N   Drills      Backspace   Abort"

func display(h):
	if not g.outside():
		return
	if phase=="idle":
		return
	var x=h.size.x*.5-205
	h.draw_rect(Rect2(x,29,410,69),h.INK)
	h.label(Vector2(x+16,55),"0%d    /    %s"%( [index+1,ROUTES[index][0].to_upper()] ),18,h.TEAL)
	var status="READY   %d"%ceili(timer) if phase=="countdown" else result.to_upper() if phase=="finished" else "%.1f s"%elapsed
	h.label(Vector2(x+237,55),status,17,h.GOLD,156,HORIZONTAL_ALIGNMENT_RIGHT)
	h.label(Vector2(x+16,81),last if last!="" else "Follow the marked lane",16)
