extends Node
# Holds the game state in memory and writes it to / reads it from disk.
# World objects (bosses, doors, pickups) call set_flag() / get_flag()
# the moment something happens, so state survives level swaps.
# Save stations (or the debug key for now) call save_game().
# The main menu "Continue" calls load_game(), then asks SceneManager
# to load the level stored in game_state["last_checkpoint"].

signal player_value_changed(key: String, value)

const POSITION_CHECKPOINT_ID := "__position__"
const SAVE_PATH := "user://save.json"
const SETTINGS_PATH := "user://settings.cfg"

#Everything that needs to survive a level swap or a quit lives in here
var game_state: Dictionary = {}
var settings := ConfigFile.new()

const DEFAULT_SETTINGS := {
	"audio": {
		"master_volume": 1.0,
		"music_volume": 1.0,
		"sfx_volume": 1.0,
	},
}
const REBINDABLE_ACTIONS := {
	"move_left": "Move Left",
	"move_right": "Move Right",
	"up": "Jump",
	"attack": "Attack",
	"dash": "Dash",
	"interact": "Interact",
}
const BIND_SLOTS := 2

func _init() -> void:
	new_game()
	load_settings()


# Game state setup

#The starting values for a brand new game
func get_default_state() -> Dictionary:
	return {
		"last_checkpoint": "",      # ID of the save station last used
		"last_scene": "",           # scene path for that checkpoint
		"player": {
			"health": 6,
			"max_health": 6,
			"damage": 10,
			"invincibility": 0.6,
			"has_double_jump": false,
			"has_dash": false,
			"has_air_attack": false,
		},
		"flags": {},                # e.g. "bulky_01_defeated": true
		"checkpoint_position": {},
	}


#Resets in-memory state to a fresh game. Does NOT touch the save file.
func new_game() -> void:
	game_state = get_default_state()



# Player values (stats and unlocks)


func set_player_value(key: String, value) -> void:
	game_state["player"][key] = value
	player_value_changed.emit(key, value)


func get_player_value(key: String, default_value = null):
	return game_state["player"].get(key, default_value)



# Flags (one-time world events: bosses, doors, items)

func set_flag(flag_name: String, value: bool = true) -> void:
	game_state["flags"][flag_name] = value


# Returns false for any flag that was never set.
func get_flag(flag_name: String) -> bool:
	return game_state["flags"].get(flag_name, false)



# Checkpoints

# Called by a save station (later) before save_game().
func set_checkpoint(checkpoint_id: String, scene_path: String) -> void:
	game_state["last_checkpoint"] = checkpoint_id
	game_state["last_scene"] = scene_path



func set_position_checkpoint(scene_path: String, position: Vector2) -> void:
	set_checkpoint(POSITION_CHECKPOINT_ID, scene_path)
	game_state["checkpoint_position"] = {"x": position.x, "y": position.y}


func get_checkpoint_position() -> Vector2:
	var p: Dictionary = game_state.get("checkpoint_position", {})
	return Vector2(p.get("x", 0.0), p.get("y", 0.0))

func save_at_position(position: Vector2) -> void:
	set_position_checkpoint(get_tree().current_scene.scene_file_path, position)
	save_game()

# Disk

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


# Writes the current in-memory state to the save file.
func save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: could not open save file for writing")
		return
	# "\t" pretty-prints the JSON so the file is readable when debugging.
	file.store_string(JSON.stringify(game_state, "\t"))
	file.close()
	print("SaveManager: game saved to ", ProjectSettings.globalize_path(SAVE_PATH))


# Reads the save file into memory. Returns true if it worked.
# This only fills game_state; reloading the level is SceneManager's job.
func load_game() -> bool:
	if not has_save():
		print("SaveManager: no save file found")
		return false

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var data = JSON.parse_string(file.get_as_text())
	file.close()

	if typeof(data) != TYPE_DICTIONARY:
		push_error("SaveManager: save file is corrupted or unreadable")
		return false

	#Start from defaults and lay the saved data on top, so a save made
	#before a new field was added still loads with that field present.
	game_state = get_default_state()
	for section in data:
		if game_state.get(section) is Dictionary and data[section] is Dictionary:
			game_state[section].merge(data[section], true)
		else:
			game_state[section] = data[section]

	print("SaveManager: game loaded")
	return true


func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(SAVE_PATH)


# Settings (separate file, survives New Game and delete_save)

func get_setting(section: String, key: String):
	return settings.get_value(section, key, DEFAULT_SETTINGS[section][key])

func set_setting(section: String, key: String, value) -> void:
	settings.set_value(section, key, value)
	save_settings()


