extends SceneTree
## Godot --headless --path game --script ../tools/lan_input_test.gd
## Exercise the host's control path against the real scene, without sockets.
const Match=preload("res://lan_match.gd")
const Controls=preload("res://lan_input.gd")
const Replica=preload("res://lan_replica.gd")
var failures:=[]
var checks:=0

func expect(ok:bool,what:String):
	checks+=1
	if not ok:failures.append(what)

func _initialize():call_deferred("run")

func run():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.open_lan()
	expect(root.disable_3d and g.lan_lobby.visible,"skip the hidden campus in the browser")
	g.leave_lan()
	expect(not root.disable_3d,"restore 3D for the solo roster")
	g.lan.hosting=true
	for i in 4:g.lan.players[i+1]={"hero":i,"ready":true}
	g.kind=0
	var m:=Match.new()
	g.lan_match=m
	g.start()
	expect(not root.disable_3d and g.fx.last_dusk==0.,"daylight and 3D at match start")
	expect(g.radius>=Vector2(g.LIMIT,g.LIMIT).length(),"safe corners through opening")
	for i in m.SPAWNS.size():
		var at:Vector2=m.SPAWNS[i]
		expect(at.length()>46. and not g.grid.is_point_solid(Vector2i(at)),"open street spawn %d"%i)
		expect(not g.grid.get_id_path(Vector2i(at),Vector2i(m.FINISH)).is_empty(),"path from spawn %d"%i)
	var previous_radius:=INF
	for second in range(int(m.ROUND_SECONDS)+2):
		g.elapsed=float(second)
		m._ring()
		if g.radius>previous_radius or g.radius<.34:failures.append("invalid ring at %d s"%second)
		if second<=40 and g.radius!=m.OPEN_RADIUS:failures.append("early storm")
		previous_radius=g.radius
	expect(is_equal_approx(g.radius,.35) and g.zone==m.FINISH and g.phase==3,"stable overtime on south path")
	g.elapsed=157.5
	m._ring()
	expect(is_equal_approx(g.fx.last_dusk,.5),"shared clock lights the match")
	g.elapsed=215.
	m._ring()
	expect(is_equal_approx(g.fx.last_dusk,1.),"sunset in the final ring")
	g.elapsed=0.
	m._ring()
	expect(g.fx.last_dusk==0.,"daylight on reset")
	# These snapshots exercise combat after docking. At startup Dylan's
	# underground camera intentionally hides the three surface actors.
	m.countdown=0.
	g.intro.present_lan(0.,m.COUNTDOWN,1./60.)
	expect(not g.player.active() and g.fighters[2].visible,"dock before handoff")
	m._leave_stall()
	expect(g.player.active() and not g.intro.visible,"return to the combat view")
	var remote=g.fighters[2]
	var d=m.drivers[2]
	for a in g.fighters:a.position=Vector3(a.kind*.6,80,0)
	var wall:=StaticBody3D.new()
	var box:=CollisionShape3D.new()
	box.shape=BoxShape3D.new()
	wall.add_child(box)
	root.add_child(wall)
	wall.position=remote.position+Vector3(0,1.2,3.)
	await physics_frame
	await physics_frame
	var cam:Camera3D=m.cameras[2]
	var offset:=Vector3(1.,2.,1.4)
	g.cam.position=g.player.position+offset
	g.cam.rotation=Vector3(-.42,.23,0)
	g.cam.fov=63.
	var packet:=m.local.sample(g,1./60.,false)
	expect(packet.size()==Controls.MOTION_SIZE,"ordinary sample")
	d.accept(packet,0.)
	m._drive(remote,d,1./60.)
	expect(cam.rotation.is_equal_approx(g.cam.rotation) and cam.fov==g.cam.fov,"camera orientation and lens")
	expect(cam.position.is_equal_approx(remote.position+offset),"camera anchored to remote actor")
	g.cam.position=g.player.position+Vector3(0.,1.2,90.)
	d.accept(m.local.sample(g,1./60.,false),0.)
	m._drive(remote,d,1./60.)
	expect(cam.position.z>2. and cam.position.z<2.5,"camera blocked by host wall")
	var tap:=InputEventMouseButton.new()
	tap.button_index=MOUSE_BUTTON_RIGHT
	tap.pressed=true
	m.local.event(g,tap)
	tap.pressed=false
	m.local.event(g,tap)
	packet=m.local.sample(g,1./60.,true)
	expect(packet.size()==Controls.ACTION_SIZE,"reliable short guard")
	d.accept(packet,0.)
	m.local.last_guard=true
	var release:=m.local.sample(g,1./60.,false)
	expect(release.size()==Controls.ACTION_SIZE,"reliable guard release")
	d.accept(release,0.)
	m._drive(remote,d,1./60.)
	expect(remote.guard,"tap survives two packets in one poll")
	m._drive(remote,d,1./60.)
	expect(not remote.guard,"guard released")
	remote.confirm_hit()
	expect(g.kick==0. and remote.impact_pause>0.,"remote hit does not shake host")
	var data:={}
	g.fighters[1].heel_cast={"target":g.player}
	m.hud(data)
	expect(data.banner.contains("TWISTER"),"warn target")
	g.fighters[1].heel_cast={"target":remote}
	m.hud(data)
	expect(data.banner.is_empty(),"only warn target")
	g.cam.position=Vector3(1.,81.,6.)
	g.cam.rotation=Vector3.ZERO
	for a in g.fighters:
		a.dodge=.34
		g.fx.afterimages.sample(a,1./60.)
	expect(g.fx.afterimages.trails.size()==4,"independent trails for simultaneous dodges")
	guest_effects(g,m.replica)
	guest_air_moves(g,m.replica)
	separate_controls(g)
	shared_doors(g)
	vibe_controls(g,m)
	hack_controls(g,m)
	overdrive_controls(g,m)
	print("LAN INPUT CHECKS ",checks," failed ",failures)
	quit(0 if failures.is_empty() else 1)

