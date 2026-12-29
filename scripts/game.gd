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
var menu_layer: CanvasLayer
var menu_root: Control
var best_score := 0
var vibration_enabled := true
var game_started := false

var score := 0
var lives := 3
var enemy_kill_score := 0
var world_index := 0
var is_paused := false
var is_game_over := false
var world_theme_colors := [Color("#39785c"), Color("#9b5948"), Color("#686a91"), Color("#426b9a"), Color("#b77a3f"), Color("#397f83"), Color("#795b9d"), Color("#66834b"), Color("#8b536e"), Color("#59738f")]

var worlds := [
    {
        "title": "TRAINING ARENA",
        "platforms": [
            [0, 500, 760, 80], [300, 410, 180, 22], [540, 365, 180, 22],
            [820, 420, 190, 22], [1100, 350, 190, 22], [1390, 410, 190, 22],
            [1680, 350, 190, 22], [1970, 420, 220, 22], [2260, 345, 190, 22],
            [2540, 440, 470, 80], [2920, 390, 190, 22], [3220, 330, 200, 22], [3550, 450, 650, 80]
        ],
        "goal": [3820, 400],
        "coins": [[300,370], [560,325], [850,380], [1130,310], [1420,370], [1710,310], [2000,380], [2290,305], [2640,395], [2740,395], [2950,350], [3250,290], [3550,405]],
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
,
    {
        "title": "WHISPERING MARSH",
        "platforms": [[0,500,560,80],[220,390,150,22],[470,315,150,22],[720,405,180,22],[1010,330,160,22],[1280,420,190,22],[1570,345,170,22],[1840,440,260,70],[2220,360,170,22],[2490,285,170,22],[2780,400,240,22],[3130,460,620,80]],
        "goal": [3420,410],
        "coins": [[250,350],[500,275],[750,365],[1040,290],[1320,380],[1600,305],[1900,400],[2250,320],[2520,245],[2820,360],[3180,415]],
        "pickups": [[1040,290,"heart",4],[2520,245,"arrows",5]],
        "enemies": [[470,291,"slime"],[1010,306,"zombie"],[1570,321,"skeleton"],[2780,376,"zombie"]]
    },
    {
        "title": "CLOCKWORK KEEP",
        "platforms": [[0,500,650,80],[250,405,170,22],[520,335,170,22],[820,405,180,22],[1120,325,170,22],[1420,405,180,22],[1720,325,180,22],[2020,405,180,22],[2320,325,180,22],[2620,430,520,80],[3010,350,180,22],[3330,450,620,80]],
        "goal": [3610,400],
        "coins": [[280,365],[550,295],[850,365],[1150,285],[1450,365],[1750,285],[2050,365],[2350,285],[2670,390],[3050,310],[3370,410]],
        "pickups": [[850,365,"bombs",1],[2350,285,"heart",4]],
        "enemies": [[520,311,"zombie"],[1120,301,"skeleton"],[1720,301,"zombie"],[2320,301,"skeleton"],[3050,326,"slime"]]
    },
    {
        "title": "EMBER FOUNDRY",
        "platforms": [[0,500,620,80],[260,405,170,22],[560,350,160,22],[850,425,170,22],[1130,330,170,22],[1430,390,170,22],[1730,300,170,22],[2040,410,180,22],[2350,335,180,22],[2660,450,500,80],[3020,365,180,22],[3350,450,650,80]],
        "goal": [3630,400],
        "coins": [[290,365],[590,310],[880,380],[1160,290],[1460,350],[1760,260],[2070,370],[2380,295],[2700,410],[3050,325],[3390,410]],
        "pickups": [[1160,290,"arrows",5],[2700,410,"heart",4]],
        "enemies": [[560,326,"slime"],[1130,306,"skeleton"],[1730,276,"zombie"],[2350,311,"skeleton"],[3020,341,"zombie"]]
    },
    {
        "title": "SKY BRIDGES",
        "platforms": [[0,500,520,80],[210,395,150,22],[470,310,150,22],[750,230,150,22],[1040,315,150,22],[1330,405,170,22],[1640,320,160,22],[1940,235,160,22],[2240,320,160,22],[2540,410,190,22],[2840,330,170,22],[3150,450,650,80]],
        "goal": [3430,400],
        "coins": [[240,355],[500,270],[780,190],[1070,275],[1360,365],[1670,280],[1970,195],[2270,280],[2570,370],[2870,290],[3200,410]],
        "pickups": [[780,190,"heart",4],[1970,195,"bombs",1]],
        "enemies": [[470,286,"slime"],[1040,291,"skeleton"],[1640,296,"zombie"],[2240,296,"skeleton"],[2840,306,"slime"]]
    },
    {
        "title": "FROSTBOUND PASS",
        "platforms": [[0,500,700,80],[280,400,170,22],[590,325,170,22],[900,405,170,22],[1210,315,170,22],[1520,400,170,22],[1830,315,170,22],[2140,405,170,22],[2450,325,170,22],[2760,440,520,80],[3130,350,180,22],[3460,450,650,80]],
        "goal": [3740,400],
        "coins": [[310,360],[620,285],[930,365],[1240,275],[1550,360],[1860,275],[2170,365],[2480,285],[2800,400],[3160,310],[3500,410]],
        "pickups": [[1240,275,"heart",4],[2480,285,"arrows",5]],
        "enemies": [[590,301,"zombie"],[1210,291,"skeleton"],[1830,291,"slime"],[2450,301,"skeleton"],[3130,326,"zombie"]]
    },
    {
        "title": "SUNken TEMPLE",
        "platforms": [[0,500,600,80],[230,405,160,22],[500,330,160,22],[780,415,170,22],[1080,340,160,22],[1380,425,170,22],[1680,345,160,22],[1980,425,170,22],[2280,340,160,22],[2580,430,190,22],[2880,350,180,22],[3200,450,650,80]],
        "goal": [3480,400],
        "coins": [[260,365],[530,290],[810,375],[1110,300],[1410,385],[1710,305],[2010,385],[2310,300],[2610,390],[2910,310],[3240,410]],
        "pickups": [[1110,300,"bombs",1],[2310,300,"heart",4]],
        "enemies": [[500,306,"slime"],[1080,316,"zombie"],[1680,321,"skeleton"],[2280,316,"zombie"],[2880,326,"skeleton"]]
    }

]

func _ready() -> void:
    _load_preferences()
    _create_hud()
    _create_main_menu()
    print("PIXELQUEST_BOOT_OK | menu_ready | children=", get_child_count())

func _load_preferences() -> void:
    var config := ConfigFile.new()
    if config.load("user://pixelquest.cfg") == OK:
        vibration_enabled = bool(config.get_value("settings", "vibration", true))
        best_score = int(config.get_value("records", "best_score", 0))

func _save_preferences() -> void:
    var config := ConfigFile.new()
    config.set_value("settings", "vibration", vibration_enabled)
    config.set_value("records", "best_score", best_score)
    config.save("user://pixelquest.cfg")

func _create_main_menu() -> void:
    menu_layer = CanvasLayer.new()
    menu_layer.layer = 20
    menu_layer.process_mode = Node.PROCESS_MODE_ALWAYS
    add_child(menu_layer)
    menu_root = Control.new()
    menu_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    menu_layer.add_child(menu_root)
    _show_main_menu()

func _clear_menu() -> void:
    for child in menu_root.get_children():
        child.queue_free()

func _menu_panel(title_text: String) -> VBoxContainer:
    _clear_menu()
    var shade := ColorRect.new()
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.color = Color("#172638")
    menu_root.add_child(shade)

    # Layered voxel hills and blocky trees give the menu the same world language.
    for i in range(13):
        var block := ColorRect.new()
        var block_width := 92.0 + float((i * 37) % 65)
        var block_height := 54.0 + float((i * 19) % 70)
        block.position = Vector2(float(i) * 86.0 - 20.0, 540.0 - block_height)
        block.size = Vector2(block_width, block_height)
        block.color = Color("#294b43") if i % 2 == 0 else Color("#345b4a")
        block.mouse_filter = Control.MOUSE_FILTER_IGNORE
        menu_root.add_child(block)
        var grass := ColorRect.new()
        grass.position = block.position + Vector2(0, 0)
        grass.size = Vector2(block_width, 10)
        grass.color = Color("#79a84e")
        grass.mouse_filter = Control.MOUSE_FILTER_IGNORE
        menu_root.add_child(grass)

    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    menu_root.add_child(center)
    var panel := PanelContainer.new()
    panel.custom_minimum_size = Vector2(480, 410)
    var panel_style := StyleBoxFlat.new()
    panel_style.bg_color = Color("#263b4b")
    panel_style.border_color = Color("#101b29")
    panel_style.set_border_width_all(5)
    panel_style.set_corner_radius_all(2)
    panel_style.shadow_color = Color(0, 0, 0, 0.48)
    panel_style.shadow_size = 12
    panel_style.content_margin_left = 28
    panel_style.content_margin_right = 28
    panel_style.content_margin_top = 22
    panel_style.content_margin_bottom = 22
    panel.add_theme_stylebox_override("panel", panel_style)
    center.add_child(panel)
    var column := VBoxContainer.new()
    column.alignment = BoxContainer.ALIGNMENT_CENTER
    column.add_theme_constant_override("separation", 14)
    panel.add_child(column)
    var title := _make_label(title_text)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 38)
    title.add_theme_color_override("font_color", Color("#f8d77b"))
    title.add_theme_color_override("font_shadow_color", Color("#633d2c"))
    title.add_theme_constant_override("shadow_offset_x", 3)
    title.add_theme_constant_override("shadow_offset_y", 4)
    column.add_child(title)
    return column

