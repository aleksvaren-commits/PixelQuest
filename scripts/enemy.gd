extends CharacterBody2D

signal touched_player
signal defeated(points: int)

const GRAVITY := 1400.0
const WALK_SPEED := 70.0
var direction := -1.0
var origin_x := 0.0
var health := 2
var enemy_kind := "slime"
var hurt_flash := 0.0
var attack_clock := 0.0

func _ready() -> void:
    origin_x = global_position.x
    collision_layer = 2
    collision_mask = 1
    var collision := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(28, 24)
    collision.shape = shape
    add_child(collision)

func configure(kind: String) -> void:
    enemy_kind = kind
    if kind == "zombie":
        health = 3
    elif kind == "skeleton":
        health = 2
    else:
        health = 2

func _physics_process(delta: float) -> void:
    hurt_flash = maxf(0.0, hurt_flash - delta)
    attack_clock += delta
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

func take_damage(amount: int, knockback_direction: float = 1.0) -> void:
    health -= amount
    hurt_flash = 0.16
    velocity.x = knockback_direction * 180.0
    velocity.y = -110.0
    if health <= 0:
        defeated.emit(3 if enemy_kind == "skeleton" else 2)
        queue_free()

func _draw() -> void:
    var tint := Color("#ffffff") if hurt_flash > 0.0 else Color("#ffffff")
    if enemy_kind == "zombie":
        draw_rect(Rect2(-13, -12, 26, 22), Color("#4d985b") * tint)
        draw_rect(Rect2(-9, -7, 5, 5), Color("#f4e8c9"))
        draw_rect(Rect2(4, -7, 5, 5), Color("#f4e8c9"))
        draw_rect(Rect2(-10, 10, 8, 6), Color("#315b83"))
        draw_rect(Rect2(3, 10, 8, 6), Color("#315b83"))
    elif enemy_kind == "skeleton":
        draw_rect(Rect2(-12, -11, 24, 21), Color("#d8d5c7") * tint)
        draw_rect(Rect2(-8, -6, 5, 5), Color("#292638"))
        draw_rect(Rect2(4, -6, 5, 5), Color("#292638"))
        draw_rect(Rect2(-10, 10, 7, 6), Color("#aaa79b"))
        draw_rect(Rect2(3, 10, 7, 6), Color("#aaa79b"))
    else:
        draw_rect(Rect2(-14, -10, 28, 20), Color("#8b4b55") * tint)
        draw_rect(Rect2(-9, -6, 6, 6), Color("#fff1d2"))
        draw_rect(Rect2(4, -6, 6, 6), Color("#fff1d2"))
        draw_rect(Rect2(-7, -4, 3, 3), Color("#292638"))
        draw_rect(Rect2(6, -4, 3, 3), Color("#292638"))
        draw_rect(Rect2(-10, 9, 8, 5), Color("#4b2d42"))
        draw_rect(Rect2(3, 9, 8, 5), Color("#4b2d42"))
