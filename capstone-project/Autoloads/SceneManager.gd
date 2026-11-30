extends Node

@onready var black_screen: ColorRect = $FadeLayer/BlackScreen
@onready var world_music: AudioStreamPlayer = $WorldMusic

var pending_spawn_id: String = ""

func _ready() -> void:
	await get_tree().create_timer(2.0).timeout
	$TitleMusic.play()

func go_to(path: String, spawn_id: String = "") -> bool:
	pending_spawn_id = spawn_id
	get_tree().paused = false

	var error = get_tree().change_scene_to_file(path)
	if error != OK:
		push_error("Could not load scene: " + path)
		return false
	if path == "res://Assets/Scenes/Areas/World.tscn" and not world_music.playing:
		play_music()

	await get_tree().scene_changed
	return true


func die_fade(path: String = "", spawn_id: String = "") -> void:
	black_screen.color = Color(0, 0, 0, 0)

	var tween = create_tween()
	tween.tween_property(black_screen, "color:a", 1.0, 1.0)
	await tween.finished

	var loaded: bool = await go_to(path, spawn_id)

	if loaded:
		UILayer.set_gameplay_ui(true)

	tween = create_tween()
	tween.tween_property(black_screen, "color:a", 0.0, 1.0)
	await tween.finished
	
func play_music() -> void:
	print("Playing music")
	await get_tree().create_timer(0.2).timeout
	$LeadIn.play()
	var audio_tween := create_tween()
	audio_tween.tween_method(func(linear_val: float) -> void:
		$LeadIn.volume_db = linear_to_db(linear_val), db_to_linear(-30), db_to_linear(-15), 0.6)
	await get_tree().create_timer(0.1).timeout
	audio_tween.tween_method(func(linear_val: float) -> void:
		$TitleMusic.volume_db = linear_to_db(linear_val), db_to_linear(-15), db_to_linear(-80.0), 0.3)
	await get_tree().create_timer(0.57).timeout
	$TitleMusic.stop()
	world_music.play()
	await get_tree().create_timer(0.1).timeout
	$LeadIn.stop()

func stop_music() -> void:
	$TitleMusic.stop()
	world_music.stop()
	await get_tree().create_timer(2.0).timeout
	$TitleMusic.volume_db = -20
	$TitleMusic.play()
	
