extends CharacterBody2D
class_name Player

## Vitesse de déplacement du joueur en pixels par seconde.
const SPEED := 190.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var _is_attacking: bool = false


func _ready() -> void:
	sprite.animation_finished.connect(_on_animation_finished)


func _physics_process(_delta: float) -> void:
	var direction := Vector2.ZERO
	direction.x = Input.get_axis("move_left", "move_right")
	direction.y = Input.get_axis("move_up", "move_down")

	if direction.length() > 1.0:
		direction = direction.normalized()

	# Declenche l'attaque (bloque le deplacement pendant l'animation).
	if Input.is_action_just_pressed("attack") and not _is_attacking:
		_is_attacking = true
		sprite.play("attack")

	if _is_attacking:
		velocity = Vector2.ZERO
	else:
		velocity = direction * SPEED
		if direction != Vector2.ZERO:
			if sprite.animation != "walk":
				sprite.play("walk")
			if not is_zero_approx(direction.x):
				sprite.flip_h = direction.x < 0.0
		elif sprite.animation != "idle":
			sprite.play("idle")

	move_and_slide()


func _on_animation_finished() -> void:
	if sprite.animation == "attack":
		_is_attacking = false
		sprite.play("idle")