func shared_doors(g):
	var rooms=g.campus.rooms
	var door=rooms.doors.front()
	var visitor=g.fighters[2]
	var away:Vector3=visitor.position
	rooms.update_group(g.fighters,g.player,.25)
	expect(rooms.close_doors.is_empty(),"skip distant doors")
	visitor.position=door.at
	rooms.update_group(g.fighters,g.player,.25)
	expect(door.open==1. and door.node.disabled,"remote fighter opens a door")
	visitor.position=away
	rooms.update_group(g.fighters,g.player,.2)
	rooms.update_group(g.fighters,g.player,.2)
	expect(door.open==0. and not door.node.disabled,"abandoned doors finish closing")
	rooms.reset_doors()
	expect(rooms.close_doors.is_empty() and rooms.group_focus.is_empty(),"forget positions on restart")

func guest_effects(g,replica):
	var a=g.fighters[3]
	a.human=false
	a.dodge=0.
	var fx=g.fx.action_fx
	fx.reset()
	var packet:PackedFloat32Array=replica.capture(a)
	packet[Replica.POSE]=Replica.POSES.find("hit")
	packet[Replica.FRACTION]=.32
	packet[Replica.HITTING]=.31
	packet[Replica.FLAGS]=Replica.ALIVE | Replica.FLOOR
	packet[Replica.COMBO]=2
	replica.receive(a,packet)
	replica.render(a,1./60.)
	var agents=a.vibe.visuals.agents
	expect(a.cue!=null and agents[0].visible and agents[1].visible,"guest sees Claude, Codex and the warning")
	var target=g.fighters[1]
	target.position=a.position+Vector3(0.,-2.,-2.)
	expect(fx.readout.read(a,target,a.footprint,Vector3.FORWARD,2)=="TOO HIGH","guest warning uses host floor contact")
	expect(a.previous_limb!=Vector3.ZERO,"guest samples the moving hand")
	var strokes:int=fx.trail_index
	a.position.x+=.5
	a.pose_effects(0.,true,36.)
	expect(fx.trail_index!=strokes,"guest draws a limb trail")
	packet[Replica.FLAGS]=Replica.ALIVE | Replica.FLOOR | Replica.CONTACT
	packet[Replica.FRACTION]=.55
	packet[Replica.HITTING]=.21
	replica.receive(a,packet)
	replica.render(a,Replica.INTERVAL)
	expect(a.cue==null and agents[0].visible and agents[1].visible,"agents outlast the warning on contact")
	packet[Replica.HITTING]=0.
	packet[Replica.POSE]=Replica.POSES.find("run")
	packet[Replica.FRACTION]=0.
	replica.receive(a,packet)
	expect(agents.filter(func(agent):return agent.visible).size()==2,"guest keeps exactly the two permanent agents after recovery")
	a.model.gait.plant=0
	a.model._landing=0.
	a.velocity=Vector3.FORWARD*5.
	var particles:int=fx.particles_left
	a.pose_effects(5.,false,36.)
	expect(fx.particles_left==particles,"no guest footstep in midair")
	a.pose_effects(5.,replica.grounded(a),36.)
	expect(fx.particles_left<particles,"guest footstep uses host grounding")
	packet[Replica.VX]=5.
	packet[Replica.FLAGS]=Replica.ALIVE
	replica.receive(a,packet)
	expect(not a.visual_grounded(),"guest switches to aerial reach")
	for i in 12:replica.render(a,1./60.)
	expect(a.model.step_vec==Vector3.ZERO and a.velocity.x==5.,"stalled guest pauses the gait without changing host state")
	replica.receive(a,packet)
	replica.render(a,1./60.)
	expect(a.model.step_vec.length()>4.9,"fresh snapshot resumes the gait")

