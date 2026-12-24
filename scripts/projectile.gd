extends Area2D

var direction := 1.0
var speed := 620.0
var damage := 2
var lifetime := 2.2
var gravity_strength := 420.0
var launch_velocity_y := -35.0
var velocity := Vector2.ZERO
var owner_player: Node2D
var target_group := "enemies"

func _ready() -> void:
    collision_layer = 0
    collision_mask = 3
    var c := CollisionShape2D.new()
    var s := RectangleShape2D.new()
    s.size = Vector2(18, 5)
    c.shape = s
    add_child(c)
    velocity = Vector2(direction * speed, launch_velocity_y)
    body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
    lifetime -= delta
    velocity.y += gravity_strength * delta
    position += velocity * delta
    rotation = velocity.angle()
    queue_redraw()
    if lifetime <= 0.0:
        queue_free()

func _draw() -> void:
    draw_rect(Rect2(-10, -2, 20, 4), Color("#d9e8ef"))
    draw_colored_polygon(PackedVector2Array([Vector2(10,-4),Vector2(16,0),Vector2(10,4)]), Color("#9b7651"))

func _on_body_entered(body: Node2D) -> void:
    if body == owner_player:
        return
    if body.is_in_group(target_group) and body.has_method("take_damage"):
        if target_group == "player":
            body.take_damage(damage)
        else:
            body.take_damage(damage, direction)
        queue_free()
    elif body is StaticBody2D:
        queue_free()
