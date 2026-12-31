extends Control
# v0.8.0c
const INK=Color("101719ef")
const TEXT=Color("f2f0e5")
const GOLD=Color("ffba53")
const TEAL=Color("8dd6bc")
var game
var page=""
var sheet=Panel.new()
var title=Label.new()
var ids=TextEdit.new()
var info=RichTextLabel.new()
var list=ItemList.new()
var controls=Label.new()
var picked=""
var toast=""
var ttl=0.0
var hit_timer=0.0
var hint=""
var scene_status=""
var marker=Vector2.ZERO
var active_text=""
var rounds=""
var numbers=""
var mode_index=0
const FILTERS=["A","B","All"]
var journal={}
var group_index=0
const GROUPS=["all","range","mannequin","infected","depot"]
func rebuild():
	journal=Stats.compute(game.s.d,game.recorder.start_seq,FILTERS[mode_index],GROUPS[group_index] if page=="journal" else "all")

var scope_index=0
var item_index=0
var keys=[]
const Stats=preload("res://core/stats.gd")

func cycle(k):
	if k in [KEY_UP,KEY_DOWN]:
		scope_index=posmod(scope_index+(1 if k==KEY_DOWN else -1),6)
	else:
		item_index=posmod(item_index+(1 if k==KEY_RIGHT else -1),keys.size())
	render_page()

func setup(g):
	game=g
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(sheet)
	sheet.set_anchors_preset(Control.PRESET_CENTER)
	sheet.offset_left=-538
	sheet.offset_top=-355
	sheet.offset_right=538
	sheet.offset_bottom=355
	var sty=StyleBoxFlat.new()
	sty.bg_color=Color("131c1efc")
	sty.border_color=GOLD
	sty.border_width_top=4
	sheet.add_theme_stylebox_override("panel",sty)
	for node in [title,ids,list,controls,info]:
		sheet.add_child(node)
		node.add_theme_font_size_override("font_size",18)
	title.position=Vector2(32,24)
	title.add_theme_font_size_override("font_size",30)
	ids.position=Vector2(30,91)
	ids.size=Vector2(1014,153)
	ids.editable=false
	ids.wrap_mode=TextEdit.LINE_WRAPPING_BOUNDARY
	ids.add_theme_color_override("font_readonly_color",TEXT)
	info.bbcode_enabled=true
	info.selection_enabled=true
	info.add_theme_font_size_override("normal_font_size",19)
	info.add_theme_color_override("default_color",TEXT)
	list.position=Vector2(30,95)
	list.size=Vector2(380,529)
	list.item_selected.connect(func(i): game.choose(list.get_item_metadata(i)))
	list.item_activated.connect(func(i): game.choose(list.get_item_metadata(i)); game.action("equip"))
	controls.position=Vector2(31,652)
	controls.add_theme_color_override("font_color",GOLD)
	sheet.hide()

func note(msg:String,seconds=2.2):
	toast=msg
	ttl=seconds

func show_page(which:String,iid=""):
	page=which
	picked=iid
	sheet.visible=which!=""
	if page in ["journal","travel"]:
		rebuild()
		keys=journal.session.instances.keys()
		item_index=maxi(0,keys.find(game.s.d.active))
	if which!="":
		render_page()

func metrics(m:Dictionary)->String:
	return "Equips %d    Uses %d    Shots %d    Hits %d    Misses %d\nTargets struck %d    Damage %.2f    Ammo spent %d" % [m.equips,m.uses,m.shots,m.hits,m.misses,m.strikes,m.damage,m.spent]