func press(m,key:int):
	var e:=InputEventKey.new()
	e.physical_keycode=key
	e.pressed=true
	m.input(e)
	e.pressed=false
	m.input(e)

# Simulate a guest composing locally and the host consuming the resulting
# reliable action. Both paths deliberately use the real input dispatcher.
func terminal_packet(g,m,command:String)->PackedFloat32Array:
	g.lan.hosting=false
	press(m,KEY_X)
	for c in command.to_upper():press(m,c.unicode_at(0))
	press(m,KEY_ENTER)
	var packet:PackedFloat32Array=m.local.sample(g,1./60.,true)
	expect(packet.size()==Controls.ACTION_SIZE and int(packet[11])&Controls.ACTION_MASK==0,"prompt letters never leak into ordinary attacks")
	g.player.vibe.cancel_input()
	g.lan.hosting=true
	return packet

func vibe_controls(g,m):
	var a=g.fighters[3]
	g.player=a
	g.kind=3
	m.countdown=0.
	var d=m.drivers[3]
	var v=a.vibe
	a.human=true
	a.vibe.reset()
	a.dodge=0.
	a.hitting=0.
	var packet:=terminal_packet(g,m,"shield")
	expect(v.shield==0.,"guest cannot award its own shield")
	m.controls(3,packet)
	m._drive(a,d,1./60.)
	expect(v.shield==12. and not v.typing,"host applies the single-hit shield and closes laptop")
	var state:PackedFloat32Array=m.replica.capture(a)
	v.shield=0.
	v.typing=true
	m.replica.receive(a,state)
	m.replica.render(a,1./60.)
	expect(v.shield==12. and not v.typing and v.visuals.bubble.visible,"ack restores shield and closes guest prompt")
	v.shield=0.
	m.controls(3,packet)
	m._drive(a,d,1./60.)
	expect(v.shield==0.,"duplicate reliable command cannot renew shield")
	m.controls(3,terminal_packet(g,m,"seek"))
	m._drive(a,d,1./60.)
	expect(v.typing and v.error.contains("No visible loot"),"empty arena reports no loot")
	state=m.replica.capture(a)
	v.error=""
	m.replica.receive(a,state)
	expect(v.typing and v.error.contains("No visible loot"),"guest sees host refusal")
	g.lan.hosting=false
	press(m,KEY_ESCAPE)
	packet=m.local.sample(g,1./60.,true)
	g.lan.hosting=true
	v.typing=true
	m.controls(3,packet)
	m._drive(a,d,1./60.)
	expect(not v.typing and not m.menu_open,"Esc closes the shared prompt before pause")
	m.controls(3,terminal_packet(g,m,"attack"))
	m._drive(a,d,1./60.)
	expect(v._enemy!=null and v.free_agents()==1,"host acquires Codex target")
	var victim=v._enemy
	var previous_hp:float=victim.hp
	v._hits=3
	v.hp[0]=0.
	v.respawn[0]=4.
	v.pos[1]=victim.position+Vector3.UP
	state=m.replica.capture(a)
	v.reset()
	m.replica.receive(a,state)
	m.replica.render(a,Replica.INTERVAL)
	expect(v._enemy==victim and v._hits==3 and v.free_agents()==0,"guest receives pursuit and knocked-out helper")
	expect(v.respawn[0]==4. and v.pos[1].is_equal_approx(victim.position+Vector3.UP),"guest receives reboot time and Codex location")
	expect(victim.hp==previous_hp,"presentation never replays the host's attack")
	v.reset()
	# A new motion datagram can overtake the reliable Q. Its yaw and
	# movement must not replace the direction that Q captured.
	g.yaw=PI*.25
	press(m,KEY_Q)
	packet=m.local.sample(g,1./60.,true)
	g.yaw=0.
	g.pad=true
	var newer:PackedFloat32Array=m.local.sample(g,1./60.,true)
	m.controls(3,newer)
	m.controls(3,packet)
	expect(d.pad and d.blink.dot(Vector3.BACK.rotated(Vector3.UP,PI*.25))>.999,"Q heading survives newer controller movement")
	a.hitting=.25
	m._drive(a,d,1./60.)
	expect(a._pending_blink.dot(Vector3.BACK.rotated(Vector3.UP,PI*.25))>.999,"queued Q uses the original heading")
	a.hitting=0.
	a._clear_weave()
	var start:Vector3=a.position
	a.position+=Vector3.RIGHT*5.
	a.cds[0]=9.
	state=m.replica.capture(a)
	a.position=start
	a.cds[0]=0.
	m.replica.receive(a,state)
	expect(a.position.is_equal_approx(start+Vector3.RIGHT*5.) and v.visuals.blink_age==0.,"short blink snaps to the endpoint and shows portals")
	a.cds[1]=34.
	a.levels[1]=2
	state=m.replica.capture(a)
	a.ult=0.
	a.ult_age=0.
	a.cds[1]=0.
	a.levels[1]=1
	v.reset()
	m.replica.receive(a,state)
	m.replica.render(a,Replica.INTERVAL)
	expect(a.cds[0]==9. and a.cds[1]==34. and a.levels[1]==2,"replica receives cooldowns and Quick Hacks rank")

