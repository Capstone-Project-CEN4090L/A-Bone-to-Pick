extends Area2D

func _ready() -> void:
	if SaveManager.get_player_value("has_dash"):
		$Glow.hide()
		$Sprite2D.hide()
		$CollisionShape2D.set_deferred("disabled", true)
		$Label.set_deferred("visible", true)
func _on_body_entered(body: Node2D) -> void:
	if body.has_method("get_pickup"):
		SaveManager.set_player_value("has_dash", true)
		SaveManager.save_at_position(body.global_position)
		$Glow.hide()
		$Sprite2D.hide()
		$CollisionShape2D.set_deferred("disabled", true)
		$Label.set_deferred("visible", true)



#func _on_body_entered(body: Node2D) -> void:
	#if body.has_method("get_pickup"):
		#SaveManager.set_player_value("has_dash", true)
		#queue_free()
