extends RefCounted
# v0.7.0 | lateral offset, height, width, length, depth, top taper, surface
const CENTER={
	"head":[0,1.739,.214,.247,.219,.91,"d6c7a5"],
	"neck":[0,1.563,.119,.088,.13,.88,"758780"],
	"upper_torso":[0,1.383,.385,.255,.224,1.09,"e4d7bb"],
	"abdomen":[0,1.141,.322,.21,.201,1.05,"9bafa8"],
	"pelvis":[0,.945,.363,.167,.211,.93,"647b79"]}
const PAIR={
	"shoulder":[.283,1.438,.134,.148,.176,.88,"c68342"],
	"upper_arm":[.308,1.277,.115,.154,.132,1.09,"c7bc9d"],
	"forearm":[.37,1.063,.104,.258,.12,1.13,"90a5a1"],
	"hand":[.414,.834,.106,.182,.092,.92,"d29652"],
	"thigh":[.112,.68,.169,.341,.188,1.10,"c6b99b"],
	"lower_leg":[.128,.329,.124,.343,.141,1.15,"829c96"],
	"foot":[.128,.086,.146,.119,.25,.91,"c2834b"]}
static func parts():
	var result=CENTER.duplicate()
	for side in ["left_","right_"]:
		for limb in PAIR:
			var values=PAIR[limb].duplicate()
			values[0]*=1 if side=="left_" else -1
			result[side+limb]=values
	return result

static func table(d):
	var counts={}
	for z in parts():
		counts[z]=0
	var recent=[]
	var area=0
	for e in d.events.values():
		for c in e.outcome.get("contacts",[]):
			if c.zone=="area":
				area+=1
				continue
			counts[c.zone]+=1
			recent.push_front("#%d    %s    %s    %s    %.2f m    +%.2f"%[e.seq,d.catalog[e.model].name,c.target,c.zone.capitalize(),c.meters,c.damage])
			if recent.size()>5:
				recent.pop_back()
	var txt="[color=#ffba53]DIRECT CONTACTS     /     TARGET'S OWN LEFT AND RIGHT[/color]\n\n"
	for k in CENTER:
		txt+=k.capitalize()+"   "+str(counts[k])+"      "
	txt+="\n\n"
	for k in PAIR:
		txt+="Left "+k.replace("_"," ")+"   "+str(counts["left_"+k])+"            Right "+k.replace("_"," ")+"   "+str(counts["right_"+k])+"\n"
	return txt+"\nArea contacts   "+str(area)+"      Earlier unclassified hits excluded.\n\n[color=#8dd6bc]LAST DIRECT HITS[/color]\n"+"\n".join(recent)
