extends CharacterBody2D

signal died

const SPEED := 270.0
const JUMP_VELOCITY := -610.0
const GRAVITY := 1500.0

var facing := 1
var spawn_point := Vector2.ZERO
var invulnerable := 0.0
var anim_time := 0.0

func _ready() -> void:
    spawn_point = global_position
    collision_layer = 1
    collision_mask = 3
    var shape := RectangleShape2D.new()
    shape.size = Vector2(24, 34)
    var collision := CollisionShape2D.new()
    collision.shape = shape
    add_child(collision)
    var camera := Camera2D.new()
    camera.position = Vector2(0, -55)
    camera.position_smoothing_enabled = true
    camera.position_smoothing_speed = 6.0
    camera.limit_smoothed = true
    add_child(camera)

func _physics_process(delta: float) -> void:
    anim_time += delta
    if invulnerable > 0.0:
        invulnerable -= delta

    if not is_on_floor():
        velocity.y += GRAVITY * delta
    elif velocity.y > 0.0:
        velocity.y = 0.0

    var direction := Input.get_axis("move_left", "move_right")
    if direction != 0.0:
        facing = sign(direction)
        velocity.x = move_toward(velocity.x, direction * SPEED, 1800.0 * delta)
    else:
        velocity.x = move_toward(velocity.x, 0.0, 2100.0 * delta)

    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = JUMP_VELOCITY

    move_and_slide()
    queue_redraw()

func respawn() -> void:
    global_position = spawn_point
    velocity = Vector2.ZERO
    invulnerable = 1.2

func set_checkpoint(point: Vector2) -> void:
    spawn_point = point

func _draw() -> void:
    if invulnerable > 0.0 and int(anim_time * 12.0) % 2 == 0:
        return
    # Pixel-art adventurer: deliberately drawn with hard-edged rectangles.
    draw_rect(Rect2(-10, -5, 20, 19), Color("#e8a05b"))
    draw_rect(Rect2(-12, -16, 24, 14), Color("#6b3f2a"))
    draw_rect(Rect2(-9, -19, 18, 8), Color("#f3c27b"))
    draw_rect(Rect2(-7 if facing > 0 else 2, -13, 5, 5), Color("#25243a"))
    draw_rect(Rect2(-11, 12, 9, 8), Color("#304b9a"))
    draw_rect(Rect2(2, 12, 9, 8), Color("#304b9a"))
    draw_rect(Rect2(-13, 18, 12, 5), Color("#2a2535"))
    draw_rect(Rect2(1, 18, 12, 5), Color("#2a2535"))
    draw_rect(Rect2(-15, 0, 5, 12), Color("#f3c27b"))
    draw_rect(Rect2(10, 0, 5, 12), Color("#f3c27b"))
