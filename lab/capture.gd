extends SceneTree
# Run on a display after import. Write only in a fresh disposable profile.
var game
var destination

func _initialize():
	call_deferred("run")

func capture(label,eye=null,target=null):
	if eye!=null:
		game.cam.global_position=eye
		game.cam.look_at(target)
	await RenderingServer.frame_post_draw
	var file=destination.path_join(label+".jpg")
	var result=root.get_texture().get_image().save_jpg(file,.955)
	if result!=OK:
		push_error("Could not save "+label)
		quit(1)
	print("Captured ",label)

func run():
	if DisplayServer.get_name()=="headless":
		push_error("A display and a rendering driver are required")
		quit(1)
		return
	root.size=Vector2i(1440,900)
	destination="user://tests/captures/"+preload("res://core/identity.gd").uuid()
	DirAccess.make_dir_recursive_absolute(destination)
	print(ProjectSettings.globalize_path(destination))
	game=load("res://game/alder/home.tscn").instantiate()
	game.folder=destination+"/"
	root.add_child(game)
	await physics_frame
	await physics_frame
	game.set_physics_process(false)
	await capture("bedroom")
	if "--quick" not in OS.get_cmdline_user_args():
		game.hud.hide()
		await capture("gate",Vector3(-4.47,1.57,14.7),Vector3(-.21,2.35,2.22))
		await capture("kitchen",Vector3(1.03,1.58,.76),Vector3(3.1,1.16,-3.22))
		await capture("bath",Vector3(-2.37,1.58,1.79),Vector3(-4.08,1.15,3.33))
		await capture("lounge",Vector3(.68,1.51,.58),Vector3(4.21,1.1,2.655))
		await capture("pines",Vector3(-2.61,1.66,-6.15),Vector3(.1,2.43,-17.4))
		await capture("street",Vector3(1.38,1.78,39.36),Vector3(-14,1.04,45.5))
		await capture("lookout",Vector3(23.4,21.7,37),Vector3(0,1,4))
	game.free()
	quit()
