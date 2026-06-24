extends CharacterBody2D

const SPEED = 1000.0
const JUMP_VELOCITY = -1200.0
const GRAVITY = 80

@onready var animated_sprite = $AnimatedSprite2D

# Optional: assign these via the editor
@export var enemy_group_name: String = "enemies"
@export var killzone_group_name: String = "killzone"

var is_dead: bool = false

func _physics_process(delta: float) -> void:
	if is_dead:
		return  # Stop movement if player is dead

	# Gravity
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Jump
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Movement input
	var direction := Input.get_axis("move_left", "move_right")
	if direction > 0:
		animated_sprite.flip_h = false 
	elif direction < 0: 
		animated_sprite.flip_h = true

	# Animation control
	if is_on_floor():
		if direction == 0:
			animated_sprite.play("idle")
		else:
			animated_sprite.play("run")
	else: 
		animated_sprite.play("jump")

	# Movement
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()

	# --- Collision check for death ---
	for i in range(get_slide_collision_count()):
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		if collider and collider.is_in_group(enemy_group_name):
			die_with_animation()
		elif collider and collider.is_in_group(killzone_group_name):
			die_instantly()


# --- Death handling functions ---

func die_with_animation():
	if is_dead:
		return
	is_dead = true
	animated_sprite.play("die")  # make sure you have a "die" animation
	velocity = Vector2.ZERO
	await animated_sprite.animation_finished
	get_tree().reload_current_scene()


func die_instantly():
	if is_dead:
		return
	is_dead = true
	get_tree().reload_current_scene()
