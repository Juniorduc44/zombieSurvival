extends "res://tests/play.gd"

const DT=1.0/60
func structure(a,b):
	var hit=g.ray(a,b,1)
	return "" if not hit else hit.collider.get_meta("structure","other")

func walk(direction,meters):
	var start=g.player.position
	g.yaw=0
	for i in ceili(meters/(2.14 if direction.y>0 else 2.72)/DT):
		g.drive(direction,false,DT)
	return g.player.position.distance_to(start)

func run():
	g=load("res://game/alder/home.tscn").instantiate()
	g.folder=folder
	root.add_child(g)
	g.set_physics_process(false)
	await physics_frame
	await physics_frame
	for i in 8:g.drive(Vector2.ZERO,false,DT)
	g.camera()
	test("Alder starts alone",g.at_home() and g.house.is_inside_tree() and not g.calibration.is_inside_tree())
	test("Clear first person spawn",g.first_person and g.player.is_on_floor() and g.clear_pose(false,false,g.yaw) and g.ray(g.cam.position,g.cam.position-g.cam.basis.z*1.4,1).is_empty())
	test("New revision saves separately",g.s.path.ends_with("081g.bin"))
	test("Equipment unavailable from home",not g.action("collect") and g.focus=="" and g.recorder.recent[0].status=="rejected")
	press(KEY_X)
	g.camera()
	test("Camera stays inside",not g.first_person and g.cam.position.z<.76 and g.cam.position.x<0 and g.ray(g.player.position+Vector3.UP*1.635,g.cam.position,1).is_empty())
	g.place_player(Vector3(-3,.006,-.30))
	var distance=walk(Vector2.UP,3)
	test("Solid bed stops capsule",distance>1 and distance<1.75,distance)
	test("Curtained window blocks movement",structure(Vector3(-5,1.5,-2),Vector3(-6,1.5,-2))=="window")
	test("Mattress supports player",structure(Vector3(-3,1.8,-3),Vector3(-3,0,-3))=="mattress")
	test("Chest solid",structure(Vector3(-1.5,.6,-3),Vector3(-.1,.6,-3))=="chest")
	if g.house.stage==1:
		test("Room prototype sealed",structure(Vector3(-1,1,-.59),Vector3(1,1,-.59))=="door")
	else:
		# One uninterrupted walk from beside the bed to the bathroom and exit.
		g.place_player(Vector3(-2,.008,-.59))
		test("Bedroom to kitchen",walk(Vector2.RIGHT,3)>2.95 and g.house.location(g.player.position)=="KITCHEN")
		test("Kitchen to foyer",walk(Vector2.DOWN,2.64)>2.6 and g.player.is_on_floor())
		test("Foyer to bathroom",walk(Vector2.LEFT,4.45)>4.4 and g.house.location(g.player.position)=="BATHROOM")
		test("Return through bathroom doorway",walk(Vector2.RIGHT,4.45)>4.4)
		test("Doorway approach",walk(Vector2.DOWN,1.97)>1.93 and g.player.is_on_floor())
		for spec in [["island",3.2,-1.53],["fridge",5,-4],["tub",-4.83,2.5],["vanity",-3.21,4.23],["sofa",4.7,2.51]]:
			var p=Vector3(spec[1],.36,spec[2])
			var hit=g.ray(p+Vector3.UP*2.3,p,1)
			var tag=hit.collider.get_meta("structure","") if hit else ""
			test("Interior fixture "+spec[0],tag==spec[0] or (spec[0]=="island" and tag=="counter"),tag)
		if g.house.stage==2:
			test("House prototype sealed",walk(Vector2.DOWN,1.4)<.38)
	press(KEY_ESCAPE)
	press(KEY_F6)
	test("Pause rejects site change",g.at_home() and g.recorder.recent[0].status=="rejected")
	press(KEY_ESCAPE)
	press(KEY_F6)
	test("Switch to isolated range",g.s.scene_id=="range" and g.calibration.is_inside_tree() and not g.house.is_inside_tree())
	press(KEY_L)
	test("Depot accessible",g.outside())
	press(KEY_F6)
	test("Depot cannot skip return",g.outside() and g.recorder.recent[0].status=="rejected")
	press(KEY_L)
	press(KEY_F6)
	test("Return to bedroom",g.at_home() and g.player.position.is_equal_approx(g.Site.SPAWN))
	test("Site requests reconciled",g.recorder.report_inputs().reconciled and g.recorder.pending.is_empty())
	g.free()
	finish()
