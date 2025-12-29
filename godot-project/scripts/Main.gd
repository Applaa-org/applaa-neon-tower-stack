extends Node2D

# Block properties
const BASE_BLOCK_WIDTH: float = 200.0
const BLOCK_HEIGHT: float = 30.0
const INITIAL_SPEED: float = 200.0
const SPEED_INCREMENT: float = 15.0
const MAX_SPEED: float = 600.0

# Game state
var current_block_width: float = BASE_BLOCK_WIDTH
var current_block_x: float = 0.0
var current_block_y: float = 0.0
var block_direction: int = 1
var block_speed: float = INITIAL_SPEED
var is_game_over: bool = false
var is_dropping: bool = false

# Tower data
var tower_blocks: Array = []
var falling_pieces: Array = []

# Neon colors
var neon_colors: Array = [
	Color(0.0, 1.0, 1.0),      # Cyan
	Color(1.0, 0.0, 1.0),      # Magenta
	Color(0.6, 0.0, 1.0),      # Purple
	Color(0.0, 1.0, 0.5),      # Lime
	Color(1.0, 0.5, 0.0),      # Orange
	Color(1.0, 0.2, 0.6),      # Pink
]
var current_color_index: int = 0

# References
@onready var score_label: Label = $UI/ScoreLabel
@onready var high_score_label: Label = $UI/HighScoreLabel

func _ready():
	Global.reset_score()
	_init_game()
	_update_score_display()

func _init_game():
	tower_blocks.clear()
	falling_pieces.clear()
	current_block_width = BASE_BLOCK_WIDTH
	block_speed = INITIAL_SPEED
	is_game_over = false
	is_dropping = false
	current_color_index = 0
	
	# Create base block at bottom center
	var base_block = {
		"x": 400.0 - BASE_BLOCK_WIDTH / 2.0,
		"y": 550.0,
		"width": BASE_BLOCK_WIDTH,
		"height": BLOCK_HEIGHT,
		"color": neon_colors[0]
	}
	tower_blocks.append(base_block)
	
	# Set up first moving block
	_spawn_new_block()

func _spawn_new_block():
	current_color_index = (current_color_index + 1) % neon_colors.size()
	var top_block = tower_blocks[tower_blocks.size() - 1]
	current_block_y = top_block["y"] - BLOCK_HEIGHT - 10.0
	current_block_x = 0.0
	block_direction = 1
	is_dropping = false
	
	# Increase speed
	block_speed = min(block_speed + SPEED_INCREMENT, MAX_SPEED)

func _process(delta: float):
	if is_game_over:
		return
	
	if not is_dropping:
		# Move block left and right
		current_block_x += block_direction * block_speed * delta
		
		# Bounce off walls
		if current_block_x + current_block_width > 800.0:
			current_block_x = 800.0 - current_block_width
			block_direction = -1
		elif current_block_x < 0.0:
			current_block_x = 0.0
			block_direction = 1
	
	# Update falling pieces
	_update_falling_pieces(delta)
	
	# Scroll camera up if tower gets too high
	_update_camera()
	
	queue_redraw()

func _update_falling_pieces(delta: float):
	var pieces_to_remove: Array = []
	for i in range(falling_pieces.size()):
		falling_pieces[i]["y"] += 500.0 * delta
		falling_pieces[i]["alpha"] -= 1.5 * delta
		if falling_pieces[i]["alpha"] <= 0.0:
			pieces_to_remove.append(i)
	
	# Remove faded pieces
	for i in range(pieces_to_remove.size() - 1, -1, -1):
		falling_pieces.remove_at(pieces_to_remove[i])

func _update_camera():
	var top_block = tower_blocks[tower_blocks.size() - 1]
	if top_block["y"] < 200.0:
		var offset = 200.0 - top_block["y"]
		for block in tower_blocks:
			block["y"] += offset
		for piece in falling_pieces:
			piece["y"] += offset
		current_block_y += offset

func _input(event: InputEvent):
	if is_game_over:
		return
	
	var should_drop = false
	
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			should_drop = true
	elif event is InputEventKey:
		if event.pressed and event.keycode == KEY_SPACE:
			should_drop = true
	elif event is InputEventScreenTouch:
		if event.pressed:
			should_drop = true
	
	if should_drop and not is_dropping:
		_drop_block()

