extends SceneTree
# Read only the exported JSON. No save is opened for writing. JSON numeric
# types differ from native Godot saves, so these are indicative timings.
const Store=preload("res://core/store.gd")

func _initialize():
	var args=OS.get_cmdline_user_args()
	var archive=ZIPReader.new()
	if args.size()!=1 or archive.open(args[0])!=OK or not archive.file_exists("profile.json"):
		printerr("Pass an F8 report ZIP after --")
		quit(2)
		return
	var profile=JSON.parse_string(archive.read_file("profile.json").get_string_from_utf8())
	archive.close()
	if not profile is Dictionary or not profile.get("events") is Dictionary:
		printerr("Missing event history")
		quit(2)
		return
	var records=profile.events
	for limit in [0,mini(500,records.size()),records.size()]:
		profile.events={}
		for id in records:
			if profile.events.size()>=limit:
				break
			profile.events[id]=records[id]
		profile.seq=limit
		var times=[]
		var size=0
		for i in 15:
			var start=Time.get_ticks_usec()
			var data=var_to_bytes(profile)
			Store.digest(data)
			var cost=Time.get_ticks_usec()-start
			size=data.size()
			times.append(cost)
		times.sort()
		print("%d events, %d bytes, median %.2f ms for serialization and checksum"%[limit,size,times[7]/1000.])
	quit()
