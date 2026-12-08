
extends Node3D

const PLAYER_SCENE = preload("res://scenes/player.tscn")

var player: CharacterBody3D
var mobile_controls: Control

func _ready() -> void:
    create_world()
    create_player()
    create_controls()

    player.mobile_controls = mobile_controls

func create_world() -> void:
    # Земля
    var ground := StaticBody3D.new()
    ground.name = "Ground"
    add_child(ground)

    var ground_mesh := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(150, 150)
    ground_mesh.mesh = plane
    ground.add_child(ground_mesh)

    var ground_material := StandardMaterial3D.new()
    ground_material.albedo_color = Color(0.25, 0.28, 0.25)
    ground_mesh.material_override = ground_material

    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(150, 0.2, 150)
    collision.shape = shape
    collision.position.y = -0.1
    ground.add_child(collision)

    # Освещение
    var sunlight := DirectionalLight3D.new()
    sunlight.name = "Sun"
    sunlight.rotation_degrees = Vector3(-50, -30, 0)
    sunlight.light_energy = 1.2
    add_child(sunlight)

    # Небо
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY

    var sky := Sky.new()
    sky.sky_material = ProceduralSkyMaterial.new()
    environment.sky = sky

    var world_environment := WorldEnvironment.new()
    world_environment.environment = environment
    add_child(world_environment)

func create_player() -> void:
    player = PLAYER_SCENE.instantiate()
    player.name = "Player"
    player.position = Vector3(0, 1, 0)
    add_child(player)

func create_controls() -> void:
    mobile_controls = Control.new()
    mobile_controls.name = "MobileControls"

    mobile_controls.set_script(
        load("res://scripts/ui/mobile_controls.gd")
    )

    mobile_controls.set_anchors_and_offsets_preset(
        Control.PRESET_FULL_RECT
    )

    mobile_controls.mouse_filter = Control.MOUSE_FILTER_IGNORE

    add_child(mobile_controls)
