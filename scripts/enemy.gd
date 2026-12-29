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

# Role-specific movement states.
var leap_cooldown := 0.0
var windup_time := 0.0
var dash_time := 0.0
var dash_velocity := Vector2.ZERO
var animation_clock := 0.0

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
            move_speed = 42.0
        _:
            max_health = 2
            move_speed = 72.0
    health = max_health
    queue_redraw()

func _physics_process(delta: float) -> void:
    animation_clock += delta
    hurt_flash = maxf(0.0, hurt_flash - delta)
    knockback_time = maxf(0.0, knockback_time - delta)
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    leap_cooldown = maxf(0.0, leap_cooldown - delta)

    var player := get_tree().get_first_node_in_group("player") as Node2D
    if knockback_time > 0.0:
        velocity = knockback_velocity
        knockback_velocity.x = move_toward(knockback_velocity.x, 0.0, 620.0 * delta)
    elif windup_time > 0.0:
        windup_time = maxf(0.0, windup_time - delta)
        velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)
    elif dash_time > 0.0:
        dash_time = maxf(0.0, dash_time - delta)
        velocity = dash_velocity
        dash_velocity.x = move_toward(dash_velocity.x, 0.0, 260.0 * delta)
    else:
        match enemy_kind:
            "zombie":
                _update_zombie(player)
            "skeleton":
                _update_skeleton(player)
            _:
                _update_slime(player, delta)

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

func _update_slime(player: Node2D, delta: float) -> void:
    if not is_on_floor():
        velocity.x = move_toward(velocity.x, direction * 175.0, 100.0 * delta)
        return
    if is_instance_valid(player):
        var offset := player.global_position - global_position
        if absf(offset.x) < 185.0 and absf(offset.y) < 105.0:
            if is_on_floor() and leap_cooldown <= 0.0:
                direction = signf(offset.x) if not is_zero_approx(offset.x) else direction
                velocity.x = direction * 175.0
                velocity.y = -455.0
                leap_cooldown = 1.65
                return
    _update_patrol()

func _update_zombie(player: Node2D) -> void:
    if is_instance_valid(player):
        var offset := player.global_position - global_position
        if absf(offset.x) < 285.0 and absf(offset.y) < 135.0:
            direction = signf(offset.x) if not is_zero_approx(offset.x) else direction
            if absf(offset.x) < 112.0 and attack_cooldown <= 0.0 and is_on_floor():
                # A short pause gives the player a readable warning before the charge.
                windup_time = 0.24
                dash_time = 0.34
                dash_velocity = Vector2(direction * 285.0, -95.0)
                attack_cooldown = 1.9
                velocity.x = 0.0
                return
            _move_with_edge_guard(direction * move_speed * 1.28, true)
            return
    _update_patrol()

