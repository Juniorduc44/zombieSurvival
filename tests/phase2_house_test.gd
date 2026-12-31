extends "res://tests/check.gd"

# Phase 2 test: loads the exported house GLB (bedroom + kitchen + bathroom)
# and verifies it instances correctly with all three rooms present.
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

func _find_named(node: Node, name: String) -> Node:
	for child in node.get_children():
		if child.name == name:
			return child
		var found = _find_named(child, name)
		if found != null:
			return found
	return null

func run():
	var res = load("res://game/assets/phase2/house.glb")
	test("house.glb loads at runtime", res != null, res)

	var house = null
	if res != null:
		house = res.instantiate()

		test("house instance created", house != null, house)

		if house != null:
			var mesh_count = _count_meshes(house)
			test("house has " + str(mesh_count) + " mesh instances", mesh_count > 0, mesh_count)

			var mat_count = _count_materials(house)
			test("house has " + str(mat_count) + " materials", mat_count > 0, mat_count)

			# Bedroom furniture present (Phase 1 room reused as bedroom)
			test("bedroom mattress present", _find_named(house, "Mattress") != null, "Mattress")
			test("bedroom nightstand present", _find_named(house, "Nightstand") != null, "Nightstand")

			# Kitchen fixtures present
			test("kitchen fridge present", _find_named(house, "Fridge") != null, "Fridge")
			test("kitchen stove present", _find_named(house, "Stove") != null, "Stove")
			test("kitchen sink present", _find_named(house, "Sink") != null, "Sink")

			# Bathroom fixtures present
			test("bathroom toilet present", _find_named(house, "Toilet") != null, "Toilet")
			test("bathroom bathtub present", _find_named(house, "Bathtub") != null, "Bathtub")
			test("bathroom shower present", _find_named(house, "Shower") != null, "Shower")
			test("bathroom vanity present", _find_named(house, "Vanity") != null, "Vanity")

			# Doors present
			test("bedroom-kitchen door present", _find_named(house, "DoorBedKit") != null, "DoorBedKit")
			test("kitchen-bathroom door present", _find_named(house, "DoorKitBath") != null, "DoorKitBath")

	# Release resources before shutdown
	if house != null:
		house.free()
		house = null
	res = null

	finish()
