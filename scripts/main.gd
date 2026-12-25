extends Node3D

const CITY_MAP_PATH := "res://assets/maps/map_streets_of_crime.glb"
const HERO_MODEL_PATH := "res://assets/characters/spider_alone_hero.glb"
const HERO_MODEL_SCALE := 3.2
const WALK_SPEED := 6.0
const SWING_SPEED := 17.0
const GRAVITY := 22.0

var started := false
var hero: CharacterBody3D
var hero_visual: Node3D
var menu_layer: CanvasLayer
var loading_layer: CanvasLayer
var hud_layer: CanvasLayer
var city_map: Node3D
var camera_pivot: Node3D
var camera: Camera3D
var swing_anchor := Vector3.ZERO
var swing_length := 0.0
var is_swinging := false
var is_punching := false
var joystick_touch := -1
var joystick_origin := Vector2.ZERO
var joystick_vector := Vector2.ZERO
var joystick_base: Panel
var joystick_knob: Panel
var look_touch := -1
var last_look_pos := Vector2.ZERO
var camera_yaw := 0.0
var camera_pitch := -0.18
var swing_button: Button
var climb_button: Button

func _ready() -> void:
	_show_loading_screen()
	_build_world()
	_finish_loading_then_menu()

func _show_loading_screen() -> void:
	loading_layer = CanvasLayer.new()
	loading_layer.layer = 20
	add_child(loading_layer)
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.012, 0.022, 0.045, 1.0)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	loading_layer.add_child(backdrop)
	var title := Label.new()
	title.text = "SPIDER'ALONE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	title.anchor_left = 0.08
	title.anchor_right = 0.92
	title.anchor_top = 0.34
	title.anchor_bottom = 0.45
	backdrop.add_child(title)
	var status := Label.new()
	status.text = "MENYIAPKAN KOTA..."
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size", 16)
	status.anchor_left = 0.1
	status.anchor_right = 0.9
	status.anchor_top = 0.56
	status.anchor_bottom = 0.62
	backdrop.add_child(status)
	var progress := ProgressBar.new()
	progress.min_value = 0
	progress.max_value = 100
	progress.value = 0
	progress.show_percentage = false
	progress.anchor_left = 0.18
	progress.anchor_right = 0.82
	progress.anchor_top = 0.66
	progress.anchor_bottom = 0.70
	backdrop.add_child(progress)
	var version := Label.new()
	version.text = "ANDROID • GODOT 4"
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	version.add_theme_font_size_override("font_size", 12)
	version.anchor_left = 0.1
	version.anchor_right = 0.9
	version.anchor_top = 0.84
	version.anchor_bottom = 0.90
	backdrop.add_child(version)
	var tween := create_tween()
	tween.tween_property(progress, "value", 100.0, 1.15)

func _finish_loading_then_menu() -> void:
	await get_tree().create_timer(1.2).timeout
	if is_instance_valid(loading_layer):
		loading_layer.queue_free()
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
		mesh.size = Vector2(120, 120)
		floor.mesh = mesh
		var body := StaticBody3D.new()
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(120, 0.2, 120)
		collision.shape = shape
		body.add_child(collision)
		floor.add_child(body)
		add_child(floor)

func _load_city_map() -> bool:
	if not ResourceLoader.exists(CITY_MAP_PATH):
		push_warning("City map not installed: " + CITY_MAP_PATH)
		return false
	var packed_map := load(CITY_MAP_PATH) as PackedScene
	if packed_map == null:
		push_error("Could not import city map: " + CITY_MAP_PATH)
		return false
	city_map = Node3D.new()
	city_map.name = "CityMap"
	add_child(city_map)
	city_map.add_child(packed_map.instantiate())
	# Give imported buildings solid mesh collision so the hero cannot walk through them.
	_add_city_collisions(city_map)
	return true

func _add_city_collisions(node: Node) -> void:
	for child in node.get_children():
		if child is MeshInstance3D:
			var mesh_instance := child as MeshInstance3D
			if mesh_instance.mesh != null and mesh_instance.mesh.get_surface_count() > 0:
				var collision_shape := mesh_instance.mesh.create_trimesh_shape()
				if collision_shape != null:
					var static_body := StaticBody3D.new()
					static_body.name = "BuildingCollision"
					static_body.collision_layer = 1
					static_body.collision_mask = 1
					var shape_node := CollisionShape3D.new()
					shape_node.shape = collision_shape
					static_body.add_child(shape_node)
					mesh_instance.add_child(static_body)
		_add_city_collisions(child)

