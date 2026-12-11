extends Spatial

var player
var camera
var qi = 0
var stones = 20
var realm_index = 0
var realm_names = ["Phàm Nhân", "Luyện Khí", "Trúc Cơ", "Kim Đan", "Nguyên Anh", "Hóa Thần", "Luyện Hư", "Hợp Thể", "Đại Thừa", "Độ Kiếp", "Chân Tiên"]
var realm_needs = [100, 100, 250, 500, 900, 1500, 2400, 3600, 5200, 7500, 11000]
var hud_label
var message_label
var move_dir = Vector2.ZERO
var touch_move = Vector3.ZERO
var camera_yaw = 0.0

func _ready():
    _build_world()
    _build_player()
    _build_ui()
    _refresh_hud()

func _material(color):
    var m = SpatialMaterial.new()
    m.albedo_color = color
    m.roughness = 0.9
    return m

func _add_box(parent, size, pos, color):
    var mesh = CubeMesh.new()
    mesh.size = size
    var node = MeshInstance.new()
    node.mesh = mesh
    node.material_override = _material(color)
    node.translation = pos
    parent.add_child(node)
    return node

func _add_tree(pos):
    var trunk = MeshInstance.new()
    var tm = CylinderMesh.new()
    tm.top_radius = 0.16
    tm.bottom_radius = 0.25
    tm.height = 2.0
    trunk.mesh = tm
    trunk.material_override = _material(Color(0.29, 0.20, 0.15))
    trunk.translation = pos + Vector3(0, 1, 0)
    add_child(trunk)
    var crown = MeshInstance.new()
    var cm = ConeMesh.new()
    cm.radius = 1.15
    cm.height = 3.0
    crown.mesh = cm
    crown.material_override = _material(Color(0.12, 0.29, 0.20))
    crown.translation = pos + Vector3(0, 3.2, 0)
    add_child(crown)

func _build_world():
    VisualServer.set_default_clear_color(Color(0.48, 0.65, 0.73))
    var env = WorldEnvironment.new()
    var environment = Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color(0.48, 0.65, 0.73)
    environment.ambient_light_color = Color(0.68, 0.73, 0.78)
    environment.ambient_light_energy = 0.8
    env.environment = environment
    add_child(env)

    var sun = DirectionalLight.new()
    sun.rotation_degrees = Vector3(-55, -30, 0)
    sun.light_energy = 1.25
    add_child(sun)

    var ground = MeshInstance.new()
    var plane = PlaneMesh.new()
    plane.size = Vector2(100, 100)
    ground.mesh = plane
    ground.material_override = _material(Color(0.20, 0.34, 0.24))
    add_child(ground)

    for i in range(12):
        var mountain = MeshInstance.new()
        var cone = ConeMesh.new()
        cone.radius = 4.0 + float(i % 3)
        cone.height = 8.0 + float(i % 4)
        mountain.mesh = cone
        mountain.material_override = _material(Color(0.28, 0.37, 0.40))
        mountain.translation = Vector3(float(i % 6) * 10.0 - 25.0, cone.height * 0.5, -18.0 - float(i / 6) * 12.0)
        add_child(mountain)

    for i in range(26):
        var x = float((i * 17) % 53) - 26.0
        var z = float((i * 23) % 57) - 28.0
        if abs(x + 7.0) < 7.0 and z < -6.0:
            continue
        _add_tree(Vector3(x, 0, z))

    # Sect temple: platform and three golden roofs.
    _add_box(self, Vector3(9, 0.6, 8), Vector3(-7, 0.4, -10), Color(0.34, 0.24, 0.19))
    for tier in range(3):
        var roof = MeshInstance.new()
        var pyramid = PrismMesh.new()
        pyramid.size = Vector3(7.0 - tier * 1.5, 1.5, 6.0 - tier * 1.2)
        roof.mesh = pyramid
        roof.material_override = _material(Color(0.70, 0.50, 0.23))
        roof.translation = Vector3(-7, 1.5 + tier * 1.5, -10)
        add_child(roof)

    var water = MeshInstance.new()
    var water_mesh = PlaneMesh.new()
    water_mesh.size = Vector2(6, 65)
    water.mesh = water_mesh
    water.material_override = _material(Color(0.16, 0.42, 0.49))
    water.rotation_degrees = Vector3(-90, 0, 10)
    water.translation = Vector3(13, 0.04, -3)
    add_child(water)