func gamepad(m,button:int):
	var e:=InputEventJoypadButton.new()
	e.button_index=button
	e.pressed=true
	m.input(e)
	e.pressed=false
	m.input(e)

func send_controls(g,m):
	var packet:PackedFloat32Array=m.local.sample(g,1./60.,not m.menu_open)
	m.controls(3,packet)
	m._drive(g.player,m.drivers[3],1./60.)
	return packet

func hack_controls(g,m):
	var a=g.player
	var b=g.fighters[1]
	var h=a.vibe.hacks
	a.vibe.reset()
	a.ult=0.
	a.hp=65.
	a.levels[1]=1
	a.cds[1]=0.
	a.casting=0.
	a.position=Vector3(-4,80,-8)
	b.position=Vector3(7,80,-8)
	b.dodge=0.
	for i in [0,2]:g.fighters[i].position=Vector3(65,80,i)
	press(m,KEY_F)
	send_controls(g,m)
	expect(h.selecting and h.target==b and h.left==4. and a.cds[1]==0.,"host locks the nearest fighter without spending F")
	press(m,KEY_X)
	press(m,KEY_F)
	press(m,KEY_R)
	send_controls(g,m)
	expect(not a.vibe.typing and h.selecting and a.ult==0.,"selector blocks incompatible casts and the laptop")
	gamepad(m,JOY_BUTTON_B)
	send_controls(g,m)
	expect(not h.selecting and a.dodge==0. and a.dash_buffer==0. and not m.menu_open,"B cancels without dodging")
	press(m,KEY_F)
	send_controls(g,m)
	m.release_controls()
	send_controls(g,m)
	expect(m.menu_open and not h.selecting and a.cds[1]==0.,"focus loss releases the selector")
	m.command("lan_resume")
	press(m,KEY_F)
	send_controls(g,m)
	gamepad(m,JOY_BUTTON_DPAD_LEFT)
	var request:PackedFloat32Array=send_controls(g,m)
	expect(a.hp==77. and b.hp==88. and a.cds[1]==18. and h.healed==12.,"controller selects Siphon once")
	var reply:PackedFloat32Array=m.replica.capture(a)
	h.reset()
	m.replica.receive(a,reply)
	m.replica.render(a,Replica.INTERVAL)
	expect(h.target==b and h.effect==1 and h.healed==12. and b.hp==88.,"replication shows the siphon without another hit")
	h.reset()
	a.cds[1]=0.
	a.casting=0.
	press(m,KEY_F)
	send_controls(g,m)
	m.controls(3,request)
	m._drive(a,m.drivers[3],1./60.)
	expect(h.selecting and b.hp==88.,"an old selection cannot consume a new lock")
	press(m,KEY_3)
	send_controls(g,m)
	expect(h.effect==3 and b.hp==64. and a.hp==77.,"keyboard selects Crash")
	a.casting=0.

