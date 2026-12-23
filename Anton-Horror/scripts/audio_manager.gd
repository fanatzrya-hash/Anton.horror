extends Node

const AMBIENCE_PATH = "res://audio/house_ambience.wav"
var player: AudioStreamPlayer
var ambience_ready := false

func _ready() -> void:
 _start_ambience()

func _start_ambience() -> void:
 if not ResourceLoader.exists(AMBIENCE_PATH):
  push_warning("House ambience asset is missing. Run tools/generate_ambience.py before importing the project.")
  return
 var stream := load(AMBIENCE_PATH) as AudioStreamWAV
 if stream == null:
  push_error("Could not load house ambience WAV.")
  return
 stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
 stream.loop_begin = 0
 stream.loop_end = stream.get_length() * stream.mix_rate
 player = AudioStreamPlayer.new()
 player.name = "HouseAmbience"
 player.stream = stream
 player.volume_db = -7.0
 player.bus = "Master"
 add_child(player)
 player.play()
 ambience_ready = true

func set_master_volume(value: float) -> void:
 var bus := AudioServer.get_bus_index("Master")
 if bus >= 0:
  AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(value, 0.001)))
