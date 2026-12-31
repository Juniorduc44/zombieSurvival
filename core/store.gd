extends RefCounted
const Directions=preload("res://core/directions.gd")
const Training = preload("res://core/training.gd")
const ID = preload("res://core/identity.gd")
const Catalog = preload("res://core/catalog.gd")
const BUILD = preload("res://core/version.gd").BUILD
var d: Dictionary
var path: String
var error := ""
var busy := false
var interrupt_before_publish := false
var last_event := ""
var orbit_mode=false
var version_on_disk := -1

func open(filename:String) -> bool:
	path=filename
	if not FileAccess.file_exists(path):
		if FileAccess.file_exists(path+".part") or FileAccess.file_exists(path+".initialized"):
			return reject("Profile missing or incomplete. Save files retained.")
		var fresh=Catalog.create()
		if fresh.is_empty() or not persist(fresh):
			return false
		var marker=FileAccess.open(path+".initialized",FileAccess.WRITE)
		if marker:
			marker.store_string("Profile created")
			marker.close()
	else:
		var f=FileAccess.open(path,FileAccess.READ)
		if not f or f.get_length()<65:
			return reject("Cannot read profile. Save retained.")
		var checksum=f.get_buffer(64).get_string_from_ascii()
		var bytes=f.get_buffer(f.get_length()-64)
		f.close()
		if checksum!=digest(bytes):
			return reject("Save checksum failed. Original retained.")
		var data=bytes_to_var(bytes)
		if typeof(data)!=TYPE_DICTIONARY or data.get("schema")!=1:
			return reject("Unsupported save schema. Original retained.")
		error=audit(data)
		if not error.is_empty():
			return false
		d=data
		version_on_disk=d.seq
	if not d.events.is_empty():
		last_event=d.events.keys().back()
	return true

static func digest(bytes:PackedByteArray) -> String:
	var h=HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(bytes)
	return h.finish().hex_encode()

func reject(msg:String) -> bool:
	error=msg
	return false

func persist(next:Dictionary) -> bool:
	var bytes=var_to_bytes(next)
	var f=FileAccess.open(path+".part",FileAccess.WRITE)
	if not f:
		return reject("Cannot write save")
	f.store_buffer(digest(bytes).to_ascii_buffer())
	f.store_buffer(bytes)
	f.flush()
	var ok=f.get_position()==bytes.size()+64 and f.get_error()==OK
	f.close()
	if not ok or interrupt_before_publish:
		return reject("Write interrupted")
	if DirAccess.rename_absolute(path+".part",path)!=OK:
		return reject("Could not publish save")
	d=next
	version_on_disk=d.seq
	return true

func at(loc:String, data:Dictionary=d) -> String:
	for item in data.items.values():
		if item.location==loc:
			return item.id
	return ""

func held() -> Array:
	var result=[]
	for item in d.items.values():
		if item.location==d.bag:
			result.append(item.id)
	return result

func slot(loc:String, data:Dictionary=d) -> int:
	for i in data.slots.size():
		if data.slots[i].id==loc:
			return i
	return -1

func slot_name(loc:String) -> String:
	if loc==d.bag:
		return "Pack"
	var n=slot(loc)
	return d.slots[n].name if n>=0 else "Floor"

func original(index:int) -> String:
	for x in d.items.values():
		if x.origin==d.slots[index].id:
			return x.id
	return ""

func model_stats(model:String) -> Dictionary:
	var all=Catalog.METRICS.duplicate()
	for item in d.items.values():
		if item.model==model:
			for k in all:
				all[k]+=item.metrics[k]
	return all

static func legal_floor(p) -> bool:
	if typeof(p)!=TYPE_VECTOR3 or not p.is_finite() or abs(p.y)>0.001 or abs(p.x)>6.35 or p.z>4.72 or p.z< -30:
		return false
	if abs(p.x)<2.0 and p.z> -2.15 and p.z<1.25:
		return false
	if abs(p.x)>1.4 and abs(p.x)<3.85 and abs(p.z+1.05)<0.85:
		return false
	return true

