
extends Control

var move_vector = Vector2.ZERO
var jump_pressed = false
var sprint_pressed = false
var crouch_pressed = false

var joystick_touch = -1
var joystick_center = Vector2.ZERO
var joystick_position = Vector2.ZERO

func _ready():
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_IGNORE

func _input(event):
    if event is InputEventScreenTouch:
        if event.pressed:
            var pos = event.position
            var screen = get_viewport_rect().size

            if pos.x < screen.x * 0.45 and pos.y > screen.y * 0.45:
                if joystick_touch == -1:
                    joystick_touch = event.index
                    joystick_center = pos
                    joystick_position = pos

            elif pos.x > screen.x * 0.78:
                if pos.y > screen.y * 0.78:
                    jump_pressed = true
                elif pos.y > screen.y * 0.55:
                    sprint_pressed = true
                else:
                    crouch_pressed = true
        else:
            if event.index == joystick_touch:
                joystick_touch = -1
                move_vector = Vector2.ZERO
            jump_pressed = false
            sprint_pressed = false
            crouch_pressed = false

    if event is InputEventScreenDrag:
        if event.index == joystick_touch:
            var offset = event.position - joystick_center
            move_vector = offset.limit_length(65.0) / 65.0
            move_vector.y = -move_vector.y

func _draw():
    var screen = get_viewport_rect().size

    var center = Vector2(115, screen.y - 120)

    draw_circle(center, 75, Color(0.15, 0.2, 0.25, 0.45))
    draw_circle(center + Vector2(move_vector.x, -move_vector.y) * 55, 30, Color(0.8, 0.85, 0.9, 0.65))

    draw_circle(Vector2(screen.x - 75, screen.y - 100), 38, Color(0.2, 0.65, 0.9, 0.7))
    draw_string(ThemeDB.fallback_font, Vector2(screen.x - 91, screen.y - 94), "JUMP")

    draw_circle(Vector2(screen.x - 75, screen.y - 220), 38, Color(0.9, 0.6, 0.1, 0.7))
    draw_string(ThemeDB.fallback_font, Vector2(screen.x - 98, screen.y - 214), "SPRINT")

    draw_circle(Vector2(screen.x - 75, screen.y - 340), 38, Color(0.4, 0.5, 0.6, 0.7))
    draw_string(ThemeDB.fallback_font, Vector2(screen.x - 101, screen.y - 334), "CROUCH")
