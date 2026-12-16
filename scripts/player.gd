extends CharacterBody3D

const MESSAGE_DURATION: float = 4.0

@export var walk_speed: float = 4.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.002

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var mouse_captured: bool = true

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var interaction_ray: RayCast3D = $Head/Camera3D/InteractionRay

var prompt_label: Label
var message_label: Label
var message_time_left: float = 0.0

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_create_hud()

func _process(delta: float) -> void:
	if message_time_left <= 0.0:
		return

	message_time_left -= delta
	if message_time_left <= 0.0:
		message_label.text = ""

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and mouse_captured:
		rotate_y(-event.relative.x * mouse_sensitivity)
		head.rotate_x(-event.relative.y * mouse_sensitivity)
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-85), deg_to_rad(85))

	if event.is_action_pressed("ui_cancel"):
		mouse_captured = not mouse_captured
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if mouse_captured else Input.MOUSE_MODE_VISIBLE

	if event.is_action_pressed("interact"):
		_try_interact()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := (transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()

	if direction:
		velocity.x = direction.x * walk_speed
		velocity.z = direction.z * walk_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, walk_speed * 8.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, walk_speed * 8.0 * delta)

	move_and_slide()
	_update_interaction_prompt()

func _create_hud() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)

	prompt_label = Label.new()
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.anchor_left = 0.2
	prompt_label.anchor_right = 0.8
	prompt_label.anchor_top = 0.78
	prompt_label.anchor_bottom = 0.86
	prompt_label.add_theme_font_size_override("font_size", 18)
	canvas.add_child(prompt_label)

	message_label = Label.new()
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	message_label.anchor_left = 0.15
	message_label.anchor_right = 0.85
	message_label.anchor_top = 0.12
	message_label.anchor_bottom = 0.32
	message_label.add_theme_font_size_override("font_size", 20)
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	canvas.add_child(message_label)

func _update_interaction_prompt() -> void:
	if not is_instance_valid(prompt_label):
		return

	if interaction_ray.is_colliding():
		var target := interaction_ray.get_collider()
		if target and target.has_method("get_prompt"):
			prompt_label.text = target.call("get_prompt")
			return

	prompt_label.text = ""

func _try_interact() -> void:
	if not interaction_ray.is_colliding():
		return

	var target := interaction_ray.get_collider()
	if target and target.has_method("interact"):
		message_label.text = str(target.call("interact"))
		message_time_left = MESSAGE_DURATION
