extends RefCounted
# v0.8.0c | Routes use world metres, time in physics seconds.
const ROUTES=[
	["Crossing",Vector3(8,0,-18),Vector3(40,0,-18),1.5,Vector3(24,0,-10)],
	["Occlusion",Vector3(17,0,-35),Vector3(38,0,-35),1.5,Vector3(24,0,-10)],
	["Approach",Vector3(18,0,-55),Vector3(18,0,-12),2.0,Vector3(18,0,-10)],
	["Contact",Vector3(24,0,-22),Vector3(24,0,-12),1.4,Vector3(24,0,-10)],
	["Hunt",Vector3(19,0,-40),Vector3(19,0,-21),2.7,Vector3(19,0,-21)]]
var retry_in=0.0
var mind
const Awareness=preload("res://game/awareness.gd")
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
var intercepted=false
var result=""
var last=""
var marker
var kind="infected"
var selected_kind="infected"
var shield_next=false
var fight
const Infected=preload("res://game/infected.gd")
const Contact=preload("res://core/contact.gd")
var speed_scale=1.0

func setup(game):
	g=game
	g.recorder.routes=ROUTES
	var prior={}
	for e in g.s.d.events.values():
		if e.type=="encounter" and e.outcome.result not in ["strike","awareness","pursuit"]:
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
	if fight!=null:
		if mind!=null and label=="defeat":
			payload.stealth=not mind.ever_alerted
		payload.final_attack=fight.final_id
		payload.final_source=fight.last_source
		payload.player_hp=fight.player_hp
		payload.enemy_hp=fight.hp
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
	if fight!=null:
		fight.dress(self)
		return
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
	if phase=="idle" or not guide_on or index==4:
		return
	var a=ROUTES[index][1]
	var b=ROUTES[index][2]
	guide=g.room.group(g.yard)
	for i in range(0,int(a.distance_to(b))+1,2):
		g.room.box(guide,a.move_toward(b,i)+Vector3.UP*.014,Vector3(.13,.012,.13),"+86d5ba")

func start(n):
	if not g.outside() or n<0 or n>=ROUTES.size() or not g.handling.interrupt("start") or not g.checkpoint() or not stop():
		return false
	retry_in=0
	index=n
	kind="infected" if index==4 else selected_kind
	mind=Awareness.new() if index==4 else null
	fight=Infected.new() if kind=="infected" else null
	if fight!=null:
		fight.shield=shield_next and index==3
	result=""
	last=""
	distance=0
	returning=false
	intercepted=false
	speed_scale=1
	timer=3
	elapsed=0
	phase="countdown"
	g.s.context={"id":g.s.ID.uuid(),"route":ROUTES[index][0],"kind":kind,"life":g.s.ID.uuid(),"opponent":g.s.ID.uuid()}
	var mark=ROUTES[index][4]+Vector3.UP*.006
	if index==3 and fight!=null:
		mark.z=-11.16
	g.s.context["shield"]=fight!=null and fight.shield
	g.s.context["mark"]=mark
	g.place_player(mark)
	spawn()
	if index==0 and not g.orbiting:
		g.yaw=atan2(16.0,8.0)
		g.actor.rotation.y=g.yaw
		g.camera()
	draw_path()
	g.depot.glow.light_energy=4.0
	g.depot.beacon.material_override=g.room.mat("+ffaa32")
	if not record("start"):
		clear()
		return false
	g.hud.ttl=0
	g.refresh()
	return true

func clear():
	retry_in=0
	mind=null
	g.actor.rotation.x=0
	g.actor.position.y=0
	if fight!=null and is_instance_valid(fight.cover):
		fight.cover.free()
	fight=null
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
	if phase!="idle" and not g.checkpoint():
		return false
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
	g.checkpoint()
	phase="finished"
	g.handling.interrupt("drill_end")
	if reason in ["death","defeat"]:
		phase="collapse"
		fight.time=0
		if reason=="death":
			g.body.enable(false)
	g.handling.held=false
	g.s.live=""
	enemy.enable(false)
	npc.collision_layer=0
	if reason in ["complete","obstruction"] and fight!=null:
		npc.hide()
		last="Survived with %.2f HP   /   Practice only"%fight.hp
	if reason=="defeat":
		last="Kill confirmed    /    Free practice"
	if reason=="death":
		last="You died    /    Resetting at the bay"
	result=reason
	if mind!=null and reason in ["defeat","death"]:
		retry_in=5.0
	if not record(reason):
		g.hud.note("Drill ended. Check space on disk.",5)
	g.depot.glow.light_energy=.5
	g.s.context={}

