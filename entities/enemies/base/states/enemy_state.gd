## Base state class for all enemy states. Provides a reference to the root Enemy node.
class_name EnemyState extends State

# Reference to the enemy root node
var enemy: Enemy

func _ready() -> void:
	await owner.ready
	enemy = owner as Enemy