func _menu_button(parent: VBoxContainer, caption: String, callback: Callable) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(360, 56)
    button.add_theme_font_size_override("font_size", 22)
    button.add_theme_color_override("font_color", Color("#fff1c8"))
    button.add_theme_color_override("font_hover_color", Color("#ffffff"))
    button.add_theme_color_override("font_pressed_color", Color("#f3d37a"))
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color("#527b45")
    normal.border_color = Color("#1b352d")
    normal.set_border_width_all(4)
    normal.set_corner_radius_all(2)
    normal.content_margin_top = 8
    normal.content_margin_bottom = 8
    var hover := normal.duplicate() as StyleBoxFlat
    hover.bg_color = Color("#6d994f")
    var pressed := normal.duplicate() as StyleBoxFlat
    pressed.bg_color = Color("#3d623c")
    button.add_theme_stylebox_override("normal", normal)
    button.add_theme_stylebox_override("hover", hover)
    button.add_theme_stylebox_override("pressed", pressed)
    button.add_theme_stylebox_override("focus", hover)
    button.pressed.connect(callback)
    parent.add_child(button)

func _show_main_menu() -> void:
    if is_instance_valid(touch_controls):
        touch_controls.call("set_controls_enabled", false)
        touch_controls.visible = false
    var column := _menu_panel("PIXEL QUEST")
    var subtitle := _make_label("ПРИКЛЮЧЕНИЕ АЛЕКСА")
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    column.add_child(subtitle)
    _menu_button(column, "ИГРАТЬ", _start_game)
    _menu_button(column, "НАСТРОЙКИ", _show_settings)
    _menu_button(column, "ТАБЛИЦА РЕКОРДОВ", _show_records)
    var best := _make_label("ЛУЧШИЙ РЕЗУЛЬТАТ: %d" % best_score)
    best.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    column.add_child(best)

