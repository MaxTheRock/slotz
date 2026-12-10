extends AudioStreamPlayer2D

# just so you know if your reading, ive never done music stems like this before so please dont judge the code as its been made through learning

const SILENT = -60.0

const S_DRUMS = 0
const M_DRUMS = 1
const H_DRUMS = 2
const S_BASS = 3
const M_BASS = 4
const H_BASS = 5
const S_CHORDS = 6
const M_CHORDS = 7
const H_CHORDS = 8

var sync
var tweens := {}
var current_state = ""
var xfade_tween: Tween

const STATES = {
	"1": [S_BASS, S_CHORDS],
	"2": [S_DRUMS, S_BASS, S_CHORDS],
	"3": [M_DRUMS, M_BASS, M_CHORDS],
	"4": [H_DRUMS, M_BASS, H_CHORDS],
	"5": [H_DRUMS, H_BASS, H_CHORDS],
}

func _ready() -> void:
	sync = stream as AudioStreamSynchronized
	set_music_state(1, 0)
	play()

# most of this is copied of some guide cant lie but i have tried to learn in the process
func set_music_state(state, duration = 1.5) -> void:
	state = str(state)
	if state == current_state or not STATES.has(state):
		return
	current_state = state

	if xfade_tween and xfade_tween.is_valid():
		xfade_tween.kill()

	var start = []
	var target = []
	for i in sync.stream_count:
		start.append(db_to_linear(sync.get_sync_stream_volume(i)))
		target.append(1.0 if i in STATES[state] else 0.0)

	if duration <= 0.0:
		for i in sync.stream_count:
			sync.set_sync_stream_volume(i, 0.0 if target[i] > 0.0 else SILENT)
		return

	xfade_tween = create_tween()
	xfade_tween.tween_method(_apply_crossfade.bind(start, target), 0.0, 1.0, duration)

func _apply_crossfade(p: float, start: Array, target: Array) -> void:
	var gain_in = sin(p * PI / 2.0)
	var gain_out = cos(p * PI / 2.0)
	for i in start.size():
		var g: float
		if target[i] > start[i]:
			g = start[i] + (target[i] - start[i]) * gain_in
		elif target[i] < start[i]:
			g = start[i] * gain_out
		else:
			g = start[i]
		sync.set_sync_stream_volume(i, linear_to_db(maxf(g, 0.0001)))
