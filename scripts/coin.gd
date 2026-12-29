extends Area2D

signal collected

var clock := 0.0

func _ready() -> void:
    var collision := CollisionShape2D.new()
    var shape := CircleShape2D.new()
    shape.radius = 13.0
    collision.shape = shape
    add_child(collision)
    body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
    clock += delta
    queue_redraw()

func _draw() -> void:
    var bob := sin(clock * 4.0) * 3.0
    var pulse := 1.0 + sin(clock * 5.5) * 0.08
    draw_circle(Vector2(0, bob), 17.0 * pulse, Color(1.0, 0.78, 0.25, 0.12))
    draw_circle(Vector2(0, bob), 12.0, Color("#9b5b24"))
    draw_circle(Vector2(0, bob), 9.5, Color("#f6b936"))
    draw_circle(Vector2(0, bob), 7.0, Color("#ffdf72"))
    draw_rect(Rect2(-2, bob - 6, 4, 12), Color("#fff4b5"))
    draw_rect(Rect2(-5, bob - 3, 2, 6), Color("#fff4b5"))
    draw_circle(Vector2(-4, bob - 5), 2.0, Color(1, 1, 1, 0.8))

func _on_body_entered(body: Node2D) -> void:
    if body.is_in_group("player"):
        collected.emit()
        queue_free()