func _show_menu() -> void:
	menu_layer = CanvasLayer.new()
	menu_layer.layer = 10
	add_child(menu_layer)
	var panel := ColorRect.new()
	panel.color = Color(0.018, 0.03, 0.058, 0.97)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_layer.add_child(panel)
	var accent := ColorRect.new()
	accent.color = Color(0.75, 0.08, 0.12, 0.9)
	accent.anchor_left = 0.0
	accent.anchor_right = 1.0
	accent.anchor_top = 0.0
	accent.anchor_bottom = 0.0
	accent.offset_bottom = 5
	panel.add_child(accent)
	var title := Label.new()
	title.text = "SPIDER'ALONE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 46)
	title.add_theme_color_override("font_color", Color(0.96, 0.97, 1.0))
	title.anchor_left = 0.06
	title.anchor_right = 0.94
	title.anchor_top = 0.27
	title.anchor_bottom = 0.40
	panel.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "KOTA TERBUKA  •  WEB SWING  •  PETUALANGAN"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 14)
	subtitle.add_theme_color_override("font_color", Color(0.68, 0.76, 0.88))
	subtitle.anchor_left = 0.06
	subtitle.anchor_right = 0.94
	subtitle.anchor_top = 0.43
	subtitle.anchor_bottom = 0.49
	panel.add_child(subtitle)
	var play := Button.new()
	play.text = "PLAY"
	play.custom_minimum_size = Vector2(240, 66)
	play.anchor_left = 0.5
	play.anchor_right = 0.5
	play.anchor_top = 0.57
	play.anchor_bottom = 0.57
	play.position = Vector2(-120, 0)
	play.add_theme_font_size_override("font_size", 22)
	play.pressed.connect(_start_game)
	panel.add_child(play)
	var hint := Label.new()
	hint.text = "Tekan PLAY untuk mulai bermain"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", Color(0.65, 0.72, 0.82))
	hint.anchor_left = 0.08
	hint.anchor_right = 0.92
	hint.anchor_top = 0.70
	hint.anchor_bottom = 0.76
	panel.add_child(hint)
	var version := Label.new()
	version.text = "SPIDER'ALONE  •  BUILD 0.1.0"
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	version.add_theme_font_size_override("font_size", 11)
	version.add_theme_color_override("font_color", Color(0.45, 0.52, 0.64))
	version.anchor_left = 0.08
	version.anchor_right = 0.92
	version.anchor_top = 0.90
	version.anchor_bottom = 0.95
	panel.add_child(version)
	var pulse := create_tween().set_loops()
	pulse.tween_property(title, "modulate:a", 0.72, 1.0)
	pulse.tween_property(title, "modulate:a", 1.0, 1.0)

func _start_game() -> void:
	if started:
		return
	started = true
	menu_layer.queue_free()
	hero = CharacterBody3D.new()
	hero.name = "MainCharacter"
	hero.position = Vector3(0, 2, 0)
	hero.floor_snap_length = 0.35
	hero.floor_max_angle = deg_to_rad(48)
	var collider := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.38
	shape.height = 1.8
	collider.shape = shape
	collider.position.y = 0.9
	hero.add_child(collider)
	if not _load_hero_model(hero):
		_add_fallback_hero(hero)
	add_child(hero)
	_build_camera()
	_build_mobile_hud()

func _load_hero_model(parent: Node3D) -> bool:
	if not ResourceLoader.exists(HERO_MODEL_PATH):
		push_warning("Hero GLB not installed: " + HERO_MODEL_PATH)
		return false
	var packed_model := load(HERO_MODEL_PATH) as PackedScene
	if packed_model == null:
		return false
	hero_visual = packed_model.instantiate()
	hero_visual.name = "SpiderHeroVisual"
	hero_visual.scale = Vector3.ONE * HERO_MODEL_SCALE
	parent.add_child(hero_visual)
	var animation_player := _find_animation_player(hero_visual)
	if animation_player != null:
		var names := animation_player.get_animation_list()
		for preferred in ["idle", "Idle", "run", "Run", "walk", "Walk"]:
			if names.has(preferred):
				animation_player.play(preferred)
				break
		if animation_player.current_animation == "":
			if not names.is_empty():
				animation_player.play(names[0])
	return true

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null

