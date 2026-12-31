extends RefCounted
# v0.8.1a  |  The observer learns a position only from sight or audible events.
const HEARING={"walking":7.0,"sprinting":14.0,"crouching":3.2,"crawling":1.4,"Pistol":34.0,"Rifle":46.0,"Shotgun":42.0,"Knife":2.0,"Training grenade":40.0}
var state="quiet"
var stimulus="watching"
var memory=Vector3.ZERO
var alert=0.0
var seen=false
var nav=preload("res://game/yard_path.gd").new()
var searching=0.0
var following=false
var last_detection=""
var blind=0.0
var noise_m=0.0
var active_alert=false
var ever_alerted=false
var hearing_delay=0.0
var source=""
var audio_pos=Vector3.ZERO

func transition(d,next,why):
	if state==next:
		return
	var old=state
	state=next
	stimulus=why
	var first=next=="alert" and not active_alert
	if first:
		active_alert=true
		ever_alerted=true
		last_detection=why
	var escaped=active_alert and next=="quiet"
	if next=="quiet":
		active_alert=false
	var info={"avoided":not escaped and next=="quiet","prior":old,"state":next,"cue":why,"observer":d.npc.position,"memory":memory,"first":first,"escaped":escaped}
	d.g.recorder.line("awareness",info)
	if not d.record("awareness",info):
		d.g.hud.note("Could not save awareness event")

func sound(d,what,pos,effect=""):
	if not HEARING.has(what):
		return
	var listener=d.npc.position+Vector3.UP*1.54
	var blocked=not d.g.ray(listener,pos.move_toward(listener,.01),1).is_empty()
	var limit=HEARING[what]*(.68 if blocked else 1.0)
	var audible=listener.distance_to(pos)<=limit
	if effect!="":
		d.g.recorder.line("sound",{"effect":effect,"cue":what,"point":pos,"blocked":blocked,"radius":limit,"audible":audible})
	if not audible:
		return
	if hearing_delay<=0 or HEARING[what]>=HEARING.get(source,0):
		source=what
		audio_pos=pos
		hearing_delay=.25

func foot(d,meters,category):
	if not HEARING.has(category):
		return
	noise_m+=meters
	if noise_m>=.75:
		noise_m=fmod(noise_m,.75)
		sound(d,category,d.g.player.position+Vector3.UP*.8)

const STANDING=18.0
const CROUCHED=13.0
const PRONE_DAY=CROUCHED*.8
const PRONE_DARK=8.0
var exposed=""
var reach=0.0
var distance_m=0.0

func daylight(g):
	var sun=g.depot.sun
	if sun!=null and is_instance_valid(sun) and sun.is_visible_in_tree():
		return sun
	if g.house!=null and is_instance_valid(g.house) and g.house.is_inside_tree() and g.house.sun!=null and g.house.sun.is_visible_in_tree():
		return g.house.sun
	return null

func sight_range(g):
	if not g.prone:
		return CROUCHED if g.crouched else STANDING
	var sun=daylight(g)
	if sun==null or sun.light_energy<=0:
		return PRONE_DARK
	var motion=g.player.get_position_delta()
	if Vector2(motion.x,motion.z).length()>.00001:
		return PRONE_DAY
	# Stationary in daylight gets concealment only in full shade.
	for zone in g.body.zones.values():
		var point=zone.b.global_position
		if g.ray(point,point+sun.global_basis.z*80,1).is_empty():
			return PRONE_DAY
	return PRONE_DARK

func visible_region(g,eye):
	# Check all animated hit regions. Try centres first, then extremities
	# for a partially exposed head, hand, foot or other body part.
	for name in g.body.zones:
		var region=g.body.zones[name]
		if g.ray(eye,region.b.global_position,1).is_empty():
			return name
	for name in g.body.zones:
		var region=g.body.zones[name]
		var frame=region.b.global_transform
		var half=region.cs.shape.size*.5
		for i in 8:
			var corner=Vector3(1 if i&1 else -1,1 if i&2 else -1,1 if i&4 else -1)
			if g.ray(eye,frame*(half*corner),1).is_empty():
				return name
	return ""

func sight(d):
	var actor=d.npc
	var flat=d.g.player.position-actor.position
	flat.y=0
	distance_m=flat.length()
	reach=sight_range(d.g)
	exposed=""
	if not seen:
		if distance_m>reach or (distance_m>1.25 and (-actor.basis.z).dot(flat.normalized())<.5):
			return false
	exposed=visible_region(d.g,actor.position+Vector3.UP*1.58)
	# Nearby cover retains contact, never live coordinates or strike permission.
	return exposed!="" or (seen and distance_m<=reach)

