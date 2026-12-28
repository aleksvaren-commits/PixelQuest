extends CharacterBody2D

var direction := 1.0
var fuse := 1.35
var blast_radius := 92.0
var damage := 4
var clock := 0.0
var owner_player: CharacterBody2D

func _ready() -> void:
    collision_layer = 0
    collision_mask = 1
    var collision := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(18, 18)
    collision.shape = shape
    add_child(collision)
    if is_instance_valid(owner_player):
        add_collision_exception_with(owner_player)
    velocity = Vector2(direction * 260.0, -300.0)

func _physics_process(delta: float) -> void:
    clock += delta
    fuse -= delta
    velocity.y += 850.0 * delta
    move_and_slide()
    if is_on_floor():
        velocity.y = -145.0
        velocity.x *= 0.76
    if is_on_wall():
        velocity.x = -velocity.x * 0.45
    if fuse <= 0.0:
        _explode()
    queue_redraw()

func _draw() -> void:
    var pulse := 1.0 + sin(clock * 10.0) * 0.08
    draw_circle(Vector2.ZERO, 15.0 * pulse, Color(1.0, 0.48, 0.12, 0.10))
    draw_rect(Rect2(-10, -7, 20, 14), Color("#202b38"))
    draw_rect(Rect2(-8, -6, 16, 11), Color("#56616b"))
    draw_rect(Rect2(-6, -5, 8, 3), Color("#aeb8bf"))
    draw_rect(Rect2(-7, 2, 14, 3), Color("#303b49"))
    draw_rect(Rect2(5, -10, 5, 5), Color("#d9a64e"))
    draw_line(Vector2(7, -9), Vector2(10, -14), Color("#d6d1c5"), 2.0)
    if fuse < 0.45:
        var flash := 14.0 + sin(clock * 38.0) * 5.0
        draw_circle(Vector2(9, -15), flash, Color(1.0, 0.56, 0.12, 0.20))
        if int(clock * 14.0) % 2 == 0:
            draw_circle(Vector2(9, -15), 5.0, Color("#fff2a6"))
        draw_circle(Vector2(-12, -12), 2.0, Color("#ffdb72"))

func _explode() -> void:
    var space := get_world_2d().direct_space_state
    var query := PhysicsShapeQueryParameters2D.new()
    var shape := CircleShape2D.new()
    shape.radius = blast_radius
    query.shape = shape
    query.transform = Transform2D(0.0, global_position)
    query.collision_mask = 2
    query.collide_with_areas = false
    for hit in space.intersect_shape(query, 64):
        var body: Object = hit.get("collider")
        if body is Node2D and body != self and body.has_method("take_damage"):
            var dist: float = (body.global_position - global_position).length()
            var knockback := signf(body.global_position.x - global_position.x)
            body.take_damage(damage if dist < blast_radius * 0.55 else 2, knockback)
    queue_free()
