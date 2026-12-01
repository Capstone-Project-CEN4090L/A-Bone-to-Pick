extends Area2D

@export var area: String = ""

func _ready() -> void:
	if (area == "green" and SaveManager.get_flag("green_hp_powerup_used")) or (area == "blue" and SaveManager.get_flag("blue_hp_powerup_used")) or (area == "pink" and SaveManager.get_flag("pink_hp_powerup_used")):
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("increase_max_health"):
		if area == "green":
			SaveManager.set_flag("green_hp_powerup_used", true)
		elif area == "blue":
			SaveManager.set_flag("blue_hp_powerup_used", true)
		elif area == "pink":
			SaveManager.set_flag("pink_hp_powerup_used", true)
		SaveManager.save_at_position(body.global_position)
		body.increase_max_health(2)
		$Glow.hide()
		$Sprite2D.hide()
		$CollisionShape2D.set_deferred("disabled", true)
		$Label.set_deferred("visible", true)
		await get_tree().create_timer(3.0).timeout
		queue_free()
