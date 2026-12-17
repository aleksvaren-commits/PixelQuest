extends Area2D

var direction := 1.0
var fuse := 1.35
var blast_radius := 92.0
var damage := 4
var velocity := Vector2.ZERO
var clock := 0.0
var dynamite := false

func _ready() -> void:
    collision_layer = 0
    collision_mask = 0
    velocity = Vector2(direction * 260.0, -300.0)

func _physics_process(delta: float) -> void:
    clock += delta
    fuse -= delta
    velocity.y += 850.0 * delta
    position += velocity * delta
    velocity.x = move_toward(velocity.x, 0.0, 100.0 * delta)
    if fuse <= 0.0:
        _explode()
    queue_redraw()

func _draw() -> void:
    if dynamite:
        draw_rect(Rect2(-12,-5,24,10), Color("#b83d35"))
        draw_rect(Rect2(7,-8,5,5), Color("#f0cf69"))
    else:
        draw_circle(Vector2.ZERO, 9, Color("#39434c"))
        draw_circle(Vector2(-3,-3), 3, Color("#aeb8bf"))
    if fuse < 0.45 and int(clock * 14.0) % 2 == 0:
        draw_circle(Vector2.ZERO, 14, Color("#ffb347"))

func _explode() -> void:
    var space := get_world_2d().direct_space_state
    var query := PhysicsShapeQueryParameters2D.new()
    var shape := CircleShape2D.new()
    shape.radius = blast_radius
    query.shape = shape
    query.transform = Transform2D(0.0, global_position)
    query.collision_mask = 3
    query.collide_with_areas = false
    for hit in space.intersect_shape(query, 64):
        var body: Object = hit.get("collider")
        if body is Node2D and body != self:
            var dist := (body.global_position - global_position).length()
            if body.has_method("take_damage"):
                body.take_damage(damage if dist < blast_radius * 0.55 else 2, signf(body.global_position.x - global_position.x))
            elif body.has_method("apply_explosion_damage"):
                body.apply_explosion_damage(damage)
    queue_free()
