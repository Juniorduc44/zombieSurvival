extends "res://tests/check.gd"

# Phase 1 test: loads the exported room GLB and verifies it instances correctly.
# Uses load() at runtime to trigger Godot's import pipeline for .glb files.

func _count_meshes(node: Node) -> int:
	var count = 0
	for child in node.get_children():
		if child is MeshInstance3D:
			count += 1
		count += _count_meshes(child)
	return count

func _count_materials(node: Node) -> int:
	var count = 0
	for child in node.get_children():
		if child is MeshInstance3D:
			if child.material_override != null or child.get_active_material(0) != null:
				count += 1
		count += _count_materials(child)
	return count

func run():
	var res = load("res://game/assets/phase1/room.glb")
	test("room.glb loads at runtime", res != null, res)

	var room_instance = null
	if res != null:
		# Instance the room
		room_instance = res.instantiate()

		# Check 2: Room instances
		test("room instance created", room_instance != null, room_instance)

		# Check 3: Room has children (geometry loaded)
		var child_count = room_instance.get_child_count()
		test("room has " + str(child_count) + " children", child_count > 0, child_count)

		# Count mesh instances
		var mesh_count = _count_meshes(room_instance)
		test("room has " + str(mesh_count) + " mesh instances", mesh_count > 0, mesh_count)

		# Check 4: At least one mesh has a material override
		var mat_count = _count_materials(room_instance)
		test("room has " + str(mat_count) + " materials", mat_count > 0, mat_count)

	# Release resources before shutdown to avoid headless leak diagnostics
	if room_instance != null:
		room_instance.free()
		room_instance = null
	res = null

	finish()
