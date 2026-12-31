extends RefCounted

# Batch plants by species and 20 m cell for frustum and distance culling.
var batches={}
var rng=RandomNumberGenerator.new()

func place(kind,x,z,size,height=-.027):
	var key=Vector2i(floori(x/20),floori(z/20))
	if not batches.has(kind):
		batches[kind]={}
	if not batches[kind].has(key):
		batches[kind][key]=[]
	var axes=Basis(Vector3.UP,rng.randf_range(0,TAU)).scaled(Vector3.ONE*size)
	batches[kind][key].append(Transform3D(axes,Vector3(x,height,z)))

func grow(site):
	rng.seed=1301
	var grove=Node3D.new()
	grove.name="Grove"
	site.add_child(grove)
	for row in range(-14,15):
		for col in range(-14,15):
			var x=col*4.55+rng.randf_range(-1.54,1.54)
			var z=row*4.55+rng.randf_range(-1.54,1.54)
			if z>38 and z<52:
				continue
			if absf(x)<9.2 and z> -9.8 and z<50:
				continue
			if z> -11 and z<50 and absf(x)<32 and rng.randf()<.83:
				continue
			if absf(x)>32 and z> -12 and rng.randf()<.52:
				continue
			if absf(absf(x)-49.75)<.75 or absf(z+49.75)<.75:
				continue
			var size=rng.randf_range(.58,1.47)
			place("fir",x,z,size)
			if absf(x)>50 or absf(z)>49:
				continue
			site.block(grove,Vector3(x,size*3,z),Vector3(.48,6,.48)*size,"trunk")
			for i in rng.randi_range(2,6):
				var p=Vector2.from_angle(rng.randf_range(0,TAU))*rng.randf_range(.61,2.61)
				place("fern" if i==0 else "tuft",x+p.x,z+p.y,rng.randf_range(.71,1.58))
			if rng.randf()<.27:
				place("shrub",x-1.14,z+.59,rng.randf_range(.65,1.54))
	for i in 1420:
		var x=rng.randf_range(-32,32)
		var z=rng.randf_range(-23,39)
		if (absf(x)<6.1 and z> -5.17 and z<7.49) or (z>5 and absf(x-1)<2.58):
			continue
		if i%27==0 and z<36:
			var size=rng.randf_range(.36,1.42)
			place("stone",x,z,size)
			site.block(grove,Vector3(x,.195*size,z),Vector3(1.42,.47,1.33)*size,"boulder")
			place("fern",x+.73*size,z+.46*size,1.28)
		else:
			place("tuft",x,z,rng.randf_range(.53,1.1))
	# Denser foundation beds and wild shoulders.
	for side in [-1,1]:
		for i in 68:
			var z=rng.randf_range(7.4,38.6)
			place("tuft",1+side*rng.randf_range(2.25,2.9),z,rng.randf_range(.6,1.3))
		for i in 50:
			var z=rng.randf_range(-5.3,7.75)
			var x=side*rng.randf_range(6.21,7.69)
			place(["shrub","tuft","fern","tuft","fern"][i%5],x,z,rng.randf_range(.72,1.18))
		for i in 16:
			var x=1+side*rng.randf_range(2.67,5.45)
			place("fern" if i%3 else "tuft",x,rng.randf_range(7.34,8.26),rng.randf_range(.69,1.17))
	# A shorter understory breaks up the uniform height of mature trees.
	for i in 68:
		var x=rng.randf_range(-39,39)
		var z=rng.randf_range(-38,-10.3)
		var size=rng.randf_range(.21,.55)
		place("fir",x,z,size)
		site.block(grove,Vector3(x,size*3,z),Vector3(.48,6,.48)*size,"trunk")
	for kind in batches:
		var template=load("res://game/alder/"+kind+".glb").instantiate()
		var source=template if template is MeshInstance3D else template.find_children("*","MeshInstance3D",true,false)[0]
		var mesh=source.mesh.duplicate()
		template.free()
		for i in mesh.get_surface_count():
			mesh.surface_set_material(i,site.material(mesh.surface_get_material(i).resource_name))
		for key in batches[kind]:
			var poses=batches[kind][key]
			var batch=MultiMesh.new()
			batch.transform_format=MultiMesh.TRANSFORM_3D
			batch.mesh=mesh
			batch.instance_count=poses.size()
			for i in poses.size():
				batch.set_instance_transform(i,poses[i])
			var group=MultiMeshInstance3D.new()
			group.layers=2
			group.multimesh=batch
			group.name=kind+"_%s_%s"%[key.x,key.y]
			if kind!="fir":
				group.visibility_range_end=38 if kind=="tuft" else 67
				group.visibility_range_end_margin=4
			if kind in ["tuft","fern"]:
				group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			grove.add_child(group)