func _build_player():
    player = Spatial.new()
    player.translation = Vector3(0, 0, 3)
    add_child(player)

    var robe = MeshInstance.new()
    var body_mesh = CylinderMesh.new()
    body_mesh.top_radius = 0.38
    body_mesh.bottom_radius = 0.58
    body_mesh.height = 1.25
    robe.mesh = body_mesh
    robe.material_override = _material(Color(0.40, 0.27, 0.53))
    robe.translation.y = 1.05
    player.add_child(robe)

    var head = MeshInstance.new()
    var sphere = SphereMesh.new()
    sphere.radius = 0.34
    sphere.height = 0.68
    head.mesh = sphere
    head.material_override = _material(Color(0.88, 0.69, 0.54))
    head.translation.y = 2.0
    player.add_child(head)

    var hair = MeshInstance.new()
    var hair_mesh = SphereMesh.new()
    hair_mesh.radius = 0.36
    hair_mesh.height = 0.38
    hair.mesh = hair_mesh
    hair.material_override = _material(Color(0.10, 0.09, 0.14))
    hair.translation.y = 2.24
    player.add_child(hair)

    camera = Camera.new()
    camera.current = true
    camera.fov = 62
    add_child(camera)
    camera.translation = Vector3(0, 5, 9)
    camera.look_at(player.translation + Vector3(0, 1, 0), Vector3.UP)

func _build_ui():
    var layer = CanvasLayer.new()
    add_child(layer)
    var panel = Panel.new()
    panel.rect_position = Vector2(12, 12)
    panel.rect_size = Vector2(360, 110)
    layer.add_child(panel)
    hud_label = Label.new()
    hud_label.rect_position = Vector2(12, 8)
    hud_label.rect_size = Vector2(330, 70)
    panel.add_child(hud_label)

    var cultivate = Button.new()
    cultivate.text = "Tu luyện +15"
    cultivate.rect_position = Vector2(12, 130)
    cultivate.rect_size = Vector2(140, 48)
    cultivate.connect("pressed", self, "_on_cultivate")
    layer.add_child(cultivate)

    var breakthrough = Button.new()
    breakthrough.text = "Đột phá"
    breakthrough.rect_position = Vector2(162, 130)
    breakthrough.rect_size = Vector2(120, 48)
    breakthrough.connect("pressed", self, "_on_breakthrough")
    layer.add_child(breakthrough)

    message_label = Label.new()
    message_label.rect_position = Vector2(12, 188)
    message_label.rect_size = Vector2(500, 40)
    layer.add_child(message_label)

    var help = Label.new()
    help.text = "WASD / phím mũi tên hoặc cụm nút: di chuyển · Q/E: xoay camera"
    help.rect_position = Vector2(12, 238)
    help.rect_size = Vector2(650, 32)
    layer.add_child(help)

    # On-screen directional controls for touch devices.
    _add_move_button(layer, "↑", Vector2(92, 560), Vector3(0, 0, -1))
    _add_move_button(layer, "↓", Vector2(92, 650), Vector3(0, 0, 1))
    _add_move_button(layer, "←", Vector2(8, 605), Vector3(-1, 0, 0))
    _add_move_button(layer, "→", Vector2(176, 605), Vector3(1, 0, 0))

func _add_move_button(layer, caption, position, direction):
    var button = Button.new()
    button.text = caption
    button.rect_position = position
    button.rect_size = Vector2(76, 76)
    button.focus_mode = Control.FOCUS_NONE
    button.connect("button_down", self, "_touch_move_start", [direction])
    button.connect("button_up", self, "_touch_move_stop", [direction])
    layer.add_child(button)

func _touch_move_start(direction):
    touch_move += direction

func _touch_move_stop(direction):
    touch_move -= direction

func _refresh_hud():
    if hud_label:
        hud_label.text = "TOBBI TIÊN ĐẠO 3D\nCảnh giới: %s\nTu vi: %d / %d    Linh thạch: %d" % [realm_names[realm_index], qi, realm_needs[realm_index], stones]

func _on_cultivate():
    qi += 15
    message_label.text = "Linh khí hội tụ: +15 tu vi."
    _refresh_hud()

func _on_breakthrough():
    var need = 30 if realm_index == 0 else realm_needs[realm_index]
    if realm_index >= realm_names.size() - 1:
        message_label.text = "Đã đạt cảnh giới cao nhất của bản thử nghiệm."
    elif qi >= need:
        qi -= need
        realm_index += 1
        stones += 20
        message_label.text = "Đột phá thành công: %s!" % realm_names[realm_index]
    else:
        message_label.text = "Tu vi chưa đủ để đột phá."
    _refresh_hud()

func _unhandled_input(event):
    if event is InputEventKey and event.pressed and not event.echo:
        if event.scancode == KEY_Q:
            camera_yaw -= 0.18
        elif event.scancode == KEY_E:
            camera_yaw += 0.18

func _process(delta):
    var direction = touch_move
    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
        direction.z -= 1
    if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
        direction.z += 1
    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
        direction.x -= 1
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
        direction.x += 1
    if direction.length() > 0:
        direction = direction.normalized()
        var basis = Basis(Vector3.UP, camera_yaw)
        direction = basis.xform(direction)
        player.translation += direction * 4.0 * delta
        player.rotation.y = atan2(direction.x, direction.z)
    var target = player.translation + Vector3(0, 1.0, 0)
    var offset = Basis(Vector3.UP, camera_yaw).xform(Vector3(0, 5.0, 9.0))
    camera.translation = target + offset
    camera.look_at(target, Vector3.UP)