func render_page():
	var s=game.s
	var d=s.d
	var st=d.stats
	var inv=page=="inventory"
	var detail=page in ["diagnostics","inspect"]
	list.visible=inv
	ids.visible=detail
	info.position=Vector2(443 if inv else 34,261 if detail else 95)
	info.size=Vector2(600 if inv else 1008,364 if detail else 527)
	info.scroll_to_line(0)
	controls.text="ESC   Close     /     F8   Export playtest     /     Scroll for details"
	var text=""
	if inv:
		title.text="PACK     /     %02d  HELD"%s.held().size()
		list.clear()
		for key in s.held():
			list.add_item((">  " if key==d.active else "    ")+game.item_label(key))
			list.set_item_metadata(list.item_count-1,key)
			if key==game.selected:
				list.select(list.item_count-1)
				list.ensure_current_is_visible()
		controls.text="Click to select     /     ENTER   Equip     /     F   Inspect     /     G   Drop     /     Z   Place     /     ESC   Close"
		if game.selected!="":
			var x=d.items[game.selected]
			text="[color=#ffba53]"+game.item_label(x.id)+"[/color]\n\n"+d.catalog[x.model].category+"    /    Origin "+s.slot_name(x.origin)+"\n\nPickups %d    Drops %d\n\n"%[x.pickups,x.drops]
			if x.kind<5:
				text+="THIS ITEM\n"+metrics(x.metrics)+"\n\nALL OF THIS MODEL\n"+metrics(s.model_stats(x.model))
				if x.kind<3:
					text+="\n\nCarried ammo    %d"%s.Training.available(d,x.kind)
					text+="\nLoaded rounds    %d / %d"%[x.ammo,d.catalog[x.model].cap]
			else:
				if x.kind in [7,8,9]:
					text+="Rounds in box    %d"%s.Training.units(x)
					if s.Training.units(x)==0:
						text+="\nPress E at an ammo crate to refill all boxes."
				else:
					text+="Inventory and inspection only"
			text+="\n\nFace a matching empty slot and press Z to place your selection."
		else:
			text="Your pack is empty.\n\nTurn around with Q. Approach a rack or table, line up the marker and press E."
	elif page in ["journal","travel"]:
		var scope_label=["SESSION","LIFETIME","SESSION   /   MODEL","LIFETIME   /   MODEL","SESSION   /   INSTANCE","LIFETIME   /   INSTANCE"][scope_index]
		var bucket=journal.session if scope_index%2==0 else journal.lifetime
		var key=keys[item_index]
		var model=d.items[key].model
		title.text=("MOVEMENT    /    " if page=="travel" else "COMBAT RECORD    /    ")+scope_label
		title.text+="   ·   "+["A NORMAL","B ORBIT","ALL (A+B)"][mode_index]
		var line=bucket.total
		if scope_index>=4:
			line=bucket.instances[key]
			text="[color=#ffba53]"+game.item_label(key)+"     "+key.left(12)+"[/color]"+"\n"
		elif scope_index>=2:
			line=bucket.models[model]
			text="[color=#ffba53]"+d.catalog[model].name+"    /    All copies[/color]"+"\n"
		if page=="travel":
			text+=Stats.Directions.display(line)
			controls.text="B   A / B / All     ↑↓ Scope     ←→ Weapon     Scroll   Sprint details     J   Combat     K   Close"
		else:
			text+="[color=#ffba53]Y    /    "+GROUPS[group_index].to_upper()+"[/color]     •     All, range, mannequin, infected, depot free practice\n\n"
			if scope_index<2 and GROUPS[group_index] not in ["range","depot"]:
				text+=game.drill.Contact.describe(game.drill.Contact.totals(d,game.recorder.start_seq if scope_index==0 else 0,FILTERS[mode_index],GROUPS[group_index]))
			text+=Stats.display(line)
			controls.text="B   A / B / All     Y   Activity    ↑↓ Scope     ←→ Weapon     Scroll   Regions     K   Movement     J   Close"
	elif page=="interactions":
		title.text="INTERACTIONS    /    THIS SESSION"
		var rec=game.recorder
		var tally=rec.counts
		text="Attempts %d    Executed %d    Rejected %d    Cancelled %d    Pending %d\n\n"%[tally.intent,tally.executed,tally.rejected,tally.cancelled,rec.pending.size()]
		for row in rec.recent:
			text+=row.action.capitalize()+"    "+row.status+"    "+str(row.reason)+"\n"
		controls.text="Recent 32    /    F8   Export     F7   Close"
	elif page=="anatomy":
		title.text="IMPACT HISTORY     /     19 REGIONS"
		text=preload("res://core/anatomy.gd").table(d)
	elif page=="stats":
		title.text="FIELD RECORD     /     LIFETIME"
		text="[color=#ffba53]PICKUPS    %d        DISTINCT ITEMS    %d / 23        MODELS    %d / 13[/color]\n\n"%[st.pickups,st.distinct.size(),st.models.size()]
		text+="Dropped %d       Recovered %d       Inspected %d       Returned %d       Placed elsewhere %d\n"%[st.drops,st.recoveries,st.inspections,st.returns,st.placements]
		text+="Distance %.2f m       Steps %d  (estimated at %.2f m)\n\n"%[st.meters,st.steps,st.stride]
		text+="[color=#8dd6bc]PICKUPS BY CATEGORY[/color]\n"
		var cats=[]
		for m in d.catalog.values():
			if not cats.has(m.category):
				cats.append(m.category)
		for c in cats:
			text+=c+"  "+str(st.categories.get(c,0))+"       "
		text+="\n\n[color=#8dd6bc]PICKUPS AND TOTALS BY MODEL[/color]\n"
		for key in d.catalog:
			var definition=d.catalog[key]
			text+="\n[color=#ffba53]"+definition.name+"    "+str(st.models.get(key,0))+"[/color]\n"
			if definition.power:
				text+=metrics(s.model_stats(key))+"\n"
		text+="\n[color=#8dd6bc]INDIVIDUAL WEAPONS[/color]\n"
		for item in d.items.values():
			if item.kind<5:
				text+="\n"+game.item_label(item.id)+"    /    "+item.id.left(12)+"\n"+metrics(item.metrics)+"\n"
	elif detail:
		var key=picked if d.items.has(picked) else s.original(0)
		var x=d.items[key]
		title.text=("INSPECT    /    " if page=="inspect" else "DIAGNOSTICS    /    ")+game.item_label(key)+"    ·    "+d.catalog[x.model].category
		ids.text="Player    "+d.player+"\nModel    "+x.model+"\nInstance    "+x.id+"\nLocation    "+s.slot_name(x.location)+"    "+x.location+"\nOrigin    "+s.slot_name(x.origin)+"    "+x.origin
		var violation=s.audit(d)
		text="[color=#8dd6bc]REGISTRY    %d / 23      Audit    %s      Events    %d[/color]\n"%[d.items.size(),"OK" if violation=="" else violation,d.seq]
		var hist=[]
		for owner in x.history:
			hist.append("You" if owner==d.player else "Range")
		text+="Custodian    "+hist.back()+"    "+x.owner+"\nHistory    "+"  >  ".join(hist)+"\nPickups %d     Drops %d     "%[x.pickups,x.drops]+("On floor "+str(x.world) if x.world!=null else "")+"\n"
		if x.kind<5:
			text+=metrics(x.metrics)+"\n"
		text+="\n[color=#ffba53]RECENT EVENTS[/color]\n"
		var keys=d.events.keys()
		keys.reverse()
		for k in keys.slice(0,10):
			var e=d.events[k]
			text+="#%d   %s   %s\n"%[e.seq,e.type,e.id]
			text+=(game.item_label(e.item)+"   " if e.item!="" else "")+("Committed" if e.outcome.is_empty() else JSON.stringify(e.outcome))+"\n"
		controls.text="Drag to select IDs     /     CTRL+C   Copy     /     Scroll for events     /     F8   Export     /     ESC   Close"
	elif page=="drills":
		title.text="BAY 03     /     "+game.drill.selected_kind.to_upper()
		text="[color=#ffba53]M   Opponent    /    "+game.drill.selected_kind.to_upper()+"         Y   Contact barrier    /    "+("ON" if game.drill.shield_next else "OFF")+"[/color]\n\n"
		text+="""[color=#8dd6bc]CHOOSE A ROUTE     /     PRESS A NUMBER TO BEGIN[/color]

1     CROSSING           8 m ahead. Track the figure across the apron and back.

2     OCCLUSION        Watch it pass behind the ambulance and through the service gate.

3     APPROACH          A straight 45 m sightline along the measured lane.

4     CONTACT             The infected strikes here. Sidestep when the arm rises.

5     HUNT                 Fight or hide. New round after a kill or death. Backspace to leave.

[color=#ffba53]Each selection places you at the firing mark and starts a three-second countdown.[/color]
Movement, orbit and reload remain available. The clock stops while a menu is open.
Dodge in Contact to end it. In Hunt, the infected can follow you. Spent rounds stay spent.

U   Path markers      O   Hit regions      T   Repeat      BACKSPACE   Abort to ready bay"""
		controls.text="1 – 5   Begin      /      ESC   Resume      /      N   Close"
	elif page=="pause":
		title.text="RANGE   /   01       •       CONTROLS"
		text="""[color=#ffba53]GET STARTED[/color]
F6   House / range     Q   Turn around     E   Collect at the range equipment wall
E   Restock at ammo crates     R   Reload     Backspace   Return to ready bay\nL   Switch rooms     •     N   Depot drills     T   Repeat     O   Regions     BACKSPACE   Abort

X   Perspective     B   Toggle orbit    RMB + mouse   Steer
WASD   Move       SHIFT   Sprint       MOUSE   Look       Q   Turn around
E   Collect       F   Inspect       I   Pack       G   Drop selection on open floor
Z   Place selection in a matching slot or return it near its original position
1–5   Select weapon type       WHEEL   Cycle weapons       ENTER   Equip selection
LEFT CLICK   Use       RIGHT CLICK   Aim       R   Reload       V   Rifle mode

C   Crouch      LEFT CTRL   Prone      SPACE   Jump      H   Damage labels\nJ   Combat record + XP preview       F4   Anatomy
K   Movement by direction       F2   Performance      P   Screenshot
TAB   Local records       F3   Diagnostics       F7   Interactions      F8   Export ZIP
F9   Open save folder       ESC   Resume       F10   Save and exit

[color=#8dd6bc]All records stay on this device. You decide whether to share a playtest.[/color]"""
		controls.text="ESC   Resume     /     F10   Save and exit"
	info.text=text

