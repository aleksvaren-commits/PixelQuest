extends Node2D

const PLAYER_SCENE_SCRIPT = preload("res://scripts/player.gd")
const COIN_SCRIPT = preload("res://scripts/coin.gd")
const ENEMY_SCRIPT = preload("res://scripts/enemy.gd")

var player: CharacterBody2D
var hud: CanvasLayer
var score_label: Label
var lives_label: Label
var health_label: Label
var world_label: Label
var weapon_label: Label
var message_label: Label
var touch_layer: CanvasLayer

var score := 0
var lives := 3
var enemy_kill_score := 0
var world_index := 0
var is_paused := false

var worlds := [
    {
        "title": "GREENWOOD TRAIL",
        "platforms": [
            [0, 500, 780, 80], [250, 405, 170, 24], [500, 330, 170, 24],
            [740, 420, 190, 24], [1030, 350, 180, 24], [1320, 430, 210, 24],
            [1630, 350, 190, 24], [1940, 420, 210, 24], [2240, 340, 180, 24],
            [2530, 450, 470, 80]
        ],
        "coins": [[300,365], [550,290], [800,380], [1090,310], [1380,390],
                  [1680,310], [1990,380], [2290,300], [2640,405], [2740,405]],
        "enemies": [[620,468], [1450,398], [2050,388]]
    },
    {
        "title": "SUNSET RUINS",
        "platforms": [
            [0,500,600,80], [180,395,160,24], [430,320,170,24], [700,405,180,24],
            [980,300,170,24], [1260,390,180,24], [1540,315,180,24],
            [1830,420,190,24], [2130,330,190,24], [2430,430,570,80]
        ],
        "coins": [[220,355], [470,280], [740,365], [1020,260], [1300,350],
                  [1580,275], [1870,380], [2170,290], [2520,385], [2650,385]],
        "enemies": [[500,288], [1350,358], [2200,298]]
    },
    {
        "title": "CRYSTAL CAVERN",
        "platforms": [
            [0,500,650,80], [220,390,170,24], [500,300,170,24], [780,390,170,24],
            [1060,300,170,24], [1340,390,170,24], [1620,300,170,24],
            [1900,390,170,24], [2180,300,170,24], [2460,430,540,80]
        ],
        "coins": [[260,350], [540,260], [820,350], [1100,260], [1380,350],
                  [1660,260], [1940,350], [2220,260], [2520,385], [2700,385]],
        "enemies": [[560,268], [1400,358], [2240,268]]
    }
]

func _ready() -> void:
    _create_hud()
    _load_world(0)

func _process(_delta: float) -> void:
    if Input.is_action_just_pressed("pause_game"):
        _toggle_pause()

func _create_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)

    var panel := PanelContainer.new()
    panel.position = Vector2(16, 14)
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.07, 0.11, 0.19, 0.88)
    style.set_corner_radius_all(8)
    style.content_margin_left = 12
    style.content_margin_right = 12
    style.content_margin_top = 8
    style.content_margin_bottom = 8
    panel.add_theme_stylebox_override("panel", style)
    hud.add_child(panel)

    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 22)
    panel.add_child(row)

    score_label = _make_label("МОНЕТЫ 0")
    lives_label = _make_label("♥ ♥ ♥")
    health_label = _make_label("HP 10/10")
    world_label = _make_label("МИР 1/3")
    row.add_child(score_label)
    row.add_child(lives_label)
    row.add_child(health_label)
    row.add_child(world_label)
    weapon_label = _make_label("ОРУЖИЕ: МЕЧ")
    row.add_child(weapon_label)

    message_label = _make_label("PIXEL QUEST")
    message_label.add_theme_font_size_override("font_size", 22)
    message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message_label.anchor_left = 0.25
    message_label.anchor_right = 0.75
    message_label.offset_top = 12
    hud.add_child(message_label)

    _create_touch_controls()

func _make_label(value: String) -> Label:
    var label := Label.new()
    label.text = value
    label.add_theme_color_override("font_color", Color("#fff3d6"))
    label.add_theme_font_size_override("font_size", 18)
    return label

func _create_touch_controls() -> void:
    touch_layer = CanvasLayer.new()
    touch_layer.layer = 2
    hud.add_child(touch_layer)

    _add_touch_button("◀", Vector2(24, -98), Vector2(76, 70), "move_left", false)
    _add_touch_button("▶", Vector2(108, -98), Vector2(76, 70), "move_right", false)
    _add_touch_button("ПРЫЖОК", Vector2(-226, -98), Vector2(104, 76), "jump", true)
    _add_touch_button("АТАКА", Vector2(-112, -98), Vector2(100, 76), "attack", true)
    _add_touch_button("СМЕНА", Vector2(-112, -180), Vector2(100, 64), "switch_weapon", true)

