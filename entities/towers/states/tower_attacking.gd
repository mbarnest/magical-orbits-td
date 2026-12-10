## Tower attacking state that launches orbiting enemies when their tangential velocity aligns with the target
class_name TowerAttacking extends TowerState

@export_range(0.1, 30.0) var launch_window_angle: float = 15.0
#var target: Enemy

func enter(_msg := {}) -> void:
	tower.state_label.text = "Attacking"
	tower.set_range_color(Color(1.0, 0.0, 0.149, 0.353))
	
#func exit() -> void:
	#pass
	
func physics_update(_delta: float) -> void:
	if tower.orbiting_enemies.is_empty():
		return
	
	var target: Enemy = get_most_advanced_enemy()
	if not target:
		return

	for enemy in tower.orbiting_enemies:
		var enemy_velocity: Vector2 = enemy.state_machine.current_state.get_tangential_velocity()
		var speed: float = enemy_velocity.length()

		# Linear shoot prediction based on projectile flight time
		var time_to_target: float = enemy.global_position.distance_to(target.global_position) / speed
		var target_future_position: Vector2 = (target.global_position + target.velocity * time_to_target) - enemy.global_position

		if abs(enemy_velocity.angle_to(target_future_position)) <= deg_to_rad(launch_window_angle):
			enemy.state_machine.transition_to("Launched", {"velocity": target_future_position.normalized() * speed})

## Returns the most advanced free enemy
func get_most_advanced_enemy() -> Enemy:
	var most_advanced_enemy: Enemy = null
	var max_x: float = -INF

	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.state_machine.current_state.name != "Move":
			continue
		
		if enemy.global_position.x > max_x:
			max_x = enemy.global_position.x
			most_advanced_enemy = enemy

	return most_advanced_enemy
