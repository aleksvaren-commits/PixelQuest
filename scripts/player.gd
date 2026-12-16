extends CharacterBody2D

signal fell_out

const MOVE_SPEED := 260.0
const JUMP_SPEED := -590.0
const GRAVITY := 1450.0

var spawn_position := Vector2.ZERO
var invulnerability_time := 0.0
var animation_clock := 0.0
var facing := 1.0

func _ready() -> void:
    collision_layer = 1
    collision_mask = 1

    var collision := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(24, 34)
    collision.shape = shape
    add_child(collision)

    var camera := Camera2D.new()
    camera.position = Vector2(0, -55)
    camera.position_smoothing_enabled = true
    camera.position_smoothing_speed = 5.0
    add_child(camera)

func _physics_process(delta: float) -> void:
    animation_clock += delta
    invulnerability_time = maxf(0.0, invulnerability_time - delta)

    if not is_on_floor():
        velocity.y += GRAVITY * delta
    else:
        velocity.y = 0.0

    var axis := Input.get_axis("move_left", "move_right")
    if axis != 0.0:
        facing = signf(axis)
        velocity.x = move_toward(velocity.x, axis * MOVE_SPEED, 1700.0 * delta)
    else:
        velocity.x = move_toward(velocity.x, 0.0, 2100.0 * delta)

    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = JUMP_SPEED

    move_and_slide()
    queue_redraw()

    if global_position.y > 850.0:
        fell_out.emit()

func set_spawn(point: Vector2) -> void:
    spawn_position = point

func respawn() -> void:
    global_position = spawn_position
    velocity = Vector2.ZERO
    invulnerability_time = 1.25

func _draw() -> void:
    if invulnerability_time > 0.0 and int(animation_clock * 12.0) % 2 == 0:
        return

    # Simple original pixel-art adventurer assembled from rectangles.
    draw_rect(Rect2(-10, -5, 20, 18), Color("#e8a05b"))
    draw_rect(Rect2(-12, -17, 24, 14), Color("#633f32"))
    draw_rect(Rect2(-9, -20, 18, 8), Color("#f3c27b"))
    draw_rect(Rect2(-7 if facing > 0 else 2, -13, 5, 5), Color("#25243a"))
    draw_rect(Rect2(-11, 11, 9, 9), Color("#35549b"))
    draw_rect(Rect2(2, 11, 9, 9), Color("#35549b"))
    draw_rect(Rect2(-13, 18, 12, 5), Color("#292638"))
    draw_rect(Rect2(1, 18, 12, 5), Color("#292638"))
    draw_rect(Rect2(-15, 0, 5, 11), Color("#f3c27b"))
    draw_rect(Rect2(10, 0, 5, 11), Color("#f3c27b"))
