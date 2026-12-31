extends RefCounted
# v0.8.0c | retired depot worker. Pose and strike share the same right hand joint.
const Contact=preload("res://core/contact.gd")
const R=Contact.RULES
var hp=100.0
var player_hp=100.0
var injury={"left":0.0,"right":0.0}
var stage="walk"
var time=0.0
var swing_id=""
var previous=Vector3.ZERO
var landed=false
var wound=""
var flash=0.0
var counter=0
var last_source=""
var final_id=""
var shield=false
var cover
var physics_ball=SphereShape3D.new()

func _init():
	physics_ball.radius=R.hand_radius

func dress(d):
	var r=d.rig
	var p=d.g.room
	for part in [r.torso]+r.arms+r.legs:
		for child in part.get_children():
			if child is Label3D:
				child.hide()
			if child is MeshInstance3D:
				var col="7c3c32" if part==r.torso else "283537" if part in r.legs else "724736"
				if part==r.torso and child.position.y>.48:
					col="80876a" if child.position.y<.69 else "333934"
				if part==r.torso and child.position.y>.62 and absf(child.position.x)>.145:
					child.hide()
				if part in r.arms and child.position.y< -.27:
					col="767f60"
				child.material_override=p.mat(col)
	p.box(r.torso,Vector3(0,.58,-.086),Vector3(.172,.113,.126),"81806a",true)
	p.box(r.torso,Vector3(0,.59,-.151),Vector3(.10,.032,.011),"32292a").rotation.z=-.18
	for side in [-1,1]:
		p.box(r.torso,Vector3(side*.058,.658,-.128),Vector3(.067,.042,.035),"232729",true)
		p.box(r.torso,Vector3(side*.058,.656,-.145),Vector3(.026,.019,.008),"+decb72",true)
		p.box(r.torso,Vector3(side*.13,.276,-.159),Vector3(.061,.38,.027),"ae8742").rotation.z=side*.1
		p.box(r.torso,Vector3(side*.13,.28,.207),Vector3(.06,.37,.042),"91723a")
	p.box(r.torso,Vector3(0,.139,-.171),Vector3(.404,.035,.018),"d2ccb4")
	p.box(r.torso,Vector3(.105,.319,-.191),Vector3(.065,.093,.022),"ded4ac").rotation.z=-.25
	for i in 3:
		p.box(r.torso,Vector3(-.04+i*.04,.591,-.157),Vector3(.014,.009,.005),"b7ac86")
	for i in 5:
		p.box(r.torso,Vector3(-.177+.083*i,.013,-.136),Vector3(.083,.12+.027*(i%3),.072),"633934").rotation.z=sin(i)*.12
	if shield and d.index==3:
		cover=p.solid(d.g.yard,Vector3(24,1.02,-11.58),Vector3(1.48,2.04,.052),"36575b")
		# Narrow viewing slot is covered by the transparent training panel.
		var visor=StandardMaterial3D.new()
		visor.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		visor.albedo_color=Color("69bccc39")
		cover.get_child(1).material_override=visor
		for side in [-1,1]:
			p.box(cover,Vector3(side*.735,0,0),Vector3(.047,2.04,.06),"b09447")
		p.box(cover,Vector3(0,-.55,0),Vector3(1.47,.073,.062),"+eba342")

func pose(d):
	var r=d.rig
	var beat=d.distance*PI/.72
	var wave=sin(beat) if stage=="walk" else 0.0
	r.torso.rotation=Vector3(-.155+.044*wave,.08*wave,.065+.056*wave)
	r.torso.position=Vector3(0,1.003+.021*abs(wave),-.03)
	r.arms[0].rotation=Vector3(.75-.27*wave,-.12,-.14)
	r.arms[1].rotation=Vector3(.43+.3*wave,.04,.12)
	for j in 2:
		var hurt=injury["left" if j==0 else "right"]>=R.leg_threshold
		r.legs[j].rotation.x=wave*(1 if j==0 else -1)*(.16 if hurt else .39)
	# Successive swings alternate overhead and low arcs. Only geometric contact picks the region.
	var low=counter%2==1 if not landed else (counter-1)%2==1
	if stage=="windup":
		var t=smoothstep(0.0,R.windup,time)
		r.arms[1].rotation=Vector3(.43+(1.24 if low else 2.09)*t,.04+.17*t,.12-.1*t)
		r.torso.rotation.x=-.155+.09*t
	elif stage=="sweep":
		var t=smoothstep(0.0,R.swing,time)
		r.arms[1].rotation=Vector3(1.67-.99*t if low else 2.52-1.84*t,.21+.34*t,.02)
		r.torso.rotation.x=-.065-.195*t
		r.torso.position.z=-.03-.129*sin(PI*t)
		if low:
			r.torso.position.y-=.18*sin(PI*t)
	elif stage=="recover":
		var t=smoothstep(0.0,.78,time)
		r.arms[1].rotation=Vector3(.68-.25*t,.55-.51*t,.02+.10*t)
		r.torso.rotation.x=-.26+.105*t

