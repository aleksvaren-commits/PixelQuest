extends CharacterBody2D

signal fell_out
signal health_changed(value: int)
signal attack_started
signal weapon_changed(arrows_left: int, bombs_left: int)
signal death_animation_finished

const PROJECTILE_SCRIPT = preload("res://scripts/projectile.gd")
const EXPLOSIVE_SCRIPT = preload("res://scripts/explosive.gd")

const MOVE_SPEED := 285.0
const JUMP_SPEED := -650.0
const GRAVITY := 1450.0
const MAX_HEALTH := 10
const MAX_ARROWS := 10
const MAX_BOMBS := 3
const ATTACK_COOLDOWN := 0.42
const ARROW_COOLDOWN := 0.34
const BOMB_COOLDOWN := 0.78

var spawn_position := Vector2.ZERO
var invulnerability_time := 0.0
var animation_clock := 0.0
var facing := 1.0
var health := MAX_HEALTH
var arrows := MAX_ARROWS
var bombs := MAX_BOMBS
var attack_cooldown := 0.0
var arrow_cooldown := 0.0
var bomb_cooldown := 0.0
var attack_flash := 0.0
var attack_area: Area2D
var is_dying := false
var death_timer := 0.0
var death_phase := 0
var death_by_fall := false
var landing_time := 0.0

func _ready() -> void:
    collision_layer = 1
    collision_mask = 3

    var collision := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(24, 34)
    collision.shape = shape
    add_child(collision)

    attack_area = Area2D.new()
    attack_area.collision_layer = 0
    attack_area.collision_mask = 2
    attack_area.position = Vector2(27, -2)
    var attack_shape := CollisionShape2D.new()
    var attack_rect := RectangleShape2D.new()
    attack_rect.size = Vector2(38, 30)
    attack_shape.shape = attack_rect
    attack_area.add_child(attack_shape)
    add_child(attack_area)
    attack_area.monitoring = true
    attack_shape.disabled = true
    attack_area.set_meta("attack_shape", attack_shape)

    var camera := Camera2D.new()
    camera.name = "FollowCamera"
    camera.position = Vector2(0, -55)
    camera.position_smoothing_enabled = true
    camera.position_smoothing_speed = 5.0
    add_child(camera)

    weapon_changed.emit(arrows, bombs)

func _physics_process(delta: float) -> void:
    animation_clock += delta
    if is_dying:
        death_timer += delta
        if death_by_fall:
            # Falling death: frantic reaching, then a wide-armed helpless fall.
            if death_timer < 0.38:
                death_phase = 0
                velocity.y += GRAVITY * delta * 0.18
                velocity.x = sin(death_timer * 38.0) * 54.0
            elif death_timer < 0.92:
                death_phase = 1
                velocity.y += GRAVITY * delta * 0.48
                velocity.x = sin(death_timer * 42.0) * 72.0
            else:
                death_phase = 2
                velocity.y += GRAVITY * delta * 1.55
                velocity.x = sin(death_timer * 15.0) * 18.0
        else:
            # Keep the compact, familiar hit-death animation for ordinary deaths.
            death_phase = 3
            velocity.y += GRAVITY * delta * 0.72
            velocity.x = move_toward(velocity.x, 0.0, 360.0 * delta)
        move_and_slide()
        queue_redraw()
        if death_timer >= (1.45 if death_by_fall else 0.82):
            set_physics_process(false)
            death_animation_finished.emit()
        return
    landing_time = maxf(0.0, landing_time - delta)
    var grounded_before := is_on_floor()
    invulnerability_time = maxf(0.0, invulnerability_time - delta)
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    arrow_cooldown = maxf(0.0, arrow_cooldown - delta)
    bomb_cooldown = maxf(0.0, bomb_cooldown - delta)
    attack_flash = maxf(0.0, attack_flash - delta)

    if not is_on_floor():
        velocity.y += GRAVITY * delta
    else:
        velocity.y = 0.0

    var axis := Input.get_axis("move_left", "move_right")
    if axis != 0.0:
        facing = signf(axis)
        velocity.x = move_toward(velocity.x, axis * MOVE_SPEED, 1700.0 * delta)
    else:
        velocity.x = move_toward(velocity.x, 0.0, 2100.0 * delta)

    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = JUMP_SPEED

    if Input.is_action_just_pressed("attack"):
        attack()
    if Input.is_action_just_pressed("shoot"):
        shoot_arrow()
    if Input.is_action_just_pressed("throw_bomb"):
        throw_bomb()

    attack_area.position.x = 27.0 * facing
    var was_falling := velocity.y > 0.0
    move_and_slide()
    if not grounded_before and is_on_floor():
        landing_time = 0.18
    if was_falling:
        for collision_index in range(get_slide_collision_count()):
            var hit := get_slide_collision(collision_index).get_collider()
            if hit is Node2D and hit.is_in_group("enemies") and global_position.y < hit.global_position.y:
                if hit.has_method("take_damage"):
                    hit.take_damage(999, signf(global_position.x - hit.global_position.x))
                bounce_from_stomp()
                break
    queue_redraw()

    if global_position.y > 560.0:
        fell_out.emit()

