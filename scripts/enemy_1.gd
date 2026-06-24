extends CharacterBody2D

const SPEED = 200.0
const GRAVITY = 80

@onready var animated_sprite = $AnimatedSprite2D
@onready var direction_timer = $DirectionTimer # Timer node inside the enemy scene

var direction: int = 1  # 1 = right, -1 = left

func _ready() -> void:
	add_to_group("enemies") # So the player can detect it as an enemy
	direction_timer.timeout.connect(_on_direction_timer_timeout)

func _physics_process(delta: float) -> void:
	# Apply gravity
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	# Move horizontally
	velocity.x = direction * SPEED
	move_and_slide()

	# Check if we hit a wall, then flip direction
	if is_on_wall():
		_flip_direction()

	# Flip sprite visually
	animated_sprite.flip_h = direction < 0

	# Play run animation
	if not animated_sprite.is_playing():
		animated_sprite.play("run")

	# --- Check collisions for player ---
	for i in range(get_slide_collision_count()):
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		if collider and collider.is_in_group("player"):
			# If it hits the player, call player's die_with_animation()
			if collider.has_method("die_with_animation"):
				collider.die_with_animation()

# --- Called by timer every few seconds ---
func _on_direction_timer_timeout():
	_flip_direction()

# --- Helper: change movement direction ---
func _flip_direction():
	direction *= -1
	animated_sprite.flip_h = direction < 0
