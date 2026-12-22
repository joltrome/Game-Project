extends Node2D
## Pure presentation. Short mint air ribbons, not the sharp live rail arcs.
const P := preload("res://scripts/astra/press.gd")
const HALF_GRILLE := 64
const JADE := Color("268f80")
const MINT := Color("7bf6bd")
const DARK := Color("14565d")
@onready var lift = get_parent()
@onready var still: bool = lift.board.get_node("Astra").muted_motion

func box(x:int,y:int,w:int,h:int,c:Color) -> void:
	draw_rect(Rect2(x,y,w,h), c)

func _draw() -> void:
	var now:float = lift.board.survival_time
	var left:float = lift.deadline-now
	var age:float = (lift.RIDE if lift.active else lift.open_duration)-left
	var port:int = lift.port
	var dir:int = lift.direction
	if lift.armed or lift.active:
		_grille(port, now, lift.armed, left < 0.60)
		if lift.armed or age < 0.28:
			_wind(port, now, 0 if lift.armed else int(age*378))
		_service_tray(port+dir*218,dir,age,left,lift.active)
	elif lift.retract_end > now and not still:
		# No bright tread, guide or full-width platform once collision is gone.
		var width := int(172*(lift.retract_end-now)/0.15)
		box(port+dir*218-(width if dir>0 else 0),342,width,7,P.SLATE)

func _grille(x:int,t:float,open:bool,closing:bool) -> void:
	box(x-68,454,136,40,P.INK)
	box(x-HALF_GRILLE,450,2*HALF_GRILLE,48,P.INK)
	box(x-HALF_GRILLE,456,2*HALF_GRILLE,36,P.SLATE)
	box(x-60,454,120,4,P.STEEL)
	box(x-56,458,112,30,P.INK)
	for offset in [-36,0,36]:
		var cx:int = x+offset
		box(cx-14,464,28,18,DARK)
		box(cx-10,460,20,26,DARK)
		for k in 4:
			var angle:float = k*PI/2 + (floor(t*16)*PI/8 if open and not still else 0.0)
			var radial := Vector2.from_angle(angle)
			for i in [6,10]:
				var tip := Vector2i((radial*i+radial.orthogonal()*(i-6)).round())
				box(cx+tip.x-3,470+tip.y,6,6,JADE if open else P.GUN)
		box(cx-3,470,6,6,MINT if open else P.STEEL)
	for side in [-1,1]:
		box(x+side*60-2,461,4,24,P.INK)
		box(x+side*60-2,461,4,14,(P.HOT if closing else MINT) if open else P.GUN)
	for i in 4:
		box(x-55,460+i*8,110,2 if open else 7,Color("0c142494") if open else P.GUN)
		if not open: box(x-55,460+i*8,110,2,P.SLATE)
	box(x-53,490,106,3,JADE if open else P.GUN)

func _wind(x:int,t:float,wake:int) -> void:
	for i in 7:
		var lane := x+(i-3)*16
		var phase := (i*37+(0 if still else int(t*116)))%94
		var y := 450-phase-wake
		var h := mini(450-y-wake,18+4*(i%3))
		box(lane-2,y,4,h,JADE)
		box(lane-2,y,4,mini(8,h),MINT)
		if h>14: box(lane-2,y+h+2,4,3,DARK)
	# One small vane remains legible even with motion reduced.
	for i in 4:
		box(x-4-i*4,412+i*4,8,4,MINT)
		box(x-4+i*4,412+i*4,8,4,MINT)

func _service_tray(wall:int,dir:int,age:float,left:float,solid:bool) -> void:
	var x := wall-(172 if dir>0 else 0)
	var extension := 1.0 if still else clampf(age/0.18,0,1)
	var width := roundi(172*extension*(2-extension))
	var start := wall-(width if dir>0 else 0)
	var edge := wall-dir*width
	var alarm := solid and left<0.60
	var ink := P.HOT if alarm else MINT
	# Fixed pocket, steel telescoping runners and a travelling end stop.
	box(wall-9,324,18,36,P.INK)
	box(wall-6,327,12,29,P.SLATE)
	box(wall-4,329,8,5,P.STEEL)
	box(x,336,172,12,P.INK)
	box(start,337,width,10,P.SLATE if solid else DARK)
	for i in 10:
		if i*16+14<=width: box(wall-dir*(8+i*16)-5,339,10,5,P.STEEL if solid else JADE)
	box(edge-4,334,8,15,P.INK)
	box(edge-2,336,4,9,ink)
	if solid:
		box(x,332,172,5,ink)
		box(x,348,172,5,P.INK)
		var remaining := roundi(172*clampf(left/lift.RIDE,0,1))
		box(wall-(remaining if dir>0 else 0),349,remaining,3,ink)
		if alarm:
			for i in 6:
				box(wall-dir*(14+i*26)-8,338,16,7,P.BRASS if left*10>i else P.INK)
	else:
		for i in 11: box(x+3+i*15,332,10,3,JADE)
