
extends Node3D

const FULL_PHOTO: Texture2D = preload("res://assets/iniyan_full_photo.jpg")
const FACE_PHOTO: Texture2D = preload("res://assets/iniyan_face.jpg")

var vehicle: Node3D
var camera: Camera3D
var ui_layer: CanvasLayer
var start_ui: Control
var drive_ui: Control
var hud_label: Label

var vehicle_kind := "Car"
var speed := 0.0
var steering := 0.0
var accelerating := false
var braking := false
var driving := false

const MAX_SPEED := 1.0

func _ready() -> void:
    _build_world()
    _show_start_screen()

func _build_world() -> void:
    var env_node := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.55, 0.76, 0.95)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.8, 0.8, 0.8)
    env.ambient_light_energy = 0.8
    env_node.environment = env
    add_child(env_node)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 1.2
    add_child(sun)

    _make_box(Vector3(0, -0.35, -1000), Vector3(100, 0.5, 2200), Color(0.28, 0.48, 0.22))
    _make_box(Vector3(0, -0.04, -1000), Vector3(10, 0.12, 2200), Color(0.17, 0.18, 0.19))

    for x in [-5.2, 5.2]:
        _make_box(Vector3(x, 0.03, -1000), Vector3(0.12, 0.08, 2200), Color(0.95, 0.9, 0.75))

    for z in range(-2100, 10, 8):
        _make_box(Vector3(0, 0.04, float(z)), Vector3(0.13, 0.025, 3.2), Color(1, 1, 0.85))

    for i in range(70):
        var z := -float(i) * 28.0 - 5.0
        _make_tree(Vector3(-9, 0, z))
        _make_tree(Vector3(9, 0, z))

        if i % 5 == 0:
            _make_house(Vector3(14, 0, z))
            _make_house(Vector3(-14, 0, z))

    _make_banner(Vector3(7, 0, -14), FULL_PHOTO, true)

    for z in [-50.0, -90.0, -135.0, -185.0, -250.0, -340.0, -450.0]:
        _make_banner(Vector3(7, 0, z), FACE_PHOTO, false)

    camera = Camera3D.new()
    camera.current = true
    add_child(camera)

    ui_layer = CanvasLayer.new()
    add_child(ui_layer)

    _make_vehicle()

func _make_box(pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    node.mesh = mesh
    node.position = pos

    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    node.material_override = mat
    add_child(node)
    return node

func _make_tree(pos: Vector3) -> void:
    _make_box(pos + Vector3(0, 1, 0), Vector3(0.45, 2, 0.45), Color(0.3, 0.18, 0.09))

    var crown := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = 1.25
    mesh.height = 2.5
    crown.mesh = mesh
    crown.position = pos + Vector3(0, 2.8, 0)

    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.12, 0.38, 0.15)
    crown.material_override = mat
    add_child(crown)

func _make_house(pos: Vector3) -> void:
    _make_box(pos + Vector3(0, 1, 0), Vector3(4, 2, 3), Color(0.78, 0.64, 0.45))
    _make_box(pos + Vector3(0, 2.25, 0), Vector3(4.5, 0.5, 3.5), Color(0.48, 0.2, 0.12))

func _make_banner(pos: Vector3, photo: Texture2D, large: bool) -> void:
    var width := 4.0 if large else 3.0
    var height := 3.0 if large else 2.3

    for dx in [-width * 0.48, width * 0.48]:
        _make_box(pos + Vector3(dx, height * 0.5, 0), Vector3(0.12, height, 0.12), Color(0.6, 0.6, 0.6))

    var board := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(width, height)
    board.mesh = plane
    board.position = pos + Vector3(0, height * 0.5, 0)
    board.rotation_degrees.x = 0

    var mat := StandardMaterial3D.new()
    mat.albedo_texture = photo
    mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    board.material_override = mat
    add_child(board)

    var panel := _make_box(pos + Vector3(0, 0.32, 0.08), Vector3(width, 0.62, 0.1), Color(0.05, 0.1, 0.35))

    var label := Label3D.new()
    label.text = "இனியன்\nவருக! வருக!"
    label.font_size = 48 if large else 38
    label.pixel_size = 0.004
    label.position = pos + Vector3(0, 0.35, 0.16)
    label.modulate = Color(1, 0.95, 0.2)
    add_child(label)

