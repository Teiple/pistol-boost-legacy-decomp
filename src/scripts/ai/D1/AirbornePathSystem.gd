@tool
extends GridMap
class_name AirbornePathSystem
@export var calculate := false :
	set(val):
		_calculate()
@export var auto_fill_index := 0
@export var auto_fill := false :
	set(val):
		_auto_fill(auto_fill_step, auto_fill_index)
@export var auto_clear := false :
	set(val):
		_auto_clear()
@export_range(1, 10) var auto_fill_step := 1
@export var max_connect_distance := 2.0
@export var max_neighbours_per_point := 6
@export var shapecast_radius : float = 0.3
@export var point_dct : Dictionary
@onready var shape_cast : ShapeCast3D = $ShapeCast3D
var a_star : AStar3D
@export var clear_bounds := false :
	set(val):
		_clear_by_item(1)
@export var clear_normal_points := false :
	set(val):
		_clear_by_item(0)
@export var clear_unused_points : = false :
	set(val):
		_clear_unused_points()
@export var clear_all := false :
	set(val):
		_clear_all()
@export var show_connections_when_being_invisible := false

func _calculate():
	point_dct.clear()
	var cells = get_used_cells_by_item(0)
	cells.append_array(get_used_cells_by_item(2))
	for cell in cells:
		point_dct[cell] = {}
		point_dct[cell]['neighbours'] = []
	shape_cast.shape.radius = shapecast_radius
	for p1 in point_dct:
		shape_cast.global_position = map_to_local(p1)
		for p2 in point_dct:
			if point_dct[p1]['neighbours'].size() >= max_neighbours_per_point:
				break
			if p1 == p2: continue
			if Vector3(p1).distance_squared_to(Vector3(p2)) > max_connect_distance * max_connect_distance: continue
			if get_cell_item(p1) == 2 && get_cell_item(p2) == 2:
				point_dct[p1]['neighbours'].push_back(p2)
				continue
			shape_cast.target_position = shape_cast.to_local(map_to_local(p2))
			shape_cast.force_shapecast_update()
			if !shape_cast.is_colliding():
				point_dct[p1]['neighbours'].push_back(p2)
	
#	notify_property_list_changed()
	print_debug("calculated.")

func _clear_by_item(id : int):
	var cells = get_used_cells_by_item(id)
	for c in cells:
		set_cell_item(c, INVALID_CELL_ITEM)
	print_debug("cleared by item with index " + str(id) + ". ")

func _clear_all():
	clear()
	point_dct.clear()
	
#	notify_property_list_changed()
	print_debug("cleared all.")

func _clear_unused_points():
	
	for p1 in point_dct.keys():
		if point_dct[p1]['neighbours'].size() <= 0:
			set_cell_item(p1, INVALID_CELL_ITEM)
			point_dct.erase(p1)
		
	print_debug("cleared unused points.")

func _process(delta):
	if Engine.is_editor_hint():
		if visible || show_connections_when_being_invisible:
			_draw_connections()
	elif DebugGlobal.airborne_path_debug_view:
		show()
		_draw_connections()
	else:
		hide()

func _ready():
	if Engine.is_editor_hint(): return
	a_star = AStar3D.new()
	var keys = point_dct.keys()
	for i in keys.size():
		a_star.add_point(i, map_to_local(keys[i]))
	for i in a_star.get_point_count():
		var neighbours = point_dct[keys[i]]['neighbours']
		for n in neighbours:
			var n_id = cell_to_id(n)
			if n_id < 0: continue
			if !a_star.are_points_connected(i, n_id):
				a_star.connect_points(i, n_id)
#	_clear_all()
#	test:
#	current_path = a_star.get_point_path(0, keys.size() - 1)

func id_to_cell(id : int) -> Vector3i:
	return point_dct.keys()[id]

func cell_to_id(cell : Vector3i) -> int:
	return point_dct.keys().find(cell)

func get_closest_a_star_point_position(pos : Vector3) -> Vector3:
	return a_star.get_point_position(a_star.get_closest_point(pos))

func get_a_star_path(from : Vector3, to : Vector3):
	return a_star.get_point_path(a_star.get_closest_point(from), a_star.get_closest_point(to))

func _auto_fill(step : int = 1, id : int = 0):
	var bounds = get_used_cells_by_item(1)
	if bounds.size() < 2: return
	var min_bound = min_cell(bounds[0], bounds[1])
	var max_bound = max_cell(bounds[0], bounds[1])
	for x in range(min_bound.x, max_bound.x + 1, step):
		for y in range(min_bound.y, max_bound.y + 1, step):
			for z in range(min_bound.z, max_bound.z + 1, step):
				var cell = Vector3i(x, y, z)
				if cell in bounds: continue
				set_cell_item(cell, id)
	print_debug("auto-filled.")

func _auto_clear():
	var bounds = get_used_cells_by_item(1)
	if bounds.size() < 2: return
	var min_bound = min_cell(bounds[0], bounds[1])
	var max_bound = max_cell(bounds[0], bounds[1])
	for x in range(min_bound.x, max_bound.x + 1):
		for y in range(min_bound.y, max_bound.y + 1):
			for z in range(min_bound.z, max_bound.z + 1):
				var cell = Vector3i(x, y, z)
				if cell in bounds: continue
				set_cell_item(Vector3i(x, y, z), INVALID_CELL_ITEM)
	print_debug("auto-cleared.")

func min_cell(cell_1 : Vector3i, cell_2 : Vector3i) -> Vector3i:
	return Vector3i(min(cell_1.x, cell_2.x), min(cell_1.y, cell_2.y), min(cell_1.z, cell_2.z))

func max_cell(cell_1 : Vector3i, cell_2 : Vector3i) -> Vector3i:
	return Vector3i(max(cell_1.x, cell_2.x), max(cell_1.y, cell_2.y), max(cell_1.z, cell_2.z))

func _draw_connections():
	for p1 in point_dct:
		for p2 in point_dct[p1]["neighbours"]:
			DebugDraw3D.draw_line(map_to_local(p1), map_to_local(p2), Color.SEA_GREEN)

func get_random_neighbour_position(near_pos : Vector3, depth : int = 1) -> Vector3:
	var map_cell = point_dct.keys()[a_star.get_closest_point(near_pos)]
	var rand_cell = Vector3i.ZERO
	for i in 5:
		rand_cell = point_dct[map_cell]["neighbours"].pick_random()
		if get_cell_item(rand_cell) == 0:
			break
	if depth > 1:
		return get_random_neighbour_position(map_to_local(rand_cell), depth - 1)
	return map_to_local(rand_cell)