func _process(dt):
	ttl=maxf(0,ttl-dt)
	hit_timer=maxf(0,hit_timer-dt)
	queue_redraw()

func label(at:Vector2,msg:String,sz:=18,c:=TEXT,width:float=-1,align:=HORIZONTAL_ALIGNMENT_LEFT):
	draw_string(ThemeDB.fallback_font,at,msg,align,width,sz,c)

func _draw():
	if not game or not game.ready_for_play:
		return
	var mid=size*.5
	if page!="":
		draw_rect(Rect2(Vector2.ZERO,size),Color("060b0e99"))
	elif game.at_home():
		draw_rect(Rect2(32,30,248,46),INK)
		draw_rect(Rect2(32,30,3,46),GOLD)
		label(Vector2(48,59),"ALDER    /    "+scene_status,16,TEXT)
		var help="F6   Range      X   View      Esc   Help"
		if game.s.d.active!="":
			help=active_text+"    "+rounds+"      F6   Range"
		draw_rect(Rect2(size.x-420,size.y-72,388,40),INK)
		label(Vector2(size.x-412,size.y-46),help,15,TEXT,372,HORIZONTAL_ALIGNMENT_CENTER)
		if marker!=Vector2.ZERO:
			draw_arc(marker,17,0,TAU,28,GOLD,2.2,true)
		if hint!="":
			var width=minf(size.x-32,560)
			draw_rect(Rect2(mid.x-width*.5,size.y-131,width,41),INK)
			label(Vector2(mid.x-width*.5,size.y-104),hint,16,TEXT,width,HORIZONTAL_ALIGNMENT_CENTER)
		if not (game.aiming and game.first_person and not game.orbiting and is_instance_valid(game.view_prop) and game.view_prop.has_meta("sight")):
			draw_circle(mid,2,TEXT)
	else:
		draw_rect(Rect2(31,29,290,70),INK)
		draw_rect(Rect2(31,29,4,70),GOLD)
		label(Vector2(51,57),"RANGE   /   01       v"+game.s.BUILD,20)
		label(Vector2(51,83),scene_status,15,TEAL)
		draw_rect(Rect2(size.x-324,29,292,70),INK)
		label(Vector2(size.x-303,58),active_text,19)
		label(Vector2(size.x-303,82),rounds,15,GOLD)
		draw_rect(Rect2(30,size.y-85,399,57),INK)
		label(Vector2(48,size.y-51),numbers,17)
		draw_rect(Rect2(size.x-502,size.y-85,470,57),INK)
		label(Vector2(size.x-484,size.y-51),"I  Pack   L  Travel   J  Combat   K  Moves   ESC  Help",16)
		if game.orbiting:
			label(Vector2(48,206),"B   ORBIT     /     RMB   Steer" if game.projected!=null else "B   ORBIT     /     Aim outside view",17,GOLD)
			mid=game.projected if game.projected!=null else Vector2(-100,-100)
		for v in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
			draw_line(mid+v*4,mid+v*11,Color("141b1d99"),4)
			draw_line(mid+v*4,mid+v*11,TEXT,1.65)
			if hit_timer>0:
				var t=v.rotated(PI/4)
				draw_line(mid+t*9,mid+t*18,GOLD,3)
		draw_circle(mid,1.5,GOLD)
		var h=game.handling
		if h.loading>0 or h.draw>0:
			var progress=1-h.loading/h.settings().reload if h.loading>0 else 1-h.draw/h.settings().draw
			draw_arc(mid,27,-PI/2,-PI/2+progress*TAU,42,TEAL,3,true)
		if marker!=Vector2.ZERO:
			draw_arc(marker,17,0,TAU,28,GOLD,2.2,true)
		if hint!="":
			draw_rect(Rect2(size.x*.5-325,size.y-164,650,49),INK)
			label(Vector2(size.x*.5-320,size.y-133),hint,18,TEXT,640,HORIZONTAL_ALIGNMENT_CENTER)
	if page=="":
		game.drill.display(self)
	if game.show_perf and not game.recorder.last.is_empty():
		var m=game.recorder.last
		draw_rect(Rect2(31,109,322,62),INK)
		label(Vector2(45,133),"%.0f FPS    %.2f ms    %.1f MiB"%[m.fps,m.mean_ms,m.memory],16,TEAL)
		label(Vector2(45,155),game.recorder.gpu.left(38),14,TEXT)
	if ttl>0:
		var pos=Vector2(size.x*.5-392,18 if page!="" else 146 if game.drill.mind!=null else 109)
		draw_rect(Rect2(pos,Vector2(784,42)),Color("121a1bfc"))
		label(pos+Vector2(5,27),toast,17,GOLD,774,HORIZONTAL_ALIGNMENT_CENTER)