func _update_skeleton(player: Node2D) -> void:
    if is_instance_valid(player):
        var offset := player.global_position - global_position
        if absf(offset.x) <= 460.0 and absf(offset.y) <= 165.0:
            direction = signf(offset.x) if not is_zero_approx(offset.x) else direction
            if absf(offset.x) < 165.0:
                # Archer tries to keep space instead of walking into melee range.
                _move_with_edge_guard(-direction * move_speed * 1.35, true)
            else:
                velocity.x = move_toward(velocity.x, 0.0, move_speed * 7.0)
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
    if health <= 0:
        return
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
    var tint := Color("#ff9a9a") if hurt_flash > 0.0 else Color.WHITE
    var moving := absf(velocity.x) > 12.0
    var gait := sin(animation_clock * 10.0) * (3.0 if moving else 0.7)
    var bob := sin(animation_clock * 5.2) * 1.5 + (absf(gait) * 0.25 if moving else 0.0)
    draw_ellipse(Vector2(0, 15), Vector2(16, 4), Color(0.02, 0.025, 0.04, 0.25))
    if enemy_kind == "zombie":
        # Heavy undead: broad shoulders and a forward-leaning silhouette while charging.
        var lean := -direction * 2.0 if dash_time > 0.0 else 0.0
        draw_rect(Rect2(-13 + lean, -8 + bob, 26, 21), Color("#263e35") * tint)
        draw_rect(Rect2(-11 + lean, -9 + bob, 18, 19), Color("#6fa45e") * tint)
        draw_rect(Rect2(7 + lean, -9 + bob, 4, 19), Color("#416b4b") * tint)
        draw_rect(Rect2(-11 + lean, -9 + bob, 18, 4), Color("#91bd70") * tint)
        draw_rect(Rect2(-10 + lean, -15 + bob, 20, 14), Color("#6fa45e") * tint)
        draw_rect(Rect2(-13 + lean, -17 + bob, 9, 6), Color("#416b4b") * tint)
        draw_rect(Rect2(4 + lean, -17 + bob, 9, 6), Color("#416b4b") * tint)
        draw_rect(Rect2(-8 + lean, -10 + bob, 5, 4), Color("#f4e8bd"))
        draw_rect(Rect2(4 + lean, -10 + bob, 5, 4), Color("#f4e8bd"))
        draw_rect(Rect2(-7 + lean, -9 + bob, 2, 3), Color("#e15c46"))
        draw_rect(Rect2(5 + lean, -9 + bob, 2, 3), Color("#e15c46"))
        draw_rect(Rect2(-4 + lean, -2 + bob, 9, 3), Color("#29352d"))
        draw_line(Vector2(-10 + lean, 0 + bob), Vector2(-17 - gait + lean, 8 + bob), Color("#6fa45e"), 5.0)
        draw_line(Vector2(10 + lean, 0 + bob), Vector2(17 + gait + lean, 8 + bob), Color("#6fa45e"), 5.0)
        draw_line(Vector2(-6 + lean, 8 + bob), Vector2(-7 + gait + lean, 17), Color("#416b4b"), 5.0)
        draw_line(Vector2(6 + lean, 8 + bob), Vector2(7 - gait + lean, 17), Color("#416b4b"), 5.0)
        draw_rect(Rect2(-11 + gait + lean, 14, 10, 5), Color("#344b6c"))
        draw_rect(Rect2(2 - gait + lean, 14, 10, 5), Color("#344b6c"))
        draw_rect(Rect2(-11 + lean, 9, 9, 3), Color("#547c9a"))
        draw_rect(Rect2(2 + lean, 9, 9, 3), Color("#547c9a"))
        draw_rect(Rect2(-11 + lean, 11, 5, 2), Color("#b28a52"))
        draw_rect(Rect2(4 + lean, 11, 5, 2), Color("#b28a52"))
        if windup_time > 0.0:
            draw_arc(Vector2(0, -25), 8.0 + sin(animation_clock * 24.0) * 2.0, 0.0, TAU, 20, Color("#ffd36a"), 2.5)
    elif enemy_kind == "skeleton":
        # Archer: pale bone frame, narrow body and visible bow.
        draw_rect(Rect2(-11, -15 + bob, 22, 16), Color("#8c887c") * tint)
        draw_rect(Rect2(-10, -16 + bob, 17, 15), Color("#e8e1ca") * tint)
        draw_rect(Rect2(7, -15 + bob, 4, 14), Color("#b5ae9b") * tint)
        draw_rect(Rect2(-10, -16 + bob, 17, 4), Color("#fff1d2") * tint)
        draw_rect(Rect2(-8, -12 + bob, 4, 5), Color("#272a35"))
        draw_rect(Rect2(4, -12 + bob, 4, 5), Color("#272a35"))
        draw_rect(Rect2(-4, -5 + bob, 8, 2), Color("#756e65"))
        draw_rect(Rect2(-8, 1, 16, 12), Color("#d7d0bc") * tint)
        for rib in range(3):
            draw_arc(Vector2(0, 2 + rib * 3), 7.0, 0.15, PI - 0.15, 10, Color("#8f8a7e"), 2.0)
        draw_line(Vector2(-7, 0), Vector2(-14, 9), Color("#e7dfc9"), 4.0)
        draw_line(Vector2(7, 0), Vector2(14, 9), Color("#e7dfc9"), 4.0)
        draw_line(Vector2(-4, 12), Vector2(-7 + gait, 20), Color("#e7dfc9"), 4.0)
        draw_line(Vector2(4, 12), Vector2(7 - gait, 20), Color("#e7dfc9"), 4.0)
        draw_circle(Vector2(-7 + gait, 20), 2.5, Color("#fff1d2"))
        draw_circle(Vector2(7 - gait, 20), 2.5, Color("#fff1d2"))
        draw_line(Vector2(10.0 * direction, -2), Vector2(19.0 * direction, 8), Color("#9c7547"), 3.0)
        draw_arc(Vector2(19.0 * direction, 1), 8.0, -PI * 0.65, PI * 0.65, 16, Color("#d7d0bc"), 2.0)
        if attack_cooldown > 1.45:
            draw_line(Vector2(15.0 * direction, -5), Vector2(25.0 * direction, -5), Color("#bcecff"), 2.0)
    else:
        # Slime compresses before a leap and stretches into the jump.
        var stretch := 1.0
        if not is_on_floor() and absf(velocity.y) > 100.0:
            stretch = 1.22
        var squash := 0.82 if leap_cooldown > 1.35 and is_on_floor() else 1.0
        draw_set_transform(Vector2(0, bob), 0.0, Vector2(1.0 / squash, stretch * squash))
        draw_ellipse(Vector2(0, 1), Vector2(15, 12), Color("#593747") * tint)
        draw_ellipse(Vector2(0, -1), Vector2(12, 10), Color("#a95a69") * tint)
        draw_ellipse(Vector2(-3, -5), Vector2(7, 4), Color("#e99a9d") * tint)
        draw_rect(Rect2(-9, -3, 5, 5), Color("#fff1d2"))
        draw_rect(Rect2(4, -3, 5, 5), Color("#fff1d2"))
        draw_rect(Rect2(-7, -2, 2, 3), Color("#292638"))
        draw_rect(Rect2(6, -2, 2, 3), Color("#292638"))
        draw_arc(Vector2(0, 3), 5.0, 0.2, PI - 0.2, 10, Color("#542d42"), 1.5)
        draw_circle(Vector2(-5, -7), 2.0, Color(1, 1, 1, 0.7))
        draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

    # Health bar gets a dark frame, bright fill and a glint.
    draw_rect(Rect2(-17, -25, 34, 6), Color("#202a36"))
    draw_rect(Rect2(-16, -24, 32, 4), Color("#583d48"))
    var health_ratio := clampf(float(health) / float(max_health), 0.0, 1.0)
    var hp_color := Color("#83d879").lerp(Color("#e85b55"), 1.0 - health_ratio)
    draw_rect(Rect2(-16, -24, 32.0 * health_ratio, 4), hp_color)
    draw_line(Vector2(-15, -23), Vector2(-15 + 30.0 * health_ratio, -23), Color(1, 1, 1, 0.35), 1.0)

func draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
    var points := PackedVector2Array()
    for i in range(24):
        var angle := TAU * float(i) / 24.0
        points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
    draw_colored_polygon(points, color)
