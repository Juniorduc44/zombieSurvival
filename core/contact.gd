extends RefCounted
# v0.8.0c | amounts are local simulation units. Keep fractional values.
const RULES={"health":100.0,"head":4.0,"neck":2.0,"upper_torso":1.0,"abdomen":1.0,"pelvis":.9,"area":1.0,"limb":.65,"leg_threshold":25.0,"slow":.65,"strike":15.0,"player_scale":1.0,"windup":.65,"swing":.23,"recovery":1.5,"hand_radius":.087}
const HEAD_BLAST=1.0

static func blast_damage(b):
	if b.direct or (b.zone=="head" and b.distance<=HEAD_BLAST):
		return RULES.health
	return RULES.health*.95*clampf(1.0-b.distance/b.radius,0.0,1.0)

static func damage(a,hp,incoming=false):
	a.before=hp
	a.multiplier=RULES.player_scale if incoming else RULES.get(a.zone,RULES.limb)
	a.scaled=a.raw*a.multiplier
	if a.has("blast"):
		a.scaled=blast_damage(a.blast)
		a.multiplier=a.scaled/a.raw
	a.mitigated=0.0
	a.effective=clampf(a.scaled-a.mitigated,0,hp)
	a.after=hp-a.effective
	a.lethal=hp>0 and a.after<=0
	if a.lethal:
		a.result="death" if incoming else "defeat"
	return a

static func side(zone):
	if zone.ends_with("thigh") or zone.ends_with("lower_leg") or zone.ends_with("foot"):
		return "left" if zone.begins_with("left") else "right"
	return ""

static func blank():
	return {"chase":0.0,"hidden":0.0,"chased_m":0.0,"stealth":0,"avoided":0,"alerts":0,"escapes":0,"sources":{},"runs":0,"complete":0,"aborted":0,"incomplete":0,"obstruction":0,"defeat":0,"death":0,"slowed":0,"outgoing":0,"hits":0,"misses":0,"blocked":0,"incoming":0,"taken":0,"evaded":0,"shielded":0,"dealt":0.0,"received":0.0,"to_enemy":{},"to_player":{},"hurt_m":0.0,"hurt_steps":0}

static func totals(d,start,mode,space="all"):
	var t=blank()
	for e in d.events.values():
		if e.seq<=start or not e.has("drill") or (space!="all" and e.drill.kind!=space):
			continue
		if mode!="All" and ("B" if e.orbit else "A")!=mode:
			continue
		var o=e.outcome
		if e.type=="encounter":
			if o.result=="pursuit":
				t.chase+=o.chase
				t.hidden+=o.hidden
				t.chased_m+=o.meters
			if o.result=="defeat":
				t.stealth+=int(o.get("stealth",false))
			if o.result=="awareness":
				t.avoided+=int(o.get("avoided",false))
				if o.first:
					t.alerts+=1
					t.sources[o.cue]=t.sources.get(o.cue,0)+1
				t.escapes+=int(o.escaped)
			if o.result=="start":
				t.runs+=1
			elif o.result in ["incomplete","aborted","obstruction","defeat","death","complete"]:
				t[o.result]+=1
				t.complete+=int(o.result in ["death","defeat"])
		if e.type=="move" and e.drill.get("hurt",false):
			t.hurt_m+=o.meters
			t.hurt_steps+=o.steps
		if not o.has("attack"):
			continue
		var a=o.attack
		var hit=a.effective>0
		if e.type=="use":
			t.outgoing+=1
			t.hits+=int(hit)
			t.misses+=int(not hit and a.result!="blocked")
			t.blocked+=int(a.result=="blocked")
			t.dealt+=a.effective
			t.slowed+=int(a.get("new_slow",false))
			if hit:
				t.to_enemy[a.zone]=t.to_enemy.get(a.zone,0.0)+a.effective
		else:
			t.incoming+=1
			t.taken+=int(hit)
			t.evaded+=int(a.result=="evaded")
			t.shielded+=int(a.result=="blocked")
			t.received+=a.effective
			if hit:
				t.to_player[a.zone]=t.to_player.get(a.zone,0.0)+a.effective
	t.accuracy=float(t.hits)/t.outgoing if t.outgoing else null
	return t

static func describe(t):
	var text="[color=#8dd6bc]DRILLS    /    %d starts     %d complete     %d defeated     %d deaths     %d slowed[/color]\n"%[t.runs,t.complete,t.defeat,t.death,t.slowed]
	text+="Dealt %.2f     %d attempts     %d hits     %d misses     %d blocked\n"%[t.dealt,t.outgoing,t.hits,t.misses,t.blocked]
	text+="Received %.2f     %d swings     %d contacts     %d evaded     %d blocked\n"%[t.received,t.incoming,t.taken,t.evaded,t.shielded]
	text+="Hurt   %.2f m   %d steps     Aborted %d     Incomplete %d     Obstructed %d\n"%[t.hurt_m,t.hurt_steps,t.aborted,t.incomplete,t.obstruction]
	text+="Alerts %d     Escapes %d     "%[t.alerts,t.escapes]
	for cue in t.sources:
		text+=str(cue)+" "+str(t.sources[cue])+"   "
	text+="\n"
	text+="Chased %.1f s · %.1f m     Undetected %.1f s     Avoided %d     Stealth kills %d\n"%[t.chase,t.chased_m,t.hidden,t.avoided,t.stealth]
	for k in ["to_player","to_enemy"]:
		if t[k].size():
			text+="Received by region     " if k=="to_player" else "Dealt by region     "
			for z in t[k]:
				text+=z.capitalize()+" %.2f   "%t[k][z]
			text+="\n"
	return text+"\n"
