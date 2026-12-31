extends RefCounted
# v0.5 | virtual training outcomes only. All changes are in the staged snapshot.
const Catalog=preload("res://core/catalog.gd")
static func apply(next:Dictionary,x:Dictionary,op:String,targets,out:Dictionary)->String:
	if x.location!=next.bag or x.kind>4:
		return "Select a carried weapon"
	var m=x.metrics
	var defn=next.catalog[x.model]
	if op=="equip":
		if next.active==x.id:
			return "Already equipped"
		out.previous_active=next.active
		next.active=x.id
		m.equips+=1
		return ""
	if next.active!=x.id:
		return "Equip this item first"
	if op=="refill":
		if x.ammo>=defn.cap:
			return "No refill needed"
		out.added=defn.cap-x.ammo
		x.ammo=defn.cap
		return ""
	if op!="use" or typeof(targets)!=TYPE_ARRAY:
		return "Invalid use"
	if defn.cap>0 and x.ammo<=0:
		return "Empty    /    T   Refill"
	var distinct={}
	for t in targets:
		if not Catalog.TARGETS.has(t):
			return "Unknown target"
		distinct[t]=true
	if defn.cap>0:
		x.ammo-=1
		m.shots+=1
		m.spent+=1
	m.uses+=1
	out.targets=distinct.keys()
	out.hit=distinct.size()>0
	out.damage=defn.power*distinct.size()
	out.spent=1 if defn.cap>0 else 0
	out.remaining=x.ammo
	if out.hit:
		m.hits+=1
	else:
		m.misses+=1
	m.strikes+=distinct.size()
	m.damage+=out.damage
	for t in distinct:
		next.damage[t]+=defn.power
	return ""
