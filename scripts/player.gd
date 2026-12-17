extends CharacterBody2D

signal fell_out
signal health_changed(value: int)
signal attack_started
signal weapon_changed(weapon: String, ammo: int)

const MOVE_SPEED := 260.0
const JUMP_SPEED := -590.0
const GRAVITY := 1450.0
const MAX_HEALTH := 10
const ATTACK_COOLDOWN := 0.42
const PROJECTILE_SCRIPT = preload("res://scripts/projectile.gd")
const EXPLOSIVE_SCRIPT = preload("res://scripts/explosive.gd")
const WEAPONS := ["sword", "bow", "bomb", "dynamite"]

var spawn_position := Vector2.ZERO
var invulnerability_time := 0.0
var animation_clock := 0.0
var facing := 1.0
var health := MAX_HEALTH
var attack_cooldown := 0.0
var attack_flash := 0.0
var attack_area: Area2D
var selected_weapon := 0
var arrows := 18
var bombs := 5
var dynamites := 2
var ranged_cooldown := 0.0

func _ready() -> void:
    collision_layer = 1
    collision_mask = 1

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
    camera.position = Vector2(0, -55)
    camera.position_smoothing_enabled = true
    camera.position_smoothing_speed = 5.0
    add_child(camera)

func _physics_process(delta: float) -> void:
    animation_clock += delta
    invulnerability_time = maxf(0.0, invulnerability_time - delta)
    attack_cooldown = maxf(0.0, attack_cooldown - delta)\n    ranged_cooldown = maxf(0.0, ranged_cooldown - delta)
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

    if Input.is_action_just_pressed("switch_weapon"):
        cycle_weapon()
    if Input.is_action_just_pressed("attack"):
        use_weapon()

    attack_area.position.x = 27.0 * facing
    move_and_slide()
    queue_redraw()

    if global_position.y > 850.0:
        fell_out.emit()

func cycle_weapon() -> void:
    selected_weapon = (selected_weapon + 1) % WEAPONS.size()
    weapon_changed.emit(WEAPONS[selected_weapon], get_ammo())

func get_ammo() -> int:
    match WEAPONS[selected_weapon]:
        "bow": return arrows
        "bomb": return bombs
        "dynamite": return dynamites
        _: return -1

func use_weapon() -> void:
    match WEAPONS[selected_weapon]:
        "sword":
            attack()
        "bow":
            if arrows > 0 and ranged_cooldown <= 0.0:
                arrows -= 1
                ranged_cooldown = 0.38
                var shot := Area2D.new()
                shot.set_script(PROJECTILE_SCRIPT)
                shot.direction = facing
                shot.global_position = global_position + Vector2(18.0 * facing, -7)
                get_parent().add_child(shot)
                weapon_changed.emit("bow", arrows)
        "bomb", "dynamite":
            var is_dynamite := WEAPONS[selected_weapon] == "dynamite"
            if (bombs if not is_dynamite else dynamites) <= 0 or ranged_cooldown > 0.0:
                return
            if is_dynamite:
                dynamites -= 1
            else:
                bombs -= 1
            ranged_cooldown = 0.55
            var item := Area2D.new()
            item.set_script(EXPLOSIVE_SCRIPT)
            item.direction = facing
            item.dynamite = is_dynamite
            if is_dynamite:
                item.fuse = 2.0
                item.blast_radius = 145.0
                item.damage = 7
            item.global_position = global_position + Vector2(15.0 * facing, -8)
            get_parent().add_child(item)
            weapon_changed.emit(WEAPONS[selected_weapon], get_ammo())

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

func take_damage(amount: int) -> void:
    if invulnerability_time > 0.0:
        return
    health = maxi(0, health - amount)
    invulnerability_time = 1.15
    velocity.y = -220.0
    velocity.x = -facing * 150.0
    health_changed.emit(health)

func heal(amount: int) -> void:
    health = mini(MAX_HEALTH, health + amount)
    health_changed.emit(health)

func set_spawn(point: Vector2) -> void:
    spawn_position = point

func respawn() -> void:
    global_position = spawn_position
    velocity = Vector2.ZERO
    health = MAX_HEALTH
    invulnerability_time = 1.25
    health_changed.emit(health)

func _draw() -> void:
    if invulnerability_time > 0.0 and int(animation_clock * 12.0) % 2 == 0:
        return
    # Original blocky adventurer sprite, with a sword swing during attacks.
    draw_rect(Rect2(-10, -5, 20, 18), Color("#e8a05b"))
    draw_rect(Rect2(-12, -17, 24, 14), Color("#633f32"))
    draw_rect(Rect2(-9, -20, 18, 8), Color("#f3c27b"))
    draw_rect(Rect2(-7 if facing > 0 else 2, -13, 5, 5), Color("#25243a"))
    draw_rect(Rect2(-11, 11, 9, 9), Color("#35549b"))
    draw_rect(Rect2(2, 11, 9, 9), Color("#35549b"))
    draw_rect(Rect2(-13, 18, 12, 5), Color("#292638"))
    draw_rect(Rect2(1, 18, 12, 5), Color("#292638"))
    draw_rect(Rect2(-15, 0, 5, 11), Color("#f3c27b"))
    draw_rect(Rect2(10, 0, 5, 11), Color("#f3c27b"))
    if WEAPONS[selected_weapon] == "bow":
        draw_line(Vector2(12 * facing, -12), Vector2(22 * facing, 4), Color("#9b7651"), 3)
        draw_line(Vector2(12 * facing, -12), Vector2(22 * facing, -26), Color("#d9e8ef"), 1)
    elif WEAPONS[selected_weapon] in ["bomb", "dynamite"]:
        draw_circle(Vector2(17 * facing, -9), 6, Color("#39434c") if WEAPONS[selected_weapon] == "bomb" else Color("#b83d35"))
    if attack_flash > 0.0:
        var sx := 12.0 * facing
        draw_rect(Rect2(sx, -7, 27.0 * facing, 5), Color("#d9e8ef"))
        draw_rect(Rect2(sx + 20.0 * facing, -12, 5, 15), Color("#9b6b42"))