func audit(data:Dictionary) -> String:
	if not data.has_all(["items","slots","player","range","bag","events","catalog","active","seq","stats","damage"]) or data.items.size()!=23 or data.slots.size()!=23 or data.catalog.size()!=13:
		return "Incomplete manifest"
	var seen={data.bag:true,data.player:true,data.range:true}
	var occupied={}
	var origins={}
	for i in 23:
		var s=data.slots[i]
		if seen.has(s.id) or not data.catalog.has(s.model) or s.model!=ID.canonical(Catalog.MODELS[Catalog.SLOTS[i]][0]).sha256_text() or data.catalog[s.model].definition.sha256_text()!=s.model:
			return "Slot or catalog mismatch"
		seen[s.id]=true
	for iid in data.items:
		var x=data.items[iid]
		var n=slot(x.origin,data)
		if iid!=x.id or ID.instance_id(x.model,x.seed_hex)!=iid or n<0 or origins.has(x.origin) or data.slots[n].model!=x.model or x.kind!=Catalog.SLOTS[n]:
			return "Invalid instance or origin"
		origins[x.origin]=true
		if x.history.is_empty() or x.history.back()!=x.owner or x.owner!=(data.player if x.location==data.bag else data.range):
			return "Invalid custodian"
		if x.location!=data.bag:
			if occupied.has(x.location):
				return "Slot occupied twice"
			occupied[x.location]=true
			var dest=slot(x.location,data)
			if dest>=0:
				if data.slots[dest].model!=x.model or x.world!=null or x.dropped_by!="":
					return "Incompatible item"
			elif seen.has(x.location) or not legal_floor(x.world) or x.dropped_by!=data.player:
				return "Invalid floor position"
		elif x.world!=null or x.dropped_by!="":
			return "Carried item on floor"
		if x.has("rounds") and (x.kind not in [7,8,9] or typeof(x.rounds)!=TYPE_INT or x.rounds<0 or x.rounds>Training.BOX[x.kind-7]):
			return "Invalid ammo count"
		var m=x.metrics
		if x.get("reserve",0)<0 or x.get("reserve",0)>data.catalog[x.model].cap*3 or x.ammo<0 or x.ammo>data.catalog[x.model].cap or m.hits+m.misses!=m.uses or m.shots!=m.spent:
			return "Invalid usage"
	if data.active!="" and (not data.items.has(data.active) or data.items[data.active].location!=data.bag or data.items[data.active].kind>4):
		return "Invalid equipment"
	var count=0
	for key in data.events:
		count+=1
		var e=data.events[key]
		if seen.has(key) or e.id!=key or e.seq!=count or e.actor!=data.player or (e.item!="" and (not data.items.has(e.item) or e.model!=data.items[e.item].model)):
			return "Invalid event"
	return "" if count==data.seq else "Sequence mismatch"

func act(op:String,iid:String="",arg=null,request:String="") -> bool:
	if busy:
		return reject("Busy")
	busy=true
	error=""
	var ok=_apply(op,iid,arg,ID.uuid() if request=="" else request)
	busy=false
	return ok

