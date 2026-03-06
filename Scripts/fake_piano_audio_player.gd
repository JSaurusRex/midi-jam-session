extends AudioStreamPlayer

var score = 0;
var pressed = false
var pressed_timer = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	score -= delta * 127 / 3
	
	if not pressed:
		pressed_timer = clampf(pressed_timer-delta, 0, 1)

	volume_linear = pressed_timer
	#print("pressed timer ", volume_linear)
	pass

var base_note = 52
var note = 0

func play_note(midi_pitch, velocity):
	print(get_name(), " ", midi_pitch, " ", velocity)
	
	if midi_pitch != note and velocity == 0:
		return
	
	if velocity > 0:
		pressed = true
		pressed_timer = sqrt(velocity / 127.0)
		play()
	else:
		pressed = false
	
	note = midi_pitch;
	
	score = velocity;
	
	var semitones = midi_pitch - base_note
	pitch_scale = pow(2.0, semitones / 12.0)
