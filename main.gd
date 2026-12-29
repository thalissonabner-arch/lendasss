extends Node3D

const CAR_SCRIPT = preload("res://scripts/car_controller.gd")
const STEERING_PAD_SCRIPT = preload("res://scripts/steering_pad.gd")
var car: RigidBody3D
var camera: Camera3D
var hud: CanvasLayer
var speed_label: Label
var rpm_label: Label
var gear_label: Label
var mode_button: Button
var steering_mode := "buttons"
var gas := false
var brake := false
var left := false
var right := false
var wheel_value := 0.0

func _ready() -> void:
    Engine.max_fps = 60
    _make_environment()
    _make_terrain_and_track()
    _make_roadside_props()
    _make_car()
    _make_camera()
    _make_hud()

func _process(_delta: float) -> void:
    if not is_instance_valid(car):
        return
    var steer := 0.0
    if steering_mode == "wheel":
        steer = wheel_value
    else:
        steer = float(right) - float(left)
    car.set_drive_input(float(gas), float(brake), steer)
    var speed_kmh: int = round(car.linear_velocity.length() * 3.6)
    speed_label.text = "%03d km/h" % speed_kmh
    rpm_label.text = "RPM %04d" % car.get_rpm()
    gear_label.text = str(car.get_gear())

func _make_environment() -> void:
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.sky.sky_material = ProceduralSkyMaterial.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.62, 0.68, 0.78)
    env.ambient_light_energy = 0.65
    world.environment = env
    add_child(world)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 1.25
    sun.shadow_enabled = true
    add_child(sun)

func _mat(color: Color, roughness := 0.8, metallic := 0.0) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = roughness
    m.metallic = metallic
    return m

func _box(parent: Node3D, name: String, pos: Vector3, size: Vector3, material: Material, collision := false) -> Node3D:
    var mesh_node := MeshInstance3D.new()
    mesh_node.name = name
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_node.mesh = mesh
    mesh_node.position = pos
    mesh_node.material_override = material
    parent.add_child(mesh_node)
    if collision and parent is StaticBody3D:
        var shape := CollisionShape3D.new()
        var box_shape := BoxShape3D.new()
        box_shape.size = size
        shape.shape = box_shape
        shape.position = pos
        parent.add_child(shape)
    return mesh_node

func _static_box(name: String, pos: Vector3, size: Vector3, material: Material) -> void:
    var body := StaticBody3D.new()
    body.name = name
    body.position = pos
    add_child(body)
    _box(body, name + "Mesh", Vector3.ZERO, size, material, true)

func _make_terrain_and_track() -> void:
    var grass := _mat(Color(0.18, 0.31, 0.19))
    var asphalt := _mat(Color(0.095, 0.105, 0.12), 0.95)
    var barrier := _mat(Color(0.72, 0.75, 0.78), 0.55, 0.35)
    _static_box("Terrain", Vector3(0, -0.7, 0), Vector3(240, 1, 240), grass)
    # Wide, simple closed test loop with long straights and square corners.
    _static_box("RoadNorth", Vector3(0, -0.08, 30), Vector3(12, 0.22, 68), asphalt)
    _static_box("RoadSouth", Vector3(0, -0.08, -30), Vector3(12, 0.22, 68), asphalt)
    _static_box("RoadEast", Vector3(48, -0.08, 0), Vector3(68, 0.22, 12), asphalt)
    _static_box("RoadWest", Vector3(-48, -0.08, 0), Vector3(68, 0.22, 12), asphalt)
    for z in [-4.0, 4.0]:
        _static_box("NorthGuardrail", Vector3(0, 0.25, 30 + z), Vector3(72, 0.65, 0.25), barrier)
        _static_box("SouthGuardrail", Vector3(0, 0.25, -30 + z), Vector3(72, 0.65, 0.25), barrier)
    for x in [-4.0, 4.0]:
        _static_box("EastGuardrail", Vector3(48 + x, 0.25, 0), Vector3(0.25, 0.65, 72), barrier)
        _static_box("WestGuardrail", Vector3(-48 + x, 0.25, 0), Vector3(0.25, 0.65, 72), barrier)