func attack() -> void:
    if attack_cooldown > 0.0:
        return
    attack_cooldown = ATTACK_COOLDOWN
    attack_flash = 0.18
    attack_area.position.x = 27.0 * facing
    var hit_shape: CollisionShape2D = attack_area.get_meta("attack_shape")
    hit_shape.disabled = false
    attack_started.emit()
    await get_tree().physics_frame
    for body in attack_area.get_overlapping_bodies():
        if body.has_method("take_damage"):
            body.take_damage(1, facing)
    await get_tree().create_timer(0.12).timeout
    if is_instance_valid(hit_shape):
        hit_shape.disabled = true

func shoot_arrow() -> void:
    if arrows <= 0 or arrow_cooldown > 0.0:
        return
    arrows -= 1
    arrow_cooldown = ARROW_COOLDOWN

    var arrow = PROJECTILE_SCRIPT.new()
    arrow.set("direction", facing)
    arrow.set("owner_player", self)
    get_parent().add_child(arrow)
    arrow.global_position = global_position + Vector2(25.0 * facing, -4.0)
    weapon_changed.emit(arrows, bombs)

func throw_bomb() -> void:
    if bombs <= 0 or bomb_cooldown > 0.0:
        return
    bombs -= 1
    bomb_cooldown = BOMB_COOLDOWN

    var bomb = EXPLOSIVE_SCRIPT.new()
    bomb.set("direction", facing)
    bomb.set("owner_player", self)
    get_parent().add_child(bomb)
    bomb.global_position = global_position + Vector2(18.0 * facing, -8.0)
    weapon_changed.emit(arrows, bombs)

func take_damage(amount: int) -> void:
    if is_dying or invulnerability_time > 0.0:
        return
    health = maxi(0, health - amount)
    invulnerability_time = 1.15
    velocity.y = -220.0
    velocity.x = -facing * 150.0
    health_changed.emit(health)
    if health <= 0:
        play_death_animation()

func play_death_animation(from_fall: bool = false) -> void:
    if is_dying:
        return
    is_dying = true
    death_timer = 0.0
    death_phase = 0
    death_by_fall = from_fall
    invulnerability_time = 999.0
    velocity = Vector2(0.0, 70.0) if from_fall else Vector2(-facing * 150.0, -220.0)
    if is_instance_valid(attack_area):
        attack_area.monitoring = false
    set_collision_layer_value(1, false)
    set_collision_mask_value(1, false)

func add_arrows(amount: int) -> void:
    arrows = mini(MAX_ARROWS, arrows + amount)
    weapon_changed.emit(arrows, bombs)

func add_bombs(amount: int) -> void:
    bombs = mini(MAX_BOMBS, bombs + amount)
    weapon_changed.emit(arrows, bombs)

func heal(amount: int) -> void:
    health = mini(MAX_HEALTH, health + amount)
    health_changed.emit(health)

func set_spawn(point: Vector2) -> void:
    spawn_position = point

func respawn() -> void:
    is_dying = false
    death_timer = 0.0
    death_phase = 0
    death_by_fall = false
    set_physics_process(true)
    set_collision_layer_value(1, true)
    set_collision_mask_value(1, true)
    if is_instance_valid(attack_area):
        attack_area.monitoring = true
    global_position = spawn_position
    velocity = Vector2.ZERO
    health = MAX_HEALTH
    arrows = MAX_ARROWS
    bombs = MAX_BOMBS
    invulnerability_time = 1.25
    health_changed.emit(health)
    weapon_changed.emit(arrows, bombs)

