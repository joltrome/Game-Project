extends Node2D
## Enamel, steel and copper. Immutable cabinet parts are cached by CanvasItem.
enum Layer { RECESS, SHELL, DYNAMO, GATE, COOLING }
const INK := Color("0c1424")
const SHADOW := Color("111e31")
const GUN := Color("22364a")
const SLATE := Color("345061")
const STEEL := Color("76909a")
const BONE := Color("f4e7c6")
const CLARET := Color("661e36")
const WINE := Color("94283b")
const RED := Color("d33e46")
const LIP := Color("f16b57")
const BRASS := Color("ed9c42")
const HOT := Color("ffdb79")
const GAPS := [0,4,10,16,24,42]
var layer: Layer
var stage := 0
var frame := 0
var hold := false

func _draw() -> void:
	match layer:
		Layer.RECESS: _recess()
		Layer.SHELL: _shell()
		Layer.DYNAMO: _dynamo()
		Layer.GATE: _gate()
		Layer.COOLING: _cooling()

func box(x:int,y:int,w:int,h:int,c:Color) -> void:
	draw_rect(Rect2(x,y,w,h),c)

func bolt(x:int,y:int) -> void:
	box(x-1,y-1,10,10,CLARET)
	box(x,y,8,6,STEEL)
	box(x,y,8,2,BONE)
	box(x+2,y+2,4,2,GUN)

func _recess() -> void:
	# Offset shadow under the suspended rack. Keep the dodge lane empty.
	box(114,94,648,228,INK)
	box(118,98,640,216,SLATE)
	box(118,314,640,6,GUN)
	box(122,320,638,72,SHADOW)
	box(134,326,606,54,Color("182a40"))
	for x in [146,624]:
		for i in 5:
			box(x+i*10,338,6,24,SHADOW)
			box(x+i*10,362,6,2,GUN)
	for i in 3:
		box(220,340+i*10,376,4,SHADOW)
		box(222,344+i*10,372,2,GUN)
	# Elevator cassette: shelf lips, vertical chain, shadowed stock behind glass.
	box(800,116,248,458,SHADOW)
	box(808,124,232,444,SLATE)
	box(812,128,224,436,INK)
	for x in [816,1024]:
		box(x,150,8,398,GUN)
		for y in range(154,546,16):
			box(x,y,8,6,SLATE)
	for row in 5:
		var y := 156+row*78
		box(830,y,190,72,Color("1b3042"))
		for col in 3:
			_stock(862+col*62,y+8,(row+col*2)%3)
		box(828,y+62,192,8,SLATE)
		box(828,y+62,192,2,STEEL)
		box(830,y+70,188,4,INK)
	for x in range(840,1008,14):
		box(x,548,8,8,SLATE)
	box(826,154,196,386,Color("08163138"))
	# Lower chamfer and a recessed backing for the existing safe rail.
	box(168,532,632,42,Color("152238"))
	box(168,530,632,2,INK)
	for x in range(186,794,72):
		box(x,518,6,4,SHADOW)
	box(104,442,56,4,INK)
	for row in 5:
		box(112,452+row*8,40,4,SHADOW)

func _stock(x:int,y:int,kind:int) -> void:
	var base:Color = [Color("9d4748"),Color("396598"),Color("468278")][kind]
	var shine:Color = [Color("cd6657"),Color("689ac2"),Color("67a38c")][kind]
	box(x-21,y+2,42,54,INK)
	box(x-16,y,32,54,SLATE)
	box(x-16,y,32,4,STEEL)
	box(x-18,y+6,36,42,base)
	box(x-16,y+8,4,38,shine)
	box(x+12,y+6,6,42,Color("0d16283d"))
	box(x-16,y+48,32,4,STEEL)
	if kind == 0:
		for i in 6: box(x-10+i*3,y+34-i*4,7,4,Color("ded3b8"))
	elif kind == 1:
		box(x-9,y+16,18,20,Color("c99546"))
		box(x-5,y+20,10,12,GUN)
	else:
		box(x-8,y+18,16,16,GUN)
		box(x-12,y+24,24,4,Color("8ab7a3"))

