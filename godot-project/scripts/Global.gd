extends Node

var score: int = 0
var high_score: int = 0
var last_player_name: String = ""
var game_id: String = "neon-tower-stack"

func _ready():
	load_game_data()

func add_score(points: int):
	score += points
	if score > high_score:
		high_score = score

func reset_score():
	score = 0

func save_score(player_name: String):
	last_player_name = player_name
	if score > high_score:
		high_score = score
	
	# Save using JavaScriptBridge for web export
	if OS.has_feature("web"):
		JavaScriptBridge.eval("""
			window.parent.postMessage({
				type: 'applaa-game-save-score',
				gameId: '%s',
				playerName: '%s',
				score: %d
			}, '*');
		""" % [game_id, player_name, score])

func load_game_data():
	if OS.has_feature("web"):
		JavaScriptBridge.eval("""
			window.parent.postMessage({
				type: 'applaa-game-load-data',
				gameId: '%s'
			}, '*');
		""" % game_id)