func _make_roadside_props() -> void:
    var trunk_mat := _mat(Color(0.22, 0.13, 0.08))
    var leaf_mat := _mat(Color(0.10, 0.25, 0.13))
    for i in range(32):
        var z := -54.0 + float(i) * 3.5
        for side in [-1.0, 1.0]:
            var x := side * (10.0 + float(i % 3) * 2.0)
            var trunk := MeshInstance3D.new()
            var trunk_mesh := CylinderMesh.new()
            trunk_mesh.top_radius = 0.18
            trunk_mesh.bottom_radius = 0.28
            trunk_mesh.height = 2.2
            trunk.mesh = trunk_mesh
            trunk.position = Vector3(x, 1.1, z)
            trunk.material_override = trunk_mat
            add_child(trunk)
            var crown := MeshInstance3D.new()
            var crown_mesh := PrismMesh.new()
            crown_mesh.size = Vector3(2.3, 2.8, 2.3)
            crown.mesh = crown_mesh
            crown.position = Vector3(x, 3.0, z)
            crown.material_override = leaf_mat
            add_child(crown)

func _make_car() -> void:
    car = RigidBody3D.new()
    car.name = "Player - R34 inspired prototype"
    car.position = Vector3(0, 1.0, 20)
    car.mass = 1350.0
    car.linear_damp = 0.12
    car.angular_damp = 3.0
    car.continuous_cd = true
    car.set_script(CAR_SCRIPT)
    add_child(car)

    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(1.85, 0.72, 4.0)
    collision.shape = shape
    collision.position = Vector3(0, 0.1, 0)
    car.add_child(collision)

    var blue := _mat(Color(0.025, 0.12, 0.68), 0.28, 0.62)
    var glass := _mat(Color(0.025, 0.045, 0.07), 0.16, 0.25)
    var black := _mat(Color(0.018, 0.02, 0.025), 0.7)
    var silver := _mat(Color(0.68, 0.72, 0.78), 0.28, 0.75)
    _car_box("Body", Vector3(0, 0.22, 0), Vector3(1.8, 0.48, 3.85), blue)
    _car_box("Cabin", Vector3(0, 0.67, -0.28), Vector3(1.38, 0.58, 1.8), glass)
    _car_box("FrontBumper", Vector3(0, 0.02, 1.95), Vector3(1.82, 0.25, 0.28), blue)
    _car_box("RearWing", Vector3(0, 0.78, -1.65), Vector3(1.9, 0.09, 0.34), black)
    for side in [-1.0, 1.0]:
        for axle in [-1.0, 1.0]:
            var wheel := MeshInstance3D.new()
            var cyl := CylinderMesh.new()
            cyl.top_radius = 0.37
            cyl.bottom_radius = 0.37
            cyl.height = 0.22
            wheel.mesh = cyl
            wheel.rotation_degrees.z = 90
            wheel.position = Vector3(side * 0.96, -0.08, axle * 1.28)
            wheel.material_override = black
            car.add_child(wheel)
            var hub := MeshInstance3D.new()
            var hub_mesh := CylinderMesh.new()
            hub_mesh.top_radius = 0.19
            hub_mesh.bottom_radius = 0.19
            hub_mesh.height = 0.235
            hub.mesh = hub_mesh
            hub.rotation_degrees.z = 90
            hub.material_override = silver
            wheel.add_child(hub)

func _car_box(n: String, pos: Vector3, size: Vector3, material: Material) -> void:
    var node := MeshInstance3D.new()
    node.name = n
    var mesh := BoxMesh.new()
    mesh.size = size
    node.mesh = mesh
    node.position = pos
    node.material_override = material
    car.add_child(node)

func _make_camera() -> void:
    camera = Camera3D.new()
    camera.name = "Third Person Camera"
    camera.current = true
    camera.fov = 68
    add_child(camera)
    camera.position = car.global_position + Vector3(0, 4.2, -8.5)
    camera.look_at(car.global_position + Vector3(0, 1.0, 2.0), Vector3.UP)

func _process_camera(delta: float) -> void:
    if not is_instance_valid(car) or not is_instance_valid(camera):
        return
    var desired := car.global_transform * Transform3D(Basis.IDENTITY, Vector3(0, 4.0, -8.2))
    camera.global_position = camera.global_position.lerp(desired.origin, 1.0 - exp(-5.0 * delta))
    var target := car.global_position + Vector3.UP * 1.0 + -car.global_basis.z * 2.0
    camera.look_at(target, Vector3.UP)

func _physics_process(_delta: float) -> void:
    _process_camera(get_physics_process_delta_time())

