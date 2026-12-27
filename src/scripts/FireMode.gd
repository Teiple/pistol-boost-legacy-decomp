extends Node
class_name FireMode

enum Mode{
	NORMAL,
	SHOTGUN,
	ENEMY_PIERCING,
	WALL_PIERCING,
	WALL_BOUNCING,
	TELEPORTER,
	FULL_AUTOMATIC,
	MULTI
}

static func get_random_special_fire_mode() -> int:
	var fire_modes = Mode.values()
	fire_modes.erase(Mode.NORMAL)
	fire_modes.erase(Mode.SHOTGUN)
	fire_modes.erase(Mode.TELEPORTER)
	return fire_modes.pick_random()

static var ammo_dct : Dictionary = {
	Mode.NORMAL : NumberType.INFINITE,
	Mode.SHOTGUN : NumberType.INFINITE,
	Mode.ENEMY_PIERCING : 5,
	Mode.WALL_PIERCING : 10,
	Mode.WALL_BOUNCING : 40,
	Mode.TELEPORTER : 20,
	Mode.FULL_AUTOMATIC : 100,
	Mode.MULTI : 20
}

static var damage_dct : Dictionary = {
	Mode.NORMAL : 10.0,
	Mode.SHOTGUN : 10.0,
	Mode.ENEMY_PIERCING : 100.0,
	Mode.WALL_PIERCING : 50.0,
	Mode.WALL_BOUNCING : 10.0,
	Mode.TELEPORTER: 0.0,
	Mode.FULL_AUTOMATIC: 10.0,
	Mode.MULTI: 5.0
}

static  var white : Color = Color(1, 1, 1, 0.7843)
static var yellow : Color = Color(0.9896, 0.9896, 0.0928, 0.7843)
static var red : Color = Color(0.974, 0.0913, 0.0913, 0.7843)
static var cyan : Color = Color(0.0365, 0.8193, 1, 0.7843)

static var trail_color_dct : Dictionary = {
	Mode.NORMAL : white,
	Mode.SHOTGUN : yellow,
	Mode.ENEMY_PIERCING : red,
	Mode.WALL_PIERCING : cyan,
	Mode.WALL_BOUNCING : white,
	Mode.TELEPORTER: Color.TRANSPARENT,
	Mode.FULL_AUTOMATIC : yellow,
	Mode.MULTI : yellow,
}

enum NumberType{
	INFINITE = -1
}

static func get_ammo(mode : Mode) -> int:
	return ammo_dct.get(mode, 0)

static func get_mode_name(mode : Mode) -> String:
	return Mode.keys()[mode].capitalize()

static func get_damage(mode : Mode) -> float:
	return 1.0 * damage_dct.get(mode, 0)

static func get_trail_color(mode : Mode) -> Color:
	return  trail_color_dct.get(mode, white)