func _add_touch_button(caption: String, offset: Vector2, button_size: Vector2,
        action_name: String, right_side: bool) -> void:
    var button := Button.new()
    button.text = caption
    button.size = button_size
    button.position = offset
    button.add_theme_font_size_override("font_size", 21)
    button.modulate = Color(1, 1, 1, 0.86)
    if right_side:
        button.anchor_left = 1.0
        button.anchor_right = 1.0
    button.anchor_top = 1.0
    button.anchor_bottom = 1.0
    touch_layer.add_child(button)
    button.button_down.connect(func(): Input.action_press(action_name))
    button.button_up.connect(func(): Input.action_release(action_name))
    button.tree_exiting.connect(func(): Input.action_release(action_name))

func _load_world(index: int) -> void:
    world_index = index
    for child in get_children():
        if child != hud:
            child.queue_free()

    var world: Dictionary = worlds[world_index]
    _draw_background()

    for item in world["platforms"]:
        _create_platform(Vector2(item[0], item[1]), Vector2(item[2], item[3]))

    for item in world["coins"]:
        var coin := Area2D.new()
        coin.set_script(COIN_SCRIPT)
        coin.position = Vector2(item[0], item[1])
        add_child(coin)
        coin.collected.connect(_on_coin_collected)

    var enemy_number := 0
    for item in world["enemies"]:
        var enemy := CharacterBody2D.new()
        enemy.set_script(ENEMY_SCRIPT)
        enemy.position = Vector2(item[0], item[1])
        add_child(enemy)
        var kinds := ["slime", "zombie", "skeleton"]
        enemy.configure(kinds[enemy_number % kinds.size()])
        enemy.touched_player.connect(_on_enemy_touched)
        enemy.defeated.connect(_on_enemy_defeated)
        enemy_number += 1

    _create_goal(Vector2(2890, 410))

    player = CharacterBody2D.new()
    player.set_script(PLAYER_SCENE_SCRIPT)
    player.add_to_group("player")
    player.position = Vector2(90, 445)
    add_child(player)
    player.set_spawn(Vector2(90, 445))
    player.fell_out.connect(_on_player_fell)
    player.health_changed.connect(_on_health_changed)
    player.weapon_changed.connect(_on_weapon_changed)

    # A small number of explicitly destructible crates; normal platforms remain indestructible.
    for crate_pos in [Vector2(900, 458), Vector2(1770, 308)]:
        var crate := StaticBody2D.new()
        crate.set_script(load("res://scripts/destructible_block.gd"))
        crate.position = crate_pos
        crate.configure(Vector2(38, 38), 3)
        add_child(crate)

    score_label.text = "МОНЕТЫ %d" % score
    lives_label.text = "♥ ♥ ♥"
    health_label.text = "HP %d/10" % player.health
    world_label.text = "МИР %d/3" % (world_index + 1)
    weapon_label.text = "ОРУЖИЕ: МЕЧ"
    message_label.text = ["ЛЕСНАЯ ТРОПА", "РУИНЫ НА ЗАКАТЕ", "ХРУСТАЛЬНАЯ ПЕЩЕРА"][world_index]

func _draw_background() -> void:
    var parallax := ParallaxBackground.new()
    parallax.name = "WorldParallax"
    parallax.z_index = -20
    add_child(parallax)

    var far_layer := ParallaxLayer.new()
    far_layer.motion_scale = Vector2(0.12, 0.12)
    parallax.add_child(far_layer)
    var far_art := Node2D.new()
    far_art.draw.connect(func():
        far_art.draw_rect(Rect2(-6000, -1200, 14000, 2200), Color("#79b8d0"))
        far_art.draw_circle(Vector2(620, 125), 42, Color("#ffe7a0"))
        for i in range(-12, 28):
            var x := float(i) * 520.0
            var peak := 220.0 + float(posmod(i, 3)) * 55.0
            far_art.draw_colored_polygon(PackedVector2Array([
                Vector2(x, 500), Vector2(x + 250, peak), Vector2(x + 520, 500)
            ]), Color("#8aa9a0"))
    )
    far_layer.add_child(far_art)

    var mid_layer := ParallaxLayer.new()
    mid_layer.motion_scale = Vector2(0.34, 0.34)
    parallax.add_child(mid_layer)
    var mid_art := Node2D.new()
    mid_art.draw.connect(func():
        for i in range(-15, 35):
            var x := float(i) * 300.0
            mid_art.draw_rect(Rect2(x + 45, 350, 42, 155), Color("#355e50"))
            mid_art.draw_rect(Rect2(x + 12, 290, 108, 90), Color("#39785c"))
            mid_art.draw_rect(Rect2(x + 28, 255, 76, 80), Color("#468966"))
    )
    mid_layer.add_child(mid_art)

    var near_layer := ParallaxLayer.new()
    near_layer.motion_scale = Vector2(0.68, 0.68)
    parallax.add_child(near_layer)
    var near_art := Node2D.new()
    near_art.draw.connect(func():
        for i in range(-20, 45):
            var x := float(i) * 190.0
            near_art.draw_rect(Rect2(x, 465, 18, 35), Color("#4d8d50"))
            near_art.draw_rect(Rect2(x + 18, 478, 12, 22), Color("#6aa85b"))
    )
    near_layer.add_child(near_art)