func _shell() -> void:
	# Stepped pressings on the outside of the appliance, never over warnings.
	box(18,44,1116,6,CLARET)
	box(26,50,1100,4,LIP)
	box(26,54,6,550,WINE)
	box(1120,54,6,550,CLARET)
	box(34,604,1084,6,WINE)
	box(26,610,1100,8,CLARET)
	box(42,618,1068,6,INK)
	box(62,84,1028,6,Color("dba377"))
	box(62,90,1028,4,Color("ffefcf"))
	for x in [34,1090]:
		for y in [62,584]: bolt(x+10,y)
		for y in [102,548]:
			for i in 4:
				box(x+4,y+i*8,20,6,WINE)
				box(x+6,y+i*8,16,4,CLARET)
				box(x+6,y+i*8+4,16,2,LIP)
	for x in [66,1062]:
		for y in [114,426,562]:
			for n in 3:
				box(x+4+n*4,y+n*4,8,4,Color("c58d66"))
	for x in [104]:
		for i in 4:
			box(x+i*10,590,6,10,CLARET)
	# Heavy foot and metal return channel beneath the belt.
	box(160,616,896,4,INK)
	for x in [128,1056]:
		box(x,584,28,30,INK)
		box(x+4,588,20,20,SLATE)
		box(x+6,590,16,16,GUN)
		bolt(x+10,594)
	for x in [110,826]:
		box(x,148,168 if x==110 else 204,4,CLARET)
		box(x,126,168 if x==110 else 204,2,LIP)

static func menu_trim(canvas:CanvasItem, result:bool) -> void:
	# Retain C2's authored plates, typography and usable button rectangles.
	for x in [32,1088]:
		for y in [34,594]:
			canvas.draw_rect(Rect2(x,y,32,8),CLARET)
			canvas.draw_rect(Rect2(x+4,y,24,2),LIP)
		for i in 7:
			canvas.draw_rect(Rect2(x+4,160+14*i,22,10),INK)
			canvas.draw_rect(Rect2(x+6,162+14*i,18,6),LIP if result else WINE)
	for x in [260,764]:
		canvas.draw_rect(Rect2(x,28,128,6),CLARET)
		canvas.draw_rect(Rect2(x,28,128,2),LIP)

func _dynamo() -> void:
	# Two cooling banks open toward the center as the lid slips. At MAX,
	# exposed copper and a dropped, skewed lip survive a missed transition.
	var gap:int = GAPS[stage]
	var pulse := 0 if hold else frame % 8
	var heat:Color = [SLATE,STEEL,BRASS,LIP,Color("ff8053"),HOT][stage]
	for bank in [0,1]:
		var ox := 332 if bank == 0 else 738
		box(ox,56,80,26,CLARET)
		box(ox+2,58,76,20,INK)
		for n in 6:
			var lit:bool = (n if bank else 5-n) < [0,1,2,3,4,6][stage]
			box(ox+6+n*12,60,8,16,WINE if lit else GUN)
			box(ox+6+n*12,62,8,10,heat if lit else SLATE)
			if lit: box(ox+6+n*12,62,8,2,BONE)
	# Exhaust winding on the service hatch. Closed at boot.
	var x := 818
	box(x,52,136,26+gap,CLARET)
	box(x+2,54,132,20+gap,INK)
	for i in 7:
		var sx := x+8+18*i
		box(sx,58,12,10+gap,SLATE)
		if gap>0:
			box(sx,58,10,gap,Color("ad5231"))
			box(sx,58,4,gap,BRASS)
			for y in range(58,54+gap,8):
				box(sx,y,10,2,WINE)
				box(sx,y+2,8,2,heat)
			if stage>=4 and not hold:
				box(sx,58+(pulse*4+i*2)%gap,8,2,BONE)
	for i in 8:
		var sy := 56+gap+floori(i*gap/32.0)
		box(x+i*16,sy,16,18,INK)
		box(x+i*16,sy,16,12,RED)
		box(x+i*16,sy,16,3,LIP)
		box(x+i*16,sy+10,16,4,WINE)
	bolt(x+6,58+gap)
	bolt(x+112,58+gap+floori(7*gap/32.0))
	# Independent mechanical shutters: warm, steady, never cyan or blinking.
	for side in 2:
		var sx := 66 if side == 0 else 1062
		for row in (2 if side==0 else 3):
			var sy:int = [184,310,458][row]
			box(sx,sy,24,92,INK)
			for k in 6:
				var on := stage > row and (stage >= 4 or k < (stage-row)*2)
				var y:int = sy+74-k*14
				box(sx+2,y,20,12,WINE if on else GUN)
				box(sx+4,y+2,16,6,LIP if on else SLATE)
				if on: box(sx+6,y+2,10,2,HOT)
		if stage >= 4:
			var dx := 34 if side==0 else 1090
			var dy := 174 if side==0 else 370
			var opening := 68 if stage==5 else 26
			box(dx,dy,28,opening+88,CLARET)
			box(dx+2,dy+2,24,opening,INK)
			for k in range(4,opening-4,8):
				box(dx+6,dy+k,16,4,BRASS)
				box(dx+8,dy+k,8,2,heat)
			box(dx+2,dy+opening,24,82,RED)
			box(dx+2,dy+opening,24,4,LIP)
			bolt(dx+10,dy+opening+8)
	if stage >= 3:
		# Heat fractures stay on the enamel.
		for i in 8:
			var px := 70+i*5
			var py := 86+absi(i-4)*3
			box(px,py,6,4,WINE)
			box(px+2,py+4,4,2,BRASS)

