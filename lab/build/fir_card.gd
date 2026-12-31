extends SceneTree
# Bake the actual Alder crown for distant forest cells with Godot's renderer.
func _initialize(): call_deferred("run")

func run():
	root.size=Vector2i(640,1024)
	root.transparent_bg=true
	var tree=load("res://game/alder/fir.glb").instantiate()
	root.add_child(tree)
	var site=load("res://game/alder/site.gd").new()
	var source=tree.find_children("*","MeshInstance3D",true,false)[0]
	for i in source.mesh.get_surface_count():
		var mat=site.material(source.mesh.surface_get_material(i).resource_name)
		source.set_surface_override_material(i,mat)
	var world=WorldEnvironment.new()
	world.environment=Environment.new()
	world.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color=Color("d3e4f4")
	world.environment.ambient_light_energy=.67
	root.add_child(world)
	var sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-42,-52,0)
	sun.light_color=Color("ffebce")
	sun.light_energy=1.35
	root.add_child(sun)
	var cam=Camera3D.new()
	root.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=13
	cam.position=Vector3(0,6.45,18)
	for i in 4:await RenderingServer.frame_post_draw
	var image=root.get_texture().get_image()
	image.fix_alpha_edges()
	var e=image.save_webp("res://game/alder/maps/distant_fir.webp",true,.94)
	site.free()
	quit(e)
