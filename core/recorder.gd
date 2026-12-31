extends RefCounted
# v0.2 | Non-authoritative, game-only playtest trace
const BUILD=preload("res://core/version.gd").BUILD
var file:FileAccess
var folder:String
var path:String
var session:String
func start(s,dir:String):
	folder=dir
	session=s.ID.uuid()
	path=folder+"session_"+session+".jsonl"
	file=FileAccess.open(path,FileAccess.WRITE)
	line("start",{"version":BUILD,"engine":Engine.get_version_info().string,"player":s.d.player,"start_seq":s.d.seq})

func line(action:String,details:Dictionary={}):
	if file:
		file.store_line(JSON.stringify({"ms":Time.get_ticks_msec(),"action":action,"data":details}))
		file.flush()

func export_zip(s) -> String:
	if not file:
		return ""
	line("export",{"seq":s.d.seq})
	var dst=folder+"Range01_v"+BUILD+"_"+session.left(8)+"_"+str(Time.get_ticks_msec())+".zip"
	var zip=ZIPPacker.new()
	if zip.open(dst)!=OK:
		return ""
	var data=s.d.duplicate(true)
	for item in data.items.values():
		item.erase("seed_hex")
	var files={"session.jsonl":FileAccess.get_file_as_bytes(path),"profile.json":JSON.stringify(data,"  ",false,true).to_utf8_buffer(),"summary.txt":("Range 01 v"+BUILD+"\nGodot "+Engine.get_version_info().string+"\nAudit: "+("OK" if s.audit(s.d)=="" else s.audit(s.d))+"\n").to_utf8_buffer()}
	if folder=="user://" and FileAccess.file_exists("user://logs/godot.log"):
		files["engine.log"]=FileAccess.get_file_as_bytes("user://logs/godot.log")
	for k in files:
		if zip.start_file(k)!=OK or zip.write_file(files[k])!=OK or zip.close_file()!=OK:
			zip.close()
			return ""
	if zip.close()!=OK:
		return ""
	return ProjectSettings.globalize_path(dst)