func _make_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    var panel := Control.new()
    panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    hud.add_child(panel)

    speed_label = _label(panel, "000 km/h", Vector2(0.78, 0.03), Vector2(0.98, 0.13), 34, HORIZONTAL_ALIGNMENT_RIGHT)
    rpm_label = _label(panel, "RPM 0000", Vector2(0.80, 0.14), Vector2(0.98, 0.21), 20, HORIZONTAL_ALIGNMENT_RIGHT)
    gear_label = _label(panel, "1", Vector2(0.89, 0.22), Vector2(0.98, 0.32), 34, HORIZONTAL_ALIGNMENT_RIGHT)

    mode_button = _button(panel, "DIREÇÃO: BOTÕES", Vector2(0.02, 0.03), Vector2(0.23, 0.12))
    mode_button.pressed.connect(_toggle_mode)

    var left_btn := _button(panel, "◀", Vector2(0.03, 0.68), Vector2(0.13, 0.91))
    _bind_hold(left_btn, "left")
    var right_btn := _button(panel, "▶", Vector2(0.17, 0.68), Vector2(0.27, 0.91))
    _bind_hold(right_btn, "right")
    var brake_btn := _button(panel, "FREIO", Vector2(0.70, 0.74), Vector2(0.83, 0.94))
    _bind_hold(brake_btn, "brake")
    var gas_btn := _button(panel, "ACELERAR", Vector2(0.85, 0.70), Vector2(0.99, 0.95))
    _bind_hold(gas_btn, "gas")

    var wheel_area := Control.new()
    wheel_area.set_script(STEERING_PAD_SCRIPT)
    wheel_area.name = "VirtualSteeringWheel"
    wheel_area.custom_minimum_size = Vector2(260, 210)
    wheel_area.anchor_left = 0.02
    wheel_area.anchor_top = 0.66
    wheel_area.anchor_right = 0.32
    wheel_area.anchor_bottom = 0.96
    wheel_area.visible = false
    wheel_area.connect("steering_changed", func(v): wheel_value = v)
    panel.add_child(wheel_area)
    panel.set_meta("wheel_area", wheel_area)
    panel.set_meta("left_button", left_btn)
    panel.set_meta("right_button", right_btn)

func _label(parent: Control, text_value: String, a: Vector2, b: Vector2, size: int, align: HorizontalAlignment) -> Label:
    var l := Label.new()
    l.text = text_value
    l.anchor_left = a.x
    l.anchor_top = a.y
    l.anchor_right = b.x
    l.anchor_bottom = b.y
    l.add_theme_font_size_override("font_size", size)
    l.add_theme_color_override("font_color", Color.WHITE)
    l.horizontal_alignment = align
    l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    parent.add_child(l)
    return l

func _button(parent: Control, text_value: String, a: Vector2, b: Vector2) -> Button:
    var btn := Button.new()
    btn.text = text_value
    btn.anchor_left = a.x
    btn.anchor_top = a.y
    btn.anchor_right = b.x
    btn.anchor_bottom = b.y
    btn.add_theme_font_size_override("font_size", 22)
    btn.add_theme_color_override("font_color", Color.WHITE)
    btn.add_theme_stylebox_override("normal", _button_style(Color(0.035, 0.055, 0.085, 0.78)))
    btn.add_theme_stylebox_override("pressed", _button_style(Color(0.08, 0.22, 0.42, 0.9)))
    parent.add_child(btn)
    return btn

func _button_style(c: Color) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = c
    s.corner_radius_top_left = 14
    s.corner_radius_top_right = 14
    s.corner_radius_bottom_left = 14
    s.corner_radius_bottom_right = 14
    s.border_width_left = 2
    s.border_width_right = 2
    s.border_width_top = 2
    s.border_width_bottom = 2
    s.border_color = Color(0.7, 0.8, 1.0, 0.5)
    return s

func _bind_hold(btn: Button, key_name: String) -> void:
    btn.button_down.connect(func(): _set_hold(key_name, true))
    btn.button_up.connect(func(): _set_hold(key_name, false))

func _set_hold(key_name: String, value: bool) -> void:
    match key_name:
        "gas": gas = value
        "brake": brake = value
        "left": left = value
        "right": right = value

func _toggle_mode() -> void:
    steering_mode = "wheel" if steering_mode == "buttons" else "buttons"
    mode_button.text = "DIREÇÃO: VOLANTE" if steering_mode == "wheel" else "DIREÇÃO: BOTÕES"
    var panel := hud.get_child(0) as Control
    panel.get_node("VirtualSteeringWheel").visible = steering_mode == "wheel"
    panel.get_node("VirtualSteeringWheel").set_process_input(steering_mode == "wheel")
    panel.get_meta("left_button").visible = steering_mode == "buttons"
    panel.get_meta("right_button").visible = steering_mode == "buttons"