func animate(dt):
	var beat=distance*PI/.72
	var swing=sin(beat)
	rig.torso.position.y=1.02+.028*abs(swing)
	for j in 2:
		var sign_side=1 if j==0 else -1
		rig.legs[j].rotation.x=.38*swing*sign_side
		rig.arms[j].rotation.x=-.43*swing*sign_side
		rig.arms[j].rotation.z=-.1*sign_side
	if fight!=null:
		fight.pose(self)
	enemy.debug=debug
	enemy.sync(dt)

func tick(dt):
	if fight!=null:
		fight.flash=maxf(0,fight.flash-dt)
	if is_instance_valid(marker):
		marker.visible=debug
	if phase=="collapse":
		fight.collapse(self,dt)
		return
	if phase=="finished" and retry_in>0:
		retry_in=maxf(0,retry_in-dt)
		if retry_in<=0:
			g.request_drill(4,"auto")
		return
	if phase=="idle" or phase=="finished":
		return
	if phase=="countdown":
		timer-=dt
		g.depot.glow.light_energy=2.5+2*cos(timer*TAU)
		g.depot.beacon.material_override=g.room.mat("+ffb83a" if cos(timer*TAU)>0 else "8e601c")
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
	if mind!=null:
		mind.tick(self,dt)
		return
	if fight!=null and (index==3 or intercepted):
		if fight.stage!="walk":
			fight.process_attack(self,dt)
			return
		var diff=g.player.position-npc.position
		if diff.z>=0.0 and diff.z<=.852 and absf(diff.x)<.62:
			fight.strike(self)
			return
	var motion=npc.position.move_toward(goal,ROUTES[index][3]*speed_scale*dt)-npc.position
	var from=npc.position
	var collision=npc.move_and_collide(motion)
	distance+=npc.position.distance_to(from)
	animate(dt)
	if collision:
		var player_contact=collision.get_collider()==g.player
		g.recorder.line("route_contact",{"player":player_contact,"point":collision.get_position(),"route":index,"drill":g.s.context.id})
		if player_contact and fight!=null:
			intercepted=true
			face_player()
			fight.strike(self)
			g.hud.note("Intercepted    /    Sidestep or counter",.6)
			return
		end("obstruction")
		return
	if npc.position.distance_to(goal)<.0001:
		if index==3 and fight!=null:
			fight.strike(self)
		elif index==0 and not returning:
			returning=true
			goal=ROUTES[index][1]
			npc.look_at(goal)
			animate(0)
		else:
			end("complete")

func blast_contact(point,hit,radius):
	if hit.has("collider") and hit.collider.get_meta("target","")==kind:
		return {"zone":hit.collider.get_meta("zone"),"distance":0.0,"radius":radius,"direct":true}
	var start=point+hit.get("normal",Vector3.ZERO)*.01
	var nearest={}
	var limit=radius
	var low=point.y-npc.position.y<=.45
	var lower={}
	for name in enemy.zones:
		var region=enemy.zones[name]
		var half=region.cs.shape.size*.5
		var local=region.b.to_local(point).clamp(-half,half)
		var surface=region.b.to_global(local)
		var gap=surface.distance_to(point)
		if gap>=radius or not g.ray(start,surface,1).is_empty():
			continue
		var candidate={"zone":name,"distance":gap,"radius":radius,"direct":false}
		if name=="head" and gap<=Contact.HEAD_BLAST:
			return candidate
		if low and Contact.side(name)!="" and gap<lower.get("distance",radius):
			lower=candidate
		if gap<limit:
			nearest=candidate
			limit=gap
	return lower if lower else nearest

