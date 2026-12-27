class_name AttackInfo

var origin := Vector3()
var hit_point := Vector3()
var damage := 0.0
var hit_force := 0.0
var attacker : Node = null
var hit_object : Node = null
var msg : Dictionary = {}

# side effect: every info will be passed by reference
func _init(origin : Vector3 = Vector3.ZERO, hit_point : Vector3 = Vector3.ZERO, damage : float = 0.0, hit_force : float = 0.0, attacker : Node = null, hit_object : Node = null, msg : Dictionary = {}):
	self.origin = origin
	self.hit_point = hit_point
	self.damage = damage
	self.hit_force = hit_force
	self.attacker = attacker
	self.hit_object = hit_object
	self.msg = msg

static func dup(info : AttackInfo) -> AttackInfo:
	var new_info = AttackInfo.new(info.origin, info.hit_point, info.damage, info.hit_force,
	info.attacker, info.hit_object, info.msg)
	return new_info

func get_attack_vector() -> Vector3:
	return (hit_point - origin).normalized() * hit_force

func get_attack_direction() -> Vector3:
	return (hit_point - origin).normalized()
