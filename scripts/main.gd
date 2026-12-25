extends Node3D

const FULL_PHOTO: Texture2D = preload("res://assets/iniyan_full_photo.jpg")
const FACE_PHOTO: Texture2D = preload("res://assets/iniyan_face.jpg")

var vehicle_kind := "Car"
var vehicle: Node3D
var camera: Camera3D
var speed := 0.0
var steering := 0.0
var driving := false
var road_z := 0.0
var hud_label: Label
var start_ui: Control
var drive_ui: Control

func _ready() -> void:
    _build_world()
    _show_start_screen()

func _build_world() -> void:
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.55, 0.76, 0.95)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.75, 0.78, 0.82)
    env.ambient_light_energy = 0.8
    world_env.environment = env
    add_child(world_env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 1.25
    add_child(sun)

    _make_box("Ground", Vector3(0, -0.35, -90), Vector3(100, 0.5, 260), Color(0.28, 0.48, 0.22))
    _make_box("Road", Vector3(0, -0.04, -90), Vector3(10, 0.12, 260), Color(0.18, 0.19, 0.20))
    for x in [-5.25, 5.25]:
        _make_box("Road edge", Vector3(x, 0.03, -90), Vector3(0.12, 0.08, 260), Color(0.92, 0.88, 0.72))
    for z in range(-215, 10, 8):
        _make_box("Lane marking", Vector3(0, 0.04, float(z)), Vector3(0.13, 0.025, 3.2), Color(0.95, 0.92, 0.78))

    # Simple fields, trees and village-side buildings for the first playable prototype.
    for i in range(24):
        var z := -float(i) * 9.0 - 5.0
        _make_tree(Vector3(-8.0 - float(i % 3), 0, z))
        _make_tree(Vector3(8.0 + float((i + 1) % 3), 0, z - 3.0))
        if i % 4 == 0:
            _make_house(Vector3(13, 0, z - 2))
            _make_house(Vector3(-13, 0, z - 6))

    _make_banner(Vector3(7.0, 0, -13), FULL_PHOTO, "இனியன்\nவருக! வருக!", true)
    for z in [-48.0, -88.0, -132.0, -178.0]:
        _make_banner(Vector3(7.0, 0, z), FACE_PHOTO, "இனியன்\nவருக! வருக!", false)

    camera = Camera3D.new()
    camera.position = Vector3(0, 5.2, 9.5)
    camera.rotation_degrees = Vector3(-17, 0, 0)
    camera.current = true
    add_child(camera)
    _make_vehicle()

func _make_box(label: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = label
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
    var trunk := _make_box("Tree trunk", pos + Vector3(0, 1, 0), Vector3(0.45, 2, 0.45), Color(0.30, 0.18, 0.09))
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
    _make_box("Village house", pos + Vector3(0, 1.0, 0), Vector3(4, 2, 3), Color(0.78, 0.64, 0.45))
    _make_box("House roof", pos + Vector3(0, 2.25, 0), Vector3(4.5, 0.5, 3.5), Color(0.48, 0.20, 0.12))

func _make_banner(pos: Vector3, photo: Texture2D, words: String, large: bool) -> void:
    var width := 3.8 if large else 2.8
    var height := 2.6 if large else 2.1
    for dx in [-width * 0.46, width * 0.46]:
        _make_box("Flex pole", pos + Vector3(dx, height * 0.5, 0), Vector3(0.12, height, 0.12), Color(0.62, 0.62, 0.62))
    var board := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(width, height)
    board.mesh = plane
    board.position = pos + Vector3(0, height * 0.62, 0)
    board.rotation_degrees.x = 90
    var mat := StandardMaterial3D.new()
    mat.albedo_texture = photo
    mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    board.material_override = mat
    add_child(board)

    var text_board := _make_box("Banner text panel", pos + Vector3(0, 0.35, 0.08), Vector3(width, 0.65, 0.08), Color(0.08, 0.12, 0.32))
    var label := Label3D.new()
    label.text = words
    label.font_size = 52 if large else 42
    label.pixel_size = 0.004
    label.position = pos + Vector3(0, 0.38, 0.14)
    label.modulate = Color(1.0, 0.92, 0.18)
    label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
    add_child(label)

func _make_vehicle() -> void:
    if is_instance_valid(vehicle):
        vehicle.queue_free()
    vehicle = Node3D.new()
    vehicle.position = Vector3(0, 0.2, 2)
    add_child(vehicle)
    var body_color := Color(0.10, 0.32, 0.78) if vehicle_kind == "Car" else Color(0.78, 0.22, 0.08)
    var body_size := Vector3(1.9, 0.65, 3.2) if vehicle_kind == "Car" else Vector3(2.3, 2.4, 5.8)
    _vehicle_box(body_size, Vector3(0, 0.75, 0), body_color)
    if vehicle_kind == "Car":
        _vehicle_box(Vector3(1.55, 0.8, 1.55), Vector3(0, 1.42, -0.15), Color(0.22, 0.42, 0.55, 0.85))
    else:
        _vehicle_box(Vector3(2.05, 0.75, 0.1), Vector3(0, 1.95, -2.92), Color(0.92, 0.82, 0.18))
    for x in [-0.95, 0.95]:
        for z in [-1.0, 1.0] if vehicle_kind == "Car" else [-2.0, 2.0]:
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
    add_child(start_ui)
    var panel := ColorRect.new()
    panel.color = Color(0.02, 0.04, 0.08, 0.88)
    panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    start_ui.add_child(panel)
    var title := Label.new()
    title.text = "OfTech Driving\nஇனியன்"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 48)
    title.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
    title.offset_top = 35
    title.offset_bottom = 155
    start_ui.add_child(title)
    var photo := TextureRect.new()
    photo.texture = FULL_PHOTO
    photo.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
    photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    photo.anchor_left = 0.36
    photo.anchor_right = 0.64
    photo.anchor_top = 0.24
    photo.anchor_bottom = 0.72
    start_ui.add_child(photo)
    _add_start_button("Drive Car", 0.76, "Car")
    _add_start_button("Drive Bus", 0.86, "Bus")

func _add_start_button(caption: String, y: float, kind: String) -> void:
    var b := Button.new()
    b.text = caption
    b.add_theme_font_size_override("font_size", 30)
    b.anchor_left = 0.35
    b.anchor_right = 0.65
    b.anchor_top = y
    b.anchor_bottom = y + 0.08
    b.pressed.connect(func(): _start_driving(kind))
    start_ui.add_child(b)

func _start_driving(kind: String) -> void:
    vehicle_kind = kind
    _make_vehicle()
    start_ui.queue_free()
    driving = true
    _show_drive_controls()

func _show_drive_controls() -> void:
    drive_ui = Control.new()
    drive_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(drive_ui)
    var steer_left := _control_button("◀", 0.02, 0.78, 0.14, 0.18)
    steer_left.button_down.connect(func(): steering = -1.0)
    steer_left.button_up.connect(func(): steering = 0.0)
    var steer_right := _control_button("▶", 0.17, 0.78, 0.14, 0.18)
    steer_right.button_down.connect(func(): steering = 1.0)
    steer_right.button_up.connect(func(): steering = 0.0)
    var brake := _control_button("BRAKE", 0.68, 0.80, 0.14, 0.16)
    brake.button_down.connect(func(): speed = maxf(speed - 0.04, 0.0))
    var accel := _control_button("ACCEL", 0.84, 0.80, 0.14, 0.16)
    accel.button_down.connect(func(): speed = minf(speed + 0.10, 1.0))
    hud_label = Label.new()
    hud_label.text = "OfTech Driving | " + vehicle_kind
    hud_label.add_theme_font_size_override("font_size", 22)
    hud_label.position = Vector2(20, 16)
    drive_ui.add_child(hud_label)

func _control_button(caption: String, left: float, top: float, right: float, bottom: float) -> Button:
    var b := Button.new()
    b.text = caption
    b.add_theme_font_size_override("font_size", 24)
    b.anchor_left = left
    b.anchor_top = top
    b.anchor_right = right
    b.anchor_bottom = bottom
    drive_ui.add_child(b)
    return b

func _process(delta: float) -> void:
    if not driving or not is_instance_valid(vehicle):
        return
    vehicle.position.z -= speed * 13.0 * delta
    vehicle.position.x = clampf(vehicle.position.x + steering * 4.0 * delta, -3.5, 3.5)
    camera.position.x = lerpf(camera.position.x, vehicle.position.x * 0.35, delta * 2.0)
    camera.position.z = vehicle.position.z + 7.5
    camera.look_at(vehicle.position + Vector3(0, 0.5, -8), Vector3.UP)
    if is_instance_valid(hud_label):
        hud_label.text = "OfTech Driving | " + vehicle_kind + " | Speed: " + str(roundi(speed * 100.0)) + " km/h"
