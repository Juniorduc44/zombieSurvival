extends RefCounted
# v0.7.3. Only preview() is used in the range. No player currency or ranks.
static var rules=JSON.parse_string(FileAccess.get_file_as_string("res://config/progression.json"))

static func preview(zone:String,meters:float,range_skill_pct:=0.0) -> Dictionary:
	if zone=="area" or meters<0 or not is_finite(meters):
		return {}
	var scale=rules.head_distance_multiplier if zone=="head" else 1.0
	var percent=meters*rules.distance_percent_per_m*scale*(1.0+range_skill_pct/100.0)
	var extra=rules.base_hit*percent/100.0
	return {"revision":rules.revision,"base":rules.base_hit,"bonus_percent":percent,"bonus":extra,"total":rules.base_hit+extra}

# Simulation only. One object represents one spawned zombie, never an entire lobby.
var contributors={}
var resolved=false
var seen={}
func credit_damage(event_id:String,actor:String,amount:float) -> bool:
	if resolved or actor=="" or event_id=="" or amount<=0 or not is_finite(amount) or seen.has(event_id):
		return false
	seen[event_id]=true
	contributors[actor]=contributors.get(actor,0.0)+amount
	return true

func finish(final_actor:String) -> Dictionary:
	if resolved or not contributors.has(final_actor):
		return {}
	resolved=true
	var rewards={}
	for actor in contributors:
		var role="kill" if actor==final_actor else "assist"
		rewards[actor]={"role":role,"xp":rules.simulation_only[role]}
	return rewards

static func simulated_spread(base:float,skill_pct:float,support_pct:float,braced:bool) -> float:
	var combined=maxf(0,skill_pct)+(maxf(0,support_pct) if braced else 0.0)
	return base*(1-clampf(combined,0,rules.simulation_only.max_spread_reduction_percent)/100.0)