func shadow_point(d):
	var g=d.g
	var sun=daylight(g)
	if sun==null or distance_m>STANDING or not sun.shadow_enabled or sun.light_energy<=0:
		return null
	var eye=d.npc.position+Vector3.UP*1.58
	# A low stance in an open lane still benefits from its shorter range.
	var to_player=g.player.position-d.npc.position
	to_player.y=0
	if distance_m>reach and (-d.npc.basis.z).dot(to_player.normalized())>=.5 and visible_region(g,eye)!="":
		return null
	var light=sun.global_basis.z
	# Project sunlit anatomy onto the first solid receiver, independently
	# of the camera and the visibility of the first-person player mesh.
	for name in ["head","left_hand","right_hand","upper_torso","pelvis","left_foot","right_foot"]:
		var part=g.body.zones[name].b.global_position
		if not g.ray(part,part+light*80,1).is_empty():
			continue
		var hit=g.ray(part,part-light*STANDING,1)
		if hit.is_empty():
			continue
		var offset=hit.position-d.npc.position
		offset.y=0
		if offset.length()>STANDING or (offset.length()>1.25 and (-d.npc.basis.z).dot(offset.normalized())<.5):
			continue
		if hit.normal.dot(eye-hit.position)>0 and g.ray(eye,hit.position+hit.normal*.01,1).is_empty():
			return hit.position
	return null

func face(d,pos,dt):
	var v=pos-d.npc.position
	if Vector2(v.x,v.z).length()>.01:
		d.npc.rotation.y=rotate_toward(d.npc.rotation.y,atan2(-v.x,-v.z),dt*3.8)

func sense(d,dt):
	var prior=seen
	var was_visible=exposed!=""
	seen=sight(d)
	var visible=exposed!=""
	if prior!=seen or was_visible!=visible:
		d.g.recorder.line("sight",{"prior":prior,"contact":seen,"region":exposed,"distance_m":distance_m,"range_m":reach})
	var heard=hearing_delay>0
	hearing_delay=maxf(0.0,hearing_delay-dt)
	var shadow=null if seen or heard else shadow_point(d)
	if visible or heard:
		blind=0
		memory=d.g.player.position if visible else audio_pos
		memory.y=0
		var loud=heard and HEARING[source]>=30
		if visible:
			alert=minf(1,alert+dt*(.75 if d.g.prone else 1.2 if d.g.crouched else 2.3))
		if loud or active_alert:
			alert=1
		if alert>=1:
			transition(d,"alert",source if heard else "sight")
		else:
			transition(d,"suspicious",source if heard else "sight")
	elif shadow!=null:
		blind=0
		memory=Vector3(shadow.x,0,shadow.z)
		transition(d,"suspicious","shadow")
	elif seen:
		blind=0
	else:
		blind+=dt
		alert=maxf(0,alert-dt*.4)
		if state in ["alert","suspicious"] and blind>.45:
			transition(d,"search","last position")
		if state=="search" and ((not following and blind>4.5) or searching>=3.2 or blind>22):
			transition(d,"quiet","lost contact")
	if state!="quiet" and d.fight.stage=="walk" and searching==0:
		face(d,memory,dt)

var hidden=0.0
var chase=0.0
var pursued_m=0.0

func flush(d):
	if hidden+chase<=0:
		return true
	if not d.record("pursuit",{"hidden":hidden,"chase":chase,"meters":pursued_m}):
		return false
	hidden=0
	chase=0
	pursued_m=0
	return true

func tick(d,dt):
	following=true
	sense(d,dt)
	if active_alert:
		chase+=dt
	elif state=="quiet":
		hidden+=dt
	if d.fight.stage!="walk":
		d.fight.process_attack(d,dt)
		return
	var start=d.distance
	var delta=memory-d.npc.position
	delta.y=0
	if state!="search":
		searching=0
	if exposed!="" and active_alert and delta.length()<=.85:
		d.face_player()
		d.fight.strike(d)
		return
	if state=="search" and delta.length()<=.9:
		searching+=dt
		d.npc.rotation.y+=dt*2
	elif state!="quiet" and delta.length()>.80:
		nav.follow(d,memory,dt,(2.7 if active_alert else 1.5)*d.speed_scale)
	if active_alert:
		pursued_m+=d.distance-start
	d.animate(dt)

func display(d,h):
	var x=h.size.x*.5-205
	var col=h.GOLD if state!="quiet" else h.TEAL
	h.draw_rect(Rect2(x,100,410,40),h.INK)
	h.label(Vector2(x+16,126),state.to_upper()+"    /    "+stimulus,16,col)
	h.draw_rect(Rect2(x+300,117,94,6),Color("455152"))
	h.draw_rect(Rect2(x+300,117,94*alert,6),col)
