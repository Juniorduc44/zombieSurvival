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

func sound(d,what,pos):
	if not HEARING.has(what):
		return
	var listener=d.npc.position+Vector3.UP*1.54
	var blocked=not d.g.ray(listener,pos+Vector3.UP*.8,1).is_empty()
	var limit=HEARING[what]*(.68 if blocked else 1.0)
	if listener.distance_to(pos+Vector3.UP*.8)>limit:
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
		sound(d,category,d.g.player.position)

func sight(d):
	var actor=d.npc
	var eye=actor.position+Vector3.UP*1.58
	var p=d.g.player.position+Vector3.UP*d.g.eye_height()
	var offset=p-eye
	var flat=Vector3(offset.x,0,offset.z)
	var reach=8.0 if d.g.prone else 13.0 if d.g.crouched else 18.0
	if offset.length()>reach or (flat.length()>1.25 and (-actor.basis.z).dot(flat.normalized())<.5):
		return false
	return d.g.ray(eye,p,1).is_empty()

func face(d,pos,dt):
	var v=pos-d.npc.position
	if Vector2(v.x,v.z).length()>.01:
		d.npc.rotation.y=rotate_toward(d.npc.rotation.y,atan2(-v.x,-v.z),dt*3.8)

func sense(d,dt):
	seen=sight(d)
	var heard=hearing_delay>0
	hearing_delay=maxf(0.0,hearing_delay-dt)
	if seen or heard:
		blind=0
		memory=d.g.player.position if seen else audio_pos
		memory.y=0
		var loud=heard and HEARING[source]>=30
		if seen:
			alert=minf(1,alert+dt*(.75 if d.g.prone else 1.2 if d.g.crouched else 2.3))
		if loud or active_alert:
			alert=1
		if alert>=1:
			transition(d,"alert",source if heard else "sight")
		else:
			transition(d,"suspicious",source if heard else "sight")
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
	if seen and active_alert and delta.length()<=.85:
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
