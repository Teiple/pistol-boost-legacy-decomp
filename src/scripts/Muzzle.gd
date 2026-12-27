extends Node3D
class_name  Muzzle

@onready var muzzle_light : OmniLight3D = $MuzzleLight
@onready var particles : GPUParticles3D = $Particles
@export var max_light_energy := 0.5

func _ready():
	muzzle_light.light_energy = 0.0

func fire():
	particles.restart()
	muzzle_light.light_energy = max_light_energy

func _process(delta):
	muzzle_light.light_energy -= 10.0 * delta
	if muzzle_light.light_energy < 0: muzzle_light.light_energy = 0
