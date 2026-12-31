extends RefCounted

# Batch plants by species and 12 m cell for frustum and distance culling.
var batches={}
var rng=RandomNumberGenerator.new()

func place(kind,x,z,size,height=-.027):
	var key=Vector2i(floori(x/12),floori(z/12))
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
	# Scatter short grass in patches without changing the collision seed.
	for i in 1400:
		var x=rng.randf_range(-31,31)
		var z=rng.randf_range(-23,38)
		if (absf(x)<6.7 and z> -5.8 and z<8) or (z>6 and absf(x-1)<2.6):
			continue
		for j in 12:
			place("grasslet",x+rng.randfn(0,.37),z+rng.randfn(0,.36),rng.randf_range(.78,2.4))
		if i%8==0:
			place("briar",x,z,rng.randf_range(.84,2.16))
	for side in [-1,1]:
		for i in 440:
			var x=1+side*rng.randf_range(1.97,3.61)
			var z=rng.randf_range(7.38,39)
			place("grasslet",x,z,rng.randf_range(1.1,2.39))
			if i%16==0:
				place("briar",x,z,rng.randf_range(.78,1.83))
	# Low foliage between the tree line and the cleared driveway.
	for side in [-1,1]:
		for i in 54:
			var x=side*rng.randf_range(8.7,29)
			var z=rng.randf_range(-9,37)
			for j in 3:
				place("fern",x+rng.randfn(0,.43),z+rng.randfn(0,.44),rng.randf_range(.8,1.68))
			if i%3==0:
				place("shrub",x,z,rng.randf_range(.64,1.48))
	var card=distant_fir()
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
			group.visibility_range_end={"grasslet":15,"briar":18,"tuft":20,"fern":24,"shrub":31,"fir":26,"stone":62}[kind]
			if kind=="fir":
				var distant=MultiMeshInstance3D.new()
				distant.layers=2
				distant.multimesh=MultiMesh.new()
				distant.multimesh.transform_format=MultiMesh.TRANSFORM_3D
				distant.multimesh.mesh=card
				distant.multimesh.instance_count=poses.size()
				for i in poses.size():
					distant.multimesh.set_instance_transform(i,poses[i])
				distant.custom_aabb=batch.get_aabb()
				distant.visibility_range_begin=group.visibility_range_end
				distant.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				grove.add_child(distant)
			if kind in ["tuft","fern","grasslet","briar"]:
				group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			grove.add_child(group)

# Retain the original trunk positions and sizes even in the far canopy.
func distant_fir():
	var mat=StandardMaterial3D.new()
	mat.albedo_texture=preload("res://game/alder/maps/distant_fir.webp")
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mat.alpha_scissor_threshold=.27
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(mat)
	for angle in [0.,PI/2]:
		for uv in [Vector2.ZERO,Vector2.DOWN,Vector2.ONE,Vector2.ONE,Vector2.RIGHT,Vector2.ZERO]:
			st.set_uv(uv)
			st.add_vertex(Vector3((uv.x-.5)*8.125,12.95-13*uv.y,0).rotated(Vector3.UP,angle))
	return st.commit()
