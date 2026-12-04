extends CanvasLayer

const hp_per_heart := 2

@export var full_icon: Texture2D
@export var half_icon: Texture2D
@export var empty_icon: Texture2D

@onready var health_icons: HBoxContainer = $HealthIcons
@onready var double_jump_icon: TextureRect = $MajorPowerups/DoubleJumpIcon
@onready var air_attack_icon: TextureRect = $MajorPowerups/AirAttackIcon
@onready var dash_icon: TextureRect = $MajorPowerups/DashIcon
@onready var damage_slot: TextureRect = $MinorPowerups/DamageSlot
@onready var invincibility_slot: TextureRect = $MinorPowerups/InvincibilitySlot

func _ready() -> void:
	SaveManager.player_value_changed.connect(func(_key, _value): refresh_powerups())
	refresh_powerups()

func update_health(current: int, maximum: int) -> void:
	# Number of heart containers to show, e.g. max 10 -> 5 hearts, max 9 -> 5 hearts
	var heart_count: int = ceili(float(maximum) / hp_per_heart)

	while health_icons.get_child_count() < heart_count:
		health_icons.add_child(health_icons.get_child(0).duplicate())

	for i in health_icons.get_child_count():
		var icon: TextureRect = health_icons.get_child(i)
		icon.visible = i < heart_count

		# How much health is left in this heart (0, 1, or 2)
		var hp_in_heart: int = clampi(current - i * hp_per_heart, 0, hp_per_heart)

		if hp_in_heart >= hp_per_heart:
			icon.texture = full_icon
		elif hp_in_heart > 0:
			icon.texture = half_icon
		else:
			icon.texture = empty_icon


func refresh_powerups() -> void:
	double_jump_icon.visible = SaveManager.get_player_value("has_double_jump", false)
	air_attack_icon.visible = SaveManager.get_player_value("has_air_attack", false)
	dash_icon.visible = SaveManager.get_player_value("has_dash", false)

	var start: Dictionary = SaveManager.get_default_state()["player"]
	set_minor_slot(damage_slot, SaveManager.get_player_value("damage") / float(start["damage"]))
	set_minor_slot(invincibility_slot, SaveManager.get_player_value("invincibility") / float(start["invincibility"]))


func set_minor_slot(slot: TextureRect, multiplier: float) -> void:
	slot.visible = multiplier > 1.0
	var label: Label = slot.get_node("Count")
	if is_equal_approx(multiplier, roundf(multiplier)):
		label.text = str(int(roundf(multiplier))) + "x"
	else:
		label.text = "%.1fx" % multiplier
