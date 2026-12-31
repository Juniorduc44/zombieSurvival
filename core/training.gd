extends RefCounted
# v0.7.3 | virtual training outcomes only. All changes are in the staged snapshot.
const Scoring=preload("res://core/scoring.gd")
const Catalog=preload("res://core/catalog.gd")
const BOX=[36,72,18]
static func units(x):
	return x.get("rounds",BOX[x.kind-7]) if x.kind in [7,8,9] else 0

static func available(d,k):
	var total=0
	for box in d.items.values():
		if box.location==d.bag and box.kind==k+7:
			total+=units(box)
	return total

static func apply(next:Dictionary,x:Dictionary,op:String,targets,out:Dictionary,live="",scene="range")->String:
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
	var supply=available(next,x.kind)
	if op=="cancel_reload":
		out.reason=str(targets)
		return ""
	if op=="reload":
		var count=mini(defn.cap-x.ammo,supply)
		if count<=0:
			return "Cannot reload"
		var left=count
		out.sources={}
		for box in next.items.values():
			if box.location==next.bag and box.kind==x.kind+7 and units(box)>0:
				var taken=mini(left,units(box))
				box.rounds=units(box)-taken
				out.sources[box.id]=taken
				left-=taken
				if left==0:
					break
		x.ammo+=count
		out.added=count
		out.remaining=x.ammo
		out.reserve=supply-count
		return ""
	if op!="use" or typeof(targets) not in [TYPE_DICTIONARY,TYPE_ARRAY]:
		return "Invalid use"
	if defn.cap>0 and x.ammo<=0:
		return "Empty    /    R   Reload" if supply else "Empty    /    Collect matching ammo"
	var distinct={}
	if targets is Dictionary:
		var regions=preload("res://core/anatomy.gd").parts()
		out.contacts=[]
		out.aimed=targets.aimed
		out.mode=targets.mode
		out.reason=targets.get("reason","")
		if targets.has("attack"):
			out.attack=targets.attack.duplicate(true)
		for c in targets.contacts:
			if (not Catalog.TARGETS.has(c.target) if scene=="range" else live=="" or live!=c.target) or (c.zone!="area" if x.kind==4 else not regions.has(c.zone)) or not is_finite(c.meters) or c.meters<0 or distinct.has(c.target):
				return "Invalid contact"
			distinct[c.target]=true
			var amount=defn.power
			if scene=="depot":
				if not out.has("attack") or out.attack.raw!=defn.power or not is_finite(out.attack.effective) or out.attack.effective<0:
					return "Invalid drill contact"
				var a=out.attack
				if a.has("blast"):
					var blast=a.blast
					if x.kind!=4 or live!="infected" or not regions.has(a.zone) or a.zone!=blast.zone:
						return "Invalid blast region"
					if blast.radius<=0 or blast.distance<0 or blast.distance>=blast.radius or (blast.direct and blast.distance!=0):
						return "Invalid blast distance"
					var expected=preload("res://core/contact.gd").blast_damage(blast)
					if not is_equal_approx(a.effective,minf(a.before,expected)):
						return "Invalid blast damage"
				elif a.zone!=c.zone or a.effective>defn.power*4:
					return "Invalid drill contact"
				amount=out.attack.effective
			out.contacts.append({"target":c.target,"zone":c.zone,"meters":c.meters,"damage":amount})
		targets=[]
	for t in targets:
		if scene!="range" or not Catalog.TARGETS.has(t):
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
	out.damage=out.attack.effective if out.has("attack") else defn.power*distinct.size()
	out.spent=1 if defn.cap>0 else 0
	out.remaining=x.ammo
	if out.hit:
		m.hits+=1
	else:
		m.misses+=1
	m.strikes+=distinct.size()
	m.damage+=out.damage
	for t in distinct:
		if Catalog.TARGETS.has(t):
			next.damage[t]+=defn.power
	return ""
