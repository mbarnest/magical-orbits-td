## Base interface for all finite state machine states
class_name State extends Node

## Actions to execute when entering the state
func enter(_msg: Dictionary = {}) -> void:
	pass

## Actions to execute when exiting the state
func exit() -> void:
	pass

## Actions to execute every physics frame
func physics_update(_delta: float) -> void:
	pass
