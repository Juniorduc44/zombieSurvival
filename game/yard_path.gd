extends RefCounted
# v0.8.1b • Half-metre grid for the level, axis-aligned depot solids.
# Inflate by body radius and a small margin. Keep physics as the final authority.
const STEP=.5
const PAD=.41
var grid=AStarGrid2D.new()
var target=Vector2i(-1,-1)
var points=[]
var cooldown=0.0
var stalls=0.0
var retries=0
var builds=0
# Depot hunts keep the original direct-child grid. The land opts into both flags.
var custom=false
var nested=false
var root_override=null
var region=Rect2i(1,1,95,119)

func build(root):
	var source=root if root_override==null else root_override
	if custom:
		grid=AStarGrid2D.new()
	else:
		region=Rect2i(1,1,95,119)
	grid.region=region
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	if nested:
		_fill(source)
	else:
		for n in source.get_children():
			_solid(n)
	builds+=1

func _fill(node):
	_solid(node)
	for child in node.get_children():
		_fill(child)

func _solid(n):
	if not n is StaticBody3D or (n.collision_layer & 1)==0:
		return
	var cs=n.get_child(0)
	if not cs is CollisionShape3D or not cs.shape is BoxShape3D:
		return
	var half=cs.shape.size*.5
	var p=cs.global_position
	if p.y+half.y<.02 or p.y-half.y>1.84:
		return
	var origin=region.position
	var far=origin+region.size-Vector2i.ONE
	var left=clampi(ceili((p.x-half.x-PAD)/STEP),origin.x,far.x)
	var top=clampi(ceili((-p.z-half.z-PAD)/STEP),origin.y,far.y)
	var right=clampi(floori((p.x+half.x+PAD)/STEP),origin.x,far.x)
	var bottom=clampi(floori((-p.z+half.z+PAD)/STEP),origin.y,far.y)
	if not custom:
		left=maxi(1,ceili((p.x-half.x-PAD)/STEP))
		top=maxi(1,ceili((-p.z-half.z-PAD)/STEP))
		right=mini(95,floori((p.x+half.x+PAD)/STEP))
		bottom=mini(119,floori((-p.z+half.z+PAD)/STEP))
	if right>=left and bottom>=top:
		grid.fill_solid_region(Rect2i(left,top,right-left+1,bottom-top+1))

func cell(pos):
	var c=Vector2i(roundi(pos.x/STEP),roundi(-pos.z/STEP))
	var best=INF
	var result=region.position-Vector2i.ONE
	for i in range(-2,3):
		for j in range(-2,3):
			var k=c+Vector2i(i,j)
			if grid.is_in_boundsv(k) and not grid.is_point_solid(k):
				var dist=pos.distance_squared_to(world(k))
				if dist<best:
					result=k
					best=dist
	return result

func world(c):
	return Vector3(c.x*STEP,0,-c.y*STEP)

func follow(d,where,dt,speed):
	if builds==0:
		build(d.g.yard)
	cooldown-=dt
	var pos=d.npc.position
	var flat=Vector3(where.x,0,where.z)
	if cooldown<=0:
		var next=cell(flat)
		if target!=next or points.is_empty():
			target=next
			var start=cell(pos)
			points.clear()
			if grid.is_in_boundsv(start) and grid.is_in_boundsv(target):
				for id in grid.get_id_path(start,target):
					points.append(world(id))
				if points.size()>1 and retries==0:
					points.pop_front()
		cooldown=.24
	while not points.is_empty() and points.front().distance_to(pos)<.065:
		points.pop_front()
	var dest=points.front() if not points.is_empty() else flat
	var motion=pos.move_toward(dest,speed*dt)-pos
	if motion.length_squared()>.0000001:
		d.npc.look_at(dest)
		var contact=d.npc.move_and_collide(motion)
		var actual=pos.distance_to(d.npc.position)
		d.distance+=actual
		if contact and actual<.001:
			stalls+=dt
		else:
			stalls=0
		if stalls>.45:
			retries+=1
			points.clear()
			cooldown=0
			stalls=0
			build(d.g.yard)
			d.g.recorder.line("repath",{"reason":"blocked","position":pos,"attempt":retries})