func _create_platform(position_value: Vector2, size_value: Vector2) -> void:
    var body := StaticBody2D.new()
    body.position = position_value
    body.collision_layer = 1
    body.collision_mask = 1

    var collision := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = size_value
    collision.shape = shape
    body.add_child(collision)

    var ground := Polygon2D.new()
    ground.polygon = PackedVector2Array([
        Vector2(-size_value.x / 2, -size_value.y / 2),
        Vector2(size_value.x / 2, -size_value.y / 2),
        Vector2(size_value.x / 2, size_value.y / 2),
        Vector2(-size_value.x / 2, size_value.y / 2)
    ])
    ground.color = Color("#80533d")
    body.add_child(ground)

    var grass := Polygon2D.new()
    grass.polygon = PackedVector2Array([
        Vector2(-size_value.x / 2, -size_value.y / 2),
        Vector2(size_value.x / 2, -size_value.y / 2),
        Vector2(size_value.x / 2, -size_value.y / 2 + 9),
        Vector2(-size_value.x / 2, -size_value.y / 2 + 9)
    ])
    grass.color = Color("#58a65a")
    body.add_child(grass)
    add_child(body)

func _create_goal(goal_position: Vector2) -> void:
    var goal := Area2D.new()
    goal.position = goal_position
    var collision := CollisionShape2D.new()
    var shape := CircleShape2D.new()
    shape.radius = 28
    collision.shape = shape
    goal.add_child(collision)
    goal.body_entered.connect(_on_goal_entered)
    goal.draw.connect(func():
        goal.draw_rect(Rect2(-5, -55, 10, 90), Color("#e8e2c8"))
        goal.draw_rect(Rect2(5, -55, 48, 28), Color("#e6b84f"))
        goal.draw_rect(Rect2(5, -27, 35, 7), Color("#f4d77a"))
    )
    add_child(goal)

func _on_weapon_changed(weapon: String, ammo: int) -> void:
    if not is_instance_valid(weapon_label):
        return
    var names := {"sword":"МЕЧ", "bow":"ЛУК", "bomb":"БОМБА", "dynamite":"ДИНАМИТ"}
    weapon_label.text = "ОРУЖИЕ: %s" % names.get(weapon, weapon.to_upper())
    if ammo >= 0:
        weapon_label.text += " ×%d" % ammo

func _on_coin_collected() -> void:
    score += 1
    score_label.text = "МОНЕТЫ %d" % score

func _on_enemy_touched() -> void:
    if is_instance_valid(player):
        player.take_damage(2)

func _on_health_changed(value: int) -> void:
    if not is_instance_valid(health_label):
        return
    health_label.text = "HP %d/10" % value
    var hearts := ""
    for i in range(5):
        hearts += "♥ " if i < ceili(float(value) / 2.0) else "♡ "
    lives_label.text = hearts.strip_edges()
    if value <= 0:
        player.invulnerability_time = 0.0
        _lose_life()

func _on_enemy_defeated(points: int) -> void:
    score += points
    score_label.text = "МОНЕТЫ %d" % score

func _on_player_fell() -> void:
    _lose_life()

func _lose_life() -> void:
    if not is_instance_valid(player) or player.invulnerability_time > 0.0:
        return
    lives -= 1
    lives_label.text = "♥ ♥ ♥"
    health_label.text = "HP %d/10" % player.health
    if lives <= 0:
        get_tree().paused = true
        message_label.text = "ИГРА ОКОНЧЕНА — ПЕРЕЗАПУСТИТЕ УРОВЕНЬ"
    else:
        player.respawn()
        _on_health_changed(player.health)

func _on_goal_entered(body: Node2D) -> void:
    if body != player:
        return
    if world_index < worlds.size() - 1:
        _load_world(world_index + 1)
    else:
        get_tree().paused = true
        message_label.text = "ПОБЕДА! МОНЕТЫ: %d" % score

func _toggle_pause() -> void:
    is_paused = not is_paused
    get_tree().paused = is_paused
    if is_paused:
        message_label.text = "ПАУЗА — ESC / НАЗАД"
    else:
        message_label.text = ["ЛЕСНАЯ ТРОПА", "РУИНЫ НА ЗАКАТЕ", "ХРУСТАЛЬНАЯ ПЕЩЕРА"][world_index]

func _exit_tree() -> void:
    get_tree().paused = false