func _add_fallback_hero(parent: Node3D) -> void:
	var visual := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	visual.mesh = capsule
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.8, 0.08, 0.1)
	visual.material_override = mat
	visual.position.y = 0.9
	parent.add_child(visual)
	hero_visual = visual

func _build_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.name = "ThirdPersonCameraPivot"
	camera_pivot.position = Vector3(0, 1.45, 0)
	hero.add_child(camera_pivot)
	camera = Camera3D.new()
	camera.position = Vector3(0, 1.0, 6.5)
	camera.fov = 75.0
	camera.current = true
	camera_pivot.add_child(camera)
	camera_pivot.rotation.y = camera_yaw
	camera_pivot.rotation.x = camera_pitch

func _build_mobile_hud() -> void:
	hud_layer = CanvasLayer.new()
	hud_layer.layer = 5
	add_child(hud_layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(root)
	var hint := Label.new()
	hint.text = "KIRI: GERAK  •  KANAN: PUTAR KAMERA"
	hint.add_theme_font_size_override("font_size", 14)
	hint.position = Vector2(18, 16)
	root.add_child(hint)
	swing_button = _make_hud_button(root, "SWING", Vector2(-118, -190), Vector2(104, 58))
	swing_button.pressed.connect(_toggle_swing)
	climb_button = _make_hud_button(root, "NAIK", Vector2(-118, -258), Vector2(104, 58))
	climb_button.button_down.connect(_start_reel)
	climb_button.button_up.connect(_stop_reel)
	var punch := _make_hud_button(root, "TONJOK", Vector2(-238, -120), Vector2(104, 58))
	punch.pressed.connect(_punch)
	var jump := _make_hud_button(root, "LOMPAT", Vector2(-118, -120), Vector2(104, 58))
	jump.pressed.connect(_jump)
	var release := _make_hud_button(root, "LEPAS", Vector2(-238, -190), Vector2(104, 58))
	release.pressed.connect(_release_swing)

func _make_stick_panel(parent: Control, offset: Vector2, size: Vector2, color: Color) -> Panel:
\tvar panel := Panel.new()
\tpanel.anchor_left = 0.0
\tpanel.anchor_right = 0.0
\tpanel.anchor_top = 1.0
\tpanel.anchor_bottom = 1.0
\tpanel.position = offset
\tpanel.size = size
\tvar style := StyleBoxFlat.new()
\tstyle.bg_color = color
\tstyle.corner_radius_top_left = 90
\tstyle.corner_radius_top_right = 90
\tstyle.corner_radius_bottom_left = 90
\tstyle.corner_radius_bottom_right = 90
\tpanel.add_theme_stylebox_override("panel", style)
\tpanel.mouse_filter = Control.MOUSE_FILTER_IGNORE
\tparent.add_child(panel)
\treturn panel

func _update_stick_visual() -> void:
\tif joystick_knob == null:
\t\treturn
\tjoystick_knob.position = Vector2(79, -139) + joystick_vector * 43.0

func _make_hud_button(parent: Control, label: String, offset: Vector2, size: Vector2) -> Button:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size = size
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.position = offset
	button.add_theme_font_size_override("font_size", 16)
	parent.add_child(button)
	return button

func _input(event: InputEvent) -> void:
	if not started:
		return
	var viewport_size := get_viewport().get_visible_rect().size
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < viewport_size.x * 0.42 and joystick_touch == -1:
				joystick_touch = event.index
				joystick_origin = event.position
				joystick_vector = Vector2.ZERO
			elif event.position.x >= viewport_size.x * 0.42 and look_touch == -1:
				look_touch = event.index
				last_look_pos = event.position
		else:
			if event.index == joystick_touch:
				joystick_touch = -1
				joystick_vector = Vector2.ZERO
			if event.index == look_touch:
				look_touch = -1
	elif event is InputEventScreenDrag:
		if event.index == joystick_touch:
			joystick_vector = ((event.position - joystick_origin) / 85.0).limit_length(1.0)
		elif event.index == look_touch:
			var drag := event.position - last_look_pos
			camera_yaw -= drag.x * 0.006
			camera_pitch = clampf(camera_pitch - drag.y * 0.004, -0.85, 0.35)
			camera_pivot.rotation = Vector3(camera_pitch, camera_yaw, 0)
			last_look_pos = event.position

func _physics_process(delta: float) -> void:
	if not started or hero == null:
		return
	var input := joystick_vector
	input.x += Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	input.y += Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	input = input.limit_length(1.0)
	var forward := -camera_pivot.global_basis.z
	var right := camera_pivot.global_basis.x
	forward.y = 0
	right.y = 0
	forward = forward.normalized()
	right = right.normalized()
	var move_dir := (right * input.x + forward * -input.y).normalized()
	if move_dir.length() > 0.05:
		hero.velocity.x = move_toward(hero.velocity.x, move_dir.x * WALK_SPEED, 24.0 * delta)
		hero.velocity.z = move_toward(hero.velocity.z, move_dir.z * WALK_SPEED, 24.0 * delta)
		var target_yaw := atan2(-move_dir.x, -move_dir.z)
		hero.rotation.y = lerp_angle(hero.rotation.y, target_yaw, 10.0 * delta)
	else:
		hero.velocity.x = move_toward(hero.velocity.x, 0.0, 16.0 * delta)
		hero.velocity.z = move_toward(hero.velocity.z, 0.0, 16.0 * delta)
	if is_swinging:
		var to_anchor := swing_anchor - hero.global_position
		var pull := to_anchor.normalized()
		hero.velocity += pull * SWING_SPEED * delta
		if Input.is_action_just_pressed("jump"):
			_release_swing()
		var radial := hero.global_position - swing_anchor
		if radial.length() > swing_length:
			hero.global_position = swing_anchor + radial.normalized() * swing_length
			var outward_speed := hero.velocity.dot(radial.normalized())
			if outward_speed > 0:
				hero.velocity -= radial.normalized() * outward_speed
	else:
		hero.velocity.y -= GRAVITY * delta
	if hero.is_on_floor() and hero.velocity.y < 0:
		hero.velocity.y = -0.5
	hero.move_and_slide()
	if camera_pivot != null:
		camera_pivot.position = Vector3(0, 1.45, 0)

func _toggle_swing() -> void:
	if is_swinging:
		_release_swing()
	else:
		_attach_web()

func _attach_web() -> void:
	if camera == null or hero == null:
		return
	var origin := camera.global_position
	var end := origin + -camera.global_basis.z * 85.0
	var query := PhysicsRayQueryParameters3D.create(origin, end)
	query.exclude = [hero.get_rid()]
	query.collision_mask = 1
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return
	swing_anchor = hit.position
	swing_length = maxf(hero.global_position.distance_to(swing_anchor), 4.0)
	is_swinging = true
	swing_button.text = "PUTUS"

func _release_swing() -> void:
	is_swinging = false
	if swing_button != null:
		swing_button.text = "SWING"

var reeling := false
func _start_reel() -> void:
	reeling = true
func _stop_reel() -> void:
	reeling = false

func _process(delta: float) -> void:
	if is_swinging and reeling:
		swing_length = maxf(3.0, swing_length - 12.0 * delta)

func _jump() -> void:
	if hero == null:
		return
	if is_swinging:
		_release_swing()
	hero.velocity.y = 8.5

func _punch() -> void:
	if is_punching or hero_visual == null:
		return
	is_punching = true
	var original := hero_visual.rotation
	var tween := create_tween()
	tween.tween_property(hero_visual, "rotation", original + Vector3(0.0, 0.0, -0.45), 0.09)
	tween.tween_property(hero_visual, "rotation", original + Vector3(0.0, 0.0, 0.22), 0.08)
	tween.tween_property(hero_visual, "rotation", original, 0.16)
	tween.finished.connect(func(): is_punching = false)
