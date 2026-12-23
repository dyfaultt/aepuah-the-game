extends RefCounted
## Per-laptop render budget. Sample actual presented frames, never the
## fixed physics ticks or the 30 Hz network stream. The UI stays native.
enum { AUTO, PERFORMANCE, QUALITY }
const SCALE:=[1.,.88,.78,.70]
const SHADOW_RANGE:=[83.,72.,62.,52.]
var preset:=AUTO
var level:=0
var show_stats:=false
var notice_until:=0
var _last:=0
var _window:=0.
var _frames:=0
var _fast:=0
var _slow:=0
var _floor:=0

func label()->String:
	return ["AUTO","PERFORMANCE","QUALITY"][preset]

func cycle():
	preset=(preset+1)%3
	level=SCALE.size()-1 if preset==PERFORMANCE else 0
	_floor=0
	notice_until=Time.get_ticks_msec()+3200
	reset_window()

func reset_window():
	_last=0
	_window=0.
	_frames=0
	_fast=0
	_slow=0

func frame(now:int)->bool:
	if preset!=AUTO:return false
	var delta:=(now-_last)*.000001
	var initial:=_last==0
	_last=now
	# Ignore a window move, shader stall or laptop sleep. No resolution
	# change can fix a single long interruption.
	if initial or delta<=0. or delta>.25:return false
	_window+=delta
	_frames+=1
	if _window<.75:return false
	var fps:=_frames/_window
	_window=0.
	_frames=0
	_slow=_slow+1 if fps<52. else 0
	_fast=_fast+1 if fps>=58. else 0
	if _slow>=2 and level<SCALE.size()-1:
		# A failed recovery probe locks that step until resize or the next
		# round. Avoid repeatedly reallocating targets on a 60 Hz display.
		if _floor>level:level=_floor
		else:level+=1
	elif _fast>=14 and level>_floor:
		_floor=level
		level-=1
	else:
		if _fast>=4 and level<_floor:_floor=0
		return false
	reset_window()
	return true

func resize():
	_floor=0
	reset_window()
