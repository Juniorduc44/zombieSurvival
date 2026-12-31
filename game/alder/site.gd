extends Node3D

const MAPS="res://game/alder/maps/"
const SPAWN=Vector3(-1.18,.015,.025)
const STAGE=3
# Right nightstand top, forward of the lamp. Supply sits by the bedroom door.
const DESK=Vector3(-1.556,.78,-3.72)
const SUPPLY=Vector3(-2.35,.31,.35)
var materials={}
var stage=STAGE
var grove
var sun
var desk_gun
var horde=null

func build():
	name="Alder"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--phase="):
			stage=clampi(int(arg.trim_prefix("--phase=")),1,STAGE)
	var world=WorldEnvironment.new()
	var env=Environment.new()
	env.background_mode=Environment.BG_SKY
	var sky=Sky.new()
	var air=PanoramaSkyMaterial.new()
	air.panorama=load(MAPS+"kloofendal.webp")
	env.sky_rotation=Vector3(0,deg_to_rad(-24),0)
	sky.sky_material=air
	env.sky=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("dee7f2")
	env.ambient_light_energy=.32
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	if stage==3:
		env.fog_enabled=true
		env.fog_light_color=Color("c4d2db")
		env.fog_density=.0036
		env.fog_light_energy=.52
		env.fog_sky_affect=.19
	world.environment=env
	add_child(world)
	sun=DirectionalLight3D.new()
	sun.name="Sun"
	sun.rotation_degrees=Vector3(-32,-58,0)
	sun.light_color=Color("ffebce")
	sun.light_energy=1.22
	sun.shadow_enabled=true
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_split_1=.28
	sun.directional_shadow_max_distance=32
	sun.shadow_bias=.035
	sun.shadow_normal_bias=.8
	add_child(sun)
	load_section("bedroom")
	_armory()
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
		return
	load_section("veranda")
	load_section("land")
	grove=preload("res://game/alder/grove.gd").new()
	grove.grow(self)

func material(style):
	if materials.has(style):
		return materials[style]
	if style=="grass":
		var ground=ShaderMaterial.new()
		ground.shader=preload("res://game/alder/heath.gdshader")
		for layer in ["turf","stones"]:
			var base=MAPS+("heath" if layer=="turf" else "gravel")
			ground.set_shader_parameter(layer,load(base+"_diff.webp"))
			ground.set_shader_parameter(layer+"_n",load(base+"_normal.webp"))
		materials[style]=ground
		return ground
	if style=="grasslet":
		return material("tuft")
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
	if style in ["stone","needles","fern","shrub","tuft","briar"]:
		mat.albedo_texture=load(path+".webp")
		if style!="stone":
			mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			mat.alpha_scissor_threshold=.38
			mat.cull_mode=BaseMaterial3D.CULL_DISABLED
			mat.backlight_enabled=true
			mat.backlight=Color("655b42")
			if style in ["tuft","briar"]:
				mat.albedo_color=Color("dab783")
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
		if section=="land":
			part.layers=2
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
		light.light_cull_mask=1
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

func _armory():
	var supply=block(self,SUPPLY,Vector3(.72,.62,.48),"supply")
	supply.name="Supply"
	var room=preload("res://game/props.gd").new()
	room.box(supply,Vector3.ZERO,Vector3(.72,.62,.48),"394834")
	room.tag(supply,"AMMO",Vector3(0,.08,.25),.09)
	room.tag(supply,"E  /  RESTOCK",Vector3(0,.42,0),.07)
	desk_gun=preload("res://game/alder/sidearm.gd").mount(self)
	desk_gun.position=DESK-Vector3(0,desk_gun.get_meta("bottom"),0)
	desk_gun.name="DeskSidearm"

func sidearm_ready(store) -> bool:
	var id=store.original(0)
	if id=="" or not store.d.items.has(id):
		return false
	var item=store.d.items[id]
	return item.location==item.origin and item.world==null

func show_sidearm(on):
	if is_instance_valid(desk_gun):
		desk_gun.visible=on

func location(p):
	if absf(p.x)>5.7 or absf(p.z)>4.7:
		if p.z>=42:
			return "STREET"
		if p.z< -9 or absf(p.x)>32:
			return "FOREST"
		if absf(p.x)<=5.8 and p.z>4.7 and p.z<7:
			return "PORCH"
		return "DRIVEWAY" if p.z>=7 and absf(p.x-1)<2.25 else "YARD"
	if p.z<.8:
		return "BEDROOM" if p.x<0 else "KITCHEN"
	if p.x< -2.04:
		return "BATHROOM"
	return "LOUNGE" if p.x>2 else "ENTRY"
