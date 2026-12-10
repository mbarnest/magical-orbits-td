## Enemy State when the enemy dies
class_name EnemyDie extends EnemyState

func enter(_msg := {}) -> void:
	GameManager.mana += enemy.mana
	SignalManager.hud_update.emit()

	enemy.state_label.text = enemy.state_machine.current_state.name

	# Disable collisions
	enemy.set_deferred("collision_layer", 0)
	enemy.set_deferred("collision_mask", 0)
	
	enemy.velocity = Vector2.ZERO
	
	enemy.animated_sprite.play("die")
	await enemy.animated_sprite.animation_finished
	
	enemy.queue_free()
