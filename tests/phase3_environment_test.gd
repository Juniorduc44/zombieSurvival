extends "res://tests/check.gd"

# Phase 3 test: loads the exported 100x100 grassy environment GLB (house +
# backyard forest + driveway to off-map street) and verifies it instances
# correctly with all expected parts present.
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

func _count_prefix(node: Node, prefix: String) -> int:
	var count = 0
	for child in node.get_children():
		if child.name.begins_with(prefix):
			count += 1
		count += _count_prefix(child, prefix)
	return count

func _find_named(node: Node, name: String) -> Node:
	for child in node.get_children():
		if child.name == name:
			return child
		var found = _find_named(child, name)
		if found != null:
			return found
	return null

func run():
	var res = load("res://game/assets/phase3/environment.glb")
	test("environment.glb loads at runtime", res != null, res)

	var env = null
	if res != null:
		env = res.instantiate()

		test("environment instance created", env != null, env)

		if env != null:
			var mesh_count = _count_meshes(env)
			test("environment has " + str(mesh_count) + " mesh instances", mesh_count > 0, mesh_count)

			var mat_count = _count_materials(env)
			test("environment has " + str(mat_count) + " materials", mat_count > 0, mat_count)

			# 100x100 grassy grid: 10x10 grass patches
			var grass = _count_prefix(env, "GrassPatch")
			test("100 grass patches present", grass == 100, grass)

			# Driveway leading to off-map street
			test("driveway present", _find_named(env, "Driveway") != null, "Driveway")
			test("off-map street present", _find_named(env, "OffMapStreet") != null, "OffMapStreet")

			# Backyard forest: 17 trees x (trunk + crown) = 34 tree objects
			var trees = _count_prefix(env, "Tree_")
			test("17 backyard trees present (34 parts)", trees == 34, trees)

			# Phase 2 house placed inside the environment
			test("house floor present", _find_named(env, "HouseFloor") != null, "HouseFloor")
			test("house bedroom mattress present", _find_named(env, "Mattress") != null, "Mattress")

	# Release resources before shutdown
	if env != null:
		env.free()
		env = null
	res = null

	finish()
