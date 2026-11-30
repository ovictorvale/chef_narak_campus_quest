extends Node

# Players dedicados: um para música de fundo e outro para efeitos sonoros
var bgm_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer

# Dicionário com as músicas de fundo (BGM)
var bgm_tracks = {
	"menu": preload("res://assets/audio/bgm/menu.mp3"),
	"mapa": preload("res://assets/audio/bgm/mapa.mp3"),
	"fases": preload("res://assets/audio/bgm/fases.mp3"),
	"relogio": preload("res://assets/audio/bgm/relogio.mp3")
}

# Dicionário com os efeitos sonoros (SFX)
var sfx_tracks = {
	"ponto": preload("res://assets/audio/sfx/ponto.mp3"),
	"errado": preload("res://assets/audio/sfx/errado.mp3"),
	"pulo": preload("res://assets/audio/sfx/pulo.mp3"),
	"vitoria": preload("res://assets/audio/sfx/vitoria.mp3"),
	"derrota": preload("res://assets/audio/sfx/derrota.mp3")
}

var current_bgm: String = ""

func _ready() -> void:
	bgm_player = AudioStreamPlayer.new()
	bgm_player.bus = "Master"
	add_child(bgm_player)

	sfx_player = AudioStreamPlayer.new()
	sfx_player.bus = "Master"
	add_child(sfx_player)

# Toca uma música de fundo (evita reiniciar se já estiver tocando a mesma)
func play_bgm(track_name: String) -> void:
	if current_bgm == track_name and bgm_player.playing:
		return
	if bgm_tracks.has(track_name):
		current_bgm = track_name
		bgm_player.stream = bgm_tracks[track_name]
		bgm_player.play()

func stop_bgm() -> void:
	bgm_player.stop()
	current_bgm = ""

# Toca um efeito sonoro sem interromper a música
func play_sfx(sfx_name: String) -> void:
	if sfx_tracks.has(sfx_name):
		sfx_player.stream = sfx_tracks[sfx_name]
		sfx_player.play()
