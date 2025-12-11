extends CharacterBody2D

# Movement variables
@export var speed: float = 50.0
@export var gravity: float = 980.0

# Direction: 1 = right, -1 = left
var direction: int = 1
var hp = 50


# Raycasts for edge detection
@onready var floor_checker_right: RayCast2D
@onready var floor_checker_left: RayCast2D
@onready var wall_checker: RayCast2D

func _ready():
	# Create raycasts for edge detection
	setup_raycasts()
	$"../Dice".visible = false
		
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		$"../Dice2".visible = true
		get_tree().paused = true
		$"../Dice2".target_enemy = self

func setup_raycasts():
	# Right edge checkers
	floor_checker_right = RayCast2D.new()
	floor_checker_right.position = Vector2(16, 0)  # Adjust based on enemy width
	floor_checker_right.target_position = Vector2(0, 20)  # Check downward
	floor_checker_right.enabled = true
	add_child(floor_checker_right)
	
	# Left edge checker
	floor_checker_left = RayCast2D.new()
	floor_checker_left.position = Vector2(-16, 0)  # Adjust based on enemy width
	floor_checker_left.target_position = Vector2(0, 20)  # Check downward
	floor_checker_left.enabled = true
	add_child(floor_checker_left)
	
	# Wall checker
	wall_checker = RayCast2D.new()
	wall_checker.target_position = Vector2(20, 0)  # Check forward
	wall_checker.enabled = true
	add_child(wall_checker)
	
@export var dice_scene: PackedScene   # Drag your Dice scene here

func _show_dice():
	var dice = dice_scene.instantiate()
	get_tree().current_scene.add_child(dice)
	dice.global_position = Vector2(400, 300)  # show dice at center of screen

func _physics_process(delta):
	# Apply gravity
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0
	
	# Check for edges and walls
	check_turn_around()
	
	# Move horizontally
	velocity.x = direction * speed
	
	# Update wall checker direction
	wall_checker.target_position = Vector2(20 * direction, 0)
	
	# Flip sprite based on direction
	if has_node("AnimatedSprite2D"):
		$AnimatedSprite2D.flip_h = direction < 0
		# Play attack animation while patrolling
		$AnimatedSprite2D.play("attack")
	
	move_and_slide()

func check_turn_around():
	# Check if reaching edge (no floor ahead)
	var no_floor_ahead = false
	
	if direction == 1 and not floor_checker_right.is_colliding():
		no_floor_ahead = true
	elif direction == -1 and not floor_checker_left.is_colliding():
		no_floor_ahead = true
	
	# Check if hitting wall
	var hit_wall = wall_checker.is_colliding()
	
	# Turn around if edge or wall detected
	if no_floor_ahead or hit_wall:
		direction *= -1
		
func attack():
	print("ENEMY ATTACKS!")
	
func take_damage(amount):
	hp -= amount
	print("Enemy HP:", hp)

	if hp <= 0:
		die()

func die():
	print("ENEMY DIED!")
	if has_node("AnimatedSprite2D"):
		$AnimatedSprite2D.play("dead")

	# Wait for dead animation → remove enemy
	await get_tree().create_timer(0.5).timeout
	queue_free()
