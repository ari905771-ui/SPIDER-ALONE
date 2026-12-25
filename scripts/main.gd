extends Node3D

const CITY_MAP_PATH := "res://assets/maps/map_streets_of_crime.glb"

var started := false
var hero: CharacterBody3D
var menu_layer: CanvasLayer
var city_map: Node3D

func _ready() -> void:
	_build_world()
	_show_menu()

func _build_world() -> void:
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55, -25, 0)
	light.light_energy = 1.2
	add_child(light)

	var map_loaded := _load_city_map()
	if not map_loaded:
		var floor := MeshInstance3D.new()
		var mesh := PlaneMesh.new()
		mesh.size = Vector2(80, 80)
		floor.mesh = mesh
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.12, 0.16, 0.2)
		floor.material_override = material
		add_child(floor)

	var camera := Camera3D.new()
	camera.position = Vector3(0, 5, 10)
	camera.look_at(Vector3.ZERO)
	add_child(camera)
	camera.current = true

func _load_city_map() -> bool:
	if not ResourceLoader.exists(CITY_MAP_PATH):
		push_warning("City map not installed. Copy the supplied GLB to: " + CITY_MAP_PATH)
		return false

	var packed_map := load(CITY_MAP_PATH) as PackedScene
	if packed_map == null:
		push_error("Could not import city map as a Godot PackedScene: " + CITY_MAP_PATH)
		return false

	city_map = Node3D.new()
	city_map.name = "CityMap"
	add_child(city_map)
	var imported_map := packed_map.instantiate()
	city_map.add_child(imported_map)
	return true

func _show_menu() -> void:
	menu_layer = CanvasLayer.new()
	add_child(menu_layer)
	var panel := ColorRect.new()
	panel.color = Color(0.025, 0.035, 0.06, 0.94)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_layer.add_child(panel)
	var title := Label.new()
	title.text = "SPIDER'ALONE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 56)
	title.anchor_left = 0.1
	title.anchor_right = 0.9
	title.anchor_top = 0.28
	title.anchor_bottom = 0.42
	panel.add_child(title)
	var play := Button.new()
	play.text = "PLAY"
	play.custom_minimum_size = Vector2(220, 64)
	play.anchor_left = 0.5
	play.anchor_right = 0.5
	play.anchor_top = 0.56
	play.anchor_bottom = 0.56
	play.position = Vector2(-110, 0)
	play.pressed.connect(_start_game)
	panel.add_child(play)

func _start_game() -> void:
	if started:
		return
	started = true
	menu_layer.queue_free()
	hero = CharacterBody3D.new()
	hero.position = Vector3(0, 1, 0)
	var body_mesh := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.45
	capsule.height = 1.8
	body_mesh.mesh = capsule
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.8, 0.08, 0.1)
	body_mesh.material_override = mat
	hero.add_child(body_mesh)
	var collider := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.45
	shape.height = 1.8
	collider.shape = shape
	hero.add_child(collider)
	add_child(hero)

func _physics_process(_delta: float) -> void:
	if not started or hero == null:
		return
	var input := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	)
	var direction := Vector3(input.x, 0, input.y).normalized()
	hero.velocity.x = direction.x * 5.0
	hero.velocity.z = direction.z * 5.0
	if not hero.is_on_floor():
		hero.velocity.y -= 18.0 * _delta
	else:
		hero.velocity.y = 0.0
	hero.move_and_slide()
