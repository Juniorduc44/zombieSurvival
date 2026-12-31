extends "res://tests/check.gd"
func run():
	var s=fixture("identity")
	var prior=var_to_bytes(s.d)
	var a=s.original(0)
	var b=s.original(5)
	var m=s.d.items[a].model
	var r=s.d.items[s.original(1)].model
	var orig=s.d.slots[0].id
	var p=s.d.player
	var rx=RegEx.new()
	rx.compile("^[0-9a-f]{64}$")
	test("Model canonical and repeatable",m==ID.canonical("weapon.pistol.standard").sha256_text() and m==ID.canonical("weapon.pistol.standard").sha256_text(),m)
	test("Distinct lowercase rifle key",m!=r and rx.search(m)!=null and rx.search(r)!=null,r)
	test("Two independent pistols",a!=b and s.d.items[b].model==m and rx.search(a)!=null and rx.search(b)!=null,[a,b])
	test("Duplicate registry insert rejected",not ID.insert(s.d.items,s.d.items[a]) and var_to_bytes(s.d)==prior)
	s.d.catalog[m].name="Rename fixture"
	s.d.items[a].condition=55
	test("Rename & condition leave keys intact",s.d.items[a].id==a and s.d.items[a].model==m)
	s=fixture("identity")
	test("Player and identical reload",s.d.player==p and prior==var_to_bytes(s.d),p)
	s.interrupt_before_publish=true
	test("Interrupt pre-publish",not s.act("collect",a) and s.error=="Write interrupted" and prior==var_to_bytes(s.d))
	s=fixture("identity")
	test("Reopen after interruption",var_to_bytes(s.d)==prior and s.at(orig)==a and s.d.stats.pickups==0)
	var uid=ID.uuid()
	var ok=s.act("collect",a,orig,uid)
	test("Ownership and location transferred",ok and s.at(orig)=="" and s.held()==[a] and s.d.items[a].owner==p and s.d.items[a].model==m and s.d.items.size()==23,s.error)
	var after=var_to_bytes(s.d)
	s=fixture("identity")
	test("Post-publish reopen exact",var_to_bytes(s.d)==after and s.d.stats.pickups==1 and s.d.slots[0].id==orig and s.d.events.has(uid),uid)
	test("Replay ignored",not s.act("collect",a,null,uid) and s.error=="Duplicate request" and var_to_bytes(s.d)==after)
	test("Second event",s.act("inspect",b))
	var events=s.d.events.keys()
	var complete=var_to_bytes(s.d)
	s=fixture("identity")
	test("All records and event IDs stable",var_to_bytes(s.d)==complete and events[0]!=events[1] and s.d.events.keys()==events and s.audit(s.d)=="" and s.d.slots[0].id!=s.d.slots[1].id and s.d.items[a].model==ID.canonical("weapon.pistol.standard").sha256_text(),events)
	var bad=fixture("fault")
	var file=FileAccess.open(bad.path,FileAccess.WRITE)
	file.store_string("corrupt fixture")
	file.close()
	test("Refuse damaged profile",not bad.open(bad.path) and FileAccess.get_file_as_string(bad.path)=="corrupt fixture",bad.error)
	finish()
