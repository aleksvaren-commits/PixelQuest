extends Node2D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const COIN_SCRIPT = preload("res://scripts/pickup.gd")
const ENEMY_SCRIPT = preload("res://scripts/enemy.gd")

var player: CharacterBody2D
var hud: CanvasLayer
var score := 0
var lives := 3
var level_index := 0
var paused := false
var level_width := 3000.0
var message_label: Label
var score_label: Label
var lives_label: Label
var level_label: Label
var touch_layer: CanvasLayer

var levels := [
    {
        "name": "Greenwood Trail",
        "platforms": [[0, 500, 780, 80], [250, 405, 170, 24], [500, 330, 170, 24], [740, 420, 190, 24], [1030, 350, 180, 24], [1320, 430, 210, 24], [1630, 350, 190, 24], [1940, 420, 210, 24], [2240, 340, 180, 24], [2530, 450, 470, 80]],
        "coins": [[300, 365], [550, 290], [800, 380], [1090, 310], [1380, 390], [1680, 310], [1990, 380], [2290, 300], [2640, 405], [2740, 405]],
        "enemies": [[620, 468], [1450, 398], [2050, 388]]
    },
    {
        "name": "Sunset Ruins",
        "platforms": [[0, 500, 600, 80], [180, 395, 160, 24], [430, 320, 170, 24], [700, 405, 180, 24], [980, 300, 170, 24], [1260, 390, 180, 24], [1540, 315, 180, 24], [1830, 420, 190, 24], [2130, 330, 190, 24], [2430, 430, 570, 80]],
        "coins": [[220, 355], [470, 280], [740, 365], [1020, 260], [1300, 350], [1580, 275], [1870, 380], [2170, 290], [2520, 385], [2650, 385]],
        "enemies": [[500, 288], [1350, 358], [2200, 298]]
    },
    {
        "name": "Crystal Cavern",
        "platforms": [[0, 500, 650, 80], [220, 390, 170, 24], [500, 300, 170, 24], [780, 390, 170, 24], [1060, 300, 170, 24], [1340, 390, 170, 24], [1620, 300, 170, 24], [1900, 390, 170, 24], [2180, 300, 170, 24], [2460, 430, 540, 80]],
        "coins": [[260, 350], [540, 260], [820, 350], [1100, 260], [1380, 350], [1660, 260], [1940, 350], [2220, 260], [2520, 385], [2700, 385]],
        "enemies": [[560, 268], [1400, 358], [2240, 268]]
    }
]

func _ready() -> void:
    _setup_hud()
    _load_level(0)

func _process(_delta: float) -> void:
    if player and player.global_position.y > 760:
        _lose_life()
    if Input.is_action_just_pressed("pause_game"):
        _toggle_pause()

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("pause_game"):
        _toggle_pause()

func _setup_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    var top := PanelContainer.new()
    top.position = Vector2(18, 16)
    top.add_theme_stylebox_override("panel", _panel_style(Color("#17243c"), 0.82))
    hud.add_child(top)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 26)
    top.add_child(row)
    score_label = _label("COINS  0")
    lives_label = _label("LIVES  3")
    level_label = _label("WORLD  1/3")
    row.add_child(score_label)
    row.add_child(lives_label)
    row.add_child(level_label)

    message_label = _label("PIXEL QUEST")
    message_label.add_theme_font_size_override("font_size", 22)
    message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message_label.anchor_left = 0.25
    message_label.anchor_right = 0.75
    message_label.anchor_top = 0.03
    message_label.offset_top = 42
    hud.add_child(message_label)

    _setup_touch_controls()

func _setup_touch_controls() -> void:
    touch_layer = CanvasLayer.new()
    touch_layer.layer = 2
    hud.add_child(touch_layer)

    var left := _touch_button("◀", Vector2(28, -105), Vector2(78, 70), "move_left")
    var right := _touch_button("▶", Vector2(116, -105), Vector2(78, 70), "move_right")
    var jump_btn := _touch_button("JUMP", Vector2(-118, -105), Vector2(100, 78), "jump")
    left.anchor_top = 1.0
    left.anchor_bottom = 1.0
    right.anchor_top = 1.0
    right.anchor_bottom = 1.0
    jump_btn.anchor_left = 1.0
    jump_btn.anchor_right = 1.0
    jump_btn.anchor_top = 1.0
    jump_btn.anchor_bottom = 1.0

func _touch_button(caption: String, pos: Vector2, size: Vector2, action: String) -> Button:
    var button := Button.new()
    button.text = caption
    button.position = pos
    button.size = size
    button.add_theme_font_size_override("font_size", 22)
    button.modulate = Color(1, 1, 1, 0.88)
    touch_layer.add_child(button)
    button.button_down.connect(func(): Input.action_press(action))
    button.button_up.connect(func(): Input.action_release(action))
    return button

