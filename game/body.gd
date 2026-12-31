extends RefCounted
# v0.8.0b | one catalogue for both rigs. Collisions stay independent of rendering.
var zones={}
var layer
var root
var debug=false
var marked=""
var hold=0.0
var active=true
var cold=StandardMaterial3D.new()
var hot=StandardMaterial3D.new()

func build(p,owner_id,bit,r,props):
	layer=bit
	root=props.group(p)
	root.name="Regions"
	cold.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	cold.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	cold.albedo_color=Color("40ddc870")
	hot.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	hot.albedo_color=Color("ff7535")
	var specs={
		"head":[r.torso,Vector3(0,.687,-.008),Vector3(.278,.305,.298)],
		"neck":[r.torso,Vector3(0,.5,0),Vector3(.168,.07,.18)],
		"upper_torso":[r.torso,Vector3(0,.348,.012),Vector3(.408,.235,.343)],
		"abdomen":[r.torso,Vector3(0,.134,0),Vector3(.40,.193,.314)],
		"pelvis":[r.torso,Vector3(0,-.038,0),Vector3(.414,.151,.311)]}
	for j in 2:
		var side="left_" if j==0 else "right_"
		specs[side+"shoulder"]=[r.arms[j],Vector3(0,-.015,0),Vector3(.146,.135,.185)]
		specs[side+"upper_arm"]=[r.arms[j],Vector3(0,-.166,0),Vector3(.155,.166,.181)]
		specs[side+"forearm"]=[r.arms[j],Vector3(0,-.351,-.062),Vector3(.138,.226,.141),.46]
		specs[side+"hand"]=[r.arms[j],Vector3(0,-.515,-.158),Vector3(.122,.153,.132)]
		specs[side+"thigh"]=[r.legs[j],Vector3(0,-.213,0),Vector3(.191,.401,.231)]
		specs[side+"lower_leg"]=[r.legs[j],Vector3(0,-.606,-.016),Vector3(.164,.386,.208)]
		specs[side+"foot"]=[r.legs[j],Vector3(0,-.864,-.046),Vector3(.17,.127,.289)]
	for name in specs:
		var a=specs[name]
		var b=StaticBody3D.new()
		b.collision_layer=layer
		b.collision_mask=0
		b.set_meta("target",owner_id)
		b.set_meta("zone",name)
		b.name=name
		root.add_child(b)
		var cs=CollisionShape3D.new()
		cs.shape=BoxShape3D.new()
		cs.shape.size=a[2]
		b.add_child(cs)
		var v=props.box(b,Vector3.ZERO,a[2]*1.035,"829c96")
		v.material_override=cold
		v.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		v.hide()
		zones[name]={"b":b,"cs":cs,"v":v,"spec":a}
	sync(0)

func enable(on):
	active=on
	for z in zones.values():
		z.b.collision_layer=layer if on else 0
		z.v.visible=on and debug

func sync(dt):
	hold=maxf(hold-dt,0)
	for name in zones:
		var z=zones[name]
		var a=z.spec
		var pose=a[0].global_transform
		var dims=a[2]*pose.basis.get_scale().abs()
		if not z.cs.shape.size.is_equal_approx(dims):
			z.cs.shape.size=dims
			z.v.scale=dims*1.035
		var frame=pose.basis.orthonormalized()
		if a.size()==4:
			frame=frame*Basis(Vector3.RIGHT,a[3])
		z.b.global_transform=Transform3D(frame,pose*a[1])
		z.b.force_update_transform()
		var lit=hold>0 and marked==name
		z.v.visible=active and (debug or lit)
		z.v.material_override=hot if lit else cold

func flash(zone):
	hold=.19
	marked=zone

func audit():
	var verified=[]
	var space=root.get_world_3d().direct_space_state
	var q=PhysicsPointQueryParameters3D.new()
	q.collision_mask=layer
	for name in zones:
		q.position=zones[name].b.global_position
		for h in space.intersect_point(q,12):
			if h.collider==zones[name].b and h.collider.get_meta("zone")==name:
				verified.append(name)
				break
	return verified
