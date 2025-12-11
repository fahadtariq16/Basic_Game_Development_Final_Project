extends CharacterBody2D

const SPEED = 130.0
const JUMP_VELOCITY = -300.0
const MAX_JUMPS = 2

var max_hp = 100
var hp = 100

@onready var animatedSprite = $AnimatedSprite2D
@onready var fireSprite = $FireAnimatedSprite2D

var jumps_left = MAX_JUMPS

func _ready():
	fireSprite.visible = false

func _physics_process(delta: float) -> void:

	if Input.is_action_pressed("attack"):
		animatedSprite.play("attack")
		fireSprite.visible = true
		fireSprite.play("fire")
	else:
		fireSprite.visible = false

	# GRAVITY + JUMP
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		jumps_left = MAX_JUMPS

	if Input.is_action_just_pressed("jump") and jumps_left > 0:
		velocity.y = JUMP_VELOCITY
		jumps_left -= 1

	# -----------------------------
	# HORIZONTAL MOVEMENT
	# -----------------------------
	var direction := Input.get_axis("move_left", "move_right")

	if direction > 0:
		animatedSprite.flip_h = false
		fireSprite.flip_h = false
	elif direction < 0:
		animatedSprite.flip_h = true
		fireSprite.flip_h = true

	if not Input.is_action_pressed("attack"):
		if is_on_floor():
			if direction == 0:
				animatedSprite.play("idle")
			else:
				animatedSprite.play("walk")
		else:
			animatedSprite.play("jump")

	# -----------------------------
	# APPLY MOVEMENT
	# -----------------------------
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()


func attack():
	print("PLAYER ATTACK CODE HERE")


func take_damage(amount):
	hp -= amount
	print("Player HP:", hp)

	if hp <= 0:
		die()


func die():
	print("PLAYER DIED!")

	animatedSprite.play("dead")

	set_physics_process(false)
	set_process(false)

	await get_tree().create_timer(1.2).timeout

	# Restart game
	get_tree().reload_current_scene()
