extends RefCounted
const ID = preload("res://core/identity.gd")
# Stable model key, display name, category, temporary charge limit, simulated points.
const MODELS = [
	["weapon.pistol.standard","Pistol","Sidearm",12,25],
	["weapon.rifle.standard","Rifle","Long gun",24,32],
	["weapon.shotgun.standard","Shotgun","Long gun",6,50],
	["weapon.knife.standard","Knife","Melee",0,35],
	["weapon.grenade.training","Training grenade","Training",0,20],
	["mag.pistol","Pistol magazine","Magazine",0,0],
	["mag.rifle","Rifle magazine","Magazine",0,0],
	["ammo.pistol","Pistol rounds","Ammunition",0,0],
	["ammo.rifle","Rifle rounds","Ammunition",0,0],
	["ammo.shotgun","Shotgun shells","Ammunition",0,0],
	["tool.flashlight","Flashlight","Utility",0,0],
	["aid.first","First-aid kit","Medical",0,0],
	["book.field","Field handbook","Reference",0,0]]
const SLOTS = [0,1,2,3,3, 0,4,4,5,5,5,6,6,6, 7,7,8,8,9,9,10,11,12]
const METRICS = {"equips":0,"uses":0,"shots":0,"hits":0,"misses":0,"strikes":0,"damage":0,"spent":0}
const TARGETS = ["near","lane1","lane2","lane3","lane4","lane5"]
const STRIDE = 0.75

static func create() -> Dictionary:
	var d = {"schema":1,"player":ID.uuid(),"range":ID.uuid(),"bag":ID.uuid(),"catalog":{},"items":{},"slots":[],"active":"","events":{},"seq":0,
		"stats":{"pickups":0,"categories":{},"models":{},"distinct":{},"drops":0,"recoveries":0,"inspections":0,"returns":0,"placements":0,"meters":0.0,"steps":0,"stride":STRIDE,"fraction":0.0},"damage":{}}
	for t in TARGETS:
		d.damage[t]=0
	for m in MODELS:
		var def = ID.canonical(m[0])
		d.catalog[def.sha256_text()]={"definition":def,"name":m[1],"category":m[2],"cap":m[3],"power":m[4]}
	for n in SLOTS.size():
		var kind = SLOTS[n]
		var label = ("R" if n<5 else ("A" if n<14 else "B")) + ("%02d" % [n+1 if n<5 else (n-5)%9+1])
		var model = ID.canonical(MODELS[kind][0]).sha256_text()
		var origin = ID.uuid()
		d.slots.append({"id":origin,"name":label,"model":model})
		var nonce = Crypto.new().generate_random_bytes(32).hex_encode()
		var iid = ID.instance_id(model,nonce)
		var x = {"id":iid,"model":model,"seed_hex":nonce,"created":Time.get_datetime_string_from_system(true),"kind":kind,"origin":origin,
			"location":origin,"owner":d.range,"history":[d.range],"world":null,"dropped_by":"","condition":100,"ammo":MODELS[kind][3],"metrics":METRICS.duplicate(),"pickups":0,"drops":0}
		if not ID.insert(d.items,x):
			return {}
	return d
