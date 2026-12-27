extends Control

@onready var health_bar : TextureProgressBar = %HealthBar
@export var health_bar_low_health_color : Color = Color.RED
@onready var health_counter : Label = %HealthCounter
@onready var ammo_counter : Label = %AmmoCounter
@onready var primary_fire_mode : Label = %PrimaryFireMode
@onready var wave_counter : Label = %WaveCounter
@onready var wave_countdown : Label = %WaveCountdown
@onready var health_bar_tween : Tween = create_tween()
@onready var game_over_ui : GameOverUI = %GameOverUI
@onready var pause_ui : PauseUI = $PauseUI

func _ready():
	await Global.player.ready
	Global.player.health_component.connect('took_damage', update_health_display)
	Global.player.health_component.connect('died', update_health_display)
	Global.player.health_component.connect('healed', update_health_display)
	Global.player.connect('ammo_update', update_ammo_display)
	Global.current_game.connect('game_over', game_over)
	update_health_display(Global.player.health_component)
	update_ammo_display()
	await Global.current_game.ready
	Global.current_game.enemy_spawner_manager.connect('wave_update', update_wave_display)
	update_wave_display()
	game_over_ui.hide()
	pause_ui.hide()
	
func update_wave_display():
	wave_counter.text = 'Wave: %d' % [Global.current_game.enemy_spawner_manager.current_wave]

func update_health_display(health_comp : HealthComponent):
	health_counter.text = '%.f/%.f' %[health_comp.current_health, health_comp.max_health]
	health_bar.max_value = health_comp.max_health
	if health_comp.current_health <= 0.25 * health_comp.max_health:
		health_counter.modulate = health_bar_low_health_color
	else:
		health_counter.modulate = Color.WHITE
	
	var tween = create_tween()
	tween.tween_property(health_bar, "value", health_comp.current_health, 0.1)

func update_ammo_display():
	if Global.player.primary_fire_current_ammo != FireMode.NumberType.INFINITE:
		ammo_counter.text = 'Ammo: %d' % [Global.player.primary_fire_current_ammo]
	else:
		ammo_counter.text = 'Ammo: INF'
	primary_fire_mode.text = '[%s]' % [Global.player.get_current_primary_fire_mode_name()]

func _process(delta):
	var time_till_next_wave = Global.current_game.enemy_spawner_manager.get_time_till_next_wave()
	if time_till_next_wave > 0:
		wave_countdown.text = '(%.1f s)' % [time_till_next_wave]
	elif wave_countdown.text != '':
		wave_countdown.text = ''

func game_over():
	Global.toggle_mouse_cursor()
	#wait for all parameters to update
	await get_tree().process_frame
	game_over_ui.update_ui()
	game_over_ui.show()
