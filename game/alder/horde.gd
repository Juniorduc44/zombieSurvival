extends RefCounted
# Up to twenty infected on the land. Sensing stays in game/awareness.gd.
const CAP=20
var g
var members=[]
var navigation=preload("res://game/yard_path.gd").new()
var player_hp=100.0
var down=false
var seeded=false
var rng=RandomNumberGenerator.new()

func setup(game):
	if seeded:
		return
	g=game
	rng.randomize()
	navigation.custom=true
	navigation.nested=true
	navigation.root_override=g.house
	navigation.region=Rect2i(-120,-120,240,240)
	navigation.build(g.house)
	for i in CAP:
		_spawn(i,i==0)
	seeded=true

func living():
	var open=[]
	for member in members:
		if member.phase=="running":
			open.append(member)
	return open

func get_id(id:String):
	for member in members:
		if member.id==id and member.phase=="running":
			return member
	return null

func hear_steps(meters,category):
	for member in living():
		member.mind.foot(member,meters,category)

func hear(what,pos,effect):
	for member in living():
		member.mind.sound(member,what,pos,effect)

func tick(dt):
	for member in members.duplicate():
		if member.phase=="gone":
			continue
		g.s.context=member.context
		g.s.live=member.id
		if member.phase=="collapse":
			member.fight.collapse(member,dt)
			if member.fight.time>=.75:
				_retire(member)
		else:
			member.fight.player_hp=player_hp
			member.mind.tick(member,dt)
			member.elapsed+=dt
			player_hp=member.fight.player_hp
		g.s.context={}
		g.s.live=""
	if down and player_hp<=0:
		_recover_player()

# Only the first group gets a porch contact. Replacements enter in the woods.
func _spot(porch):
	if porch:
		return Vector3(rng.randf_range(7.12,7.52),0,rng.randf_range(20.4,21.2))
	var side=1 if rng.randi_range(0,1) else -1
	return Vector3(side*rng.randf_range(12,46),0,rng.randf_range(-46,-13))

func _spawn(salt,porch=false):
	var spot=_clear(porch)
	if spot==null:
		return null
	var member=Walker.new()
	member.g=g
	member.horde=self
	member.id=g.s.ID.uuid()
	member.index=4
	member.phase="running"
	member.speed_scale=1.0
	member.context={"id":g.s.ID.uuid(),"route":"land","kind":"infected","life":g.s.ID.uuid(),"opponent":member.id}
	member.npc=CharacterBody3D.new()
	member.npc.collision_mask=5
	member.npc.collision_layer=8
	g.house.add_child(member.npc)
	var shape=CollisionShape3D.new()
	shape.shape=CapsuleShape3D.new()
	shape.shape.radius=.32
	shape.shape.height=1.82
	shape.position.y=.93
	member.npc.add_child(shape)
	member.npc.position=spot
	member.goal=spot
	member.npc.rotation.y=salt*.37
	member.rig=g.room.operator_body(member.npc)
	member.fight=preload("res://game/infected.gd").new()
	member.fight.dress(member)
	member.enemy=preload("res://game/body.gd").new()
	member.enemy.build(g.house,member.id,32,member.rig,g.room)
	member.enemy.enable(true)
	member.npc.force_update_transform()
	member.mind=preload("res://game/awareness.gd").new()
	member.mind.nav.grid=navigation.grid
	member.mind.nav.builds=navigation.builds
	member.mind.nav.region=navigation.region
	member.mind.nav.custom=true
	member.mind.nav.nested=true
	member.mind.nav.root_override=g.house
	members.append(member)
	return member

func _clear(porch):
	var q=PhysicsShapeQueryParameters3D.new()
	var capsule=CapsuleShape3D.new()
	capsule.radius=.34
	capsule.height=1.82
	q.shape=capsule
	q.collision_mask=1
	var door=Vector3(1,1.55,4.25)
	for attempt in 80:
		var spot=_spot(porch)
		if spot.distance_to(g.player.position)<6:
			continue
		if porch and not g.ray(door,spot+Vector3.UP*1.42,1).is_empty():
			continue
		var occupied=false
		for other in members:
			if other.npc.position.distance_to(spot)<2:
				occupied=true
				break
		if occupied:
			continue
		q.transform=Transform3D(Basis.IDENTITY,spot+Vector3.UP*.93)
		if g.get_world_3d().direct_space_state.intersect_shape(q,1).is_empty():
			return spot
	return null

func _retire(member):
	member.phase="gone"
	if is_instance_valid(member.enemy.root):
		member.enemy.root.free()
	if is_instance_valid(member.npc):
		member.npc.free()
	members.erase(member)
	if not down:
		_spawn(rng.randi_range(0,16))

func _recover_player():
	down=false
	player_hp=100.0
	for member in members:
		if member.fight!=null:
			member.fight.player_hp=100.0
	g.body.enable(true)
	g.place_player(g.Site.SPAWN)
	g.yaw=.565
	g.pitch=-.178
	g.camera()
	g.hud.note("You died    /    Back in the bedroom",4)

class Walker:
	extends RefCounted
	var g
	var horde
	var id=""
	var npc
	var rig
	var enemy
	var fight
	var mind
	var context={}
	var phase="running"
	var result=""
	var index=4
	var distance=0.0
	var elapsed=0.0
	var speed_scale=1.0
	var goal=Vector3.ZERO
	var last=""

	func record(label,data={}):
		var payload=data.duplicate(true)
		payload.result=label
		if label=="defeat":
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
		var prior_context=g.s.context
		var prior_live=g.s.live
		g.s.context=context
		g.s.live=id
		var ok=g.commit("encounter","",payload)
		g.s.context=prior_context
		g.s.live=prior_live
		return ok

	func end(reason):
		if phase!="running":
			return
		g.checkpoint()
		result=reason
		phase="collapse"
		fight.time=0
		if reason=="defeat":
			enemy.enable(false)
			npc.collision_layer=0
			last="Kill confirmed    /    Free practice"
		elif reason=="death":
			horde.down=true
			horde.player_hp=0
			g.body.enable(false)
			last="You died    /    Resetting"
		if not record(reason):
			g.hud.note("Encounter record failed",4)

	func face_player():
		var p=g.player.position
		p.y=npc.position.y
		if p.distance_to(npc.position)>.01:
			npc.look_at(p)

	func animate(_dt=0):
		if fight!=null:
			fight.pose(self)
		if enemy!=null:
			enemy.sync(0)

	func stance():
		return g.drill.stance()

	func view():
		return g.drill.view()
