extends Control

const default_level := "res://Assets/Scenes/Areas/World.tscn"

@onready var animation: AnimatedSprite2D = $Animation
@onready var black_screen: ColorRect = $BlackScreen
@onready var title: Sprite2D = $Title
@onready var menu: Sprite2D = $Menu
@onready var new_game_button: Button = $new_game_button
@onready var resume_game_button: Button = $resume_game_button
@onready var options_button: Button = $options_button
@onready var quit_button: Button = $quit_button


func _ready() -> void:
	Engine.time_scale = 1
	UILayer.set_gameplay_ui(false)
	title.modulate.a = 0
	menu.modulate.a = 0
	await get_tree().create_timer(2.0).timeout
	black_screen.modulate.a = 0
	animation.play("title")
	await get_tree().create_timer(1.0).timeout
	var tween := create_tween()
	tween.tween_property(title, "modulate:a", 1.0, 2.0)
	await tween.finished
	tween = create_tween()
	tween.tween_property(menu, "modulate:a", 1.0, 2.0)
	await tween.finished
	new_game_button.disabled = false
	resume_game_button.disabled = !SaveManager.has_save()
	options_button.disabled = false
	quit_button.disabled = false
	

func _on_new_game_button_pressed() -> void:
	new_game_button.disabled = true
	resume_game_button.disabled = true
	options_button.disabled = true
	quit_button.disabled = true
	SaveManager.delete_save()
	SaveManager.new_game()
	SceneManager.die_fade(default_level)


func _on_resume_game_button_pressed() -> void:
	new_game_button.disabled = true
	resume_game_button.disabled = true
	options_button.disabled = true
	quit_button.disabled = true
	if not SaveManager.load_game():
		push_warning("Error: Continue pressed but could not load")
		return
	
	var scene_path: String = SaveManager.game_state["last_scene"]
	if scene_path == "":
		scene_path = default_level
	SceneManager.die_fade(scene_path, SaveManager.game_state["last_checkpoint"])
	
func _on_options_button_pressed() -> void:
	pass
	
func _on_quit_button_pressed() -> void:
	get_tree().quit()


func _on_animation_animation_finished() -> void:
	animation.play("title_loop")