func _apply(op:String,iid:String,arg,uid:String) -> bool:
	if d.events.has(uid):
		return reject("Duplicate request")
	if op not in ["move","encounter","resupply"] and not d.items.has(iid):
		return reject("No item selected")
	# Clone mutable records. Prior event records are immutable.
	var next=d.duplicate()
	for k in ["items","stats","damage"]:
		next[k]=d[k].duplicate(true)
	next.events=d.events.duplicate()
	var st=next.stats
	var x=next.items.get(iid,{})
	var carrying=x.get("location","")==d.bag
	var e={"scene":scene_id,"session":session_id,"orbit":orbit_mode,"id":uid,"type":op,"schema":1,"actor":d.player,"seq":d.seq+1,"utc":Time.get_datetime_string_from_system(true)+"Z","item":iid,
		"model":x.get("model",""),"from":x.get("location",""),"previous_owner":x.get("owner",""),"outcome":{}}
	if not context.is_empty() and not (op=="use" and live==""):
		e.drill=context.duplicate(true)
	var out=e.outcome
	match op:
		"resupply":
			if iid!="" or arg!=scene_id or not context.is_empty():
				return reject("Return to the ready bay first")
			out.added=[0,0,0]
			out.issued=[]
			for box in next.items.values():
				if box.kind not in [7,8,9]:
					continue
				var k=box.kind-7
				var cap=Training.BOX[k]
				if box.location!=d.bag:
					if slot(box.location)<0:
						continue
					box.location=d.bag
					box.owner=d.player
					box.history.append(d.player)
					out.issued.append(box.id)
					out.added[k]+=Training.units(box)
				out.added[k]+=cap-Training.units(box)
				box.rounds=cap
			if out.added==[0,0,0]:
				return reject("Ammo full or boxes on range floor")
		"encounter":
			if iid!="" or context.is_empty() or not arg is Dictionary or not arg.has("result"):
				return reject("Inactive drill")
			e.outcome=arg.duplicate(true)
		"move":
			if iid!="":
				return reject("No valid motion")
			if arg is Dictionary:
				for field in ["meters","seconds","air_seconds","walking","sprinting","crouching","crawling","prone_entries","air","jumps","crouches"]:
					if not arg.has(field) or typeof(arg[field]) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(arg[field]) or arg[field]<0:
						return reject("Invalid movement record")
					out[field]=arg[field]
				if absf(out.walking+out.sprinting+out.crouching+out.crawling+out.air-out.meters)>.00001:
					return reject("Distance breakdown mismatch")
			elif typeof(arg)==TYPE_FLOAT and is_finite(arg) and arg>0.0:
				out.meters=arg
			else:
				return reject("No valid motion")
			if arg is Dictionary:
				out.directions=arg.get("directions",{}).duplicate(true)
				if not Directions.validate(out,st):
					return reject("Direction breakdown mismatch")
				out.steps=0
				out.crawl_strokes=0
				for direction in out.directions.values():
					out.steps+=direction.steps
					out.crawl_strokes+=direction.strokes
				if out.steps!=arg.get("footsteps",0):
					return reject("Footstep mismatch")
				st.crawl_fraction=clampf(st.get("crawl_fraction",0.0)+out.crawling/st.stride-out.crawl_strokes,0,1.0-1e-12)
				st.fraction=clampf(st.fraction+(out.walking+out.sprinting+out.crouching)/st.stride-out.steps,0,1.0-1e-12)
			else:
				var estimate=st.fraction+out.meters/st.stride
				out.steps=floori(estimate)
				st.fraction=estimate-out.steps
			st.meters+=out.meters
			st.steps+=out.steps
		"equip","use","reload","cancel_reload":
			var msg=Training.apply(next,x,op,arg,out,live,scene_id)
			if msg!="":
				return reject(msg)
		"inspect":
			st.inspections+=1
			out.inspected=true
		"collect":
			if carrying or (arg!=null and arg!=x.location):
				return reject("Source changed")
			out.recovered=x.dropped_by==d.player
			if out.recovered:
				st.recoveries+=1
			if x.kind in [7,8,9] and not out.recovered and Training.units(x)==0:
				x.rounds=Training.BOX[x.kind-7]
				out.rack_exchange=x.rounds
			x.location=d.bag
			x.owner=d.player
			x.history.append(x.owner)
			x.world=null
			x.dropped_by=""
			x.pickups+=1
			st.pickups+=1
			var cat=d.catalog[x.model].category
			st.categories[cat]=st.categories.get(cat,0)+1
			st.models[x.model]=st.models.get(x.model,0)+1
			st.distinct[iid]=true
		"drop","place":
			if not carrying:
				return reject("Select a carried item")
			if op=="drop":
				if not legal_floor(arg):
					return reject("Move to open floor")
				for other in next.items.values():
					if other.world!=null and other.world.distance_to(arg)<0.52:
						return reject("Floor occupied")
				x.location=ID.uuid()
				x.world=arg
				x.dropped_by=d.player
				x.drops+=1
				st.drops+=1
				out.floor=arg
			else:
				if typeof(arg)!=TYPE_STRING or slot(arg)<0 or d.slots[slot(arg)].model!=x.model:
					return reject("Incompatible slot")
				if at(arg)!="":
					return reject("Slot occupied")
				x.location=arg
				if arg==x.origin:
					e.type="return"
					st.returns+=1
				else:
					st.placements+=1
			x.owner=d.range
			x.history.append(x.owner)
			if d.active==iid:
				next.active=""
		_:
			return reject("Unknown action")
	e.to=x.get("location","")
	e.owner=x.get("owner","")
	e.active=next.active
	next.seq=e.seq
	next.events[uid]=e
	error=audit(next)
	if error!="" or not persist(next):
		return false
	last_event=uid
	return true

# Each checkpoint forks once. Older snapshots are only read, even on failure.
func open_revision(dir:String) -> bool:
	var versions=["v1","070","071","072","073","074","075","076","077","077a","080a","080b","080c","080d","080e","081a","081b","081c","081e","081f","081g","081h","081i"]
	var i=versions.find(BUILD.replace(".",""))
	if i<0:
		return reject("Unregistered save revision")
	var dest=dir+"range_"+versions[i]+".bin"
	for n in range(i,-1,-1):
		var candidate=dir+"range_"+versions[n]+".bin"
		if FileAccess.file_exists(candidate) or FileAccess.file_exists(candidate+".initialized") or FileAccess.file_exists(candidate+".part"):
			if n==i:
				return open(dest)
			if not open(candidate):
				return false
			path=dest
			if not persist(d):
				return false
			var marker=FileAccess.open(dest+".initialized",FileAccess.WRITE)
			if marker:
				marker.store_string("Imported from "+candidate.get_file())
				marker.close()
			return true
	return open(dest)

var scene_id="range"
var session_id=""
var context={}
var live=""
