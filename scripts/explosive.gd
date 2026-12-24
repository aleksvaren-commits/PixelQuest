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
    draw_rect(Rect2(-9, -6, 18, 12), Color("#39434c"))
    draw_circle(Vector2(-3, -3), 3, Color("#aeb8bf"))
    draw_rect(Rect2(5, -9, 5, 5), Color("#d9a64e"))
    if fuse < 0.45 and int(clock * 14.0) % 2 == 0:
        draw_circle(Vector2.ZERO, 14, Color("#ffb347"))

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
