extends Area2D

@export var area: String = ""

func _ready() -> void:
	if SaveManager.get_flag("green_invin_powerup_used") or SaveManager.get_flag("pink_invin_powerup_used"):
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("get_pickup"):
		var current_invincibility = SaveManager.get_player_value("invincibility")
		SaveManager.set_player_value("invincibility", current_invincibility * 2.0)
		if area == "green":
			SaveManager.set_flag("green_invin_powerup_used", true)
		if area == "pink":
			SaveManager.set_flag("pink_invin_powerup_used", true)
		SaveManager.save_at_position(body.global_position)
		$Glow.hide()
		$Sprite2D.hide()
		$CollisionShape2D.set_deferred("disabled", true)
		$Label.set_deferred("visible", true)
		await get_tree().create_timer(3.0).timeout
		queue_free()