func strike(d):
	stage="windup"
	time=0.0
	landed=false
	swing_id=d.g.s.ID.uuid()
	d.g.recorder.line("windup",{"id":swing_id,"life":d.g.s.context.life})
	d.g.handling.fx.sound("growl")

func process_attack(d,dt):
	time+=dt
	d.animate(dt)
	var palm=d.enemy.zones.right_hand.b.global_position
	if stage=="windup" and time>=R.windup-.000001:
		stage="sweep"
		previous=palm
		time=0.0
		d.g.handling.fx.sound("swipe")
	elif stage=="sweep":
		if not landed:
			sweep(d,previous,palm)
		previous=palm
		if time>=R.swing-.000001 and d.phase=="running":
			if not landed:
				apply_strike(d,"evaded","",palm)
			stage="recover"
			time=0
	elif stage=="recover" and time>=R.recovery-.000001:
		if d.mind!=null:
			stage="walk"
			return
		if d.intercepted and d.npc.position.distance_to(d.g.player.position)>1.35:
			d.intercepted=false
			stage="walk"
			d.npc.look_at(d.goal)
		elif d.npc.position.distance_to(d.g.player.position)>1.35 or (counter>=1 and shield):
			d.end("complete")
		else:
			if d.intercepted:
				d.face_player()
			strike(d)

func sweep(d,a,b):
	var space=d.g.get_world_3d().direct_space_state
	var q=PhysicsShapeQueryParameters3D.new()
	q.shape=physics_ball
	q.margin=.001
	var shoulder=d.enemy.zones.right_shoulder.b.global_position
	var count=maxi(1,ceili(a.distance_to(b)/.031))
	for i in range(count+1):
		var p=a.lerp(b,float(i)/count)
		var barrier=d.g.ray(shoulder,p,1)
		if barrier:
			apply_strike(d,"blocked","",barrier.position)
			return
		q.transform=Transform3D(Basis.IDENTITY,p)
		q.collision_mask=1
		if not space.intersect_shape(q,1).is_empty():
			apply_strike(d,"blocked","",p)
			return
		q.collision_mask=16
		var contact=space.get_rest_info(q)
		if contact:
			var region=instance_from_id(contact.collider_id)
			if is_instance_valid(region) and region.has_meta("zone"):
				if d.g.ray(shoulder,contact.point,1):
					apply_strike(d,"blocked","",p)
				else:
					apply_strike(d,"hit",region.get_meta("zone"),contact.point)
				return

func apply_strike(d,outcome,zone,point):
	if landed or d.phase!="running" or player_hp<=0 or hp<=0:
		return false
	var g=d.g
	var a={"id":swing_id,"source":g.s.context.opponent,"victim":g.s.d.player,"zone":zone,"position":point,"origin":d.npc.position,"meters":d.npc.position.distance_to(g.player.position),"stance":d.stance(),"view":d.view(),"weapon":"right_hand","model":"infected","result":outcome,"raw":R.strike if zone!="" else 0.0,"elapsed":d.elapsed}
	Contact.damage(a,player_hp,true)
	if not g.checkpoint() or not g.commit("encounter","",{"result":"strike","attack":a},swing_id):
		d.end("incomplete")
		return false
	landed=true
	counter+=1
	player_hp=a.after
	if zone!="":
		g.s.context.hurt=true
		wound=zone
		flash=.7
		g.body.flash(zone)
		g.handling.fx.sound("impact")
		d.last="Received   "+zone.capitalize()+"    −%.0f HP"%a.effective
	else:
		d.last="Strike   /   "+outcome.to_upper()
	if player_hp<=0:
		final_id=a.id
		last_source=a.source
		d.end("death")
	return true

func prepare(a):
	Contact.damage(a,hp)
	var leg=Contact.side(a.zone)
	a.new_slow=leg!="" and maxf(injury.left,injury.right)<R.leg_threshold and injury[leg]+a.effective>=R.leg_threshold and not a.lethal

func resolve(d,a):
	hp=a.after
	var leg=Contact.side(a.zone)
	if leg!="":
		injury[leg]+=a.effective
	if a.new_slow:
		d.speed_scale=R.slow
		d.last="Leg injured    /    Speed −35%"
	if hp<=0:
		last_source=a.source
		final_id=a.id
		d.end("defeat")

func collapse(d,dt):
	time=minf(.76,time+dt)
	var amount=smoothstep(0.0,.75,time)
	var victim=d.npc if d.result=="defeat" else d.g.actor
	victim.rotation.x=1.47*amount
	victim.position.y=.2*amount
	if d.result=="death" and not d.g.orbiting and d.g.first_person:
		d.g.cam.position.y=1.64-amount*1.24
		if is_instance_valid(d.g.view_prop):
			d.g.view_prop.hide()
	if time>=.75:
		d.phase="finished"
		if d.result=="death":
			d.g.actor.rotation.x=0
			d.g.actor.position.y=0
			d.g.place_player(Vector3(24,.006,-5))
			d.g.hud.note("Returned to ready bay    /    T   Fresh life",3)