func overdrive_controls(g,m):
	var a=g.fighters[3]
	var d=m.drivers[3]
	a.vibe.reset()
	a.ult=0.
	a.levels[1]=1
	a.cds[1]=0.
	a.charge=100.
	var denied:=terminal_packet(g,m,"flight")
	m.controls(3,denied)
	m._drive(a,d,1./60.)
	var reply:PackedFloat32Array=m.replica.capture(a)
	a.vibe.error=""
	m.replica.receive(a,reply)
	expect(a.vibe.typing and a.vibe.error=="Try shield, seek or attack" and not a.vibe.suit.active and a.charge==100.,"guest cannot equip the suit by typing flight")
	a.vibe.cancel_input()
	a.charge=70.
	press(m,KEY_R)
	send_controls(g,m)
	var suit=a.vibe.suit
	expect(not suit.active and a.charge==70.,"R requires full charge on the host")
	a.charge=100.
	a.cds[1]=3.
	press(m,KEY_R)
	var request:PackedFloat32Array=send_controls(g,m)
	expect(suit.active and suit.overhealth==30. and suit.volleys==3 and a.cds[1]==3. and a.charge==0.,"R spends the meter while Quick Hacks cools down")
	g.lan.hosting=false
	press(m,KEY_X)
	expect(not a.vibe.typing,"guest never opens the laptop during flight")
	g.pitch=.37
	g.cam.rotation.x=-.12
	var motion:PackedFloat32Array=m.local.sample(g,1./60.,true)
	g.lan.hosting=true
	motion[4]=Controls.PAD|Controls.DESCEND|Controls.RUN
	motion[11]=int(motion[11])|Controls.DASH
	m.controls(3,motion)
	m._drive(a,d,1./60.)
	expect(a.vibe.notice=="Suit active" and not a.vibe.typing,"host declines the prompt while suited")
	expect(is_equal_approx(suit.pitch,g.pitch),"pilot aim ignores the suit-up orbit")
	expect(a.suit_down and d.pad and a.want_run and a.dodge==0. and a.dash_buffer==0.,"gamepad descent keeps sprint and suppresses dash")
	m.age=d.last_seen+.5
	m._drive(a,d,1./60.)
	expect(not a.suit_down and not a.want_run,"lost stream releases descent and sprint")
	var packet:PackedFloat32Array=m.replica.capture(a)
	a.vibe.reset()
	var truncated:=packet.slice(0,packet.size()-1)
	m.replica.receive(a,truncated)
	expect(not suit.active,"truncated suit snapshot rejected")
	m.replica.receive(a,packet)
	m.replica.render(a,Replica.INTERVAL)
	expect(suit.active and suit.overhealth==30. and a.vibe.notice=="Suit active","guest restores suit and host notice")
	m.controls(3,request)
	m._drive(a,d,1./60.)
	expect(suit.volleys==3 and d.pressed==0,"replayed R never launches a volley")
	for seconds in [49.,50.,99.,100.,151.]:
		g.elapsed=seconds
		m._rank_hacks()
		var rank:=1 if seconds<50. else 2 if seconds<100. else 3
		expect(a.levels[1]==rank and suit.max_overhealth==30.,"rank %d at %d seconds leaves active suit unchanged"%[rank,seconds])

	# E only carries once, even when the same reliable packet is seen twice.
	var b=g.fighters[1]
	b.position=a.position+Vector3.FORWARD*2.
	b.invul=0.
	press(m,KEY_E)
	send_controls(g,m)
	expect(not suit.lift.target,"no pickup during assembly")
	a.casting=0.
	suit.age=suit.ACTIVATE+.2
	suit.left=suit.duration-suit.age
	a.ult=suit.left
	var ready:PackedFloat32Array=m.replica.capture(a)
	g.lan.hosting=false
	m.replica.receive(a,ready)
	expect(suit.lift.candidate()==b,"guest sees the host's grab prompt")
	g.lan.hosting=true
	press(m,KEY_E)
	var pickup:PackedFloat32Array=send_controls(g,m)
	expect(suit.lift.target==b and b.carried_by==a,"E grabs the nearby rival")
	m.controls(3,pickup)
	m._drive(a,d,1./60.)
	expect(suit.lift.target==b,"duplicate grab cannot immediately drop")
	var carried:PackedFloat32Array=m.replica.capture(a)
	suit.lift.sync_passenger(null)
	m.replica.receive(a,carried)
	expect(suit.lift.target==b and b.carried_by==a,"passenger identity restored on guest")
	var victim=m.drivers[1]
	victim.last_seen=m.age
	victim.pressed=Controls.FIRST|Controls.STRIKE
	m._drive(b,victim,1./60.)
	expect(victim.pressed==0 and b.hitting<=0. and b.cds[0]==0.,"suspended input cannot leak after release")
	gamepad(m,JOY_BUTTON_X)
	send_controls(g,m)
	expect(not suit.lift.target and not b.carried_by,"controller X releases the passenger")
	var released:PackedFloat32Array=m.replica.capture(a)
	g.lan.hosting=false
	m.replica.receive(a,released)
	expect(not suit.lift.candidate(),"guest cannot see a re-grab prompt during protection")
	g.lan.hosting=true
	suit.lift.sync_passenger(b)
	m.age=d.last_seen+.5
	m._drive(a,d,1./60.)
	expect(not suit.lift.target and not b.carried_by,"lost controls release both fighters")