func shot(payload,hit,origin,key,blast={}):
	var point=hit.get("position",origin-g.aim_basis().z*55)
	var c=payload.contacts[0] if payload.contacts else {}
	var raw=g.s.d.catalog[g.s.d.items[key].model].power
	var attack={"id":g.s.ID.uuid(),"source":g.s.d.player,"victim":g.s.context.opponent,"position":point,"origin":origin,"meters":c.get("meters",origin.distance_to(point)),"stance":stance(),"view":view(),"weapon":key,"model":g.s.d.items[key].model,"zone":c.get("zone",""),"result":"hit" if c else payload.reason.to_lower(),"raw":raw if c else 0,"effective":raw if c else 0,"mitigated":0,"before":null,"after":null,"elapsed":elapsed}
	if blast:
		attack.blast=blast
		attack.zone=blast.zone
	if fight!=null:
		fight.prepare(attack)
	return attack

func resolve(a):
	if a.zone!="":
		last=a.zone.capitalize()+"   %.1f m"%a.meters
		if is_instance_valid(marker):
			marker.free()
		marker=g.room.box(g.yard,a.position,Vector3.ONE*.053,"+ff623b",true)
		marker.visible=debug
	if fight!=null:
		fight.resolve(self,a)

func view():
	return "B" if g.orbiting else "A1" if g.first_person else "A3"

func stance():
	return "prone" if g.prone else "crouched" if g.crouched else "standing" if g.player.is_on_floor() else "airborne"

func hint():
	if phase=="collapse":
		return "ENCOUNTER ENDED"
	if phase=="finished" and retry_in>0:
		return "Next hunt in %d s     /     T   Now      Backspace   Leave"%ceili(retry_in)
	if phase=="finished":
		return result.to_upper()+"     /     T   Repeat     N   Drills     Backspace   Bay"
	if index==4:
		return "Hunt    /    O   Regions     T   Retry     Backspace   Leave"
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
	if phase in ["collapse","finished"] and fight!=null:
		status="KILLED" if result=="defeat" else "YOU DIED" if result=="death" else "NO KILL"
	if phase=="running" and mind!=null:
		mind.display(self,h)
	h.label(Vector2(x+237,55),status,17,h.GOLD,156,HORIZONTAL_ALIGNMENT_RIGHT)
	if fight!=null:
		show_health(h)
	h.label(Vector2(x+16,81),last if last!="" else "Stay out of sight or make noise" if index==4 else "Follow the marked lane",16)

func show_health(h):
	var x=h.size.x-230
	var y=181
	var red=Color("ff7358")
	h.draw_rect(Rect2(x,y,198,246),h.INK)
	h.label(Vector2(x+14,y+24),"INFECTED     %05.1f"%fight.hp,16,h.GOLD)
	h.draw_rect(Rect2(x+15,y+34,168,6),Color("3a4345"))
	h.draw_rect(Rect2(x+15,y+34,1.68*fight.hp,6),h.GOLD)
	h.label(Vector2(x+14,y+68),"YOU                 %03d"%fight.player_hp,16,h.TEAL)
	h.draw_rect(Rect2(x+15,y+78,168,6),Color("3a4345"))
	h.draw_rect(Rect2(x+15,y+78,1.68*fight.player_hp,6),red if fight.flash>0 else h.TEAL)
	var parts=preload("res://core/anatomy.gd").parts()
	for zone in parts:
		var p=parts[zone]
		var mid=Vector2(x+99+p[0]*65,y+213-p[1]*62)
		var dims=Vector2(p[2]*59,p[3]*59)
		var tint=Color("809793")
		if zone==fight.wound:
			tint=Color.WHITE if fight.flash>.39 else red
		h.draw_rect(Rect2(mid-dims/2,dims),tint)
	h.label(Vector2(x+2,y+234),fight.wound.capitalize() if fight.wound!="" else "NO INJURY",15,red if fight.wound!="" else h.TEAL,194,HORIZONTAL_ALIGNMENT_CENTER)
	if phase=="running" and fight.stage=="windup":
		h.draw_rect(Rect2(h.size.x*.5-120,168,240,40),Color("982e19ef"))
		h.label(Vector2(h.size.x*.5-120,195),"SIDESTEP",20,Color.WHITE,240,HORIZONTAL_ALIGNMENT_CENTER)
	if fight.flash>.38:
		h.draw_rect(Rect2(Vector2.ZERO,h.size),red,false,10)

func face_player():
	var p=g.player.position
	p.y=npc.position.y
	if p.distance_to(npc.position)>.01:
		npc.look_at(p)
		animate(0)
