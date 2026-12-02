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
@onready var popup: Control = $Popup
@onready var popup_message: Label = $Popup/Center/Panel/VBox/Message
@onready var popup_yes: Button = $Popup/Center/Panel/VBox/Buttons/YesButton
@onready var popup_no: Button = $Popup/Center/Panel/VBox/Buttons/NoButton

var popup_action: Callable  #what Yes does for the current popup


func _ready() -> void:
	Engine.time_scale = 1
	UILayer.set_gameplay_ui(false)
	title.modulate.a = 0
	menu.modulate.a = 0
	popup_yes.pressed.connect(_on_popup_yes)
	popup_no.pressed.connect(close_popup)
	await get_tree().create_timer(1.0).timeout
	$match.play()
	await get_tree().create_timer(1.0).timeout
	black_screen.modulate.a = 0
	animation.play("title")
	$whoosh.play()
	var audio_tween := create_tween()
	audio_tween.tween_method(func(linear_val: float) -> void:
		$whoosh.volume_db = linear_to_db(linear_val), db_to_linear(-80.0), db_to_linear(0.0), 1.0)
	await get_tree().create_timer(1.0).timeout
	$crackle.play()
	var tween := create_tween()
	tween.tween_property(title, "modulate:a", 1.0, 2.0)
	await tween.finished
	tween = create_tween()
	tween.tween_property(menu, "modulate:a", 1.0, 2.0)
	await tween.finished
	new_game_button.disabled = false
	resume_game_button.disabled = false
	options_button.disabled = false
	quit_button.disabled = false
	

func _on_new_game_button_pressed() -> void:
	$stone.play()
	if SaveManager.has_save():
		show_popup("Start a new game?\nYour current save will be erased.", "Yes", true, start_new_game)
	else:
		start_new_game()

func start_new_game() -> void:
	$stone.play()
	new_game_button.disabled = true
	resume_game_button.disabled = true
	options_button.disabled = true
	quit_button.disabled = true
	var audio_tween := create_tween()
	audio_tween.tween_method(func(linear_val: float) -> void:
		$crackle.volume_db = linear_to_db(linear_val), db_to_linear(0), db_to_linear(-80.0), 1.0)
	SaveManager.delete_save()
	SaveManager.new_game()
	SceneManager.die_fade(default_level)


func _on_resume_game_button_pressed() -> void:
	$stone.play()
	if not SaveManager.has_save():
		show_popup("No save found.", "OK", false, Callable())
		return
	new_game_button.disabled = true
	resume_game_button.disabled = true
	options_button.disabled = true
	quit_button.disabled = true
	var audio_tween := create_tween()
	audio_tween.tween_method(func(linear_val: float) -> void:
		$crackle.volume_db = linear_to_db(linear_val), db_to_linear(0), db_to_linear(-80.0), 1.0)
	if not SaveManager.load_game():
		push_warning("Error: Continue pressed but could not load")
		return
	
	var scene_path: String = SaveManager.game_state["last_scene"]
	if scene_path == "":
		scene_path = default_level
	SceneManager.die_fade(scene_path, SaveManager.game_state["last_checkpoint"])
	
func _on_options_button_pressed() -> void:
	$stone.play()
	UILayer.pause_menu.open_options_from_title()
	
func _on_quit_button_pressed() -> void:
	$stone.play()
	new_game_button.disabled = true
	resume_game_button.disabled = true
	options_button.disabled = true
	quit_button.disabled = true
	var audio_tween := create_tween()
	audio_tween.tween_method(func(linear_val: float) -> void:
		$crackle.volume_db = linear_to_db(linear_val), db_to_linear(0), db_to_linear(-80.0), 2.0)
	var quit_tween := create_tween()
	quit_tween.tween_property(black_screen, "modulate:a", 1.0, 2.0)
	await quit_tween.finished
	get_tree().quit()


func _on_animation_animation_finished() -> void:
	animation.play("title_loop")
	


func show_popup(message: String, yes_text: String, show_no: bool, on_yes: Callable) -> void:
	popup_message.text = message
	popup_yes.text = yes_text
	popup_no.text = "No"
	popup_no.visible = show_no
	popup_action = on_yes
	popup.visible = true
	if get_viewport().gui_get_focus_owner() != null:
		get_first_button().grab_focus()

func close_popup() -> void:
	popup.visible = false
	if get_viewport().gui_get_focus_owner() != null:
		new_game_button.grab_focus()

func _on_popup_yes() -> void:
	close_popup()
	if popup_action.is_valid():
		popup_action.call()



func _unhandled_input(event: InputEvent) -> void:
	if popup.visible and event.is_action_pressed("ui_cancel"):
		close_popup()
		get_viewport().set_input_as_handled()
	#Nothing focused yet: the first nav press only selects, it doesn't act.
	elif get_viewport().gui_get_focus_owner() == null and is_nav_input(event):
		get_first_button().grab_focus()
		get_viewport().set_input_as_handled()


#Moving the mouse hands control back to hover, so no stuck highlight.
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and get_viewport().gui_get_focus_owner() != null:
		get_viewport().gui_release_focus()



func is_nav_input(event: InputEvent) -> bool:
	for action in ["ui_up", "ui_down", "ui_left", "ui_right", "ui_accept"]:
		if event.is_action_pressed(action):
			return true
	return false

func get_first_button() -> Button:
	if popup.visible:
		return popup_no if popup_no.visible else popup_yes
	return new_game_button
