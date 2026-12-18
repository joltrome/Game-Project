extends Node
## Original mono PCM. Separate, bounded players never steal a gameplay voice.
const RATE := 24000
static var bank := {}
var motor: AudioStreamPlayer
var latch: AudioStreamPlayer
var contact: AudioStreamPlayer
var relay: AudioStreamPlayer
var quiet_until := 0.0
var next_pull := INF
var second_hit := INF
var stage := 0
var silenced := false

static func warm_up() -> void:
	if bank.is_empty():
		for spec in [["pull",1.2],["seat",0.10],["switch",0.095],["tin",0.085],["slam",0.15]]:
			bank[spec[0]] = _synthesize(spec[0],spec[1])

func _ready() -> void:
	warm_up()
	motor = _voice()
	latch = _voice()
	contact = _voice()
	relay = _voice()

func _voice() -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = &"SFX"
	p.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	add_child(p)
	return p

static func _synthesize(kind:String, duration:float) -> AudioStreamWAV:
	var samples := PackedByteArray()
	var count := roundi(RATE*duration)
	samples.resize(count*2)
	# Own generator: never consume the director's random sequence.
	var noise := RandomNumberGenerator.new()
	noise.seed = 6312
	var phase := 0.0
	var prev := 0.0
	for i in count:
		var t := float(i)/RATE
		var n := noise.randf_range(-1,1)
		var tick := (n-prev)*0.5
		prev = n
		var v := 0.0
		match kind:
			"pull":
				phase += TAU*(94+23*sin(PI*t/duration)+2*sin(39*t))/RATE
				var flutter := 0.83+0.13*sin(phase*0.17)
				v = (0.34*sin(phase)+0.27*sin(2*phase)+0.18*sin(4*phase)+0.06*n)*flutter
				v *= pow(sin(PI*t/duration),1.4)
			"seat":
				v = 0.46*n*exp(-210*t)+(0.45*sin(1640*t)+0.24*sin(4260*t))*exp(-53*t)
			"switch":
				v = (0.42*tick+0.32*sin(TAU*t*(670+2900*t)))*exp(-31*t)
			"tin":
				v = (0.4*sin(7288*t)+0.21*sin(11030*t)+0.1*n)*exp(-41*t)
			"slam":
				v = (0.54*sin(TAU*t*(148-360*t))+0.21*n)*exp(-27*t)
		v *= minf(1,t*1500)*minf(1,(duration-t)*350)
		samples.encode_s16(i*2,roundi(clampf(v,-1,1)*32767))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = samples
	return wav

func _play(voice:AudioStreamPlayer, key:String, gain:float) -> void:
	if silenced: return
	voice.stream = bank[key]
	voice.volume_db = gain
	voice.play()

func electric() -> void:
	_play(relay,"switch",-13.0)

func impact(now:float, boot:bool) -> void:
	quiet(now)
	_play(contact,"tin" if boot else "slam",-13.0 if boot else -11.0)

func quiet(now:float) -> void:
	quiet_until = maxf(quiet_until,now+0.15)

func advance(now:float, level:int, warning:bool, delta:float) -> void:
	var masked := warning or now < quiet_until
	if level != stage:
		stage = level
		next_pull = now+0.32
		second_hit = INF
		if stage >= 2 and not masked:
			_play(latch,"seat",-10)
			second_hit = now+0.13
	if now >= second_hit:
		if not masked: _play(latch,"seat",-14)
		second_hit = INF
	if stage >= 2 and now >= next_pull:
		next_pull = now+[0.0,0.0,6.7,5.2,4.2,3.4][stage]
		_play(motor,"pull",_gain(masked))
	if motor.playing:
		motor.volume_db = move_toward(motor.volume_db,_gain(masked),delta*(1600 if masked else 100))
	if masked and latch.playing:
		latch.stop()

func _gain(masked:bool) -> float:
	return -24.0+stage*2.0-(12.0 if masked else 0.0)

func stop() -> void:
	silenced = true
	for p in [motor,latch,contact,relay]:
		p.stop()