func _show_settings() -> void:
    var column := _menu_panel("НАСТРОЙКИ")
    var vibration := CheckBox.new()
    vibration.text = "Вибрация при нажатии"
    vibration.button_pressed = vibration_enabled
    vibration.add_theme_font_size_override("font_size", 20)
    vibration.toggled.connect(func(value: bool):
        vibration_enabled = value
        _save_preferences()
        if is_instance_valid(touch_controls):
            touch_controls.set("vibration_enabled", value)
    )
    column.add_child(vibration)
    _menu_button(column, "НАЗАД", _show_main_menu)

func _show_records() -> void:
    var column := _menu_panel("РЕКОРДЫ")
    var record := _make_label("ЛУЧШИЙ СЧЁТ: %d\nПРОЙДЕНО МИРОВ: %d/%d" % [best_score, world_index + (1 if game_started else 0), worlds.size()])
    record.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    column.add_child(record)
    _menu_button(column, "НАЗАД", _show_main_menu)

func _start_game() -> void:
    if is_instance_valid(menu_root):
        menu_root.visible = false
    game_started = true
    if is_instance_valid(touch_controls):
        touch_controls.visible = true
        touch_controls.call("set_controls_enabled", true)
        touch_controls.set("vibration_enabled", vibration_enabled)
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
    touch_controls.set("vibration_enabled", vibration_enabled)
    touch_controls.visible = false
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
    _create_world_landmarks()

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

    var sky_palette := [
        [Color("#78b9d5"), Color("#b5d8d8"), Color("#ffe4a8")],
        [Color("#d18473"), Color("#edb18a"), Color("#ffe0a2")],
        [Color("#727da8"), Color("#a5a6c8"), Color("#e6d3c4")],
        [Color("#263d65"), Color("#526b91"), Color("#b6c8e0")],
        [Color("#bd774b"), Color("#e6a46a"), Color("#ffe0a0")],
        [Color("#397d87"), Color("#82b9ad"), Color("#d6e8c5")],
        [Color("#72558e"), Color("#b08bb5"), Color("#f0c4bd")],
        [Color("#6f8e58"), Color("#b2c58a"), Color("#e4d7a2")],
        [Color("#9a5d77"), Color("#d99a9c"), Color("#f3d0b1")],
        [Color("#526f91"), Color("#9cb8c9"), Color("#e0e9e4")]
    ]
    var palette: Array = sky_palette[mini(world_index, sky_palette.size() - 1)]
    var far_layer := ParallaxLayer.new()
    far_layer.motion_scale = Vector2(0.10, 0.10)
    parallax.add_child(far_layer)
    var far_art := Node2D.new()
    far_art.draw.connect(func():
        far_art.draw_rect(Rect2(-7000, -1300, 16000, 2400), palette[0])
        far_art.draw_rect(Rect2(-7000, 180, 16000, 850), palette[1])
        var sun_center := Vector2(690, 118)
        far_art.draw_circle(sun_center, 58, Color(palette[2], 0.10))
        far_art.draw_circle(sun_center, 43, Color(palette[2], 0.22))
        far_art.draw_circle(sun_center, 29, palette[2])
        far_art.draw_circle(sun_center + Vector2(-9, -9), 8, Color(1, 1, 1, 0.35))
        # Tiny stars / distant birds create depth without visual noise.
        for i in range(-24, 70):
            var sx := float(i) * 205.0 + float(posmod(i * 31, 83))
            var sy := 45.0 + float(posmod(i * 47, 145))
            if posmod(i, 3) == 0:
                far_art.draw_circle(Vector2(sx, sy), 1.8, Color(1, 1, 1, 0.42))
            elif posmod(i, 3) == 1:
                far_art.draw_line(Vector2(sx, sy), Vector2(sx + 8, sy - 3), Color(1, 1, 1, 0.34), 1.5)
        for i in range(-18, 35):
            var x := float(i) * 510.0
            var peak := 230.0 + float(posmod(i * 7, 4)) * 48.0
            var mountain := Color("#8297a2").lerp(palette[1], 0.42)
            far_art.draw_colored_polygon(PackedVector2Array([
                Vector2(x - 30, 510), Vector2(x + 190, peak + 40),
                Vector2(x + 280, peak), Vector2(x + 370, peak + 70),
                Vector2(x + 520, 510)
            ]), mountain)
            far_art.draw_colored_polygon(PackedVector2Array([
                Vector2(x + 230, peak + 58), Vector2(x + 280, peak),
                Vector2(x + 330, peak + 56), Vector2(x + 300, peak + 47),
                Vector2(x + 280, peak + 61)
            ]), Color("#e5e8e2", 0.72) if world_index == 3 or world_index == 9 else Color("#f5d6b0", 0.22))
    )
    far_layer.add_child(far_art)

    var mid_layer := ParallaxLayer.new()
    mid_layer.motion_scale = Vector2(0.30, 0.30)
    parallax.add_child(mid_layer)
    var mid_art := Node2D.new()
    mid_art.draw.connect(func():
        for i in range(-22, 42):
            var x := float(i) * 305.0
            var trunk := Color("#514b48") if world_index % 4 != 3 else Color("#46536d")
            var leaf: Color = world_theme_colors[mini(world_index, world_theme_colors.size() - 1)]
            # Layered tree crowns with shaded undersides and highlights.
            mid_art.draw_rect(Rect2(x + 49, 340, 26, 170), trunk)
            mid_art.draw_rect(Rect2(x + 39, 365, 46, 105), trunk.darkened(0.12))
            mid_art.draw_circle(Vector2(x + 60, 315), 66, leaf.darkened(0.24))
            mid_art.draw_circle(Vector2(x + 28, 332), 39, leaf)
            mid_art.draw_circle(Vector2(x + 89, 332), 43, leaf.lightened(0.08))
            mid_art.draw_circle(Vector2(x + 59, 275), 43, leaf.lightened(0.16))
            mid_art.draw_circle(Vector2(x + 43, 286), 11, Color(1, 1, 1, 0.12))
            mid_art.draw_circle(Vector2(x + 77, 318), 8, Color(0.04, 0.08, 0.08, 0.10))
            if world_index == 2 or world_index == 4:
                mid_art.draw_rect(Rect2(x + 8, 405, 112, 12), Color("#b68a53"))
                mid_art.draw_rect(Rect2(x + 22, 380, 16, 28), Color("#d1b078"))
                mid_art.draw_circle(Vector2(x + 28, 376), 8, Color("#f5c46b", 0.7))
            elif world_index == 3 or world_index == 9:
                mid_art.draw_colored_polygon(PackedVector2Array([
                    Vector2(x + 20, 410), Vector2(x + 55, 280), Vector2(x + 90, 410)
                ]), Color("#76c9e8", 0.58))
                mid_art.draw_line(Vector2(x + 55, 292), Vector2(x + 55, 408), Color("#e4f6ff", 0.42), 3.0)
    )
    mid_layer.add_child(mid_art)

    var near_layer := ParallaxLayer.new()
    near_layer.motion_scale = Vector2(0.62, 0.62)
    parallax.add_child(near_layer)
    var near_art := Node2D.new()
    near_art.draw.connect(func():
        for i in range(-35, 75):
            var x := float(i) * 170.0
            var grass := Color("#4d8d50") if world_index % 3 != 2 else Color("#6f789c")
            near_art.draw_rect(Rect2(x, 465, 12, 35), grass)
            near_art.draw_rect(Rect2(x + 12, 478, 10, 22), grass.lightened(0.16))
            near_art.draw_line(Vector2(x + 4, 475), Vector2(x - 5, 463), grass.lightened(0.28), 2.0)
            near_art.draw_line(Vector2(x + 16, 486), Vector2(x + 23, 474), grass.lightened(0.2), 2.0)
            if posmod(i, 7) == 0:
                near_art.draw_circle(Vector2(x + 8, 458), 3.0, Color("#f4d28b", 0.75))
            # Foreground stones, flowers and mushrooms add a handcrafted world feel.
            if posmod(i, 5) == 0:
                var stone := Color("#65747a") if world_index % 3 != 1 else Color("#8b6c62")
                near_art.draw_colored_polygon(PackedVector2Array([
                    Vector2(x + 34, 499), Vector2(x + 38, 486), Vector2(x + 49, 480),
                    Vector2(x + 62, 486), Vector2(x + 67, 499)
                ]), stone)
                near_art.draw_line(Vector2(x + 43, 489), Vector2(x + 52, 485), stone.lightened(0.32), 2.0)
            if posmod(i, 9) == 0:
                var flower_color := Color("#f3c86b") if world_index % 2 == 0 else Color("#e9a6d0")
                near_art.draw_line(Vector2(x + 95, 499), Vector2(x + 95, 482), Color("#5c9854"), 2.0)
                near_art.draw_circle(Vector2(x + 95, 480), 4.0, flower_color)
                near_art.draw_circle(Vector2(x + 91, 480), 2.0, Color("#fff0c4"))
            if posmod(i, 11) == 0:
                var cap := Color("#d96f58") if world_index % 2 == 0 else Color("#8f79c7")
                near_art.draw_rect(Rect2(x + 125, 489, 3, 10), Color("#e2d6b7"))
                near_art.draw_arc(Vector2(x + 126, 490), 8.0, PI, TAU, 12, cap, 4.0)
                near_art.draw_circle(Vector2(x + 123, 487), 1.5, Color("#fff1d2"))
    )
    near_layer.add_child(near_art)

