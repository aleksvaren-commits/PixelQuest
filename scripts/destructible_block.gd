extends StaticBody2D

signal destroyed

@export var max_health := 3
@export var drop_score := 1
var health := 3
var size := Vector2(42, 42)

func configure(block_size: Vector2 = Vector2(42,42), hp: int = 3) -> void:
    size = block_size
    max_health = hp
    health = hp

func _ready() -> void:
    collision_layer = 1
    collision_mask = 1
    health = max_health
    var c := CollisionShape2D.new()
    var s := RectangleShape2D.new()
    s.size = size
    c.shape = s
    add_child(c)
    queue_redraw()

func apply_explosion_damage(amount: int) -> void:
    health -= amount
    if health <= 0:
        destroyed.emit()
        queue_free()
    else:
        queue_redraw()

func _draw() -> void:
    draw_rect(Rect2(-size.x/2,-size.y/2,size.x,size.y), Color("#94613f"))
    draw_rect(Rect2(-size.x/2+4,-size.y/2+4,size.x-8,size.y-8), Color("#b77a4b"))
    draw_line(Vector2(-size.x/2+5,-size.y/2+5), Vector2(size.x/2-5,size.y/2-5), Color("#70452f"), 3)
    draw_line(Vector2(size.x/2-5,-size.y/2+5), Vector2(-size.x/2+5,size.y/2-5), Color("#70452f"), 3)
    for i in range(maxi(0,max_health-health)):
        draw_rect(Rect2(-size.x/2+5+i*8,-size.y/2+5,5,3), Color("#ef5548"))
