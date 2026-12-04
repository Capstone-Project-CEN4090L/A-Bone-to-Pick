extends CanvasLayer

@onready var main_page = $Root/Center/PanelContainer/Margin/MainPage
@onready var options_page = $Root/Center/PanelContainer/Margin/OptionsPage
@onready var controls_page = $Root/Center/PanelContainer/Margin/ControlsPage
@onready var panel = $Root/Center/PanelContainer

var can_pause = true
var opened_from_title = false
var bind_buttons = {}     #action name -> its rebind button
var waiting_action = ""   #action waiting for input, "" when not rebinding
var waiting_slot = -1

func _ready():
	visible = false

	main_page.get_node("ResumeButton").pressed.connect(close_menu)
	main_page.get_node("OptionsButton").pressed.connect(show_page.bind(options_page))
	main_page.get_node("QuitButton").pressed.connect(quit_to_menu.bind())

	# NEW: Controls button
	main_page.get_node("ControlsButton").pressed.connect(show_page.bind(controls_page))

	options_page.get_node("BackButton").pressed.connect(go_back)
	options_page.get_node("MasterSlider").value_changed.connect(set_volume.bind("master_volume"))
	options_page.get_node("MusicSlider").value_changed.connect(set_volume.bind("music_volume"))
	options_page.get_node("SFXSlider").value_changed.connect(set_volume.bind("sfx_volume"))

	# NEW: Back button on Controls page
	controls_page.get_node("BackButton").pressed.connect(go_back)
	build_keybind_rows()
	controls_page.get_node("ResetButton").pressed.connect(reset_keybinds)

func quit_to_menu():
	close_menu()
	SceneManager.restart_music()
	SceneManager.go_to("res://Assets/Scenes/UI/main_menu.tscn")


func show_page(page):
	#Only keyboard/controller users carry focus onto the new page.
	var using_keyboard = get_viewport().gui_get_focus_owner() != null

	stop_rebind()
	main_page.visible = page == main_page
	options_page.visible = page == options_page
	if page == controls_page:
		refresh_keybind_text()
	controls_page.visible = page == controls_page

	panel.self_modulate.a = 0.0 if page == main_page else 1.0

	if page == options_page:
		options_page.get_node("MasterSlider").set_value_no_signal(SaveManager.get_setting("audio", "master_volume"))
		options_page.get_node("MusicSlider").set_value_no_signal(SaveManager.get_setting("audio", "music_volume"))
		options_page.get_node("SFXSlider").set_value_no_signal(SaveManager.get_setting("audio", "sfx_volume"))

	if using_keyboard:
		get_first_button().grab_focus.call_deferred()


func open_menu():
	visible = true
	get_tree().paused = true
	show_page(main_page)


func close_menu():
	visible = false
	get_tree().paused = false
	opened_from_title = false


func _unhandled_input(event):
	if visible and get_viewport().gui_get_focus_owner() == null and is_nav_input(event):
		get_first_button().grab_focus()
		get_viewport().set_input_as_handled()
		return
	if opened_from_title and event.is_action_pressed("toggle_pause_menu"):
		close_menu()
		get_viewport().set_input_as_handled()
		return
	if can_pause:
		if event.is_action_pressed("toggle_pause_menu"):
			if not visible:
				open_menu()
			elif options_page.visible or controls_page.visible:
				show_page(main_page)
			else:
				close_menu()

			get_viewport().set_input_as_handled()

func _input(event):
	if waiting_action != "":
		if event is InputEventKey and event.pressed and not event.echo:
			if event.physical_keycode == KEY_ESCAPE:
				stop_rebind()  #cancel, keep the old bind
			else:
				finish_rebind(SaveManager.event_to_code(event))
			get_viewport().set_input_as_handled()
			return

		if event is InputEventMouseButton and event.pressed:
			var wheel = [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_LEFT, MOUSE_BUTTON_WHEEL_RIGHT]
			if event.button_index in wheel:
				return
			var button = bind_buttons[waiting_action][waiting_slot]
			#Left-click off the listening button clears; anything else binds.
			if event.button_index == MOUSE_BUTTON_LEFT and not button.get_global_rect().has_point(event.position):
				finish_rebind("")
			else:
				finish_rebind(SaveManager.event_to_code(event))
			get_viewport().set_input_as_handled()
			return
	if visible and event is InputEventMouseMotion and get_viewport().gui_get_focus_owner() != null:
		get_viewport().gui_release_focus()

func set_volume(value, setting_key):
	SaveManager.set_setting("audio", setting_key, value)
	SaveManager.apply_settings()
	


func open_options_from_title():
	opened_from_title = true
	visible = true
	show_page(options_page)


func go_back():
	if opened_from_title:
		close_menu()
	else:
		show_page(main_page)
		

func get_first_button() -> Control:
	if options_page.visible:
		return options_page.get_node("MasterSlider")
	elif controls_page.visible:
		return bind_buttons["move_left"][0]
	return main_page.get_node("ResumeButton")


func is_nav_input(event) -> bool:
	for action in ["ui_up", "ui_down", "ui_left", "ui_right", "ui_accept"]:
		if event.is_action_pressed(action):
			return true
	return false
	

func build_keybind_rows():
	var grid = controls_page.get_node("BindGrid")
	for action in SaveManager.REBINDABLE_ACTIONS:
		var label = Label.new()
		label.text = SaveManager.REBINDABLE_ACTIONS[action]
		grid.add_child(label)

		bind_buttons[action] = []
		for slot in SaveManager.BIND_SLOTS:
			var button = Button.new()
			button.custom_minimum_size = Vector2(140, 0)
			button.pressed.connect(start_rebind.bind(action, slot))
			button.gui_input.connect(_on_bind_button_gui_input.bind(action, slot))
			grid.add_child(button)
			bind_buttons[action].append(button)
	refresh_keybind_text()


func refresh_keybind_text():
	for action in bind_buttons:
		var binds = SaveManager.get_binds(action)
		for slot in SaveManager.BIND_SLOTS:
			bind_buttons[action][slot].text = SaveManager.get_bind_text(binds[slot])


func start_rebind(action, slot):
	refresh_keybind_text()  #clears any other button stuck on "Press a key..."
	waiting_action = action
	waiting_slot = slot
	bind_buttons[action][slot].text = "Press a key..."


#Right-click a slot to clear it, but only when not listening.
func _on_bind_button_gui_input(event, action, slot):
	if waiting_action == "" and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		SaveManager.set_bind(action, slot, "")
		refresh_keybind_text()
		get_viewport().set_input_as_handled()


#Finishes a rebind. Pass "" to clear the slot.
func finish_rebind(code):
	SaveManager.set_bind(waiting_action, waiting_slot, code)
	stop_rebind()


func stop_rebind():
	waiting_action = ""
	waiting_slot = -1
	refresh_keybind_text()

func reset_keybinds():
	SaveManager.reset_keybinds()
	stop_rebind()
