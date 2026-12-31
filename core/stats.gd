extends RefCounted
# v0.7.4 | Derived on demand from immutable events, never from attempted input.
const Directions=preload("res://core/directions.gd")
const Anatomy=preload("res://core/anatomy.gd")

static func blank():
	var result={"tracked_jumps":0,"air_seconds":0.0,"crawl_strokes":0,"directions":Directions.bins(),"unclassified_steps":0,"unclassified_travel":0.0,"regions":{},"preview_base":0.0,"preview_distance":0.0,"preview_total":0.0,"scored_hits":0}
	for z in Anatomy.parts():
		result.regions[z]=0
	for k in ["resupplies","pistol_added","rifle_added","shells_added","uses","equips","switches","hits","damage","targets","shots","gun_hits","wasted","aimed","aimed_hits","hip","hip_hits","unknown_aim","unknown_contacts","contacts","areas","heads","hands","legs","feet","reloads","reloaded","refills","interrupts","pickups","recoveries","drops","steps","jumps","crouches","prone_entries"]:
		result[k]=0
	for k in ["seconds","meters","walking","sprinting","crouching","crawling","air","unclassified_m","distance_sum","longest"]:
		result[k]=0.0
	return result

static func scope(d):
	var r={"total":blank(),"models":{},"instances":{}}
	for x in d.items.values():
		if x.kind<5:
			r.models[x.model]=blank()
			r.instances[x.id]=blank()
	return r

static func add(m,e):
	var o=e.outcome
	match e.type:
		"resupply":
			m.resupplies+=1
			m.pistol_added+=o.added[0]
			m.rifle_added+=o.added[1]
			m.shells_added+=o.added[2]
		"collect":
			m.pickups+=1
			m.recoveries+=int(o.recovered)
		"drop":
			m.drops+=1
		"move":
			Directions.accumulate(m,o)
			if o.has("directions"):
				m.air_seconds+=o.air_seconds
				m.crawl_strokes+=o.crawl_strokes
				m.tracked_jumps+=o.jumps
			m.steps+=o.steps
			m.meters+=o.meters
			if not o.has("walking"):
				m.unclassified_m+=o.meters
			for k in ["seconds","walking","sprinting","crouching","crawling","air","jumps","crouches","prone_entries"]:
				m[k]+=o.get(k,0)
		"equip":
			m.equips+=1
			m.switches+=int(o.previous_active!="")
		"refill":
			m.refills+=1
		"reload":
			m.reloads+=1
			m.reloaded+=o.added
		"cancel_reload":
			m.interrupts+=1
		"use":
			m.uses+=1
			if o.has("xp_preview"):
				m.scored_hits+=1
				m.preview_base+=o.xp_preview.base
				m.preview_distance+=o.xp_preview.bonus
				m.preview_total+=o.xp_preview.total
			m.hits+=int(o.hit)
			m.damage+=o.damage
			m.targets+=o.targets.size()
			if o.spent>0:
				m.shots+=o.spent
				m.gun_hits+=int(o.hit)
				m.wasted+=int(not o.hit)
				if o.has("aimed"):
					var prefix="aimed" if o.aimed else "hip"
					m[prefix]+=1
					m[prefix+"_hits"]+=int(o.hit)
				else:
					m.unknown_aim+=1
			if not o.has("contacts"):
				m.unknown_contacts+=o.targets.size()
			for c in o.get("contacts",[]):
				if c.zone=="area":
					m.areas+=1
					continue
				m.contacts+=1
				m.regions[c.zone]+=1
				m.distance_sum+=c.meters
				m.longest=maxf(c.meters,m.longest)
				m.heads+=int(c.zone=="head")
				m.hands+=int(c.zone.ends_with("hand"))
				m.legs+=int(c.zone.ends_with("thigh") or c.zone.ends_with("lower_leg"))
				m.feet+=int(c.zone.ends_with("foot"))

static func ratio(n,d):
	return null if d==0 else float(n)/d