func guest_air_moves(g,replica):
	var a=g.fighters[0]
	var motion=a.model._dylan
	var fx=g.fx
	var silent:bool=fx.silenced
	# Exercise the actual voice channel on the headless dummy audio driver.
	fx.silenced=false
	fx.afterimages.reset()
	a.dodge=0.
	a.pose_action="gainer"
	a.pose_fraction=.12
	var packet:PackedFloat32Array=replica.capture(a)
	packet[Replica.FLAGS]=Replica.ALIVE | Replica.CONTACT
	a.pose_action="idle"
	replica.receive(a,packet)
	replica.render(a,Replica.INTERVAL)
	expect(a.model._motion.key=="gainer" and is_equal_approx(a.gainer_time,.88*a.GAINER_DURATION),"guest plays the host gainer")
	expect(fx.afterimages.slots[0].count==1,"local gainer leaves an air trail")
	packet[Replica.FRACTION]=.46
	replica.receive(a,packet)
	replica.render(a,Replica.INTERVAL)
	expect(motion.peace>.9 and motion.wink>.9,"guest sees the V and wink at the apex")
	expect(fx.voice.stream==fx.sounds.booyah,"guest crossing the cue hears the gainer")
	fx.voice.stream=null
	replica.receive(a,packet)
	expect(fx.voice.stream==null,"repeated gainer packet stays quiet")

	# Start in the middle of each release without an earlier swing frame.
	# Local clearance and the local trick cycle cannot choose these poses.
	for i in [3,1,0,2]:
		a.pose_action="run"
		a.web_coast=true
		motion.trick=i
		motion.trick_progress=.5
		packet=replica.capture(a)
		packet[Replica.FLAGS]=int(packet[Replica.FLAGS]) & ~Replica.FLOOR
		motion.trick=-1
		motion.trick_progress=0.
		replica.receive(a,packet)
		replica.render(a,Replica.INTERVAL)
		expect(motion.trick==i and motion.trick_progress==.5 and a.gainer_time==0.,"host trick and phase %d"%i)
		expect(a.model._cube.visible==(i==3),"guest puzzle prop %d"%i)
		expect(fx.voice.stream==fx.sounds[fx.RELEASE_LINES[i]],"guest quip %d"%i)
		fx.voice.stream=null
		replica.receive(a,packet)
		expect(fx.voice.stream==null,"repeated trick packet stays quiet %d"%i)
	packet[Replica.FLAGS]=Replica.ALIVE | Replica.FLOOR | Replica.CONTACT
	replica.receive(a,packet)
	replica.render(a,Replica.INTERVAL)
	expect(motion.trick<0 and not a.model._cube.visible,"landing clears guest tricks")
	fx.silenced=silent

func separate_controls(g):
	# Pressure buttons must not decode as commands, or vice versa.
	var input:=Controls.new()
	var driver:=Controls.Driver.new()
	input.pressed=Controls.PUSH_DOWN|Controls.PUSH_UP|Controls.PUSH_CANCEL|Controls.GRAB
	var push:=input.pressed
	driver.accept(input.sample(g,1./60.,false),0.)
	expect(driver.pressed==push and driver.terminal.is_empty(),"stall edges never queue a laptop task")
	driver.stop()
	var op=Controls.Operation
	input._ops.assign([op.OPEN,op.ATTACK,op.CRASH,op.INVALID])
	driver.accept(input.sample(g,1./60.,false),0.)
	expect(driver.pressed==0 and driver.terminal==[op.OPEN,op.ATTACK,op.CRASH],"three commands keep their order and never push the gauge")
	driver.accept(input.sample(g,1./60.,false),0.)
	expect(driver.pressed==0 and driver.terminal.back()==op.INVALID and driver.terminal.size()==4,"fourth command held for next reliable sample")
