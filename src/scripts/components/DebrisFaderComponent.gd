extends Node
class_name  DebrisFaderComponent

@export var delay_time := 5.0
@export var fading_time := 5.0
@export var auto_start := false
@export var target_meshes : Array[MeshInstance3D]

func _ready():
	if auto_start:
		fade()

func _process(delta):
	process_mode = Node.PROCESS_MODE_PAUSABLE

func fade():
	await  get_tree().create_timer(delay_time, false).timeout
	var tween = create_tween()
	for mesh in target_meshes:
		var s_mat = mesh.get_surface_override_material(0)
		tween.parallel().tween_property(s_mat, 'albedo_color:a', 0.0, fading_time)
	await tween.finished
	owner.call_deferred('queue_free')
