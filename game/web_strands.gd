extends RefCounted
## Wind a straight core and three thin, tapering filaments into one draw.
## The z range matches the pooled strand transform in show.beam.
static func build()->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for strand in 4:
		var start:=strand*161*5
		for j in 161:
			var u:=float(j)/160.
			var t:=pow(u,1.85)
			var envelope:=smoothstep(0.,.008,t)*(1.-smoothstep(.34,1.,t))
			var twist:=u*43.+strand*2.0944
			var loose:=envelope*(.49+.22*sin(29.*u)+1.46*exp(-pow(absf(u-.205)*29.,2.)))
			var center:=Vector3(0,0,.5-t)
			if strand>0:center+=Vector3(cos(twist),sin(twist),0)*loose
			for edge in 5:
				var theta:=TAU*edge/5.
				var delta:=Vector3(cos(theta),sin(theta),0)
				st.set_normal(delta)
				st.set_color(Color(1.,1.,1.) if strand==0 else Color(.61,.83,1.))
				st.set_uv(Vector2(t,strand))
				st.add_vertex(center+delta*(.231 if strand==0 else .087))
				if j==0:continue
				var a:=start+(j-1)*5+edge
				var b:=start+(j-1)*5+(edge+1)%5
				for idx in [a,b,b+5,a,b+5,a+5]:st.add_index(idx)
	# Three launch flashes share the web draw and disappear after release.
	var origin:=Vector2(.063,.154)
	for i in 3:
		var dir:=Vector2.UP.rotated(-.82+.415*i)
		dir.y=-dir.y
		var tangent:=dir.orthogonal()*.013
		var head:=origin+dir*.018
		var tail:=origin+dir*(.086+.043*i)
		var idx:=4*161*5+i*3
		for point in [head,tail+tangent,tail-tangent]:
			st.set_color(Color.WHITE)
			st.set_uv(Vector2(0.,8.))
			st.set_normal(Vector3.BACK)
			st.add_vertex(Vector3(point.x,point.y,.5))
		for j in [idx,idx+1,idx+2,idx,idx+2,idx+1]:st.add_index(j)
	return st.commit()
