extends Node
var player:AudioStreamPlayer
var playback:AudioStreamGeneratorPlayback
var phase=0.0
func _ready():
 var stream=AudioStreamGenerator.new()
 stream.mix_rate=22050
 stream.buffer_length=1.0
 player=AudioStreamPlayer.new()
 player.stream=stream
 player.volume_db=-18
 add_child(player)
 player.play()
 playback=player.get_stream_playback()
func _process(_d):
 if playback==null: return
 var frames=playback.get_frames_available()
 for i in range(frames):
  var t=phase/22050.0
  var swell=0.65+0.35*sin(t*0.13)
  var sample=swell*(0.075*sin(TAU*48*t)+0.028*sin(TAU*73.4*t+0.18*sin(t*0.4))+0.012*sin(TAU*110*t))
  playback.push_frame(Vector2(sample,sample))
  phase+=1
