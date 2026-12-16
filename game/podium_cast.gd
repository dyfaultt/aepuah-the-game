extends "res://avatar.gd"
## A presentation rig uses the same bones and jersey as the match. The
## winning hand drives the trophy, so it stays attached through the lift.
var _presented:=-1.

func dress(row:Dictionary):
	_presented=-1.
	setup(int(row.kind))
	if default_extra:set_variant(maxi(0,(int(row.number)-4)/4))
	scale=Vector3.ONE/(.5+.5*_height)
	for n in _meshes:
		if n.name.ends_with("Mic") or n.name.ends_with("Flies") or n.name.ends_with("Laptop"):n.hide()
	if _bar:_bar.hide()
	for bell in _bells:bell.hide()
	ink()

func present(rank:int,t:float):
	var dt:=t-_presented if _presented>=0. and t>_presented else 0.
	_presented=t
	var rise:=smoothstep(.50,1.37,t)
	var beat:=sin(t*3.85)
	var sway:=sin(t*1.78)
	var thrust:=sin(smoothstep(.76,1.67,t)*PI)
	var crouch:=sin(smoothstep(.05,1.03,t)*PI)
	_lift=0.
	if rank==0:
		_brace(.028+.12*crouch+.026*(1.-beat),.105,.163)
		_joint(TORSO,.018-.21*crouch+.053*rise,.045+.075*sway,.025+.032*beat)
		_joint(HEAD,.13*thrust-.04,.11*sin(1.7*t)-.059,-.031*beat)
		# Raise the cup past the shoulder, then salute the crowd.
		_reach(1,Vector3(.456+.09*sin(PI*rise)+.035*sway,1.28+.660*rise+.053*thrust+.03*beat,-.477+.31*rise),Vector3(1.,-.7,.37))
		var pump:=smoothstep(-1.,1.,sin(5.*t-.35))
		_reach(0,Vector3(-.496-.15*rise,1.038+rise*(.491+.32*pump),-.26),Vector3(-.76,-1.,.43))
	elif rank==1:
		# The runner-up shakes their head, wipes their brow and looks across.
		var wipe:=smoothstep(.65,1.61,fposmod(t,6.4))*(1.-smoothstep(3.21,4.02,fposmod(t,6.4)))
		_brace(.039+.014*beat,.078,.11)
		_joint(TORSO,-.14-.117*wipe,-.093,.047+.018*sway)
		_joint(HEAD,-.29+.063*beat+.17*(1.-wipe),-.28+.21*sin(t*4.36)*(1.-.87*wipe),.10-.08*wipe)
		_reach(0,Vector3(-.30,.999,-.063),Vector3(-1.,-.21,.11))
		_reach(1,Vector3(.36-.285*wipe,.98+.69*wipe,-.21-.23*wipe),Vector3(1.,-.55,-.25))
	else:
		# The third finalist drops their shoulders and gives a small sigh.
		var sigh:=smoothstep(-1.,1.,-cos(t*1.58))
		_brace(.031+.039*sigh,-.08,.061)
		_joint(TORSO,-.20-.18*sigh,.175,-.04+.026*sway)
		_joint(HEAD,-.28-.15*sigh+.094*beat,.27+.11*sway,-.13)
		_arm(0,.23+.18*sigh+.057*sway,.097,.19)
		_arm(1,.26+.20*sigh-.054*sway,.14,.154)
	# Start with planted feet and carry the shoulders into the gesture.
	_motion.sample(dt,"podium",rank,22.,_bones,_rot,_skin,Transform3D.IDENTITY,0.)
	body.position.x=(.045*sway+.072*thrust) if rank==0 else .034*sin(t*1.69+rank)
	if not default_extra:preload("res://garment_fit.gd").apply(_bones)
	body.position.y-=_floor_offset(false)
