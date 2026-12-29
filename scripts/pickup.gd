extends Area2D

signal collected(kind: String, amount: int)

var pickup_kind := "heart"
var amount := 1
var clock := 0.0

func configure(kind: String, value: int) -> void:
    pickup_kind = kind
    amount = value

func _ready() -> void:
    collision_layer = 0
    collision_mask = 1
    var collision := CollisionShape2D.new()
    var shape := CircleShape2D.new()
    shape.radius = 15.0
    collision.shape = shape
    add_child(collision)
    body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
    clock += delta
    queue_redraw()

func _draw() -> void:
    var bob := sin(clock * 3.2) * 4.0
    match pickup_kind:
        "heart":
            draw_colored_polygon(PackedVector2Array([
                Vector2(-13,bob-3), Vector2(-13,bob-10), Vector2(-6,bob-14),
                Vector2(0,bob-8), Vector2(6,bob-14), Vector2(13,bob-10),
                Vector2(13,bob-3), Vector2(0,bob+12)
            ]), Color("#e85b68"))
            draw_rect(Rect2(-2,bob-8,4,12), Color("#fff0d6"))
        "arrows":
            draw_rect(Rect2(-10,bob-3,20,6), Color("#dce8ee"))
            draw_colored_polygon(PackedVector2Array([Vector2(10,bob-7),Vector2(17,bob),Vector2(10,bob+7)]), Color("#9b7651"))
            draw_rect(Rect2(-13,bob-7,4,14), Color("#b17b45"))
        "bombs":
            draw_circle(Vector2(0,bob), 11, Color("#39434c"))
            draw_circle(Vector2(-3,bob-3), 3, Color("#aeb8bf"))
            draw_line(Vector2(4,bob-8), Vector2(9,bob-14), Color("#e8b44e"), 3)
            draw_circle(Vector2(10,bob-15), 3, Color("#ffcf66"))

func _on_body_entered(body: Node2D) -> void:
    if body.is_in_group("player"):
        collected.emit(pickup_kind, amount)
        queue_free()
