extends RefCounted
## Hand-keyed, integer pixel poses on the original boot pivot. The live
## AnimatedSprite keeps its state clock, flip, visibility and KO snapshot.
const LINE := "0a1421"
const BLUE := "20405a"
const TEAL := "219699"
const LIGHT := "65d4c1"
const CREAM := "fff3d3"
const RED := "ec4541"
static var cache := {}
var canvas: Image

func dress(sprite:AnimatedSprite2D) -> void:
	var frames := sprite.sprite_frames
	for state in frames.get_animation_names():
		if state == "death" or state == "takeoff_tuck": continue
		for index in frames.get_frame_count(state):
			frames.set_frame(state,index,pose(state,index),frames.get_frame_duration(state,index))

# Same 112x96 cells and clock as the session's reaction. Draw the service
# uniform from the live poses, not the legacy KO sheet. Pivot at (40,88).
func knockout(fried:bool) -> Texture2D:
	var key := "shock" if fried else "crush"
	if cache.has(key): return cache[key]
	var sheet := Image.create_empty(560,96,false,Image.FORMAT_RGBA8)
	for i in 5:
		canvas = pose("fall",0).get_image().duplicate()
		for eye in [18,31]:
			b(eye-1,14,7,7,"ffcf99")
			for j in 3:
				b(eye-1+j*2,14+j*2,2,2,LINE)
				b(eye+3-j*2,14+j*2,2,2,LINE)
		if i >= 2: canvas.rotate_90(CLOCKWISE)
		var heights := [46,58,48,36,30] if not fried else [58,60,50,40,30]
		canvas.resize(canvas.get_width(),heights[i],Image.INTERPOLATE_NEAREST)
		var foot := [88,68,66,82,88] if not fried else [82,64,60,80,88]
		var at := Vector2i(i*112+[15,19,19,24,26][i],foot[i]-canvas.get_height())
		sheet.blit_rect(canvas,Rect2i(Vector2i.ZERO,canvas.get_size()),at)
		canvas = sheet
		if fried and i<3:
			for side in [-1,1]:
				for k in 5:
					b(i*112+44+side*(32+4*(k%2)),13+8*k,5,9,"72f0e1")
		elif not fried and i==0:
			for side in [-1,1]:
				b(i*112+38+side*30,79,8,4,CREAM)
	cache[key] = ImageTexture.create_from_image(sheet)
	return cache[key]

func pose(state:String,index:int) -> Texture2D:
	var key := state+str(index)
	if not cache.has(key):
		cache[key] = _pose(state,index)
	return cache[key]

func b(x:int,y:int,w:int,h:int,color:String) -> void:
	var rect := Rect2i(x,y,w,h).intersection(Rect2i(0,0,canvas.get_width(),canvas.get_height()))
	if rect.has_area(): canvas.fill_rect(rect,Color(color))

func _pose(state:String,i:int) -> Texture2D:
	var run := state=="run"
	var fall := state=="fall"
	var rise := state=="jump" or state.begins_with("takeoff")
	var h := 54 if state=="takeoff_compress" else 64 if state=="takeoff_extend" else 60
	canvas = Image.create_empty(50,h,false,Image.FORMAT_RGBA8)
	var dip:int = [1,0,2,1,0,2][i] if run else [6,3,0][i] if state=="land" else i
	var stride:int = [-6,-3,2,6,3,-2][i] if run else 2 if rise else 0
	var head := 10 if run else 8
	# Work boots: passing leg lifts; the contact sole always sits on row h-1.
	for side in [-1,1]:
		var foot:int = 25+side*(8+stride)-5
		var lift:int = (6 if i in [1,4] else 3) if run and (i<3)==(side<0) else 0
		if rise and side==1: lift=7
		var sole:int = h-lift
		b(foot-2,38+dip,14,sole-39-dip,LINE)
		b(foot,40+dip,10,sole-42-dip,BLUE)
		b(foot,sole-10,8,6,TEAL)
		b(foot-2,sole-6,16,6,LINE)
		b(foot,sole-5,12,3,"708594")
	# Swing the insulated gloves opposite the stride. Open both on descent.
	for side in [-1,1]:
		var x:int = 20+side*19
		var y:int = 30+dip+(stride*side if run else 0)
		if fall: y=19+dip
		if rise: y=20 if side>0 else 34
		b(x-1,y-2,12,19,LINE)
		b(x+1,y,8,14,TEAL)
		b(x+1,y,6,3,LIGHT)
		b(x-1,y+10,12,9,LINE)
		b(x+1,y+10,8,5,"f2ad48")
	# Boilersuit, webbing and clipped red service badge.
	b(8,24+dip,34,22,LINE)
	b(10,28+dip,30,14,TEAL)
	b(10,28+dip,30,3,LIGHT)
	b(14,29+dip,4,12,BLUE)
	b(32,29+dip,4,12,BLUE)
	b(27,32+dip,8,6,RED)
	b(27,32+dip,6,2,CREAM)
	b(12,41+dip,26,4,BLUE)
	b(22,41+dip,6,3,"ffc258")
	# The brim leads by two pixels during a run. Eyes track facing direction.
	b(head,dip+5,32,24,LINE)
	b(head+3,dip+11,26,14,"ec986a")
	b(head+5,dip+12,24,11,"ffcf99")
	for eye in [10,23]:
		b(head+eye,dip+15,4,5,LINE)
		if run: b(head+eye-2,dip+14,4,2,LINE)
	b(head+16,dip+22,6,4 if fall else 2,LINE if fall else "b94a3b")
	b(head-3,dip+2,38,10,LINE)
	b(head,dip,32,10,CREAM)
	b(head+2,dip,26,2,"ffffff")
	b(head+13,dip+2,10,6,RED)
	b(head+2,dip+8,34,4,"a1bec3")
	b(head+5,dip+8,31,2,CREAM)
	b(head-2,dip+10,6,10,BLUE)
	b(head-2,dip+12,4,5,RED)
	if state in ["idle","run","land"]:
		# Grounded steel-toe stance: preserve the cap, face and contact sole.
		# Top ink y>=534, below the harmless overhead pass ending at y=532.
		var stance := Image.create_empty(50,60,false,Image.FORMAT_RGBA8)
		stance.blit_rect(canvas,Rect2i(0,0,50,27),Vector2i(0,10))
		stance.blit_rect(canvas,Rect2i(0,30,50,12),Vector2i(0,37))
		stance.blit_rect(canvas,Rect2i(0,49,50,11),Vector2i(0,49))
		canvas = stance
	return ImageTexture.create_from_image(canvas)
