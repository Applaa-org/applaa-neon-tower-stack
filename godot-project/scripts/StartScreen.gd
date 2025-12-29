extends Control

@onready var high_score_label: Label = $VBoxContainer/HighScoreLabel
@onready var player_name_input: LineEdit = $VBoxContainer/PlayerNameInput

func _ready():
	# Initialize high score display to 0 immediately
	if high_score_label:
		high_score_label.text = "High Score: 0"
		high_score_label.visible = true
	
	# Pre-fill player name if available
	if player_name_input and Global.last_player_name != "":
		player_name_input.text = Global.last_player_name
	
	# Update with loaded data
	if Global.high_score > 0:
		high_score_label.text = "High Score: %d" % Global.high_score
	
	$VBoxContainer/StartButton.pressed.connect(_on_start_pressed)
	$VBoxContainer/CloseButton.pressed.connect(_on_close_pressed)

func _on_start_pressed():
	if player_name_input and player_name_input.text != "":
		Global.last_player_name = player_name_input.text
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_close_pressed():
	get_tree().quit()