static func compute(d,start,filter_mode="history",space="all"):
	var life=scope(d)
	var session=scope(d)
	for e in d.events.values():
		var category=e.get("drill",{}).get("kind","range" if e.get("scene","range")=="range" else "depot")
		if space!="all" and category!=space:
			continue
		var tag=("B" if e.orbit else "A") if e.has("orbit") else "legacy"
		if filter_mode!="history" and (tag=="legacy" if filter_mode=="All" else tag!=filter_mode):
			continue
		var id=e.active if e.type=="move" else e.item
		for rows in ([life,session] if e.seq>start else [life]):
			add(rows.total,e)
			if rows.instances.has(id):
				add(rows.instances[id],e)
				add(rows.models[d.items[id].model],e)
	for rows in [life,session]:
		for m in [rows.total]+rows.instances.values()+rows.models.values():
			m.accuracy=ratio(m.gun_hits,m.shots)
			m.aim_accuracy=ratio(m.aimed_hits,m.aimed)
			m.hip_accuracy=ratio(m.hip_hits,m.hip)
			m.mean_m=ratio(m.distance_sum,m.contacts)
			m.uses_per_minute=ratio(m.uses*60,m.seconds)
			m.use_share=ratio(m.uses,rows.total.uses)
	return {"filter":filter_mode,"lifetime":life,"session":session,"session_after_seq":start,"through_seq":d.seq}

static func pct(r):
	return "—" if r==null else "%.1f%%"%(100*r)

static func display(m):
	var coverage=0
	for k in m.regions:
		coverage+=int(m.regions[k]>0)
	var text="[color=#ffba53]FIREARM ACCURACY     %s     ·     %d / %d[/color]\n"%[pct(m.accuracy),m.gun_hits,m.shots]
	text+="Hip    %s   (%d / %d)          Aimed    %s   (%d / %d)          Mode unknown    %d\n"%[pct(m.hip_accuracy),m.hip_hits,m.hip,pct(m.aim_accuracy),m.aimed_hits,m.aimed,m.unknown_aim]
	text+="Training resupplies %d     Pistol +%d     Rifle +%d     Shells +%d\n"%[m.resupplies,m.pistol_added,m.rifle_added,m.shells_added]
	text+="Rounds missed   %d       Loaded   %d       Legacy refills   %d       Damage   %.2f\n\n"%[m.wasted,m.reloaded,m.refills,m.damage]
	text+="[color=#ffba53]XP PREVIEW    %.2f[/color]    ·    %d hits    /    %.2f base    +    %.2f distance\n\n"%[m.preview_total,m.scored_hits,m.preview_base,m.preview_distance]
	text+="[color=#8dd6bc]DIRECT CONTACTS    %d      ·      %d / 19 REGIONS[/color]\n"%[m.contacts,coverage]
	text+="Head  %d      Hands  %d      Legs  %d      Feet  %d      Area  %d      Legacy unclassified  %d\n"%[m.heads,m.hands,m.legs,m.feet,m.areas,m.unknown_contacts]
	text+="Longest   %.2f m      Mean   %s\n\n"%[m.longest,"—" if m.mean_m==null else "%.2f m"%m.mean_m]
	text+="[color=#8dd6bc]HANDLING[/color]\nUses   %d      Share   %s      Equipped   %.1f s      Equips   %d      Switches   %d\n"%[m.uses,pct(m.use_share),m.seconds,m.equips,m.switches]
	text+="Reloads   %d      Interrupted   %d      Pickups   %d      Recovered   %d      Drops   %d\n\n"%[m.reloads,m.interrupts,m.pickups,m.recoveries,m.drops]
	text+="[color=#8dd6bc]MOVEMENT    %.1f m      ·      %d STEPS[/color]\nWalk   %.1f m     Sprint   %.1f m     Crouch   %.1f m     Prone   %.1f m     Air   %.1f m     Legacy   %.1f m\n"%[m.meters,m.steps,m.walking,m.sprinting,m.crouching,m.crawling,m.air,m.unclassified_m]
	text+="K   Directions       Jumps   %d      Crouch entries   %d      Prone entries   %d\n\n"%[m.jumps,m.crouches,m.prone_entries]
	for z in m.regions:
		text+="%s    %d\n"%[z.capitalize(),m.regions[z]]
	return text
