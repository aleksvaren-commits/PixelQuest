extends CharacterBody2D

signal touched_player
signal defeated(points: int)

const PROJECTILE_SCRIPT = preload("res://scripts/projectile.gd")
const GRAVITY := 1400.0
const PATROL_RANGE := 105.0
const EDGE_RAY_FORWARD := 18.0
const EDGE_RAY_DOWN := 34.0

var direction := -1.0
var origin_x := 0.0
var health := 2
var max_health := 2
var enemy_kind := "slime"
var move_speed := 72.0
var hurt_flash := 0.0
var attack_cooldown := 0.0
var knockback_time := 0.0
var knockback_velocity := Vector2.ZERO

func _ready() -> void:
    origin_x = global_position.x
    collision_layer = 2
    collision_mask = 1
    add_to_group("enemies")

    var collision := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(28, 24)
    collision.shape = shape
    add_child(collision)

func configure(kind: String) -> void:
    enemy_kind = kind
    match enemy_kind:
        "zombie":
            max_health = 4
            move_speed = 88.0
        "skeleton":
            max_health = 2
            move_speed = 38.0
        _:
            max_health = 2
            move_speed = 72.0
    health = max_health
    queue_redraw()

func _physics_process(delta: float) -> void:
    hurt_flash = maxf(0.0, hurt_flash - delta)
    knockback_time = maxf(0.0, knockback_time - delta)
    attack_cooldown = maxf(0.0, attack_cooldown - delta)

    var player := get_tree().get_first_node_in_group("player") as Node2D
    if knockback_time > 0.0:
        velocity.x = knockback_velocity.x
        velocity.y = knockback_velocity.y
        knockback_velocity.x = move_toward(knockback_velocity.x, 0.0, 620.0 * delta)
    else:
        match enemy_kind:
            "zombie":
                _update_zombie(player)
            "skeleton":
                _update_skeleton(player)
            _:
                _update_patrol()

    velocity.y += GRAVITY * delta
    move_and_slide()

    if is_on_wall():
        direction *= -1.0

    for index in range(get_slide_collision_count()):
        var collider := get_slide_collision(index).get_collider()
        if collider is Node2D and collider.is_in_group("player"):
            var hero := collider as CharacterBody2D
            if hero.velocity.y > 0.0 and hero.global_position.y < global_position.y - 7.0:
                if hero.has_method("bounce_from_stomp"):
                    hero.bounce_from_stomp()
                take_damage(999, signf(hero.global_position.x - global_position.x))
            else:
                touched_player.emit()

    queue_redraw()

func _update_patrol() -> void:
    if global_position.x >= origin_x + PATROL_RANGE:
        direction = -1.0
    elif global_position.x <= origin_x - PATROL_RANGE:
        direction = 1.0
    _move_with_edge_guard(direction * move_speed, true)

func _move_with_edge_guard(horizontal_speed: float, reverse_at_edge: bool) -> void:
    var move_direction := signf(horizontal_speed)
    if is_zero_approx(move_direction):
        velocity.x = 0.0
        return

    if is_on_floor() and not _has_ground_ahead(move_direction):
        velocity.x = 0.0
        if reverse_at_edge:
            direction = -move_direction
        return

    velocity.x = horizontal_speed

func _has_ground_ahead(move_direction: float) -> bool:
    var ray_start := global_position + Vector2(move_direction * EDGE_RAY_FORWARD, 8.0)
    var ray_end := ray_start + Vector2(0.0, EDGE_RAY_DOWN)
    var query := PhysicsRayQueryParameters2D.create(ray_start, ray_end, 1)
    var exclusions: Array[RID] = [get_rid()]
    var player := get_tree().get_first_node_in_group("player") as CollisionObject2D
    if is_instance_valid(player):
        exclusions.append(player.get_rid())
    query.exclude = exclusions
    var hit := get_world_2d().direct_space_state.intersect_ray(query)
    return not hit.is_empty()

func _update_zombie(player: Node2D) -> void:
    if is_instance_valid(player):
        var offset := player.global_position - global_position
        if absf(offset.x) < 250.0 and absf(offset.y) < 125.0:
            direction = signf(offset.x) if not is_zero_approx(offset.x) else direction
            _move_with_edge_guard(direction * move_speed * 1.35, false)
            return
    _update_patrol()

func _update_skeleton(player: Node2D) -> void:
    if is_instance_valid(player):
        var offset := player.global_position - global_position
        if absf(offset.x) <= 430.0 and absf(offset.y) <= 155.0:
            velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0)
            if attack_cooldown <= 0.0:
                _shoot_at_player(player)
            return
    _update_patrol()

func _shoot_at_player(player: Node2D) -> void:
    var offset := player.global_position - global_position
    direction = signf(offset.x) if not is_zero_approx(offset.x) else direction

    var arrow: Area2D = PROJECTILE_SCRIPT.new()
    arrow.set("direction", direction)
    arrow.set("speed", 360.0)
    arrow.set("damage", 1)
    arrow.set("gravity_strength", 65.0)
    arrow.set("launch_velocity_y", clampf(offset.y * 0.55, -165.0, 165.0))
    arrow.set("owner_player", self)
    arrow.set("target_group", "player")
    get_parent().add_child(arrow)
    arrow.global_position = global_position + Vector2(19.0 * direction, -5.0)
    attack_cooldown = 1.85

func take_damage(amount: int, knockback_direction: float = 1.0) -> void:
    health = maxi(0, health - amount)
    hurt_flash = 0.18
    knockback_time = 0.20
    knockback_velocity = Vector2(knockback_direction * 245.0, -165.0)
    velocity = knockback_velocity
    if health <= 0:
        var points := 4 if enemy_kind == "zombie" else (3 if enemy_kind == "skeleton" else 2)
        defeated.emit(points)
        queue_free()

func _draw() -> void:
    var tint := Color("#ff8b8b") if hurt_flash > 0.0 else Color.WHITE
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
        draw_line(Vector2(10.0 * direction, -4), Vector2(18.0 * direction, 8), Color("#8d704d"), 3.0)
    else:
        draw_rect(Rect2(-14, -10, 28, 20), Color("#8b4b55") * tint)
        draw_rect(Rect2(-9, -6, 6, 6), Color("#fff1d2"))
        draw_rect(Rect2(4, -6, 6, 6), Color("#fff1d2"))
        draw_rect(Rect2(-7, -4, 3, 3), Color("#292638"))
        draw_rect(Rect2(6, -4, 3, 3), Color("#292638"))
        draw_rect(Rect2(-10, 9, 8, 5), Color("#4b2d42"))
        draw_rect(Rect2(3, 9, 8, 5), Color("#4b2d42"))

    draw_rect(Rect2(-15, -22, 30, 4), Color("#26313a"))
    var health_ratio := clampf(float(health) / float(max_health), 0.0, 1.0)
    draw_rect(Rect2(-14, -21, 28.0 * health_ratio, 2), Color("#83c96d"))