func _draw() -> void:
    if is_dying:
        if death_by_fall:
            _draw_skeleton_death()
        else:
            _draw_normal_death()
        return
    if invulnerability_time > 0.0 and int(animation_clock * 12.0) % 2 == 0:
        return

    var running := absf(velocity.x) > 25.0 and is_on_floor()
    var run_phase := sin(animation_clock * 13.0) if running else 0.0
    var airborne := not is_on_floor()
    var bob := absf(run_phase) * 1.8 + (sin(animation_clock * 4.0) * 0.8 if not running and not airborne else 0.0)
    var leg_swing := run_phase * 6.5
    if airborne:
        leg_swing = -3.0 if velocity.y < 0.0 else 4.0
    if landing_time > 0.0:
        bob -= (landing_time / 0.18) * 2.5
    var cloak := Color("#31558f")
    var cloak_light := Color("#527bc0")
    var skin := Color("#f0b879")
    var dark := Color("#292b3d")

    # Ground shadow and soft aura make the hero readable against detailed scenery.
    draw_ellipse(Vector2(0, 24), Vector2(14, 4), Color(0.025, 0.035, 0.06, 0.28))
    draw_circle(Vector2(0, -5 - bob), 19, Color(0.35, 0.72, 1.0, 0.07))
    if airborne:
        draw_line(Vector2(-17, 1), Vector2(-22, 8), Color(0.75, 0.88, 1.0, 0.28), 2.0)
        draw_line(Vector2(17, 1), Vector2(22, 8), Color(0.75, 0.88, 1.0, 0.28), 2.0)
    if landing_time > 0.0:
        var impact := 1.0 - landing_time / 0.18
        draw_arc(Vector2(0, 23), 9.0 + impact * 14.0, 0.0, TAU, 24, Color(0.78, 0.9, 1.0, (1.0 - impact) * 0.48), 2.0)
    # Boots and articulated legs.
    draw_rect(Rect2(-10 + leg_swing, 12 - bob, 8, 10), Color("#263b68"))
    draw_rect(Rect2(2 - leg_swing, 12 - bob, 8, 10), Color("#263b68"))
    draw_rect(Rect2(-12 + leg_swing, 19 - bob, 11, 5), dark)
    draw_rect(Rect2(1 - leg_swing, 19 - bob, 12, 5), dark)
    draw_rect(Rect2(-10 + leg_swing, 13 - bob, 4, 6), Color("#456aa4"))
    draw_rect(Rect2(3 - leg_swing, 13 - bob, 4, 6), Color("#456aa4"))
    draw_rect(Rect2(-11 + leg_swing, 19 - bob, 8, 2), Color("#9cb8d8"))
    draw_rect(Rect2(2 - leg_swing, 19 - bob, 8, 2), Color("#9cb8d8"))
    # Tunic, belt, shoulder pads and highlights.
    draw_rect(Rect2(-12, -8 - bob, 24, 22), Color("#203a66"))
    draw_rect(Rect2(-10, -8 - bob, 18, 19), cloak_light)
    draw_rect(Rect2(8, -8 - bob, 4, 19), Color("#263d70"))
    draw_rect(Rect2(-10, -8 - bob, 18, 4), Color("#83a6d6"))
    draw_rect(Rect2(-8, -4 - bob, 13, 13), cloak)
    draw_rect(Rect2(-7, -3 - bob, 3, 10), Color("#6f93cb"))
    draw_rect(Rect2(-12, -6 - bob, 5, 12), Color("#263d70"))
    draw_rect(Rect2(7, -6 - bob, 5, 12), Color("#263d70"))
    draw_rect(Rect2(-10, 7 - bob, 20, 3), Color("#b17a43"))
    draw_rect(Rect2(-2, 6 - bob, 4, 5), Color("#f2d18a"))
    draw_line(Vector2(-8, -1 - bob), Vector2(-4, 8 - bob), Color("#9fc1e8"), 2.0)
    # Arms, gloves and expressive face.
    var arm_y := -1.0 - bob + (sin(animation_clock * 13.0) * 3.0 if running else (-3.0 if airborne and velocity.y < 0.0 else 2.0 if airborne else 0.0))
    draw_rect(Rect2(-15, arm_y, 5, 12), cloak)
    draw_rect(Rect2(10, arm_y, 5, 12), cloak)
    draw_rect(Rect2(-16, arm_y + 9, 6, 5), skin)
    draw_rect(Rect2(10, arm_y + 9, 6, 5), skin)
    # Square voxel head: distinct top, front and shaded side planes.
    draw_rect(Rect2(-11, -21 - bob, 22, 17), Color("#b8754f"))
    draw_rect(Rect2(-10, -21 - bob, 17, 15), skin)
    draw_rect(Rect2(7, -20 - bob, 4, 14), Color("#c88759"))
    draw_rect(Rect2(-10, -21 - bob, 17, 4), Color("#f6cb91"))
    draw_rect(Rect2(-12, -23 - bob, 24, 7), Color("#53372f"))
    draw_rect(Rect2(-10, -28 - bob, 19, 7), Color("#6f4936"))
    draw_rect(Rect2(-10, -21 - bob, 5, 4), Color("#8b583e"))
    draw_rect(Rect2(-10, -17 - bob, 20, 3), Color("#d88e57"))
    var eye_x := 4.0 * facing
    draw_rect(Rect2(eye_x - 2, -16 - bob, 3, 4), Color("#20283c"))
    draw_rect(Rect2(eye_x - 1, -16 - bob, 1, 1), Color.WHITE)
    draw_rect(Rect2(-8 if facing > 0 else 4, -11 - bob, 5, 2), Color("#9b5948"))
    # Animated sword arc with a bright core and fading trail.
    if attack_flash > 0.0:
        var progress := 1.0 - attack_flash / 0.18
        var center := Vector2(16.0 * facing, -4.0 - bob)
        var sweep := 24.0 + progress * 34.0
        draw_arc(center, sweep, -1.05 if facing > 0 else 2.1, 1.05 if facing > 0 else 4.2, 24,
            Color(0.55, 0.85, 1.0, 0.22 + attack_flash), 9.0, true)
        draw_arc(center, sweep, -1.05 if facing > 0 else 2.1, 1.05 if facing > 0 else 4.2, 24,
            Color("#e8f7ff"), 3.0, true)
        draw_line(center, center + Vector2(30.0 * facing, -13.0), Color("#ffffff"), 2.0)
func draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
    var points := PackedVector2Array()
    for i in range(20):
        var angle := TAU * float(i) / 20.0
        points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
    draw_colored_polygon(points, color)

func bounce_from_stomp() -> void:
    if not is_dying:
        velocity.y = JUMP_SPEED * 0.62
        invulnerability_time = maxf(invulnerability_time, 0.12)

func _draw_normal_death() -> void:
    # Preserve the compact original hit-death silhouette.
    var tilt := sin(death_timer * 10.0) * 0.08
    draw_set_transform(Vector2.ZERO, tilt, Vector2.ONE)
    draw_rect(Rect2(-10, -5, 20, 18), Color("#e8a05b"))
    draw_rect(Rect2(-12, -17, 24, 14), Color("#633f32"))
    draw_rect(Rect2(-9, -20, 18, 8), Color("#f3c27b"))
    draw_rect(Rect2(-11, 11, 9, 9), Color("#35549b"))
    draw_rect(Rect2(2, 11, 9, 9), Color("#35549b"))
    draw_line(Vector2(-12, 0), Vector2(-21, -8), Color("#f3c27b"), 5.0)
    draw_line(Vector2(12, 0), Vector2(21, -8), Color("#f3c27b"), 5.0)
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_skeleton_death() -> void:
    # The wide, frantic pose is reserved for falling into a pit.
    var tilt := sin(death_timer * (12.0 if death_by_fall else 5.0)) * (0.22 if death_by_fall else 0.08)
    draw_set_transform(Vector2.ZERO, tilt, Vector2.ONE)
    var bone := Color("#eee4c9")
    var shadow := Color("#9b927f")
    draw_rect(Rect2(-10, -20, 20, 17), bone)
    draw_rect(Rect2(-7, -15, 4, 5), Color("#272b36"))
    draw_rect(Rect2(3, -15, 4, 5), Color("#272b36"))
    draw_rect(Rect2(-4, -7, 8, 3), shadow)
    draw_rect(Rect2(-8, -2, 16, 17), bone)
    for rib in range(3):
        draw_rect(Rect2(-7, 1 + rib * 4, 14, 2), shadow)
    draw_rect(Rect2(-2, -1, 4, 19), shadow)
    var arm_spread := (1.45 if death_phase >= 2 else (1.0 if death_phase == 1 else 0.45)) if death_by_fall else 0.25
    var arm_y := (-13.0 if death_phase == 1 else 1.0) if death_by_fall else 8.0
    draw_line(Vector2(-8, 1), Vector2(-15.0 - 8.0 * arm_spread, arm_y), bone, 5.0)
    draw_line(Vector2(8, 1), Vector2(15.0 + 8.0 * arm_spread, arm_y), bone, 5.0)
    draw_circle(Vector2(-15.0 - 8.0 * arm_spread, arm_y), 3.0, bone)
    draw_circle(Vector2(15.0 + 8.0 * arm_spread, arm_y), 3.0, bone)
    draw_rect(Rect2(-7, 16, 14, 5), bone)
    var leg_kick := sin(death_timer * 29.0) * 5.0 if death_by_fall and death_phase < 2 else 0.0
    draw_line(Vector2(-4, 20), Vector2(-5.0 + leg_kick, 32), bone, 5.0)
    draw_line(Vector2(4, 20), Vector2(5.0 - leg_kick, 32), bone, 5.0)
    draw_rect(Rect2(-9, 30, 8, 4), shadow)
    draw_rect(Rect2(2, 30, 8, 4), shadow)
    draw_rect(Rect2(7, -1, 3, 13), Color("#4b8c83"))
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
