extends Node2D

const PLAYER_SCENE_SCRIPT = preload("res://scripts/player.gd")
const COIN_SCRIPT = preload("res://scripts/coin.gd")
const ENEMY_SCRIPT = preload("res://scripts/enemy.gd")
const TOUCH_CONTROLS_SCRIPT = preload("res://scripts/touch_controls.gd")
const PICKUP_SCRIPT = preload("res://scripts/pickup.gd")

var player: CharacterBody2D
var hud: CanvasLayer
var score_label: Label
var lives_label: Label
var health_label: Label
var world_label: Label
var message_label: Label
var weapons_label: Label
var touch_layer: CanvasLayer
var touch_controls: Node2D
var game_over_root: Control
var game_over_layer: CanvasLayer

var score := 0
var lives := 3
var enemy_kill_score := 0
var world_index := 0
var is_paused := false
var is_game_over := false

var worlds := [
    {
        "title": "TRAINING ARENA",
        "platforms": [
            [900, 500, 1900, 80], [480, 360, 190, 18],
            [980, 315, 190, 18], [1450, 360, 190, 18],
            [1930, 405, 220, 22], [2260, 330, 190, 22], [2590, 410, 240, 22],
            [3000, 500, 650, 80]
        ],
        "goal": [3280, 410],
        "coins": [[260,420], [480,315], [760,420], [980,270], [1220,420], [1450,315], [1640,420], [1930,360], [2260,285], [2590,365], [2900,420], [3100,420]],
        "pickups": [[820, 420, "heart", 4], [1510, 315, "arrows", 5], [2360, 285, "bombs", 1]],
        "enemies": [[360,448,"slime"], [560,448,"skeleton"], [1080,448,"zombie"], [2070,375,"slime"], [2650,380,"zombie"]]
    },
    {
        "title": "GREENWOOD TRAIL",
        "platforms": [
            [0, 500, 780, 80], [250, 405, 170, 24], [500, 330, 170, 24],
            [740, 420, 190, 24], [1030, 350, 180, 24], [1320, 430, 210, 24],
            [1630, 350, 190, 24], [1940, 420, 210, 24], [2240, 340, 180, 24],
            [2530, 450, 470, 80], [2920, 400, 190, 22], [3230, 330, 200, 22], [3550, 450, 650, 80]
        ],
        "goal": [3820, 400],
        "coins": [[300,365], [550,290], [800,380], [1090,310], [1380,390], [1680,310], [1990,380], [2290,300], [2640,405], [2740,405], [2950,360], [3260,290], [3550,405]],
        "pickups": [[1160, 310, "heart", 4], [2320, 300, "arrows", 5], [3320, 290, "bombs", 1]],
        "enemies": [[250,381,"slime"], [740,396,"zombie"], [1030,326,"skeleton"], [2950,375,"zombie"], [3260,305,"skeleton"]]
    },
    {
        "title": "SUNSET RUINS",
        "platforms": [
            [0,500,600,80], [180,395,160,24], [430,320,170,24], [700,405,180,24],
            [980,300,170,24], [1260,390,180,24], [1540,315,180,24],
            [1830,420,190,24], [2130,330,190,24], [2430,430,570,80], [2910,365,200,22], [3220,300,190,22], [3540,450,650,80]
        ],
        "goal": [3810, 400],
        "coins": [[220,355], [470,280], [740,365], [1020,260], [1300,350], [1580,275], [1870,380], [2170,290], [2520,385], [2650,385], [2940,325], [3250,255], [3540,405]],
        "pickups": [[700, 365, "heart", 4], [1870, 380, "arrows", 5], [3250, 255, "bombs", 1]],
        "enemies": [[430,296,"slime"], [980,276,"zombie"], [1540,291,"skeleton"], [2940,340,"slime"], [3260,275,"skeleton"]]
    },
    {
        "title": "CRYSTAL CAVERN",
        "platforms": [
            [0,500,650,80], [220,390,170,24], [500,300,170,24], [780,390,170,24],
            [1060,300,170,24], [1340,390,170,24], [1620,300,170,24],
            [1900,390,170,24], [2180,300,170,24], [2460,430,540,80], [2900,360,200,22], [3210,285,190,22], [3530,450,680,80]
        ],
        "goal": [3800, 400],
        "coins": [[260,350], [540,260], [820,350], [1100,260], [1380,350], [1660,260], [1940,350], [2220,260], [2520,385], [2700,385], [2930,320], [3240,240], [3530,405]],
        "pickups": [[820, 350, "heart", 4], [1940, 350, "arrows", 5], [3240, 240, "bombs", 1]],
        "enemies": [[560,276,"slime"], [1400,366,"zombie"], [2240,276,"skeleton"], [2930,335,"zombie"], [3240,255,"skeleton"]]
    }
]

