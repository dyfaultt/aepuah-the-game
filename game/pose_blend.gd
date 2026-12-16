extends RefCounted
## Crossfade from the displayed pose, including interrupted transitions. Extend
## the outgoing velocity a few milliseconds to carry motion across the cut.
## Fixed buffers are per pooled rig. No scene, bone or curve lookups per frame.
var key:=""
var variant:=-1
var age:=0.
var duration:=0.
var last_dt:=0.
var previous:Array[Quaternion]=[]
var start:Array[Quaternion]=[]
var carry:Array[Quaternion]=[]
var start_root:=Transform3D.IDENTITY
var root:=Transform3D.IDENTITY
var lift:=0.
var start_lift:=0.
var before_y:=0.
var start_y:=0.
var floor_fade:=1.

func reset(size:int):
	key=""
	variant=-1
	duration=0.
	last_dt=0.
	start.resize(size)
	previous.resize(size)
	carry.resize(size)
	root=Transform3D.IDENTITY
	lift=0.

func _span(next:String)->float:
	# Fit the transition inside the wind-up. A parry or new strike can
	# start during recovery, without delaying hit tests or changing input.
	if key=="hang" or key=="gaming":
		return .16 if next in ["hit","swing","grapple","stomp","uppercut","launched","cast","dodge","jump","stun"] else .31
	match next:
		"grapple","uppercut","stomp","launched","impact","gainer":return .068
		"hit":return .076 if key=="hit" else .096
		"cast","swing","airdash","dodge","parried","stun","mantle":return .098
		"block","dive","landing","jump":return .129
		"intro","show","cheer","hang","gaming":return .29
		"cape":return .209
	if key=="landing":return .115
	return .175

func sample(dt:float,next:String,tag:int,speed:float,bones:Array[MeshInstance3D],target:Array[Quaternion],skin,base:Transform3D,hop:float,plant_feet:=false):
	var swap:=next!=key or variant!=tag
	# The stride has a separate start/stop envelope. Restarting a fade
	# between idle and run here would pull a planted foot off its mark.
	if plant_feet and key in ["idle","run"]:swap=false
	if dt<=0. or key.is_empty():
		age=0.
		duration=0.
	elif swap:
		duration=_span(next)
		age=0.
		start_root=root
		start_lift=lift
		start_y=before_y
		var horizon:=clampf(.036/maxf(.013,last_dt),.24,1.65)
		for i in bones.size():
			var q:=bones[i].quaternion
			start[i]=q
			var diff:Quaternion=(q*previous[i].inverse()).normalized()
			if diff.w<0.:diff=-diff
			carry[i]=Quaternion.IDENTITY.slerp(diff,minf(horizon,.34/maxf(.001,diff.get_angle()))).normalized()
	key=next
	variant=tag
	last_dt=dt
	age+=dt
	var t:=clampf(age/duration,0.,1.) if duration>0. else 1.
	var fade:=smoothstep(0.,1.,t)
	var advance:=t*(1.-t)*4.
	var active:=t<1.
	# The upper body reacts earlier than the feet. The head trails the
	# chest, except when the character needs to track a fast attack.
	var body_t:=smoothstep(0.,.84,t)
	# Web flight can finish in 50 ms. Anticipate with the shooting arm
	# while the torso, knees and root keep their longer crossover.
	var reach:=smoothstep(-.005,.045,age) if next in ["swing","grapple"] else 0.
	floor_fade=smoothstep(0.,.9,t)
	root=start_root.interpolate_with(base,fade) if active else base
	lift=lerpf(start_lift,hop,fade) if active else hop
	var damp:=1.-exp(-speed*dt) if dt>0. else 1.
	for i in bones.size():
		var q:=bones[i].quaternion
		previous[i]=q
		var goal:=target[i]
		if active:
			var out:=Quaternion.IDENTITY.slerp(carry[i],advance)*start[i]
			var weight:=body_t if i<6 and i!=1 else fade
			if i>=2 and i<6:weight=maxf(reach,weight)
			goal=out.slerp(goal,weight)
		var follow:=1. if plant_feet and i>=6 else damp
		if dt>0. and i==1:follow=1.-exp(-speed*.78*dt)
		var result:=q.slerp(goal,follow).normalized()
		bones[i].quaternion=result
		if skin:skin.set_bone_pose_rotation(i,result)
