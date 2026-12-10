## Generic finite state machine that delegates physics updates and manages transitions between states
class_name StateMachine extends Node

## Initial state set from the Inspector
@export var initial_state: State

var current_state: State

func _ready() -> void:
	# Wait for the owner. In this way, the owner @onready properties are ready before entering the initial state
	await owner.ready

	# Enter the initial state assigned in the Inspector
	current_state = initial_state
	current_state.enter()

func _physics_process(delta: float) -> void:
	current_state.physics_update(delta)

## Exits the current state and transitions to the target state sending a message
func transition_to(target_state_name: String, msg: Dictionary = {}) -> void:
	current_state.exit()
	
	current_state = get_node(target_state_name) as State
	current_state.enter(msg)