func _ready() -> void:
    _create_hud()
    _load_world(0)
    print("PIXELQUEST_BOOT_OK | world=", world_index, " | children=", get_child_count())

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
    world_label = _make_label("МИР 1/4")
    row.add_child(score_label)
    row.add_child(lives_label)
    row.add_child(health_label)
    row.add_child(world_label)

    message_label = _make_label("PIXEL QUEST")
    message_label.add_theme_font_size_override("font_size", 22)
    message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message_label.anchor_left = 0.25
    message_label.anchor_right = 0.75
    message_label.offset_top = 12
    hud.add_child(message_label)

    weapons_label = _make_label("СТРЕЛЫ 10   БОМБЫ 3")
    weapons_label.position = Vector2(700, 16)
    weapons_label.size = Vector2(245, 30)
    weapons_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    weapons_label.add_theme_font_size_override("font_size", 16)
    hud.add_child(weapons_label)

    _create_touch_controls()
    _create_game_over_overlay()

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

    touch_controls = Node2D.new()
    touch_controls.set_script(TOUCH_CONTROLS_SCRIPT)
    touch_layer.add_child(touch_controls)

func _create_game_over_overlay() -> void:
    game_over_layer = CanvasLayer.new()
    game_over_layer.layer = 10
    game_over_layer.process_mode = Node.PROCESS_MODE_ALWAYS
    add_child(game_over_layer)

    game_over_root = Control.new()
    game_over_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    game_over_root.visible = false
    game_over_layer.add_child(game_over_root)

    var shade := ColorRect.new()
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.color = Color(0.015, 0.025, 0.05, 0.82)
    shade.mouse_filter = Control.MOUSE_FILTER_STOP
    game_over_root.add_child(shade)

    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    game_over_root.add_child(center)

    var panel := PanelContainer.new()
    panel.custom_minimum_size = Vector2(340, 230)
    center.add_child(panel)

    var column := VBoxContainer.new()
    column.alignment = BoxContainer.ALIGNMENT_CENTER
    column.add_theme_constant_override("separation", 16)
    panel.add_child(column)

    var title := _make_label("ВЫ ПОГИБЛИ")
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 30)
    column.add_child(title)

    var restart_button := Button.new()
    restart_button.text = "НАЧАТЬ ЗАНОВО"
    restart_button.custom_minimum_size = Vector2(280, 54)
    restart_button.pressed.connect(_restart_game)
    column.add_child(restart_button)

    var exit_button := Button.new()
    exit_button.text = "ВЫЙТИ ИЗ ИГРЫ"
    exit_button.custom_minimum_size = Vector2(280, 48)
    exit_button.pressed.connect(_exit_game)
    column.add_child(exit_button)

