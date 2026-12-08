extends Node3D

signal ammo_changed(current: int, reserve: int)

@export var damage: float = 25.0
@export var fire_rate: float = 0.12
@export var magazine_size: int = 30
@export var reserve_ammo: int = 120
@export var reload_time: float = 2.0
@export var range: float = 150.0

var current_ammo: int
var can_fire := true
var is_reloading := false

@onready var camera: Camera3D = get_viewport().get_camera_3d()

func _ready() -> void:
    current_ammo = magazine_size
    update_ammo()

func shoot() -> void:
    if not can_fire or is_reloading:
        return

    if current_ammo <= 0:
        reload_weapon()
        return

    current_ammo -= 1
    can_fire = false

    fire_ray()
    update_ammo()

    await get_tree().create_timer(fire_rate).timeout
    can_fire = true

func fire_ray() -> void:
    if camera == null:
        return

    var origin := camera.global_position
    var direction := -camera.global_transform.basis.z

    var query := PhysicsRayQueryParameters3D.create(
        origin,
        origin + direction * range
    )

    query.exclude = [get_parent().get_rid()]

    var result := get_world_3d().direct_space_state.intersect_ray(query)

    if result:
        var target = result.collider

        if target.has_method("take_damage"):
            target.take_damage(damage)

func reload_weapon() -> void:
    if is_reloading:
        return

    if current_ammo >= magazine_size or reserve_ammo <= 0:
        return

    is_reloading = true

    await get_tree().create_timer(reload_time).timeout

    var needed := magazine_size - current_ammo
    var amount := mini(needed, reserve_ammo)

    current_ammo += amount
    reserve_ammo -= amount

    is_reloading = false
    update_ammo()

func update_ammo() -> void:
    ammo_changed.emit(current_ammo, reserve_ammo)
