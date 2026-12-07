extends Node3D

const PLAYER_SCENE := preload("res://scenes/Player.tscn")
const PORT := 2456
const MAX_PLAYERS := 50

var players: Dictionary = {}
var status_label: Label
var name_input: LineEdit

func _ready() -> void:
    _make_world()
    _make_ui()
    multiplayer.peer_connected.connect(_on_peer_connected)
    multiplayer.peer_disconnected.connect(_on_peer_disconnected)
    _spawn_player(1)

func _make_world() -> void:
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-55, -25, 0)
    sun.light_energy = 1.1
    add_child(sun)

    var ground := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(180, 180)
    ground.mesh = plane
    var ground_mat := StandardMaterial3D.new()
    ground_mat.albedo_color = Color(0.20, 0.48, 0.27)
    ground_mat.roughness = 1.0
    ground.material_override = ground_mat
    add_child(ground)

    # Simple starter road crossing the test area.
    var road := MeshInstance3D.new()
    var road_mesh := BoxMesh.new()
    road_mesh.size = Vector3(12, 0.12, 180)
    road.mesh = road_mesh
    road.position.y = 0.06
    var road_mat := StandardMaterial3D.new()
    road_mat.albedo_color = Color(0.12, 0.13, 0.15)
    road.material_override = road_mat
    add_child(road)

    for i in range(-4, 5):
        for j in range(-4, 5):
            if abs(i) < 2 and abs(j) < 2:
                continue
            _make_building(Vector3(i * 18.0, 0, j * 18.0))

func _make_building(pos: Vector3) -> void:
    var building := StaticBody3D.new()
    building.position = pos + Vector3(0, 3, 0)
    var mesh_instance := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(8, 6 + float(abs(int(pos.x + pos.z)) % 4) * 1.8, 8)
    mesh_instance.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.65, 0.68, 0.72)
    mesh_instance.material_override = mat
    building.add_child(mesh_instance)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = box.size
    collision.shape = shape
    building.add_child(collision)
    add_child(building)

func _make_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(16, 16)
    panel.custom_minimum_size = Vector2(300, 0)
    layer.add_child(panel)
    var column := VBoxContainer.new()
    panel.add_child(column)

    var logo := TextureRect.new()
    logo.texture = load("res://assets/branding/logo.png")
    logo.custom_minimum_size = Vector2(250, 210)
    logo.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
    logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    column.add_child(logo)

    var title := Label.new()
    title.text = "CITY LIFE ONLINE  |  TEST BUILD"
    column.add_child(title)

    name_input = LineEdit.new()
    name_input.placeholder_text = "Nama pemain"
    name_input.text = "Player"
    column.add_child(name_input)

    var host_button := Button.new()
    host_button.text = "BUAT SERVER (HOST)"
    host_button.pressed.connect(_host_game)
    column.add_child(host_button)

    var join_button := Button.new()
    join_button.text = "GABUNG SERVER (IP)"
    join_button.pressed.connect(_join_game)
    column.add_child(join_button)

    status_label = Label.new()
    status_label.text = "Mode lokal: 1 pemain"
    column.add_child(status_label)

    var help := Label.new()
    help.text = "Gerak: WASD / tombol panah\nHP: gunakan tombol arah di layar jika ditambahkan."
    column.add_child(help)

func _host_game() -> void:
    var peer := ENetMultiplayerPeer.new()
    var error := peer.create_server(PORT, MAX_PLAYERS)
    if error != OK:
        status_label.text = "Gagal membuat server: " + str(error)
        return
    multiplayer.multiplayer_peer = peer
    status_label.text = "Server aktif di port %d. Pemain: %d/%d" % [PORT, players.size(), MAX_PLAYERS]

func _join_game() -> void:
    var dialog := AcceptDialog.new()
    dialog.title = "Alamat server"
    dialog.dialog_text = "Masukkan IP server di kode scripts/main.gd pada fungsi _join_game()."
    add_child(dialog)
    dialog.popup_centered()

func _on_peer_connected(id: int) -> void:
    _spawn_player(id)
    _sync_new_player.rpc(id)
    status_label.text = "Pemain terhubung: %d/%d" % [players.size(), MAX_PLAYERS]

func _on_peer_disconnected(id: int) -> void:
    if players.has(id):
        players[id].queue_free()
        players.erase(id)
    status_label.text = "Pemain tersisa: %d/%d" % [players.size(), MAX_PLAYERS]

@rpc("any_peer", "call_local", "reliable")
func _sync_new_player(id: int) -> void:
    if not players.has(id):
        _spawn_player(id)

func _spawn_player(id: int) -> void:
    if players.has(id):
        return
    var player := PLAYER_SCENE.instantiate()
    player.name = "Player_%d" % id
    player.set_multiplayer_authority(id)
    add_child(player)
    players[id] = player
    if id == multiplayer.get_unique_id():
        player.position = Vector3(0, 1, 0)
    else:
        player.position = Vector3(float(id % 5) * 2.5, 1, -5)
