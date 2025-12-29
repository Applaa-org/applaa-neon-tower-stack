extends Control

@onready var score_label: Label = $VBoxContainer/ScoreLabel
@onready var high_score_label: Label = $VBoxContainer/HighScoreLabel
@onready var new_high_label: Label = $VBoxContainer/NewHighScoreLabel

func _ready():
	var final_score = Global.score
	var high_score = Global.high_score
	
	score_label.text = "Your Score: %d" % final_score
	
	if final_score >= high_score and final_score > 0:
		new_high_label.visible = true
		new_high_label.text = "🎉 New High Score!"
		high_score_label.text = "High Score: %d" % final_score
	else:
		new_high_label.visible = false
		high_score_label.text = "High Score: %d" % high_score
	
	$VBoxContainer/RestartButton.pressed.connect(_on_restart_pressed)
	$VBoxContainer/MainMenuButton.pressed.connect(_on_main_menu_pressed)
	$VBoxContainer/CloseButton.pressed.connect(_on_close_pressed)

func _on_restart_pressed():
	Global.reset_score()
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_main_menu_pressed():
	Global.reset_score()
	get_tree().change_scene_to_file("res://scenes/StartScreen.tscn")

func _on_close_pressed():
	get_tree().quit()