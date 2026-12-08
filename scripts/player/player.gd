extends CharacterBody3D

const WALK_SPEED = 5.0
const SPRINT_SPEED = 8.0
const CROUCH_SPEED = 2.5
const JUMP_VELOCITY = 4.5
const SENSITIVITY = 0.002

@onready var head = $Head
@onready var camera = $Head/Camera3D
@onready var collision = $CollisionShape3D

var mobile_controls
var gravity = 9.8
var is_crouching = false

func _ready():
    var shape = CapsuleShape3D.new()
    shape.radius = 0.4
    shape.height = 1.8
    collision.shape = shape
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event):
    if event is InputEventMouseMotion:
        if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
            rotate_y(-event.relative.x * SENSITIVITY)
            head.rotate_x(-event.relative.y * SENSITIVITY)
            head.rotation.x = clamp(head.rotation.x, -1.5, 1.5)

    if event is InputEventScreenTouch and event.pressed:
        pass

func _physics_process(delta):
    if not is_on_floor():
        velocity.y -= gravity * delta

    var jump_pressed = Input.is_key_pressed(KEY_SPACE)
    var sprint_pressed = Input.is_key_pressed(KEY_SHIFT)
    var crouch_pressed = Input.is_key_pressed(KEY_CTRL)

    var input_dir = Vector2(
        Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
        Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
    )

    if mobile_controls:
        input_dir += mobile_controls.move_vector
        jump_pressed = jump_pressed or mobile_controls.jump_pressed
        sprint_pressed = sprint_pressed or mobile_controls.sprint_pressed
        crouch_pressed = mobile_controls.crouch_pressed

    input_dir = input_dir.limit_length(1.0)

    var speed = WALK_SPEED

    if sprint_pressed and not crouch_pressed:
        speed = SPRINT_SPEED

    if crouch_pressed:
        speed = CROUCH_SPEED

    var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

    if direction:
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
    else:
        velocity.x = move_toward(velocity.x, 0, speed * 5 * delta)
        velocity.z = move_toward(velocity.z, 0, speed * 5 * delta)

    if jump_pressed and is_on_floor() and not crouch_pressed:
        velocity.y = JUMP_VELOCITY

    move_and_slide()