func _load_world(index: int) -> void:
    world_index = index
    for child in get_children():
        if child != hud and child != game_over_layer:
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

    for item in world.get("pickups", []):
        var pickup := Area2D.new()
        pickup.set_script(PICKUP_SCRIPT)
        pickup.position = Vector2(item[0], item[1])
        pickup.configure(str(item[2]), int(item[3]))
        add_child(pickup)
        pickup.collected.connect(_on_pickup_collected)

    var enemy_number := 0
    for item in world["enemies"]:
        var enemy := CharacterBody2D.new()
        enemy.set_script(ENEMY_SCRIPT)
        enemy.position = Vector2(item[0], item[1])
        add_child(enemy)
        var kinds := ["slime", "zombie", "skeleton"]
        var kind: String = str(item[2]) if item.size() > 2 else str(kinds[enemy_number % kinds.size()])
        enemy.configure(kind)
        enemy.touched_player.connect(_on_enemy_touched)
        enemy.defeated.connect(_on_enemy_defeated)
        enemy_number += 1

    var goal_data: Array = world.get("goal", [2890, 410])
    _create_goal(Vector2(goal_data[0], goal_data[1]))

    player = CharacterBody2D.new()
    player.set_script(PLAYER_SCENE_SCRIPT)
    player.add_to_group("player")
    player.position = Vector2(90, 445)
    add_child(player)
    player.set_spawn(Vector2(90, 445))
    var follow_camera := player.get_node_or_null("FollowCamera") as Camera2D
    if is_instance_valid(follow_camera):
        follow_camera.limit_left = 0
        follow_camera.limit_right = int(goal_data[0]) + 320
        follow_camera.limit_top = -900
        follow_camera.limit_bottom = 620
    player.fell_out.connect(_on_player_fell)
    player.death_animation_finished.connect(_on_player_death_animation_finished)
    player.health_changed.connect(_on_health_changed)
    player.weapon_changed.connect(_on_weapon_changed)
    _on_weapon_changed(player.arrows, player.bombs)

    score_label.text = "МОНЕТЫ %d" % score
    lives_label.text = "ЖИЗНИ %d" % lives
    health_label.text = "HP %d/10" % player.health
    world_label.text = "МИР %d/%d" % [world_index + 1, worlds.size()]
    message_label.text = str(world["title"])

