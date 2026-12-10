## Class FlowField. Creates a FlowFild using Reverse-Dijkstra navigation to help the enemies avoid the towers if posible
class_name FlowField extends Node2D

## Navigable map grid size in tile coordinates (columns 0..29, rows 1..14)
const AREA: Rect2i = Rect2i(0, 1, 30, 14)

## Allowed movement directions
const DIRS: Array = [Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN, Vector2i(1, -1), Vector2i(1, 1)]

@onready var ground: TileMapLayer = $"../Map/Ground"
@onready var towers: Node2D = $"../Towers"
@onready var tile_size: float = float(ground.tile_set.tile_size.x)

## Max influence weight and attenuation factor
@export var i_max: float = 3.5
@export var attenuation_k: float = 0.5

var influence: Array = []
var vectors: Array = []
var dist: Array = []

func _ready() -> void:
	SignalManager.towers_changed.connect(recalculate)
	recalculate()


## Rebuilds the influence map, rebuilds flow vectors, and refreshes debug drawing.
func recalculate() -> void:
	calculate_influence()
	calculate_vectors()
	queue_redraw()


## Calculates influence array
func calculate_influence() -> void:
	influence = grid(0.0)
	# Block top and bottom bastion corners
	influence[29][1]=INF
	influence[29][14]=INF
	for tower: Tower in towers.get_children():
		block_tower_cells(ground.local_to_map(tower.global_position) + Vector2i.DOWN)
		set_tower_weight(tower)


## Calculate vectors array using Dijkstra's algorithm
func calculate_vectors() -> void:
	dist = grid(INF)
	vectors = grid(Vector2i.ZERO)
	var open: Array[Vector2i] = []
	var goal_x: int = AREA.end.x - 1

	# Sets the unblocked cells in town as 0.0
	for y: int in range(AREA.position.y, AREA.end.y):
		if not is_inf(influence[goal_x][y]):
			dist[goal_x][y] = 0.0
			vectors[goal_x][y] = Vector2i.RIGHT
			open.append(Vector2i(goal_x, y))

	while not open.is_empty():
		# Sorts the array open and takes que cell with the lowest weight
		open.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return dist[a.x][a.y] < dist[b.x][b.y])
		var curr: Vector2i = open.pop_front()
		
		# Checks all the cells that can be a previous cell in the enemies path
		for dir: Vector2i in DIRS:
			var prev: Vector2i = curr - dir
			if not can_move(prev, curr, dir):
				continue
				
			# Total cost = accumulated distance + step length (1 or sqrt(2)) + tower gravity penalty
			var cost: float = dist[curr.x][curr.y] + Vector2(dir).length() + influence[curr.x][curr.y]
			if cost < dist[prev.x][prev.y]:
				dist[prev.x][prev.y] = cost
				vectors[prev.x][prev.y] = dir
				if not prev in open:
					open.append(prev)


## Sets the 2 cells of a tower as INF
func block_tower_cells(base_cell: Vector2i) -> void:
	for cell: Vector2i in [base_cell, base_cell + Vector2i.UP]:
		if AREA.has_point(cell):
			influence[cell.x][cell.y] = INF


## Sets de influence decay around the tower
func set_tower_weight(tower: Tower) -> void:
	var center: Vector2 = tower.orbit_center.global_position
	var radius: float = tower.get_range_radius()
	for x: int in range(AREA.position.x, AREA.end.x):
		for y: int in range(AREA.position.y, AREA.end.y):
			var dist_px: float = ground.map_to_local(Vector2i(x, y)).distance_to(center)
			if dist_px <= radius + tile_size:
			#if dist_px <= radius:
				influence[x][y] += i_max / (1.0 + attenuation_k * (dist_px / tile_size))


## Tells if a tower can be placed in a cell. Retunrs true when is still a valid path for the enemies
func can_place(cell: Vector2i) -> bool:
	var top: Vector2i = cell + Vector2i.UP
	if cell.x == 0 or is_blocked(cell) or (AREA.has_point(top) and is_blocked(top)):
		return false
	block_tower_cells(cell)
	calculate_vectors()
	var valid: bool = has_valid_paths()
	recalculate()
	return valid


## Checks if every cell in column 0 has a valid path to town
func has_valid_paths() -> bool:
	for y: int in range(AREA.position.y, AREA.end.y):
		if vectors[0][y] == Vector2i.ZERO:
			return false
	return true


## Tells if cell is outside AREA or its influence is INF
func is_blocked(cell: Vector2i) -> bool:
	return not AREA.has_point(cell) or is_inf(influence[cell.x][cell.y])


## Checks if a path is valid or uses a diagonal trough 2 blocked cells
func can_move(from: Vector2i, to: Vector2i, dir: Vector2i) -> bool:
	if is_blocked(from) or is_blocked(to):
		return false
	
	# If the movement is not diagonal
	if dir.x * dir.y == 0:
		return true
	
	# Avoids diagonal paths between blocked cells
	var horizontal_neighbor: Vector2i = from + Vector2i(dir.x, 0)
	var vertical_neighbor: Vector2i = from + Vector2i(0, dir.y)
	return not is_blocked(horizontal_neighbor) and not is_blocked(vertical_neighbor)


## Fills Area with val
func grid(val: Variant) -> Array:
	var g: Array = []
	for x: int in AREA.end.x:
		var col: Array = []
		col.resize(AREA.end.y)
		col.fill(val)
		g.append(col)
	return g


## Returns a vector from actual position to the next cell center
func get_direction(pos: Vector2) -> Vector2:
	var raw_cell: Vector2i = ground.local_to_map(pos)
	if raw_cell.x >= AREA.end.x:
		return Vector2.RIGHT
	var c: Vector2i = raw_cell.clamp(AREA.position, AREA.end - Vector2i.ONE)
	if vectors[c.x][c.y] == Vector2i.ZERO:
		return Vector2.RIGHT
	var target: Vector2 = ground.map_to_local(c + vectors[c.x][c.y])
	return (target - pos).normalized()


## Draws the debug influence and vector maps
func _draw() -> void:
	if  GameManager.show_debug:
		for x: int in range(AREA.position.x, AREA.end.x):
			for y: int in range(AREA.position.y, AREA.end.y):
				var dir: Vector2i = vectors[x][y]
				if dir != Vector2i.ZERO:
					var v: Vector2 = Vector2(dir).normalized()
					var p: Vector2 = ground.map_to_local(Vector2i(x, y))
					draw_string(ThemeDB.fallback_font, p, "%.1f" % dist[x][y])
					draw_line(p - v * 12.0, p + v * 16.0, Color.CYAN, 2.0)
					draw_circle(p + v * 16.0, 3.0, Color.WHITE)
