#===============================================================================
# Least insane RPG Maker dickriding
#===============================================================================
extends Node

@onready var bgm_player: AudioStreamPlayer = %BGM
@onready var bgs_player: AudioStreamPlayer = %BGS
@onready var me_player: AudioStreamPlayer = %ME

@onready var sound_effect_queue = $SFX

var _bgm_saved_position: float = 0.0
var _bgm_stream: AudioStream = null

## Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

## Called every frame.[br]
## - _delta: Time elapsed since the previous frame, in seconds.
func _process(_delta):
	pass

#region BGM
## Plays the given stream as BGM, replacing any BGM currently playing. Does nothing if the same stream is already set.[br]
## - stream: The AudioStream to play as the background music.[br]
## - volume: Linear volume (0.0 to 1.0). Defaults to 0.
func play_bgm(stream: AudioStream, volume: float = 0):
	# Check if BGM is the same
	if bgm_player.stream == stream:
		print("The same music.")
		return
	
	# For saving later.
	_bgm_stream = stream
	
	_start_bgm(volume)

## Internal: starts playing the saved BGM stream at the given volume.[br]
## - volume: Linear volume (0.0 to 1.0) for the BGM.
func _start_bgm(volume: float) -> void:
	bgm_player.stream = _bgm_stream
	bgm_player.volume_db = linear_to_db(volume)
	bgm_player.play()

## Pauses or resumes the BGM player.[br]
## - value: If true, pauses playback; if false, resumes it.
func pause_bgm(value: bool):
	bgm_player.stream_paused = value

## Stops the BGM, optionally fading it out over time before stopping.[br]
## - fade: Duration in seconds to fade out. 0 stops instantly. Defaults to 0.
func stop_bgm(fade: float = 0):
	if fade > 0:
		var tween = get_tree().create_tween()
		tween.tween_property(bgm_player, "volume_db", -80, fade)
		await tween.finished
	
	bgm_player.stop()
	bgm_player.volume_db = 0
	bgm_player.stream = null
	_bgm_stream = null
#endregion

#region BGS
## Plays the given stream as BGS (background sound), replacing any BGS currently playing. The stream is looped. Does nothing if the same stream is already set.[br]
## - stream: The AudioStream to play as the background sound.[br]
## - volume: Linear volume (0.0 to 1.0). Defaults to 0.
func play_bgs(stream: AudioStream, volume: float = 0):
	# Check if BGM is the same
	if bgs_player.stream == stream:
		print("The same music.")
		return
	
	bgs_player.stream = stream
	bgs_player.volume_db = linear_to_db(volume)
	bgs_player.stream.loop = true
	bgs_player.play()

## Stops the BGS, optionally fading it out over time before stopping.[br]
## - fade: Duration in seconds to fade out. 0 stops instantly. Defaults to 0.
func stop_bgs(fade: float = 0):
	if fade > 0:
		var tween = get_tree().create_tween()
		tween.tween_property(bgs_player, "volume_db", -80, fade)
		await tween.finished

	bgs_player.stop()
	bgs_player.stream = null

## Sets the volume of the "BGS" audio bus directly.[br]
## - volume: Linear volume (0.0 to 1.0) applied to the BGS bus.
func bgs_volume(volume: float):
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("BGS"),linear_to_db(volume))
#endregion

## Plays a ME (music effect) on top of the BGM. If BGM is playing, its position is saved and it is paused until the ME finishes.[br]
## - stream: The AudioStream to play as the music effect.[br]
## - volume: Linear volume (0.0 to 1.0). Defaults to 0.
func play_me(stream: AudioStream, volume: float = 0) -> void:
	if bgm_player.playing:
		_bgm_saved_position = bgm_player.get_playback_position()
		bgm_player.stream_paused = true

	me_player.volume_db = linear_to_db(volume)
	me_player.stream = stream
	me_player.play()

## Signal handler: resumes the BGM from its saved position once the ME has finished playing.
func _on_me_finished() -> void:
	if bgm_player.stream != null:
		bgm_player.stream_paused = false
		bgm_player.seek(_bgm_saved_position)

#region SFX
## Plays a one-shot sound effect (SE) on the "SFX" bus. Creates a new AudioStreamPlayer per effect, which frees itself on completion.[br]
## - stream: The AudioStream to play as the sound effect.[br]
## - volume: Linear volume (0.0 to 1.0). Defaults to 0.
func play_se(stream: AudioStream, volume: float = 0):
	var sfx = AudioStreamPlayer.new()
	sound_effect_queue.add_child(sfx)
	sfx.finished.connect(_sfx_free.bind(sfx))
	sfx.bus = &"SFX"
	
	sfx.stream = stream
	sfx.volume_db = linear_to_db(volume)
	sfx.play()

## Stops and frees all currently playing sound effects.
func stop_se():
	for sound in sound_effect_queue.get_children():
		sound.stop()
		sound.queue_free()

## Internal: frees an SFX AudioStreamPlayer once its playback has finished.[br]
## - sfx_node: The AudioStreamPlayer node to free.
func _sfx_free(sfx_node):
	sfx_node.queue_free()
#endregion

## Pauses the game's audio: stops all SFX and enables the BGM bus's pause effect (effect index 0).
func pause_game() -> void:
	stop_se()
	#bgm_pause(true)
	AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index("BGM"), 0, true)

## Resumes the game's audio by disabling the BGM bus's pause effect (effect index 0).
func resume_game() -> void:
	#bgm_pause(false)
	AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index("BGM"), 0, false)
