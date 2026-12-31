extends Node3D

const MAPS="res://game/alder/maps/"
const SPAWN=Vector3(-1.18,.015,.025)
const STAGE=2
var materials={}
var stage=STAGE

func build():
	name="Alder"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--phase="):
			stage=clampi(int(arg.trim_prefix("--phase=")),1,STAGE)
	var world=WorldEnvironment.new()
	var env=Environment.new()
	env.background_mode=Environment.BG_SKY
	var sky=Sky.new()
	var air=ProceduralSkyMaterial.new()
	air.sky_top_color=Color("4380b2")
	air.sky_horizon_color=Color("f4e9d7")
	air.ground_horizon_color=air.sky_horizon_color
	air.ground_bottom_color=Color("738775")
	sky.sky_material=air
	env.sky=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("dee7f2")
	env.ambient_light_energy=.40
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	world.environment=env
	add_child(world)
	var sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-32,-58,0)
	sun.light_color=Color("ffebce")
	sun.light_energy=1.5
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=56
	sun.shadow_bias=.035
	sun.shadow_normal_bias=.8
	add_child(sun)
	load_section("bedroom")
	if stage==1:
		seal(Vector3(0,1.2,-.59),Vector3(.14,2.4,1.42))
		return
	load_section("house")
	var radio=load("res://game/alder/receiver.glb").instantiate()
	add_child(radio)
	radio.position=Vector3(2.84,1.055,-1.285)
	radio.rotation.y=-.41
	if stage==2:
		seal(Vector3(1,1.22,4.61),Vector3(1.56,2.44,.09))

func material(style):
	if materials.has(style):
		return materials[style]
	var mat=StandardMaterial3D.new()
	mat.resource_name=style
	mat.vertex_color_use_as_albedo=true
	mat.roughness=.82
	mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var path=MAPS+style
	if ResourceLoader.exists(path+"_diff.webp"):
		mat.albedo_texture=load(path+"_diff.webp")
		mat.normal_enabled=true
		mat.normal_texture=load(path+"_normal.webp")
		mat.normal_scale=.68
	if style in ["metal","ceramic","oak","walnut","tile","marble","floor"]:
		mat.roughness=.35 if style!="floor" else .55
		mat.metallic=.7 if style=="metal" else .04
	if style=="print":
		mat.albedo_texture=load(MAPS+"ridges.svg")
	if style in ["glow","light"]:
		mat.emission_enabled=true
		mat.emission=Color("ffbf65") if style=="glow" else Color("ffdc99")
		mat.emission_energy_multiplier=1.45
	if style in ["leaf","fabric"]:
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	materials[style]=mat
	return mat

func load_section(section):
	var path="res://game/alder/"+section
	var node=load(path+".glb").instantiate()
	node.name=section
	add_child(node)
	var parts=node.find_children("*","MeshInstance3D",true,false)
	if node is MeshInstance3D:
		parts.append(node)
	for part in parts:
		for i in part.mesh.get_surface_count():
			var source=part.mesh.surface_get_material(i)
			part.set_surface_override_material(i,material(source.resource_name))
	var layout=JSON.parse_string(FileAccess.get_file_as_string(path+".json"))
	for b in layout.blocks:
		block(node,Vector3(b[1],b[2],b[3]),Vector3(b[4],b[5],b[6]),b[0])
	for spec in layout.lights:
		var light=OmniLight3D.new()
		light.position=Vector3(spec[0],spec[1],spec[2])
		light.light_color=Color(spec[3])
		light.light_energy=spec[4]
		light.omni_range=spec[5]
		light.shadow_enabled=spec[6]
		node.add_child(light)
	return node

func block(parent,p,dims,kind):
	var b=StaticBody3D.new()
	b.set_meta("structure",kind)
	b.position=p
	var shape=CollisionShape3D.new()
	shape.shape=BoxShape3D.new()
	shape.shape.size=dims
	b.add_child(shape)
	parent.add_child(b)
	return b

func seal(p,dims):
	var door=block(self,p,dims,"door")
	var panel=MeshInstance3D.new()
	panel.mesh=BoxMesh.new()
	panel.mesh.size=dims
	panel.material_override=material("walnut")
	door.add_child(panel)

func location(p):
	if p.z<.8:
		return "BEDROOM" if p.x<0 else "KITCHEN"
	if p.x< -2.04:
		return "BATHROOM"
	return "LOUNGE" if p.x>2 else "ENTRY"
