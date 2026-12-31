extends RefCounted
var g
var cfg
var fx=preload("res://game/feedback.gd").new()
var auto_mode=true
var held=false
var cooldown=0.0
var draw=0.0
var loading=0.0
var queued=false
var load_key=""
var kick=0.0
var swing=0.0
var rng=RandomNumberGenerator.new()

func setup(game):
	g=game
	cfg=JSON.parse_string(FileAccess.get_file_as_string("res://config/handling.json"))
	rng.randomize()
	fx.setup(game)

func settings():
	return cfg.models[g.s.d.items[g.s.d.active].kind]

func reset_draw():
	if reload_id!="":
		interrupt("equipment_change")
	queued=false
	held=false
	swing=0
	kick=0
	cooldown=0
	fx.preview([])
	draw=0 if g.s.d.active=="" else settings().draw
	if draw>0:
		fx.sound("draw")

var reload_id=""
func interrupt(why):
	if reload_id!="":
		g.recorder.finish_request(reload_id,"cancelled",why)
		reload_id=""
	queued=false
	held=false
	fx.preview([])
	if loading<=0:
		return true
	if not g.commit("cancel_reload",load_key,why):
		return false
	loading=0
	load_key=""
	return true

func reload_mag():
	var rid=g.recorder.begin(g,"reload")
	g.blocked_reason=""
	var ok=false
	if queued or loading>0:
		g.blocked_reason="already_reloading"
	else:
		ok=start_load()
	if not ok:
		g.recorder.decision(rid,"rejected",g.blocked_reason)
		g.recorder.finish_request(rid,"rejected",g.blocked_reason)
		return false
	reload_id=rid
	g.recorder.decision(rid,"queued" if queued else "executed")
	return true

func start_load():
	var key=g.s.d.active
	if key=="" or g.s.d.items[key].kind>2:
		return g.decline("reload","Equip a firearm first")
	if loading>0:
		return false
	var x=g.s.d.items[key]
	var cap=g.s.d.catalog[x.model].cap
	if x.ammo==cap or g.s.Training.available(g.s.d,x.kind)==0:
		return g.decline("reload","Magazine full" if x.ammo==cap else "Collect matching ammunition with E")
	held=false
	if draw>0:
		queued=true
		g.recorder.line("reload_queued",{"item":key})
		return true
	loading=settings().reload
	load_key=key
	fx.sound("mag")
	g.recorder.line("reload_begin",{"item":key,"seconds":loading})
	return true

func advance(dt):
	fx.advance(dt)
	cooldown=maxf(0,cooldown-dt)
	draw=maxf(0,draw-dt)
	swing=maxf(0,swing-dt)
	if g.s.d.active=="":
		return
	if queued and draw<=0:
		queued=false
		if start_load():
			g.recorder.decision(reload_id,"executed")
		else:
			g.recorder.finish_request(reload_id,"failed",g.blocked_reason)
			reload_id=""
		return
	var cfg_now=settings()
	kick=maxf(0,kick-dt*cfg_now.get("recovery",6))
	if loading>0:
		loading=maxf(0,loading-dt)
		if loading==0:
			if g.commit("reload",load_key):
				g.recorder.finish_request(reload_id,"completed","loaded",g.s.last_event)
				fx.sound("lock")
				g.hud.note("Reload complete",.6)
			else:
				g.recorder.finish_request(reload_id,"failed",g.s.error)
			reload_id=""
			load_key=""

func trigger():
	var id=g.s.d.active
	if id=="":
		return
	var k=g.s.d.items[id].kind
	if k==4 and draw<=0:
		fx.preview(arc().points)
	if held and k==1 and auto_mode and cooldown<=0 and loading<=0 and draw<=0:
		if not g.use_active("","auto"):
			held=false

func direction():
	var k=settings()
	var radius=deg_to_rad(k.aim if g.aiming else k.hip)*sqrt(rng.randf())
	var theta=TAU*rng.randf()
	return (g.aim_basis()*Vector3(cos(theta)*radius,sin(theta)*radius,-1)).normalized()

func arc():
	var start=g.player.position+Vector3.UP*g.eye_height()
	var end=g.aim_start()-g.aim_basis().z*31
	var aim=g.ray(g.aim_start(),end,g.weapon_layers())
	if aim:
		end=aim.position-g.aim_basis().z*.08
	var points=[start]
	var result={}
	var lift=minf(settings().arc,start.distance_to(end)*.098)
	for i in range(1,25):
		var t=i/24.0
		var p=start.lerp(end,t)+Vector3.UP*(4*lift*t*(1-t))
		result=g.ray(points.back(),p,g.weapon_layers())
		if result:
			points.append(result.position)
			break
		points.append(p)
	return {"points":points,"hit":result}

func pose():
	if g.s.d.active=="":
		return Vector3.ZERO
	var spec=settings()
	var a=sin(PI*loading/spec.get("reload",1.0))
	var b=sin(PI*.5*draw/spec.draw)
	var c=sin(PI*swing/spec.interval)
	return Vector3(-.53*a-1.19*b+.48*c+deg_to_rad(kick*2),.52*a-.53*c,.67*a+.26*b)
