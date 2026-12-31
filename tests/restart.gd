extends "res://tests/check.gd"
func run():
	var args=OS.get_cmdline_user_args()
	if args.size()!=2 or not args[0].is_valid_identifier():
		quit(2)
		return
	folder="user://tests/"+args[0]+"/"
	DirAccess.make_dir_recursive_absolute(folder)
	var s=fixture("restart")
	var a=s.original(0)
	var file=folder+"expected"
	match args[1]:
		"before":
			FileAccess.open(file,FileAccess.WRITE).store_buffer(var_to_bytes(s.d))
			s.interrupt_before_publish=true
			test("Pre-rename exit leaves staging file",not s.act("collect",a) and FileAccess.file_exists(s.path+".part"))
		"after":
			test("Fresh process verifies all prior values",FileAccess.get_file_as_bytes(file)==var_to_bytes(s.d) and s.d.stats.pickups==0)
			test("Transfer then exit",s.act("collect",a))
			FileAccess.open(file,FileAccess.WRITE).store_buffer(var_to_bytes(s.d))
		"verify":
			test("Fresh process verifies entire new state",FileAccess.get_file_as_bytes(file)==var_to_bytes(s.d) and s.d.stats.pickups==1 and s.held()==[a] and s.d.items[a].model==ID.canonical("weapon.pistol.standard").sha256_text(),s.d.player)
	finish()
