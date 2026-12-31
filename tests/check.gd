extends SceneTree
const Store=preload("res://core/store.gd")
const ID=preload("res://core/identity.gd")
var failed=0
var passed=0
var folder:String
func _initialize():
	folder="user://tests/"+ID.uuid()+"/"
	DirAccess.make_dir_recursive_absolute(folder)
	print("Range 01 v",Store.BUILD,"  |  ",folder)
	call_deferred("run")

func test(label:String,ok:bool,actual=null):
	if ok:
		passed+=1
	else:
		failed+=1
	print("PASS " if ok else "FAIL ",label,"  ",actual if actual!=null else "")

func fixture(tag:String) -> RefCounted:
	var s=Store.new()
	if not s.open(folder+tag+".bin"):
		test("Open "+tag,false,s.error)
	return s

func finish():
	print("CHECKS ",passed," passed / ",failed," failed")
	quit(1 if failed else 0)