func save_settings() -> void:
	var err := settings.save(SETTINGS_PATH)
	if err != OK:
		push_error("SaveManager: could not save settings")


func load_settings() -> void:
	settings = ConfigFile.new()
	var err := settings.load(SETTINGS_PATH)
	if err != OK and err != ERR_FILE_NOT_FOUND:
		push_error("SaveManager: settings file is unreadable, using defaults")
	apply_settings()


#Pushes the current settings into the engine. Call after any change.
func apply_settings() -> void:
	set_bus_volume("Master", get_setting("audio", "master_volume"))
	set_bus_volume("Music", get_setting("audio", "music_volume"))
	set_bus_volume("SFX", get_setting("audio", "sfx_volume"))
	for action in REBINDABLE_ACTIONS:
		if settings.has_section_key("controls", action):
			var saved = settings.get_value("controls", action)
			if saved is Array:  #skips old single-number saves
				apply_binds(action, saved)


func set_bus_volume(bus_name: String, value: float) -> void:
	var bus := AudioServer.get_bus_index(bus_name)
	if bus == -1:
		push_warning("SaveManager: no audio bus named " + bus_name)
		return
	AudioServer.set_bus_volume_db(bus, linear_to_db(value))


# Keybinds (keyboard only; controller buttons are never touched)

func is_bindable(event) -> bool:
	return event is InputEventKey or event is InputEventMouseButton


func event_to_code(event: InputEvent) -> String:
	if event is InputEventKey:
		return "key:" + str(event.physical_keycode)
	if event is InputEventMouseButton:
		return "mouse:" + str(event.button_index)
	return ""


func code_to_event(code: String) -> InputEvent:
	var parts := code.split(":")
	if parts.size() != 2:
		return null
	if parts[0] == "key":
		var key_event := InputEventKey.new()
		key_event.physical_keycode = int(parts[1])
		return key_event
	if parts[0] == "mouse":
		var mouse_event := InputEventMouseButton.new()
		mouse_event.button_index = int(parts[1])
		return mouse_event
	return null


#The action's slots. Saved binds win; otherwise read Project Settings in order.
func get_binds(action: String) -> Array:
	if settings.has_section_key("controls", action):
		var saved = settings.get_value("controls", action)
		if saved is Array:
			return saved.duplicate()
	var binds := []
	for event in InputMap.action_get_events(action):
		if is_bindable(event) and binds.size() < BIND_SLOTS:
			binds.append(event_to_code(event))
	while binds.size() < BIND_SLOTS:
		binds.append("")
	return binds


#Clears the action's keyboard/mouse binds and re-adds one per filled slot.
func apply_binds(action: String, binds: Array) -> void:
	for event in InputMap.action_get_events(action):
		if is_bindable(event):
			InputMap.action_erase_event(action, event)
	for code in binds:
		var event := code_to_event(code)
		if event != null:
			InputMap.action_add_event(action, event)


func store_binds(action: String, binds: Array) -> void:
	settings.set_value("controls", action, binds)
	apply_binds(action, binds)


#Puts a bind in one slot. Pass "" to clear it.
#If the bind is already used somewhere, that slot gets this slot's old bind.
func set_bind(action: String, slot: int, code: String) -> void:
	var binds := get_binds(action)
	var old_code: String = binds[slot]
	if code != "":
		var same_action_slot := binds.find(code)
		if same_action_slot != -1 and same_action_slot != slot:
			binds[same_action_slot] = old_code
		for other in REBINDABLE_ACTIONS:
			if other == action:
				continue
			var other_binds := get_binds(other)
			var other_slot := other_binds.find(code)
			if other_slot != -1:
				other_binds[other_slot] = old_code
				store_binds(other, other_binds)
	binds[slot] = code
	store_binds(action, binds)
	save_settings()


#Button text, like "Z", "Up", or "Right Mouse".
func get_bind_text(code: String) -> String:
	var event := code_to_event(code)
	if event == null:
		return "---"
	if event is InputEventKey:
		return event.as_text_physical_keycode()
	return event.as_text().replace(" Button", "")


func reset_keybinds() -> void:
	if settings.has_section("controls"):
		settings.erase_section("controls")
	InputMap.load_from_project_settings()
	save_settings()


# ---------------------------------------------------------------------------
# Debug keys (temporary, remove once save stations exist)
# ---------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F5:
			save_game()
		elif event.keycode == KEY_F9:
			if load_game():
				# TODO: replace with a SceneManager call that loads
				# game_state["last_scene"] and spawns at the checkpoint.
				get_tree().reload_current_scene()