func _create_world_landmarks() -> void:
    # Large, readable voxel silhouettes give each world its own identity.
    # They are decorative only and never participate in collision.
    var landmarks := Node2D.new()
    landmarks.name = "VoxelWorldLandmarks"
    landmarks.z_index = -1
    landmarks.draw.connect(func():
        var positions := [430.0, 980.0, 1540.0, 2110.0, 2700.0, 3260.0]
        var foliage: Color = world_theme_colors[mini(world_index, world_theme_colors.size() - 1)]
        for i in range(positions.size()):
            var x: float = positions[i]
            var base_y := 474.0 + float(posmod(i * 17 + world_index * 9, 3)) * 9.0
            if world_index == 2 or world_index == 10:
                # Ancient ruins: chipped sandstone pillars and a broken lintel.
                var stone := Color("#b8875a") if world_index == 2 else Color("#5d887d")
                landmarks.draw_rect(Rect2(x, base_y - 112, 22, 112), stone.darkened(0.12))
                landmarks.draw_rect(Rect2(x + 5, base_y - 118, 34, 12), stone.lightened(0.2))
                landmarks.draw_rect(Rect2(x + 12, base_y - 86, 5, 65), stone.lightened(0.18))
                landmarks.draw_rect(Rect2(x + 48, base_y - 91, 18, 91), stone)
                landmarks.draw_rect(Rect2(x + 43, base_y - 98, 28, 10), stone.lightened(0.18))
                landmarks.draw_rect(Rect2(x + 18, base_y - 110, 30, 8), stone.darkened(0.08))
                landmarks.draw_rect(Rect2(x + 24, base_y - 72, 4, 4), Color("#f6d58a", 0.8))
            elif world_index == 3 or world_index == 9:
                # Crystal caverns and frost pass: luminous, faceted crystal clusters.
                var crystal := Color("#75d7ec") if world_index == 3 else Color("#b9e8ff")
                landmarks.draw_colored_polygon(PackedVector2Array([
                    Vector2(x, base_y), Vector2(x + 12, base_y - 76),
                    Vector2(x + 27, base_y - 118), Vector2(x + 43, base_y - 70),
                    Vector2(x + 50, base_y)
                ]), crystal.darkened(0.12))
                landmarks.draw_colored_polygon(PackedVector2Array([
                    Vector2(x + 27, base_y - 118), Vector2(x + 27, base_y - 12),
                    Vector2(x + 12, base_y - 76)
                ]), crystal.lightened(0.2))
                landmarks.draw_colored_polygon(PackedVector2Array([
                    Vector2(x + 53, base_y), Vector2(x + 64, base_y - 48),
                    Vector2(x + 77, base_y - 78), Vector2(x + 89, base_y)
                ]), crystal.darkened(0.08))
                landmarks.draw_line(Vector2(x + 27, base_y - 103), Vector2(x + 27, base_y - 28), Color(1, 1, 1, 0.5), 2.0)
            elif world_index == 5 or world_index == 6:
                # Clockwork keep and foundry: chunky gears, pipes and warm windows.
                var metal := Color("#687d8c")
                landmarks.draw_rect(Rect2(x + 8, base_y - 96, 12, 96), metal)
                landmarks.draw_rect(Rect2(x + 2, base_y - 102, 24, 10), metal.lightened(0.2))
                landmarks.draw_circle(Vector2(x + 58, base_y - 58), 29, Color("#354c5b"))
                landmarks.draw_circle(Vector2(x + 58, base_y - 58), 18, Color("#d39a4e"))
                landmarks.draw_circle(Vector2(x + 58, base_y - 58), 8, Color("#f6d47d"))
                for tooth in range(8):
                    var angle := TAU * float(tooth) / 8.0
                    var tip := Vector2(x + 58, base_y - 58) + Vector2(cos(angle), sin(angle)) * 34.0
                    landmarks.draw_rect(Rect2(tip - Vector2(4, 4), Vector2(8, 8)), metal.lightened(0.15))
                landmarks.draw_rect(Rect2(x + 91, base_y - 42, 18, 42), Color("#a65d3e"))
                landmarks.draw_rect(Rect2(x + 95, base_y - 36, 10, 22), Color("#ffc66b"))
            elif world_index == 7:
                # Sky bridges: floating stone islands with bright pennants.
                landmarks.draw_colored_polygon(PackedVector2Array([
                    Vector2(x, base_y - 12), Vector2(x + 18, base_y - 27),
                    Vector2(x + 82, base_y - 27), Vector2(x + 100, base_y - 12),
                    Vector2(x + 84, base_y), Vector2(x + 16, base_y)
                ]), Color("#8d9d9c"))
                landmarks.draw_colored_polygon(PackedVector2Array([
                    Vector2(x + 18, base_y - 27), Vector2(x + 82, base_y - 27),
                    Vector2(x + 72, base_y - 38), Vector2(x + 29, base_y - 38)
                ]), Color("#7dbb77"))
                landmarks.draw_line(Vector2(x + 52, base_y - 38), Vector2(x + 52, base_y - 104), Color("#765b49"), 4.0)
                landmarks.draw_colored_polygon(PackedVector2Array([
                    Vector2(x + 54, base_y - 101), Vector2(x + 88, base_y - 91),
                    Vector2(x + 54, base_y - 78)
                ]), Color("#f0c66c"))
            else:
                # Bright woodland and marsh: layered cubic trees with luminous leaves.
                var trunk := Color("#76533b")
                landmarks.draw_rect(Rect2(x + 27, base_y - 78, 18, 78), trunk)
                landmarks.draw_rect(Rect2(x + 33, base_y - 71, 5, 58), trunk.lightened(0.18))
                landmarks.draw_rect(Rect2(x + 5, base_y - 91, 62, 24), foliage.darkened(0.08))
                landmarks.draw_rect(Rect2(x + 14, base_y - 112, 47, 28), foliage)
                landmarks.draw_rect(Rect2(x + 25, base_y - 130, 25, 24), foliage.lightened(0.16))
                landmarks.draw_rect(Rect2(x + 19, base_y - 102, 8, 7), Color(1, 1, 1, 0.22))
                landmarks.draw_rect(Rect2(x + 55, base_y - 84, 7, 7), foliage.darkened(0.18))
                if world_index == 4:
                    landmarks.draw_circle(Vector2(x + 35, base_y - 52), 7, Color("#8ec9a2", 0.55))
                    landmarks.draw_circle(Vector2(x + 35, base_y - 52), 3, Color("#d9f5c2", 0.8))
    )
    add_child(landmarks)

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
    var ground_colors: Array[Color] = [Color("#80533d"),Color("#80604a"),Color("#65516c"),Color("#52677b"),Color("#8b5937"),Color("#47736f"),Color("#65517f"),Color("#617345"),Color("#805064"),Color("#52677b")]
    ground.color = ground_colors[mini(world_index, ground_colors.size() - 1)]
    body.add_child(ground)

    var grass := Polygon2D.new()
    grass.polygon = PackedVector2Array([
        Vector2(-size_value.x / 2, -size_value.y / 2),
        Vector2(size_value.x / 2, -size_value.y / 2),
        Vector2(size_value.x / 2, -size_value.y / 2 + 9),
        Vector2(-size_value.x / 2, -size_value.y / 2 + 9)
    ])
    var top_colors: Array[Color] = [Color("#58a65a"),Color("#b16b4d"),Color("#8980a8"),Color("#6c9ac4"),Color("#d18a42"),Color("#5aa7a0"),Color("#a58ac7"),Color("#8baa55"),Color("#bd7892"),Color("#83a4bc")]
    grass.color = top_colors[mini(world_index, top_colors.size() - 1)]
    body.add_child(grass)
    var top_glint := Polygon2D.new()
    top_glint.polygon = PackedVector2Array([
        Vector2(-size_value.x / 2, -size_value.y / 2),
        Vector2(size_value.x / 2, -size_value.y / 2),
        Vector2(size_value.x / 2, -size_value.y / 2 + 3),
        Vector2(-size_value.x / 2, -size_value.y / 2 + 3)
    ])
    top_glint.color = Color(1.0, 0.96, 0.72, 0.38)
    body.add_child(top_glint)

    var surface_details := Node2D.new()
    surface_details.draw.connect(func():
        var block_count := int(size_value.x / 46.0)
        for block_index in range(block_count):
            var dx := -size_value.x * 0.5 + float(block_index) * 46.0 + 8.0
            var dy := 12.0 + float(posmod(block_index * 13 + int(position_value.x), 3)) * 9.0
            surface_details.draw_rect(Rect2(dx, dy, 24, 5), Color("#684735"))
            if block_index % 3 == 0:
                surface_details.draw_rect(Rect2(dx + 8, -size_value.y * 0.5 + 10, 5, 4), Color("#8bc46a"))
            if block_index % 2 == 0:
                surface_details.draw_line(Vector2(dx + 2, size_value.y * 0.5 - 8), Vector2(dx + 18, size_value.y * 0.5 - 8), Color(0.96, 0.79, 0.55, 0.16), 1.0)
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
        var follow_camera := player.get_node_or_null("FollowCamera") as Camera2D
        if is_instance_valid(follow_camera):
            follow_camera.limit_bottom = 2400
            follow_camera.position_smoothing_enabled = false
        player.play_death_animation(true)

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
        var follow_camera := player.get_node_or_null("FollowCamera") as Camera2D
        if is_instance_valid(follow_camera):
            follow_camera.limit_bottom = 620
            follow_camera.position_smoothing_enabled = true
        player.respawn()
        _on_health_changed(player.health)

func _show_game_over() -> void:
    if is_game_over:
        return
    best_score = maxi(best_score, score)
    _save_preferences()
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
        best_score = maxi(best_score, score)
        _save_preferences()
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
