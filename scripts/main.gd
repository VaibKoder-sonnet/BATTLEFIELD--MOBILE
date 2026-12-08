
extends Node3D

var player: CharacterBody3D

func _ready():
    create_world()
    create_player()

func create_world():
    var ground = StaticBody3D.new()
    ground.name = "Ground"
    add_child(ground)

    var mesh = MeshInstance3D.new()
    var plane = PlaneMesh.new()
    plane.size = Vector2(150, 150)
    mesh.mesh = plane
    ground.add_child(mesh)

    var collision = CollisionShape3D.new()
    var shape = BoxShape3D.new()
    shape.size = Vector3(150, 0.2, 150)
    collision.shape = shape
    collision.position.y = -0.1
    ground.add_child(collision)

    var light = DirectionalLight3D.new()
    light.rotation_degrees = Vector3(-50, -30, 0)
    light.light_energy = 1.2
    add_child(light)

    var environment = WorldEnvironment.new()
    var env = Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.sky.sky_material = ProceduralSkyMaterial.new()
    environment.environment = env
    add_child(environment)

func create_player():
    player = CharacterBody3D.new()
    player.name = "Player"
    player.position = Vector3(0, 2, 0)
    add_child(player)
