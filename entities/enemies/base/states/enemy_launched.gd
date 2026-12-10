## Enemy State when the enemy dies
class_name EnemyLaunched extends EnemyState

const SFX_LAUNCH: Resource = preload("res://assets/sfx/Retro_8bit_8bitShoot_004.mp3")
const SFX_HIT: Resource = preload("res://assets/sfx/Retro_8bit_8bitHit_010.mp3")

var launch_velocity: Vector2

func enter(msg: Dictionary = {}) -> void:
	enemy.state_label.text = enemy.state_machine.current_state.name
	
	enemy.monitoring = true
	
	enemy.area_entered.connect(_on_area_entered)
	SignalManager.hud_update.emit()
	
	enemy.collision_layer = 0
	enemy.collision_mask = 0
	enemy.set_collision_layer_value(GameManager.Layer.LAUNCHED_ENEMIES, true)
	enemy.set_collision_mask_value(GameManager.Layer.FREE_ENEMIES, true)
	
	enemy.animated_sprite.self_modulate = Color.FIREBRICK
	
	launch_velocity = msg.velocity
	if GameManager.show_debug:
		print("Enemy %s launched | vel = %s | speed = %.2f px/s" % [enemy.name, launch_velocity, launch_velocity.length()])
	
	AudioManager.play_sfx(SFX_LAUNCH)

#func exit() -> void:
	#enemy.area_entered.disconnect(_on_area_entered)
	#enemy.monitoring = false
	#enemy.set_collision_layer_value(GameManager.Layer.LAUNCHED_ENEMIES, false)
	#enemy.set_collision_mask_value(GameManager.Layer.TARGETABLE_ENEMIES, false)

func physics_update(_delta: float) -> void:
	enemy.global_position += launch_velocity * _delta

## Makes damage to the enemy hitted and destroys the enemy launched
func _on_area_entered(enemy_hitted: Enemy) -> void:
	var damage = 0.5 * enemy.mass * pow(launch_velocity.length(), 2)
	enemy_hitted.take_damage(damage)
	
	if GameManager.show_debug:
		print("Enemy %s hit | mass = %.1f | speed = %.2f | damage = %.2f" % [enemy.name, enemy.mass, launch_velocity.length(), damage])

	AudioManager.play_sfx(SFX_HIT)
	enemy.queue_free()
