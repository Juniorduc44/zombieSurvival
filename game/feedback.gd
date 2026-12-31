extends RefCounted
# v0.8.0c | original synthetic transients and bounded, cosmetic effects
var game
var clips={}
var pool=[]
var pointer=0
var transient=[]
var marks=[]
var guide=[]
var marker
var light
var sounds_played=0
var rng=RandomNumberGenerator.new()

func setup(g):
	game=g
	rng.seed=1337
	for i in 9:
		var speaker=AudioStreamPlayer.new()
		g.add_child(speaker)
		speaker.volume_db=-10
		pool.append(speaker)
	for k in ["dry","pistol","rifle","shotgun","swipe","toss","burst","step","mag","lock","plate","draw","warning","growl","impact"]:
		clips[k]=synthesize(k)
	var shot=load("res://game/alder/sidearm.wav")
	if shot is AudioStream:
		clips.pistol=shot
	for i in 25:
		var dot=g.room.box(g,Vector3.ZERO,Vector3.ONE*.036,"+74e9c8",true)
		dot.hide()
		guide.append(dot)
	marker=g.room.box(g,Vector3.ZERO,Vector3(.19,.19,.19),"+ffb547",true)
	marker.hide()
	light=OmniLight3D.new()
	g.add_child(light)
	light.light_color=Color("ffd080")
	light.omni_range=2
	light.light_energy=0

func synthesize(kind):
	var specs={"dry":[.058,1220,.82],"growl":[.47,78,.39],"impact":[.18,102,.63],"warning":[.055,2550,.36],"pistol":[.27,165,.62],"rifle":[.19,117,.74],"shotgun":[.46,77,.8],"swipe":[.18,305,.93],"toss":[.12,241,.65],"burst":[.63,59,.75],"step":[.142,93,.47],"mag":[.22,670,.69],"lock":[.13,482,.48],"plate":[.19,1270,.32],"draw":[.14,339,.65]}
	var opt=specs[kind]
	var stream=AudioStreamWAV.new()
	stream.mix_rate=22050
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	var buf=PackedByteArray()
	buf.resize(2*int(opt[0]*stream.mix_rate))
	var smooth=0.0
	for n in int(buf.size()/2):
		var t=n/22050.0
		var f=t/opt[0]
		var raw=rng.randf_range(-1,1)
		smooth=lerpf(smooth,raw,.23)
		var tone=sin(TAU*opt[1]*t*(1 if kind=="plate" else 1.28-.39*f))
		var noise=lerpf(raw,smooth,.54+f*.45)
		var env=exp(-5.8*f)*minf(1,t*1800)
		if kind=="swipe":
			env=sin(f*PI)*.42
		if kind in ["dry","mag","lock","draw"]:
			env=.7*env+.52*exp(-absf(f-.41)*35)
		if kind in ["step","plate"]:
			env*=.36
		if kind=="warning":
			env=0.0 if t<.022 else .88*exp(-165*(t-.022))
		buf.encode_s16(n*2,int(27800*env*lerpf(tone,noise,opt[2])))
	stream.data=buf
	return stream

func sound(key):
	var speaker=pool[pointer]
	pointer=(pointer+1)%pool.size()
	speaker.stream=clips[key]
	speaker.pitch_scale=rng.randf_range(.96,1.04)
	if DisplayServer.get_name()!="headless":
		speaker.play()
	sounds_played+=1

func preview(points):
	for j in guide.size():
		guide[j].visible=j<points.size()
		if j<points.size():
			guide[j].position=points[j]
	marker.visible=not points.is_empty()
	if marker.visible:
		marker.position=points.back()

func add_fx(node,life,mode,velocity=Vector3.ZERO,path=[]):
	if transient.size()>=40:
		transient.pop_front().node.queue_free()
	transient.append({"node":node,"ttl":life,"life":life,"mode":mode,"velocity":velocity,"path":path})

func respond(k,hit,path,contact):
	var g=game
	sound(["pistol","rifle","shotgun","swipe","toss"][k])
	if k==4:
		var ball=g.room.box(g,path[0],Vector3.ONE*.133,"+f3ac45",true)
		add_fx(ball,.69,"arc",Vector3.ZERO,path)
		return
	if contact:
		sound("impact" if g.at_home() or (g.outside() and g.drill.kind=="infected") else "plate")
	if k==3:
		return
	var weapon=g.visible_weapon()
	var muzzle=weapon.find_child("Muzzle",true,false) if weapon else null
	var tip=muzzle.global_position if muzzle else weapon.to_global(Vector3(.156 if k==0 else .53,.047,0))
	var flash=g.room.box(g,tip,Vector3(.091,.094,.193),"+ffcb63",true)
	flash.basis=g.aim_basis().scaled_local(Vector3(.091,.094,.193))
	add_fx(flash,.058,"flash")
	light.position=tip
	light.light_energy=3.25
	var shell
	if k==0:
		shell=MeshInstance3D.new()
		var brass=CylinderMesh.new()
		brass.radial_segments=12
		brass.top_radius=.0047
		brass.bottom_radius=.005
		brass.height=.019
		shell.mesh=brass
		shell.material_override=g.room.mat("d2a158")
		g.add_child(shell)
		shell.global_position=weapon.to_global(Vector3(.033,.073,.019))
	else:
		shell=g.room.box(g,weapon.global_position,Vector3(.021,.018,.044),"d2a158",true)
	add_fx(shell,1.42,"shell",g.aim_basis().x*rng.randf_range(1.1,2.4)+Vector3.UP*1.96)
	if hit.is_empty():
		return
	var p=hit.position+hit.normal*.005
	if contact and (g.at_home() or g.outside()):
		return
	var stamp=g.room.box(g,p,Vector3(.037,.037,.012),"181f20",true)
	if hit.normal.length()>.8:
		stamp.look_at(p+hit.normal,Vector3.UP if absf(hit.normal.y)<.95 else Vector3.RIGHT)
	marks.append(stamp)
	if marks.size()>64:
		marks.pop_front().queue_free()

func advance(dt):
	light.light_energy=maxf(0,light.light_energy-54*dt)
	for a in transient.duplicate():
		a.ttl-=dt
		var t=clampf(1-a.ttl/a.life,0,1)
		var node=a.node
		match a.mode:
			"arc":
				var idx=t*(a.path.size()-1)
				node.position=a.path[int(idx)].lerp(a.path[ceili(idx)],idx-int(idx))
			"shell":
				a.velocity.y-=9.8*dt
				node.position+=a.velocity*dt
				node.rotation+=Vector3(8,12,4)*dt
				if node.position.y<.035:
					node.position.y=.035
					a.velocity.y=absf(a.velocity.y)*.29
					a.velocity.x*=.45
					a.velocity.z*=.45
			"burst":
				node.scale=Vector3.ONE*(.28+t*1.18)
		if a.ttl<=0:
			if a.mode=="arc":
				sound("burst")
				add_fx(game.room.box(game,node.position,Vector3.ONE*.14,"+ff9446",true),.14,"burst")
				for n in 12:
					var dir=Vector3(cos(n*TAU/12),.38,sin(n*TAU/12))
					add_fx(game.room.box(game,node.position,Vector3.ONE*.043,"+ffcb6c",true),.29,"shell",dir*3.45)
			node.queue_free()
			transient.erase(a)