func _gate() -> void:
	# Bolted vending escapement. The stock slides out between the jaws.
	box(-38,-18,76,32,INK)
	box(-34,-16,68,24,STEEL)
	box(-34,-12,68,18,SLATE)
	box(-28,-10,56,14,INK)
	for i in 5:
		box(-22+i*10,-8,6,8,HOT if hold else WINE)
	for side in [-1,1]:
		var x:int = side*30
		box(x-6,10,12,32,INK)
		box(x-4,10,8,26,STEEL)
		box(x-4,16,8,12,BRASS)
		box(x-4,30,8,4,SLATE)
		bolt(x-4,-10)
	box(-24,12,48,6,GUN)
	if hold:
		box(-24,18,48,8,RED)
		box(-22,18,44,2,LIP)

func _cooling() -> void:
	# The belt motor sits *behind* the drop lanes. Open its shutters in
	# steps, so a late glance can distinguish peak load without the clock.
	var heat:Color = [GUN,Color("4b3744"),Color("6b3841"),Color("93423e"),Color("b95341"),Color("eb7743")][stage]
	var well:Color = [SHADOW,SHADOW,Color("2c2536"),Color("392135"),Color("482233"),Color("5c2634")][stage]
	box(140,324,544,58,INK)
	box(144,328,536,50,well)
	for n in 2:
		var cx := 176 if n==0 else 648
		box(cx-22,338,44,30,INK)
		box(cx-16,332,32,42,INK)
		for blade in 4:
			var theta := PI*(blade*0.5+frame/16.0)
			for j in 3:
				var r := 7+j*4
				box(cx-4+2*roundi(r*cos(theta)/2),350+2*roundi(r*sin(theta)/2),8,8,heat)
		box(cx-6,348,12,12,SLATE)
		box(cx-4,350,8,8,SHADOW)
	for k in 18:
		var sx := 208+23*k
		box(sx,336,18,34,INK)
		box(sx+2,338,14,30,heat)
		box(sx+4,338,4,30,well)
		if stage==5:
			box(sx+8,344,6,18,Color("ffa964"))
	# Black retaining bars remain still when the plates separate.
	var slit:int = [0,2,6,10,18,32][stage]
	for n in 2:
		var y := 330 if n==0 else 354+slit/2
		box(204,y,414,24-slit/2,GUN)
		box(204,y,414,2,SLATE)
		for x in range(212,612,26):
			box(x,y+4,16,4,SHADOW)
	for x in [204,302,408,514,614]:
		box(x,330,6,46,SHADOW)
		box(x,334,4,4,SLATE)