func _make_vehicle() -> void:
    if is_instance_valid(vehicle):
        vehicle.queue_free()

    vehicle = Node3D.new()
    vehicle.position = Vector3(0, 0.2, 2)
    add_child(vehicle)

    var body_color := Color(0.08, 0.3, 0.8) if vehicle_kind == "Car" else Color(0.8, 0.2, 0.06)
    var body_size := Vector3(1.9, 0.65, 3.2) if vehicle_kind == "Car" else Vector3(2.3, 2.4, 5.8)

    _vehicle_box(body_size, Vector3(0, 0.75, 0), body_color)

    if vehicle_kind == "Car":
        _vehicle_box(Vector3(1.55, 0.8, 1.55), Vector3(0, 1.42, -0.15), Color(0.2, 0.42, 0.55))
    else:
        _vehicle_box(Vector3(2.05, 0.75, 0.1), Vector3(0, 1.95, -2.92), Color(0.95, 0.8, 0.12))

    var wheel_positions: Array[float] = [-1.0, 1.0]
    if vehicle_kind == "Bus":
        wheel_positions = [-2.0, 2.0]

    for x in [-0.95, 0.95]:
        for z in wheel_positions:
            var wheel := MeshInstance3D.new()
            var cyl := CylinderMesh.new()
            cyl.top_radius = 0.34
            cyl.bottom_radius = 0.34
            cyl.height = 0.22
            wheel.mesh = cyl
            wheel.rotation_degrees.z = 90
            wheel.position = Vector3(x, 0.38, z)

            var wm := StandardMaterial3D.new()
            wm.albedo_color = Color(0.04, 0.04, 0.04)
            wheel.material_override = wm
            vehicle.add_child(wheel)

func _vehicle_box(size: Vector3, pos: Vector3, color: Color) -> void:
    var part := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    part.mesh = mesh
    part.position = pos

    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    part.material_override = mat
    vehicle.add_child(part)

func _show_start_screen() -> void:
    start_ui = Control.new()
    start_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ui_layer.add_child(start_ui)

    var bg := ColorRect.new()
    bg.color = Color(0.02, 0.04, 0.08, 1)
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    start_ui.add_child(bg)

    var title := Label.new()
    title.text = "OFTECH DRIVING\nஇனியன்"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 34)
    title.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
    title.offset_top = 15
    title.offset_bottom = 100
    start_ui.add_child(title)

    var photo := TextureRect.new()
    photo.texture = FULL_PHOTO
    photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    photo.anchor_left = 0.15
    photo.anchor_right = 0.85
    photo.anchor_top = 0.16
    photo.anchor_bottom = 0.68
    start_ui.add_child(photo)

    _add_start_button("DRIVE CAR", 0.73, "Car")
    _add_start_button("DRIVE BUS", 0.85, "Bus")

func _add_start_button(caption: String, y: float, kind: String) -> void:
    var b := Button.new()
    b.text = caption
    b.add_theme_font_size_override("font_size", 25)
    b.anchor_left = 0.25
    b.anchor_right = 0.75
    b.anchor_top = y
    b.anchor_bottom = y + 0.09
    b.pressed.connect(func(): _start_driving(kind))
    start_ui.add_child(b)

func _start_driving(kind: String) -> void:
    vehicle_kind = kind
    _make_vehicle()
    start_ui.queue_free()
    driving = true
    speed = 0.0
    _show_drive_controls()

func _show_drive_controls() -> void:
    drive_ui = Control.new()
    drive_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ui_layer.add_child(drive_ui)

    var accel := _control_button("▲", 0.04, 0.78, 0.17, 0.96)
    accel.button_down.connect(func(): accelerating = true)
    accel.button_up.connect(func(): accelerating = false)

    var brake := _control_button("■", 0.19, 0.78, 0.32, 0.96)
    brake.button_down.connect(func(): braking = true)
    brake.button_up.connect(func(): braking = false)

    var left := _control_button("◀", 0.67, 0.78, 0.80, 0.96)
    left.button_down.connect(func(): steering = -1.0)
    left.button_up.connect(func(): steering = 0.0)

    var right := _control_button("▶", 0.83, 0.78, 0.96, 0.96)
    right.button_down.connect(func(): steering = 1.0)
    right.button_up.connect(func(): steering = 0.0)

    hud_label = Label.new()
    hud_label.text = "OfTech Driving | " + vehicle_kind
    hud_label.add_theme_font_size_override("font_size", 20)
    hud_label.position = Vector2(16, 12)
    drive_ui.add_child(hud_label)

func _control_button(caption: String, left: float, top: float, right: float, bottom: float) -> Button:
    var b := Button.new()
    b.text = caption
    b.add_theme_font_size_override("font_size", 30)
    b.anchor_left = left
    b.anchor_top = top
    b.anchor_right = right
    b.anchor_bottom = bottom
    drive_ui.add_child(b)
    return b

func _process(delta: float) -> void:
    if not driving or not is_instance_valid(vehicle):
        return

    if accelerating:
        speed = minf(speed + 0.32 * delta, MAX_SPEED)

    if braking:
        speed = maxf(speed - 0.85 * delta, 0.0)

    if not accelerating and not braking:
        speed = maxf(speed - 0.06 * delta, 0.0)

    vehicle.position.z -= speed * 22.0 * delta
    vehicle.position.x = clampf(vehicle.position.x + steering * 5.0 * delta, -3.5, 3.5)

    var camera_height := 1.25 if vehicle_kind == "Car" else 2.05
    camera.position = vehicle.position + Vector3(0, camera_height, 0.25)
    camera.look_at(vehicle.position + Vector3(0, camera_height, -18), Vector3.UP)

    if is_instance_valid(hud_label):
        hud_label.text = "OfTech Driving | " + vehicle_kind + " | Speed: " + str(roundi(speed * 100.0)) + " km/h"
