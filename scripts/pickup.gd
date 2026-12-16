extends Area2D

signal collected

var phase := 0.0

func _ready() -> void:
    var shape := CircleShape2D.new()
    shape.radius = 13
    var collision := CollisionShape2D.new()
    collision.shape = shape
    add_child(collision)
    body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
    phase += delta
    queue_redraw()

func _draw() -> void:
    var bob := sin(phase * 4.0) * 3.0
    draw_circle(Vector2(0, bob), 11, Color("#f4b942"))
    draw_circle(Vector2(0, bob), 7, Color("#ffe28a"))
    draw_rect(Rect2(-2, bob - 6, 4, 12), Color("#fff4bf"))

func _on_body_entered(body: Node2D) -> void:
    if body is CharacterBody2D and body.has_method("respawn"):
        collected.emit()
        queue_free()
