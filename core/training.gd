extends RefCounted
# v0.7.3 | virtual training outcomes only. All changes are in the staged snapshot.
const Scoring=preload("res://core/scoring.gd")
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
	var supply=x.get("reserve",defn.cap*3)
	if op=="cancel_reload":
		out.reason=str(targets)
		return ""
	if op=="reload":
		var count=mini(defn.cap-x.ammo,supply)
		if count<=0:
			return "Cannot reload"
		x.reserve=supply-count
		x.ammo+=count
		out.added=count
		out.remaining=x.ammo
		out.reserve=x.reserve
		return ""
	if op=="refill":
		if x.ammo>=defn.cap and supply==defn.cap*3:
			return "No refill needed"
		out.added=defn.cap-x.ammo
		x.ammo=defn.cap
		x.reserve=defn.cap*3
		out.reserve_added=x.reserve-supply
		return ""
	if op!="use" or typeof(targets) not in [TYPE_DICTIONARY,TYPE_ARRAY]:
		return "Invalid use"
	if defn.cap>0 and x.ammo<=0:
		return "Empty    /    R   Reload      T   Resupply"
	var distinct={}
	if targets is Dictionary:
		var regions=preload("res://core/anatomy.gd").parts()
		out.contacts=[]
		out.aimed=targets.aimed
		out.mode=targets.mode
		out.reason=targets.get("reason","")
		for c in targets.contacts:
			if not Catalog.TARGETS.has(c.target) or (c.zone!="area" if x.kind==4 else not regions.has(c.zone)) or not is_finite(c.meters) or c.meters<0 or distinct.has(c.target):
				return "Invalid contact"
			distinct[c.target]=true
			out.contacts.append({"target":c.target,"zone":c.zone,"meters":c.meters,"damage":defn.power})
		targets=[]
	for t in targets:
		if not Catalog.TARGETS.has(t):
			return "Unknown target"
		distinct[t]=true
	if defn.cap>0:
		x.ammo-=1
		m.shots+=1
		m.spent+=1
	m.uses+=1
	if x.kind<3 and out.get("contacts",[]).size()==1:
		var contact=out.contacts[0]
		out.xp_preview=Scoring.preview(contact.zone,contact.meters)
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