func _label(text_value: String) -> Label:
    var label := Label.new()
    label.text = text_value
    label.add_theme_color_override("font_color", Color("#fff3d6"))
    label.add_theme_font_size_override("font_size", 18)
    return label

func _panel_style(color: Color, alpha: float) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = Color(color.r, color.g, color.b, alpha)
    style.set_corner_radius_all(8)
    style.content_margin_left = 14
    style.content_margin_right = 14
    style.content_margin_top = 8
    style.content_margin_bottom = 8
    return style

func _load_level(index: int) -> void:
    level_index = index
    for child in get_children():
        if child != hud:
            child.queue_free()
    var data: Dictionary = levels[level_index]
    level_width = 3000.0
    _make_background()
    for p in data.platforms:
        _make_platform(Vector2(p[0], p[1]), Vector2(p[2], p[3]))
    for c in data.coins:
        var coin := Area2D.new()
        coin.set_script(COIN_SCRIPT)
        coin.position = Vector2(c[0], c[1])
        add_child(coin)
        coin.collected.connect(_on_coin_collected)
    for e in data.enemies:
        var enemy := CharacterBody2D.new()
        enemy.set_script(ENEMY_SCRIPT)
        enemy.position = Vector2(e[0], e[1])
        add_child(enemy)
        enemy.player_touched.connect(_on_player_hit)
    _make_goal(Vector2(2890, 410))
    player = CharacterBody2D.new()
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector2(90, 445)
    add_child(player)
    player.died.connect(_lose_life)
    message_label.text = data.name
    score_label.text = "COINS  %d" % score
    lives_label.text = "LIVES  %d" % lives
    level_label.text = "WORLD  %d/3" % (level_index + 1)

func _make_background() -> void:
    var bg := Node2D.new()
    bg.z_index = -20
    bg.draw.connect(func():
        bg.draw_rect(Rect2(-1000, -1000, 5000, 1600), Color("#78b9d1"))
        for i in range(18):
            var x := float(i) * 210.0
            bg.draw_colored_polygon(PackedVector2Array([Vector2(x, 500), Vector2(x + 95, 220 + (i % 3) * 45), Vector2(x + 210, 500)]), Color("#548b7a"))
            bg.draw_rect(Rect2(x + 35, 430, 34, 70), Color("#355d50"))
            bg.draw_circle(Vector2(x + 50, 390), 66, Color("#39785c"))
            bg.draw_circle(Vector2(x + 5, 420), 42, Color("#468966"))
    )
    add_child(bg)

func _make_platform(pos: Vector2, size: Vector2) -> void:
    var body := StaticBody2D.new()
    body.position = pos
    body.collision_layer = 1
    body.collision_mask = 1
    var shape := RectangleShape2D.new()
    shape.size = size
    var collision := CollisionShape2D.new()
    collision.shape = shape
    body.add_child(collision)
    var art := Polygon2D.new()
    art.polygon = PackedVector2Array([Vector2(-size.x/2, -size.y/2), Vector2(size.x/2, -size.y/2), Vector2(size.x/2, size.y/2), Vector2(-size.x/2, size.y/2)])
    art.color = Color("#80533d")
    body.add_child(art)
    var grass := Polygon2D.new()
    grass.polygon = PackedVector2Array([Vector2(-size.x/2, -size.y/2), Vector2(size.x/2, -size.y/2), Vector2(size.x/2, -size.y/2 + 9), Vector2(-size.x/2, -size.y/2 + 9)])
    grass.color = Color("#58a65a")
    body.add_child(grass)
    add_child(body)

func _make_goal(pos: Vector2) -> void:
    var goal := Area2D.new()
    goal.position = pos
    var shape := CircleShape2D.new()
    shape.radius = 25
    var collision := CollisionShape2D.new()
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
    score_label.text = "COINS  %d" % score

func _on_player_hit() -> void:
    if player and player.invulnerable <= 0.0:
        _lose_life()

func _lose_life() -> void:
    if not player:
        return
    if player.invulnerable > 0.0:
        return
    lives -= 1
    lives_label.text = "LIVES  %d" % lives
    if lives <= 0:
        _game_over()
    else:
        player.respawn()

func _on_goal_entered(body: Node2D) -> void:
    if body != player:
        return
    if level_index < levels.size() - 1:
        _load_level(level_index + 1)
    else:
        _victory()

func _toggle_pause() -> void:
    paused = not paused
    get_tree().paused = paused
    message_label.text = "PAUSED — press ESC / BACK" if paused else levels[level_index].name

func _game_over() -> void:
    get_tree().paused = true
    message_label.text = "GAME OVER — restart the app to try again"

func _victory() -> void:
    get_tree().paused = true
    message_label.text = "YOU WIN!  FINAL COINS: %d" % score

func _exit_tree() -> void:
    get_tree().paused = false
