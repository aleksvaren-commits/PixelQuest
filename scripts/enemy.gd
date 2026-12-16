extends CharacterBody2D

signal touched_player

const GRAVITY := 1400.0
const WALK_SPEED := 70.0
var direction := -1.0
var origin_x := 0.0

func _ready() -> void:
    origin_x = global_position.x
    collision_layer = 2
    collision_mask = 1

    var collision := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(28, 24)
    collision.shape = shape
    add_child(collision)

func _physics_process(delta: float) -> void:
    velocity.y += GRAVITY * delta
    velocity.x = direction * WALK_SPEED
    move_and_slide()

    if absf(global_position.x - origin_x) > 85.0 or is_on_wall():
        direction *= -1.0

    for index in range(get_slide_collision_count()):
        var collider := get_slide_collision(index).get_collider()
        if collider is Node2D and collider.is_in_group("player"):
            touched_player.emit()

    queue_redraw()

func _draw() -> void:
    draw_rect(Rect2(-14, -10, 28, 20), Color("#8b4b55"))
    draw_rect(Rect2(-9, -6, 6, 6), Color("#fff1d2"))
    draw_rect(Rect2(4, -6, 6, 6), Color("#fff1d2"))
    draw_rect(Rect2(-7, -4, 3, 3), Color("#292638"))
    draw_rect(Rect2(6, -4, 3, 3), Color("#292638"))
    draw_rect(Rect2(-10, 9, 8, 5), Color("#4b2d42"))
    draw_rect(Rect2(3, 9, 8, 5), Color("#4b2d42"))
