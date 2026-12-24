extends Node2D

# Each touch ID owns one action. Independent fingers can hold movement,
# jump and multiple weapon buttons simultaneously.
var finger_actions: Dictionary = {}
var action_counts: Dictionary = {}
var button_size := Vector2(78.0, 68.0)
var controls_enabled := true

func _ready() -> void:
    set_process_input(true)
    queue_redraw()

func _input(event: InputEvent) -> void:
    if not controls_enabled:
        return
    if event is InputEventScreenTouch:
        if event.pressed:
            var pressed_action := _action_at(event.position)
            if pressed_action != "":
                Input.vibrate_handheld(24)
            _update_finger(event.index, event.position)
        else:
            _release_finger(event.index)
    elif event is InputEventScreenDrag:
        _update_finger(event.index, event.position)

func _update_finger(index: int, point: Vector2) -> void:
    var next_action := _action_at(point)
    var previous_action: String = finger_actions.get(index, "")
    if previous_action == next_action:
        return
    if previous_action != "":
        _remove_action(previous_action)
    if next_action != "":
        finger_actions[index] = next_action
        _add_action(next_action)
    else:
        finger_actions.erase(index)

func _release_finger(index: int) -> void:
    var previous_action: String = finger_actions.get(index, "")
    if previous_action != "":
        _remove_action(previous_action)
    finger_actions.erase(index)

func _add_action(action_name: String) -> void:
    var count: int = action_counts.get(action_name, 0)
    action_counts[action_name] = count + 1
    if count == 0:
        Input.action_press(action_name)

func _remove_action(action_name: String) -> void:
    var count: int = action_counts.get(action_name, 0)
    if count <= 1:
        action_counts.erase(action_name)
        Input.action_release(action_name)
    else:
        action_counts[action_name] = count - 1

func _action_at(point: Vector2) -> String:
    var viewport_size := get_viewport_rect().size
    var y := viewport_size.y - 66.0
    var centers := {
        "move_left": Vector2(68.0, y),
        "move_right": Vector2(158.0, y),
        "jump": Vector2(viewport_size.x - 300.0, y),
        "attack": Vector2(viewport_size.x - 216.0, y),
        "shoot": Vector2(viewport_size.x - 132.0, y),
        "throw_bomb": Vector2(viewport_size.x - 48.0, y)
    }
    for action_name in centers:
        var rect := Rect2(centers[action_name] - button_size * 0.5, button_size)
        if rect.has_point(point):
            return action_name
    return ""

func _draw() -> void:
    var viewport_size := get_viewport_rect().size
    var y := viewport_size.y - 66.0
    _draw_button(Vector2(68.0, y), "◀")
    _draw_button(Vector2(158.0, y), "▶")
    _draw_button(Vector2(viewport_size.x - 300.0, y), "ПРЫЖОК")
    _draw_button(Vector2(viewport_size.x - 216.0, y), "МЕЧ")
    _draw_button(Vector2(viewport_size.x - 132.0, y), "ЛУК")
    _draw_button(Vector2(viewport_size.x - 48.0, y), "БОМБА")

func _draw_button(center: Vector2, caption: String) -> void:
    var rect := Rect2(center - button_size * 0.5, button_size)
    draw_rect(rect, Color(0.055, 0.09, 0.15, 0.76), true)
    draw_rect(rect, Color(0.88, 0.91, 0.96, 0.88), false, 2.0)
    var font := ThemeDB.fallback_font
    var font_size := 17 if caption.length() > 3 else 22
    draw_string(font, Vector2(rect.position.x, center.y + float(font_size) * 0.35),
        caption, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, font_size, Color.WHITE)

func set_controls_enabled(value: bool) -> void:
    controls_enabled = value
    if not controls_enabled:
        release_all_touches()

func release_all_touches() -> void:
    for action_name in action_counts:
        Input.action_release(action_name)
    action_counts.clear()
    finger_actions.clear()

func _exit_tree() -> void:
    release_all_touches()
