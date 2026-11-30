extends CanvasLayer

@onready var main_page = $Root/Center/PanelContainer/Margin/MainPage
@onready var options_page = $Root/Center/PanelContainer/Margin/OptionsPage
@onready var controls_page = $Root/Center/PanelContainer/Margin/ControlsPage

var can_pause = true

func _ready():
	visible = false

	main_page.get_node("ResumeButton").pressed.connect(close_menu)
	main_page.get_node("OptionsButton").pressed.connect(show_page.bind(options_page))
	main_page.get_node("QuitButton").pressed.connect(quit_to_menu.bind())

	# NEW: Controls button
	main_page.get_node("ControlsButton").pressed.connect(show_page.bind(controls_page))

	options_page.get_node("BackButton").pressed.connect(show_page.bind(main_page))
	options_page.get_node("VolumeSlider").value_changed.connect(set_volume)

	# NEW: Back button on Controls page
	controls_page.get_node("BackButton").pressed.connect(show_page.bind(main_page))


func quit_to_menu():
	close_menu()
	SceneManager.stop_music()
	SceneManager.go_to("res://Assets/Scenes/UI/main_menu.tscn")


func show_page(page):
	main_page.visible = page == main_page
	options_page.visible = page == options_page

	# NEW: Controls page visibility
	controls_page.visible = page == controls_page

	# Give focus to a valid button
	if page == main_page:
		main_page.get_node("ResumeButton").grab_focus.call_deferred()
	elif page == options_page:
		options_page.get_node("BackButton").grab_focus.call_deferred()
	elif page == controls_page:
		controls_page.get_node("BackButton").grab_focus.call_deferred()


func open_menu():
	visible = true
	get_tree().paused = true
	show_page(main_page)


func close_menu():
	visible = false
	get_tree().paused = false


func _unhandled_input(event):
	if can_pause:
		if event.is_action_pressed("toggle_pause_menu"):
			if not visible:
				open_menu()
			elif options_page.visible or controls_page.visible:
				show_page(main_page)
			else:
				close_menu()

			get_viewport().set_input_as_handled()


func set_volume(value):
	var bus = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(bus, linear_to_db(value))
