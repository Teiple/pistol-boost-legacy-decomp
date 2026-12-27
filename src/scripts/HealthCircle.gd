extends Node3D
class_name HealthCircle

@onready var circle : MeshInstance3D = $Circle
@export var low_health_color : Color = Color.RED
@export var normal_health_color : Color = Color.WHITE

func _ready():
	await Global.player.ready
	Global.player.health_component.connect('took_damage', update_health)
	Global.player.health_component.connect('died', update_health)
	Global.player.health_component.connect('healed', update_health)
	update_health(Global.player.health_component)
	
func update_health(health_comp : HealthComponent):
#	circle.get_active_material(0).set_shader_parameter('fill', health_comp.current_health / health_comp.max_health)
	var tween = create_tween()
	tween.tween_property(circle.get_active_material(0), "shader_parameter/fill",  health_comp.current_health / health_comp.max_health, 0.1)
	if health_comp.current_health < 0.25 * health_comp.max_health:
		circle.get_active_material(0).set_shader_parameter('albedo', low_health_color)
	else:
		circle.get_active_material(0).set_shader_parameter('albedo', normal_health_color)