func _draw_background() -> void:
    var parallax := ParallaxBackground.new()
    parallax.name = "WorldParallax"
    parallax.layer = -1
    add_child(parallax)

    var far_layer := ParallaxLayer.new()
    far_layer.motion_scale = Vector2(0.12, 0.12)
    parallax.add_child(far_layer)
    var far_art := Node2D.new()
    far_art.draw.connect(func():
        var sky_colors := [Color("#79b8d0"), Color("#d58f79"), Color("#8c9bc8"), Color("#354c75")]
        far_art.draw_rect(Rect2(-6000, -1200, 14000, 2200), sky_colors[mini(world_index, 3)])
        far_art.draw_circle(Vector2(620, 125), 42, Color("#ffe7a0"))
        for cloud_index in range(-12, 30):
            var cloud_x := float(cloud_index) * 610.0 + float(posmod(cloud_index * 7, 90))
            var cloud_y := 90.0 + float(posmod(cloud_index * 11, 120))
            far_art.draw_rect(Rect2(cloud_x, cloud_y, 95, 16), Color(0.94, 0.96, 0.94, 0.62))
            far_art.draw_rect(Rect2(cloud_x + 22, cloud_y - 10, 52, 12), Color(0.97, 0.98, 0.96, 0.68))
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
            var trunk_color := Color("#4b5148") if world_index != 3 else Color("#4b5870")
            var crown_colors: Array[Color] = [Color("#39785c"), Color("#9b5948"), Color("#686a91"), Color("#426b9a")]
            var crown_color: Color = crown_colors[mini(world_index, 3)]
            mid_art.draw_rect(Rect2(x + 45, 350, 42, 155), trunk_color)
            mid_art.draw_rect(Rect2(x + 12, 290, 108, 90), crown_color)
            mid_art.draw_rect(Rect2(x + 28, 255, 76, 80), crown_color.lightened(0.12))
            if world_index == 2:
                mid_art.draw_rect(Rect2(x + 8, 405, 112, 12), Color("#b68a53"))
                mid_art.draw_rect(Rect2(x + 22, 380, 16, 28), Color("#d1b078"))
            elif world_index == 3:
                mid_art.draw_colored_polygon(PackedVector2Array([Vector2(x+20,410),Vector2(x+55,300),Vector2(x+90,410)]), Color("#76c9e8",0.7))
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

    var surface_details := Node2D.new()
    surface_details.draw.connect(func():
        var block_count := int(size_value.x / 46.0)
        for block_index in range(block_count):
            var dx := -size_value.x * 0.5 + float(block_index) * 46.0 + 8.0
            var dy := 12.0 + float(posmod(block_index * 13 + int(position_value.x), 3)) * 9.0
            surface_details.draw_rect(Rect2(dx, dy, 24, 5), Color("#684735"))
            if block_index % 3 == 0:
                surface_details.draw_rect(Rect2(dx + 8, -size_value.y * 0.5 + 10, 5, 4), Color("#8bc46a"))
    )
    body.add_child(surface_details)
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
    lives_label.text = "ЖИЗНИ %d" % lives
    if value <= 0:
        player.play_death_animation()

func _on_weapon_changed(arrows_left: int, bombs_left: int) -> void:
    if is_instance_valid(weapons_label):
        weapons_label.text = "СТРЕЛЫ %d   БОМБЫ %d" % [arrows_left, bombs_left]

func _on_enemy_defeated(points: int) -> void:
    score += points
    score_label.text = "МОНЕТЫ %d" % score

func _on_player_fell() -> void:
    if is_instance_valid(player):
        player.play_death_animation()

func _on_player_death_animation_finished() -> void:
    if is_instance_valid(player):
        player.invulnerability_time = 0.0
    _lose_life()

func _on_pickup_collected(kind: String, amount: int) -> void:
    if not is_instance_valid(player):
        return
    match kind:
        "heart":
            player.heal(amount)
        "arrows":
            player.add_arrows(amount)
        "bombs":
            player.add_bombs(amount)

func _lose_life() -> void:
    if is_game_over or not is_instance_valid(player) or player.invulnerability_time > 0.0:
        return
    lives -= 1
    health_label.text = "HP %d/10" % player.health
    if lives <= 0:
        _show_game_over()
    else:
        player.respawn()
        _on_health_changed(player.health)

func _show_game_over() -> void:
    if is_game_over:
        return
    is_game_over = true
    message_label.text = "ИГРА ОКОНЧЕНА"
    if is_instance_valid(touch_controls):
        touch_controls.call("set_controls_enabled", false)
        touch_controls.visible = false
    game_over_root.visible = true
    get_tree().paused = true

func _restart_game() -> void:
    get_tree().paused = false
    is_paused = false
    is_game_over = false
    score = 0
    lives = 3
    enemy_kill_score = 0
    game_over_root.visible = false
    if is_instance_valid(touch_controls):
        touch_controls.visible = true
        touch_controls.call("set_controls_enabled", true)
    _load_world(0)

func _exit_game() -> void:
    get_tree().paused = false
    get_tree().quit()

func _on_goal_entered(body: Node2D) -> void:
    if body != player:
        return
    if world_index < worlds.size() - 1:
        _load_world(world_index + 1)
    else:
        get_tree().paused = true
        message_label.text = "ПОБЕДА! МОНЕТЫ: %d" % score

func _toggle_pause() -> void:
    if is_game_over:
        return
    is_paused = not is_paused
    get_tree().paused = is_paused
    if is_paused:
        message_label.text = "ПАУЗА — ESC / НАЗАД"
    else:
        message_label.text = str(worlds[world_index]["title"])

func _exit_tree() -> void:
    get_tree().paused = false
