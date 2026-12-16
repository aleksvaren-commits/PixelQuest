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
    draw_circle(Vector2(0, bob), 11.0, Color("#d88a26"))
    draw_circle(Vector2(0, bob), 8.0, Color("#ffd45c"))
    draw_rect(Rect2(-2, bob - 5, 4, 10), Color("#fff1a8"))

func _on_body_entered(body: Node2D) -> void:
    if body.is_in_group("player"):
        collected.emit()
        queue_free()
