extends Node
class_name FlashEffectComponent

@export var flash_material_overlay : Material
@export var flash_accel := 10.0
@export_range(0.0, 1.0) var max_flash_amount := 1.0
@export var target_meshes : Array[MeshInstance3D]
var flash_amount := 0.0

func _ready():
	if target_meshes.size() > 0:
		for mesh in target_meshes:
			mesh.material_overlay = flash_material_overlay

func flash():
	flash_amount = 1.0

func _process(delta):
	flash_amount = lerpf(flash_amount, 0.0, 1.0 - pow(0.5, flash_accel * delta))
	flash_amount = clampf(flash_amount, 0.0, max_flash_amount)
	var col = Color.WHITE
	col.a = flash_amount
	flash_material_overlay.set('albedo_color', col)
