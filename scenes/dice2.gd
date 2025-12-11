extends Node2D

@onready var sprite = $AnimatedSprite2D
@onready var area = $Area2D

var dice_rolled: bool = false
var final_result: int = 1
var target_enemy: Node = null  # This will store the enemy this dice is linked to


func _ready():
	visible = false
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	area.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	randomize()
	area.input_event.connect(_on_area_input_event)


func _on_area_input_event(viewport, event, shape_idx):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not dice_rolled:
			start_roll()
		else:
			end_roll()


func start_roll() -> void:
	dice_rolled = true
	roll_animation()


func roll_animation() -> void:
	var roll_time := 0.5
	var elapsed := 0.0
	var frame_delay := 0.05

	while elapsed < roll_time:
		sprite.frame = randi() % 6
		await get_tree().process_frame
		elapsed += frame_delay

	final_result = randi() % 6 + 1
	sprite.frame = final_result - 1
	print("Dice result:", final_result)

	apply_result()   # <-- CHECK RESULT HERE


func apply_result():
	var parent = get_parent()
	var player = parent.get_node("Player")
	if player == null:
		push_error("Player not found!")
		return
	
	if final_result <= 3:
		print("Enemy wins → Player takes damage")
		player.take_damage(40)
	else:
		if target_enemy != null:
			print("Player wins → Target enemy takes damage")
			target_enemy.take_damage(9999)  # kill only this enemy



func end_roll() -> void:
	visible = false
	dice_rolled = false
	get_tree().paused = false
