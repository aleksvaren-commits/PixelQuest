extends CharacterBody2D

signal player_touched

const GRAVITY := 1400.0
var direction := -1.0
var distance := 0.0
var start_x := 0.0

func _ready() -> void:
    start_x = global_position.x
    var shape := RectangleShape2D.new()
    shape.size = Vector2(30, 26)
    var collision := CollisionShape2D.new()
    collision.shape = shape
    add_child(collision)
    collision_layer = 2
    collision_mask = 1

func _physics_process(delta: float) -> void:
    velocity.y += GRAVITY * delta
    velocity.x = direction * 75.0
    move_and_slide()
    if abs(global_position.x - start_x) > 85.0 or is_on_wall():
        direction *= -1.0
    for i in range(get_slide_collision_count()):
        var collider := get_slide_collision(i).get_collider()
        if collider and collider.has_method("respawn"):
            player_touched.emit()
    queue_redraw()

func _draw() -> void:
    draw_rect(Rect2(-14, -11, 28, 22), Color("#8b4b55"))
    draw_rect(Rect2(-9, -7, 6, 6), Color("#fff1d2"))
    draw_rect(Rect2(4, -7, 6, 6), Color("#fff1d2"))
    draw_rect(Rect2(-7, -5, 3, 3), Color("#2b2638"))
    draw_rect(Rect2(6, -5, 3, 3), Color("#2b2638"))
    draw_rect(Rect2(-10, 10, 8, 5), Color("#4b2d42"))
    draw_rect(Rect2(3, 10, 8, 5), Color("#4b2d42"))
