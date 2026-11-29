extends Node

@onready var black_screen: ColorRect = $FadeLayer/BlackScreen

var pending_spawn_id: String = ""


func go_to(path: String, spawn_id: String = "") -> bool:
	pending_spawn_id = spawn_id
	get_tree().paused = false

	var error = get_tree().change_scene_to_file(path)
	if error != OK:
		push_error("Could not load scene: " + path)
		return false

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
