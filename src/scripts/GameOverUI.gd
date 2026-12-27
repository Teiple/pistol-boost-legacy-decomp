extends Control
class_name GameOverUI

@onready var game_over_text_label : RichTextLabel = %GameOverLabel
@onready var high_score_text_label = %HighScoreLabel
@onready var game_over_text : String = game_over_text_label.text

func _ready():
	update_ui()

func update_ui():
	game_over_text_label.text = game_over_text % [Global.current_game.bots_destroyed,
	Global.current_game.waves_completed, Global.current_game.completion_time, Global.current_game.score]
	
	var setting := "[center][font_size=8]\n[/font_size]"
	var high_score = Global.get_high_score()
	if high_score == 0:
		high_score_text_label.text = setting + "No high scores have been recorded yet."
	else:
		if Global.current_game.has_high_score:
			high_score_text_label.text = setting + "You just got [wave amp=50.0 freq=5.0 connected=1]a new high score![/wave]"
		else:
			high_score_text_label.text = setting + "Your high score was: " + str(high_score)
			
func _on_restart_button_pressed():
	Global.restart()

func _on_quit_button_pressed():
	Global.quit()
