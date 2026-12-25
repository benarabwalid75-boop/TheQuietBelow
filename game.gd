extends Node3D

var player: CharacterBody3D
var enemy: CharacterBody3D
var hud: CanvasLayer
var status_label: Label

func _ready() -> void:
    _build_world()
    _build_player()
    _build_enemy()
    _build_hud()

func _build_world() -> void:
    var environment := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.28, 0.32, 0.38)
    env.ambient_light_energy = 0.65
    environment.environment = env
    add_child(environment)

    var floor_body := StaticBody3D.new()
    floor_body.name = "ArenaFloor"
    var mesh := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(30, 30)
    mesh.mesh = plane
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.12, 0.15, 0.17)
    mesh.material_override = mat
    floor_body.add_child(mesh)
    var shape := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = Vector3(30, 0.2, 30)
    shape.shape = box
    shape.position.y = -0.1
    floor_body.add_child(shape)
    add_child(floor_body)

    for i in range(8):
        var pillar := MeshInstance3D.new()
        var cylinder := CylinderMesh.new()
        cylinder.top_radius = 0.35
        cylinder.bottom_radius = 0.5
        cylinder.height = 3.5
        pillar.mesh = cylinder
        var pm := StandardMaterial3D.new()
        pm.albedo_color = Color(0.20, 0.22, 0.23)
        pillar.material_override = pm
        pillar.position = Vector3(cos(i * TAU / 8.0) * 8.0, 1.75, sin(i * TAU / 8.0) * 8.0)
        add_child(pillar)

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Sera"
    player.position = Vector3(0, 0.9, 3)
    var body := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.38
    capsule.height = 1.65
    body.mesh = capsule
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.20, 0.24, 0.25)
    body.material_override = material
    player.add_child(body)
    var collision := CollisionShape3D.new()
    var capsule_shape := CapsuleShape3D.new()
    capsule_shape.radius = 0.38
    capsule_shape.height = 1.65
    collision.shape = capsule_shape
    player.add_child(collision)
    add_child(player)

    var camera := Camera3D.new()
    camera.position = Vector3(0, 4.2, 7.5)
    camera.rotation_degrees = Vector3(-22, 0, 0)
    camera.current = true
    player.add_child(camera)

func _build_enemy() -> void:
    enemy = CharacterBody3D.new()
    enemy.name = "Hollow"
    enemy.position = Vector3(0, 0.9, -3)
    var body := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.48
    capsule.height = 1.8
    body.mesh = capsule
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.08, 0.10, 0.11)
    body.material_override = material
    enemy.add_child(body)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.48
    shape.height = 1.8
    collision.shape = shape
    enemy.add_child(collision)
    add_child(enemy)

func _build_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    status_label = Label.new()
    status_label.text = "THE QUIET BELOW  |  Prototype foundation — not final art"
    status_label.position = Vector2(18, 18)
    hud.add_child(status_label)

    var hint := Label.new()
    hint.text = "Move: WASD / arrows     Thread strike: Space     Echo dodge: Shift"
    hint.position = Vector2(18, 48)
    hud.add_child(hint)

func _process(_delta: float) -> void:
    if is_instance_valid(player) and is_instance_valid(enemy):
        var direction := player.global_position - enemy.global_position
        direction.y = 0
        if direction.length() > 1.8:
            enemy.velocity = direction.normalized() * 1.5
            enemy.move_and_slide()

func _physics_process(delta: float) -> void:
    if not is_instance_valid(player):
        return
    var input_dir := Vector2.ZERO
    input_dir.x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
    input_dir.y = Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
    var move_dir := Vector3(input_dir.x, 0, input_dir.y).normalized()
    player.velocity.x = move_dir.x * 4.0
    player.velocity.z = move_dir.z * 4.0
    if not player.is_on_floor():
        player.velocity.y -= 18.0 * delta
    else:
        player.velocity.y = 0
    player.move_and_slide()

    if Input.is_action_just_pressed("ui_accept"):
        _thread_strike()
    if Input.is_action_just_pressed("ui_cancel"):
        player.velocity += -player.global_transform.basis.z * 6.0

func _thread_strike() -> void:
    if not is_instance_valid(enemy):
        return
    if player.global_position.distance_to(enemy.global_position) < 3.2:
        enemy.queue_free()
        status_label.text = "THE THREAD CONNECTS — Hollow dispersed. Prototype test."
