extends Node2D

# Each touch ID owns one action. Independent fingers can hold movement,
# jump and multiple weapon buttons simultaneously.
var finger_actions: Dictionary = {}
var action_counts: Dictionary = {}
var button_size := Vector2(70.0, 64.0)
var controls_enabled := true
var vibration_enabled := true

func _ready() -> void:
    set_process_input(true)
    queue_redraw()

func _input(event: InputEvent) -> void:
    if not controls_enabled:
        return
    if event is InputEventScreenTouch:
        if event.pressed:
            var pressed_action := _action_at(event.position)
            if pressed_action != "" and vibration_enabled:
                Input.vibrate_handheld(55, 0.85)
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
    var left_y := viewport_size.y - 78.0
    var right_x := viewport_size.x - 150.0
    var right_y := viewport_size.y - 112.0
    var centers := {
        "move_left": Vector2(82.0, left_y),
        "move_right": Vector2(208.0, left_y),
        "jump": Vector2(right_x, right_y - 78.0),
        "attack": Vector2(right_x - 78.0, right_y),
        "shoot": Vector2(right_x + 78.0, right_y),
        "throw_bomb": Vector2(right_x, right_y + 78.0)
    }
    for action_name in centers:
        var rect := Rect2(centers[action_name] - button_size * 0.5, button_size)
        if rect.has_point(point):
            return action_name
    return ""

func _draw() -> void:
    var viewport_size := get_viewport_rect().size
    var left_y := viewport_size.y - 78.0
    var right_x := viewport_size.x - 150.0
    var right_y := viewport_size.y - 112.0
    _draw_button(Vector2(82.0, left_y), "◀")
    _draw_button(Vector2(208.0, left_y), "▶")
    _draw_button(Vector2(right_x, right_y - 78.0), "↑")
    _draw_button(Vector2(right_x - 78.0, right_y), "МЕЧ")
    _draw_button(Vector2(right_x + 78.0, right_y), "ЛУК")
    _draw_button(Vector2(right_x, right_y + 78.0), "БОМБА")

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