func _drop_block():
	is_dropping = true
	
	var top_block = tower_blocks[tower_blocks.size() - 1]
	
	# Calculate overlap
	var left_edge = max(current_block_x, top_block["x"])
	var right_edge = min(current_block_x + current_block_width, top_block["x"] + top_block["width"])
	var overlap_width = right_edge - left_edge
	
	if overlap_width <= 0:
		# No overlap - game over
		_game_over()
		return
	
	# Check for perfect stack
	var is_perfect = abs(overlap_width - top_block["width"]) < 5.0
	
	if is_perfect:
		# Perfect stack bonus
		Global.add_score(2)
		overlap_width = top_block["width"]
		left_edge = top_block["x"]
	else:
		Global.add_score(1)
	
	# Create new stacked block
	var new_block = {
		"x": left_edge,
		"y": top_block["y"] - BLOCK_HEIGHT,
		"width": overlap_width,
		"height": BLOCK_HEIGHT,
		"color": neon_colors[current_color_index]
	}
	tower_blocks.append(new_block)
	
	# Create falling piece for cut-off portion
	if not is_perfect:
		if current_block_x < top_block["x"]:
			# Left portion falls
			var fall_piece = {
				"x": current_block_x,
				"y": current_block_y,
				"width": top_block["x"] - current_block_x,
				"height": BLOCK_HEIGHT,
				"color": neon_colors[current_color_index],
				"alpha": 1.0
			}
			falling_pieces.append(fall_piece)
		
		if current_block_x + current_block_width > top_block["x"] + top_block["width"]:
			# Right portion falls
			var fall_piece = {
				"x": top_block["x"] + top_block["width"],
				"y": current_block_y,
				"width": (current_block_x + current_block_width) - (top_block["x"] + top_block["width"]),
				"height": BLOCK_HEIGHT,
				"color": neon_colors[current_color_index],
				"alpha": 1.0
			}
			falling_pieces.append(fall_piece)
	
	# Update current block width for next block
	current_block_width = overlap_width
	
	_update_score_display()
	_spawn_new_block()

func _update_score_display():
	if score_label:
		score_label.text = "Score: %d" % Global.score
	if high_score_label:
		high_score_label.text = "Best: %d" % Global.high_score
		high_score_label.visible = true

func _game_over():
	is_game_over = true
	
	# Save score
	if Global.last_player_name != "":
		Global.save_score(Global.last_player_name)
	
	# Wait a moment then show game over screen
	await get_tree().create_timer(0.5).timeout
	get_tree().change_scene_to_file("res://scenes/DefeatScreen.tscn")

func _draw():
	# Draw background gradient
	draw_rect(Rect2(0, 0, 800, 600), Color(0.05, 0.0, 0.1))
	
	# Draw stacked blocks with glow effect
	for block in tower_blocks:
		_draw_neon_block(block["x"], block["y"], block["width"], block["height"], block["color"], 1.0)
	
	# Draw falling pieces
	for piece in falling_pieces:
		_draw_neon_block(piece["x"], piece["y"], piece["width"], piece["height"], piece["color"], piece["alpha"])
	
	# Draw current moving block
	if not is_game_over and not is_dropping:
		_draw_neon_block(current_block_x, current_block_y, current_block_width, BLOCK_HEIGHT, neon_colors[current_color_index], 1.0)

func _draw_neon_block(x: float, y: float, w: float, h: float, color: Color, alpha: float):
	var block_color = Color(color.r, color.g, color.b, alpha)
	var glow_color = Color(color.r, color.g, color.b, alpha * 0.3)
	
	# Draw glow layers
	for i in range(3, 0, -1):
		var glow_rect = Rect2(x - i * 2, y - i * 2, w + i * 4, h + i * 4)
		draw_rect(glow_rect, Color(glow_color.r, glow_color.g, glow_color.b, glow_color.a * (0.3 / float(i))))
	
	# Draw main block
	draw_rect(Rect2(x, y, w, h), block_color)
	
	# Draw highlight
	var highlight_color = Color(1.0, 1.0, 1.0, alpha * 0.3)
	draw_rect(Rect2(x, y, w, h * 0.3), highlight_color)