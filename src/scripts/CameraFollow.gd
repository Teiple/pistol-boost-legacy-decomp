extends Camera3D

var initial_offset : Vector3
@onready var player : Player = owner
@export var smooth_speed := 20.0
@export var max_distance_from_player := 2.0
@export var max_distance_of_lookat_point_from_player := 1.5

func _ready():
	await owner.ready
	top_level = true
	initial_offset = global_position - player.body.global_position

func _physics_process(delta):
	var look_at_point =  player.crosshair.global_position
	if look_at_point.distance_squared_to(player.body.global_position) > pow(max_distance_of_lookat_point_from_player, 2.0):
		look_at_point = player.body.global_position + player.body.global_position.direction_to(look_at_point) * max_distance_of_lookat_point_from_player
	
	global_position = lerp(global_position, look_at_point + initial_offset,
	1.0 - pow(0.5, smooth_speed * delta))
	var pos_on_z_plane = global_position * Vector3(1, 1, 0)
	var player_pos_on_z_plane = player.body.global_position * Vector3(1, 1, 0)
	if pos_on_z_plane.distance_squared_to(player_pos_on_z_plane) > pow(max_distance_from_player, 2.0):
		var tg = player_pos_on_z_plane + Vector3(0, 0, 1) * global_position.z + player_pos_on_z_plane.direction_to(pos_on_z_plane) * max_distance_from_player
		global_position = lerp(global_position, tg, 1.0 - pow(0.5, 20.0 * delta))
