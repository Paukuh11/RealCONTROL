extends Node3D

const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")
const INTERACTABLE_SCRIPT: Script = preload("res://scripts/interactable.gd")

func _ready() -> void:
	_create_lighting()
	_create_room()
	_create_props()

	var player := PLAYER_SCENE.instantiate()
	player.position = Vector3(0, 0.05, 3.2)
	add_child(player)

func _material(color: Color, roughness: float = 0.9) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	return mat

func _create_box(parent: Node3D, node_name: String, pos: Vector3, size: Vector3, mat: Material, interactive: bool = false, prompt: String = "", response: String = "") -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	if interactive:
		body.set_script(INTERACTABLE_SCRIPT)
		body.set("prompt_text", prompt)
		body.set("response_text", response)
	parent.add_child(body)

	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.material_override = mat
	body.add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	return body

func _create_lighting() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.025, 0.03, 0.027)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.35, 0.39, 0.32)
	environment.ambient_light_energy = 0.35
	world.environment = environment
	add_child(world)

	var light := OmniLight3D.new()
	light.position = Vector3(0, 3.1, 0)
	light.light_color = Color(0.72, 0.82, 0.68)
	light.light_energy = 1.1
	light.omni_range = 9.0
	add_child(light)

func _create_room() -> void:
	var floor_mat := _material(Color(0.19, 0.20, 0.17))
	var wall_mat := _material(Color(0.28, 0.29, 0.25))
	var trim_mat := _material(Color(0.11, 0.12, 0.10))

	_create_box(self, "Floor", Vector3(0, -0.15, 0), Vector3(10, 0.3, 10), floor_mat)
	_create_box(self, "BackWall", Vector3(0, 2, -5), Vector3(10, 4, 0.25), wall_mat)
	_create_box(self, "LeftWall", Vector3(-5, 2, 0), Vector3(0.25, 4, 10), wall_mat)
	_create_box(self, "RightWall", Vector3(5, 2, 0), Vector3(0.25, 4, 10), wall_mat)
	_create_box(self, "FrontWallLeft", Vector3(-2.875, 2, 5), Vector3(4.25, 4, 0.25), wall_mat)
	_create_box(self, "FrontWallRight", Vector3(2.875, 2, 5), Vector3(4.25, 4, 0.25), wall_mat)
	_create_box(self, "DoorHeader", Vector3(0, 3.5, 5), Vector3(1.5, 1.0, 0.25), wall_mat)
	_create_box(self, "BaseboardBack", Vector3(0, 0.12, -4.82), Vector3(9.8, 0.24, 0.12), trim_mat)

func _create_props() -> void:
	var desk_mat := _material(Color(0.22, 0.16, 0.12))
	var dark_mat := _material(Color(0.055, 0.07, 0.06))
	var screen_mat := _material(Color(0.12, 0.32, 0.20), 0.35)
	var paper_mat := _material(Color(0.68, 0.65, 0.53))

	_create_box(self, "DeskTop", Vector3(0, 1.0, -2.0), Vector3(2.6, 0.16, 1.0), desk_mat)
	_create_box(self, "DeskLegLeft", Vector3(-1.1, 0.48, -2.0), Vector3(0.12, 0.9, 0.8), desk_mat)
	_create_box(self, "DeskLegRight", Vector3(1.1, 0.48, -2.0), Vector3(0.12, 0.9, 0.8), desk_mat)

	_create_box(self, "ComputerBase", Vector3(0, 1.18, -2.15), Vector3(0.75, 0.12, 0.45), dark_mat)
	_create_box(self, "ComputerMonitor", Vector3(0, 1.62, -2.32), Vector3(0.95, 0.72, 0.28), dark_mat)
	_create_box(self, "MonitorScreen", Vector3(0, 1.63, -2.165), Vector3(0.78, 0.53, 0.025), screen_mat, true, "E - Use computer", "CONTINUITY PROJECT\nTERMINAL 01\n\nWelcome, employee.\n\nYour first assignment is waiting.")
	_create_box(self, "Keyboard", Vector3(0, 1.12, -1.72), Vector3(0.72, 0.06, 0.25), dark_mat)

	_create_box(self, "NotePaper", Vector3(-1.0, 1.105, -1.9), Vector3(0.42, 0.025, 0.52), paper_mat, true, "E - Read note", "PERSONAL NOTE\n\nI don't remember applying for this position.\n\nWhy is my name already on the desk?")
	_create_box(self, "Door", Vector3(0, 1.5, 4.84), Vector3(1.5, 3.0, 0.12), desk_mat, true, "E - Inspect door", "The door is locked.\n\nThere is no handle on this side.")
	_create_box(self, "FilingCabinet", Vector3(3.7, 0.9, -3.4), Vector3(1.0, 1.8, 0.8), dark_mat, true, "E - Inspect cabinet", "A metal filing cabinet.\n\nThe drawers are locked.")
