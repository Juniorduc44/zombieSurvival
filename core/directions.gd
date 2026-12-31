extends RefCounted
# v0.7.4 | All vectors are real displacement in metres after collision resolution.
const NAMES=["forward","forward_right","right","backward_right","backward","backward_left","left","forward_left"]
const MODES=["walking","sprinting","crouching","crawling","air"]
const FOOT=["walking","sprinting","crouching"]
const COUNT={"meters":0.0,"seconds":0.0,"steps":0,"starts":0,"strokes":0}
var last=""
var carry=0.0
var crawl_carry=0.0
var stride=.75

static func classify(delta:Vector3,yaw:float):
	var v=delta.rotated(Vector3.UP,-yaw)
	return NAMES[posmod(roundi(atan2(v.x,-v.z)*4.0/PI),8)]

static func row():
	var r=COUNT.duplicate()
	for mode in MODES:
		r[mode]=COUNT.duplicate()
	return r

static func bins():
	var b={}
	for k in NAMES:
		b[k]=row()
	return b

func stop():
	last=""

func begin(st):
	stride=st.stride
	carry=st.fraction*stride
	crawl_carry=st.get("crawl_fraction",0.0)*stride

func record(bucket:Dictionary,delta:Vector3,yaw:float,mode:String,dt:float) -> int:
	var length_m=Vector2(delta.x,delta.z).length()
	if length_m<=.00001 or not is_finite(length_m) or dt<=0 or length_m>5.4*dt+.002:
		stop()
		return 0
	var k=classify(delta,yaw)
	if not bucket.has("directions"):
		bucket.directions={}
	if not bucket.directions.has(k):
		bucket.directions[k]=row()
	var r=bucket.directions[k]
	var earned=0
	var strokes=0
	if mode=="crawling":
		crawl_carry+=length_m
		strokes=floori(crawl_carry/stride)
		crawl_carry-=strokes*stride
	if mode in FOOT:
		carry+=length_m
		earned=floori(carry/stride)
		carry-=earned*stride
		bucket.footsteps=bucket.get("footsteps",0)+earned
	r.starts+=int(not last.begins_with(k+"/"))
	r[mode].starts+=int(last!=k+"/"+mode)
	last=k+"/"+mode
	for dst in [r,r[mode]]:
		dst.strokes+=strokes
		dst.steps+=earned
		dst.meters+=length_m
		dst.seconds+=dt
	return earned

# Check the breakdown independently before it reaches the persistent totals.
static func validate(o,st) -> bool:
	var distance=0.0
	var n=0
	var pulls=0
	var totals={}
	for k in MODES:
		totals[k]=0.0
	for k in o.directions:
		if k not in NAMES:
			return false
		var r=o.directions[k]
		var steps=0
		var strokes=0
		var meters=0.0
		var seconds=0.0
		for mode in MODES:
			if not r.has(mode):
				return false
			var cell=r[mode]
			for field in COUNT:
				if not cell.has(field) or typeof(cell[field]) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(cell[field]) or cell[field]<0:
					return false
			if typeof(cell.strokes)!=TYPE_INT or (mode!="crawling" and cell.strokes!=0):
				return false
			if typeof(cell.steps)!=TYPE_INT or (mode not in FOOT and cell.steps!=0):
				return false
			if (cell.meters==0 and (cell.steps>0 or cell.starts>0 or cell.strokes>0 or cell.seconds>0)) or cell.meters>cell.seconds*5.5+.000001:
				return false
			meters+=cell.meters
			seconds+=cell.seconds
			totals[mode]+=cell.meters
			steps+=cell.steps
			strokes+=cell.strokes
		if r.strokes!=strokes or r.steps!=steps or absf(r.meters-meters)>.00001 or absf(r.seconds-seconds)>.00001:
			return false
		n+=steps
		pulls+=strokes
		distance+=meters
	for k in MODES:
		if absf(totals[k]-o[k])>.00001:
			return false
	var remaining=st.fraction*st.stride+o.walking+o.sprinting+o.crouching-n*st.stride
	var crawl_remaining=st.get("crawl_fraction",0.0)*st.stride+o.crawling-pulls*st.stride
	if crawl_remaining<-.0000001 or crawl_remaining>=st.stride+.0000001:
		return false
	return absf(distance-o.meters)<.00001 and remaining>=-.0000001 and remaining<st.stride+.0000001

