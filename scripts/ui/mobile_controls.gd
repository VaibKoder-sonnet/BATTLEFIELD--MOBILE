
extends Control

var move_vector = Vector2.ZERO

var jump_pressed = false
var sprint_pressed = false
var crouch_pressed = false
var shoot_pressed = false
var reload_pressed = false
var aim_pressed = false

var joystick_touch = -1
var joystick_center = Vector2.ZERO

var active_buttons = {}

func _ready():
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_IGNORE

func _input(event):
    var screen = get_viewport_rect().size

    if event is InputEventScreenTouch:
        if event.pressed:
            var pos = event.position

            if pos.x < screen.x * 0.4:
                if joystick_touch == -1:
                    joystick_touch = event.index
                    joystick_center = pos
            else:
                var button = get_button_at(pos, screen)
                if button != "":
                    active_buttons[event.index] = button
                    update_buttons()

        else:
            if event.index == joystick_touch:
                joystick_touch = -1
                move_vector = Vector2.ZERO

            active_buttons.erase(event.index)
            update_buttons()

    elif event is InputEventScreenDrag:
        if event.index == joystick_touch:
            var offset = event.position - joystick_center
            move_vector = offset.limit_length(65.0) / 65.0
            move_vector.y = -move_vector.y

    queue_redraw()

func get_button_at(pos: Vector2, screen: Vector2) -> String:
    if pos.x > screen.x * 0.82:
        if pos.y > screen.y * 0.78:
            return "jump"
        elif pos.y > screen.y * 0.60:
            return "shoot"
        elif pos.y > screen.y * 0.43:
            return "aim"
        elif pos.y > screen.y * 0.27:
            return "reload"
        else:
            return "crouch"

    if pos.x > screen.x * 0.55 and pos.y > screen.y * 0.8:
        return "sprint"

    return ""

func update_buttons():
    jump_pressed = false
    sprint_pressed = false
    crouch_pressed = false
    shoot_pressed = false
    reload_pressed = false
    aim_pressed = false

    for button in active_buttons.values():
        match button:
            "jump": jump_pressed = true
            "sprint": sprint_pressed = true
            "crouch": crouch_pressed = true
            "shoot": shoot_pressed = true
            "reload": reload_pressed = true
            "aim": aim_pressed = true

func _draw():
    var screen = get_viewport_rect().size

    var center = Vector2(115, screen.y - 120)

    draw_circle(center, 75, Color(0.15, 0.2, 0.25, 0.5))
    draw_circle(
        center + move_vector * 55,
        30,
        Color(0.8, 0.85, 0.9, 0.7)
    )

    draw_button(Vector2(screen.x - 75, screen.y - 90), "JUMP")
    draw_button(Vector2(screen.x - 75, screen.y - 180), "FIRE")
    draw_button(Vector2(screen.x - 75, screen.y - 270), "AIM")
    draw_button(Vector2(screen.x - 75, screen.y - 360), "RELOAD")

func draw_button(pos: Vector2, label: String):
    draw_circle(pos, 36, Color(0.15, 0.45, 0.7, 0.75))
    draw_string(
        ThemeDB.fallback_font,
        pos + Vector2(-25, 5),
        label,
        HORIZONTAL_ALIGNMENT_CENTER,
        55,
        12
    )
