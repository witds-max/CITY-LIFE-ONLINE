extends CharacterBody3D

const SPEED := 5.0
const JUMP_VELOCITY := 4.5
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var sync_timer := 0.0

func _ready() -> void:
    _build_character()
    if is_multiplayer_authority():
        var camera := Camera3D.new()
        camera.position = Vector3(0, 4.2, 7.5)
        camera.rotation_degrees = Vector3(-18, 0, 0)
        camera.current = true
        add_child(camera)

func _build_character() -> void:
    var body := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    body.mesh = capsule
    body.position.y = 0.9
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.15, 0.45, 0.9) if is_multiplayer_authority() else Color(0.9, 0.45, 0.15)
    body.material_override = mat
    add_child(body)

    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.42
    shape.height = 1.8
    collision.shape = shape
    collision.position.y = 0.9
    add_child(collision)

func _physics_process(delta: float) -> void:
    if is_multiplayer_authority():
        _move_player(delta)
        sync_timer += delta
        if sync_timer >= 0.05:
            sync_timer = 0.0
            _send_position.rpc(global_position, rotation.y)

func _move_player(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta
    if Input.is_action_just_pressed("ui_accept") and is_on_floor():
        velocity.y = JUMP_VELOCITY

    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction := Vector3(input_dir.x, 0, input_dir.y).normalized()
    if direction:
        velocity.x = direction.x * SPEED
        velocity.z = direction.z * SPEED
        rotation.y = atan2(-direction.x, -direction.z)
    else:
        velocity.x = move_toward(velocity.x, 0, SPEED)
        velocity.z = move_toward(velocity.z, 0, SPEED)
    move_and_slide()

@rpc("authority", "unreliable")
func _send_position(pos: Vector3, rot_y: float) -> void:
    if not is_multiplayer_authority():
        global_position = global_position.lerp(pos, 0.65)
        rotation.y = rot_y