static func accumulate(m,o):
	if not o.has("directions"):
		m.unclassified_steps+=o.steps
		m.unclassified_travel+=o.meters
		return
	for k in o.directions:
		var src=o.directions[k]
		var dst=m.directions[k]
		for field in COUNT:
			dst[field]+=src[field]
			for mode in MODES:
				dst[mode][field]+=src[mode][field]

static func subtotal(b,keys):
	var all=row()
	for k in keys:
		for field in COUNT:
			all[field]+=b[k][field]
			for mode in MODES:
				all[mode][field]+=b[k][mode][field]
	return all

static func display(m):
	var b=m.directions
	var all=subtotal(b,NAMES)
	var back=subtotal(b,["backward","backward_left","backward_right"])
	var diagonal=subtotal(b,["forward_left","forward_right","backward_left","backward_right"])
	var side=subtotal(b,["left","right"])
	var text="[color=#ffba53]TRACKED    %d steps     ·     %.2f m     ·     %.1f s moving[/color]\n"%[all.steps,all.meters,all.seconds]
	text+="Back incl. diagonals   %d steps   /   %d sprint steps       Side only   %d       All diagonals   %d\n\n"%[back.steps,back.sprinting.steps,side.steps,diagonal.steps]
	text+="[table=8]"
	for title in ["Direction","Steps","Walk","Sprint","Crouch","Starts","Metres","Seconds"]:
		text+="[cell][color=#8dd6bc]"+title+"       [/color][/cell]"
	for k in ["forward","backward","left","right","forward_left","forward_right","backward_left","backward_right"]:
		var r=b[k]
		for v in [k.capitalize(),r.steps,r.walking.steps,r.sprinting.steps,r.crouching.steps,r.starts,"%.2f"%r.meters,"%.2f"%r.seconds]:
			text+="[cell]"+str(v)+"   [/cell]"
	text+="[/table]\n\nOnly grounded travel earns steps. Distance and time include crawling and air travel.\n"
	text+="%.2f m per estimated step or crawl stroke. Each counts only where it finishes.\n"%preload("res://core/catalog.gd").STRIDE
	text+="[color=#8dd6bc]CRAWL[/color]   %d strokes    %.2f m      [color=#8dd6bc]AIR[/color]   %d jumps    %.2f s    %.2f m\n"%[m.crawl_strokes,all.crawling.meters,m.tracked_jumps,m.air_seconds,all.air.meters]
	text+="Earlier travel without direction   %.1f m   /   %d steps\n\n"%[m.unclassified_travel,m.unclassified_steps]
	text+="[color=#8dd6bc]SPRINT BREAKDOWN[/color]\n"
	for k in NAMES:
		var r=b[k].sprinting
		text+="%s     %d starts     %d steps     %.2f m     %.2f s\n"%[k.capitalize(),r.starts,r.steps,r.meters,r.seconds]
	text+="\n[color=#8dd6bc]CRAWL AND AIR BY DIRECTION[/color]\n"
	for k in NAMES:
		var r=b[k]
		text+="%s     Crawl   %d strokes  /  %.2f m     Air   %.2f m  /  %.2f s moving\n"%[k.capitalize(),r.strokes,r.crawling.meters,r.air.meters,r.air.seconds]
	return text

static func export_csv(stats):
	var lines=PackedStringArray(["period,scope,id,direction,mode,meters,moving_seconds,steps,crawl_strokes,starts"])
	for period in ["session","lifetime"]:
		var rank=stats[period]
		for scope in ["total","models","instances"]:
			var entries={"all":rank.total} if scope=="total" else rank[scope]
			for id in entries:
				for k in NAMES:
					var r=entries[id].directions[k]
					for mode in MODES:
						var cell=r[mode]
						if scope=="total" or cell.meters>0:
							lines.append("%s,%s,%s,%s,%s,%.6f,%.6f,%d,%d,%d"%[period,scope,id,k,mode,cell.meters,cell.seconds,cell.steps,cell.strokes,cell.starts])
	return "\n".join(lines)+"\n"
