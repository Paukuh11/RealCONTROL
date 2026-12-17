extends Interactable
class_name DoorInteractable

@export var open_angle_degrees: float = 90.0
@export var open_duration: float = 0.8

var is_open: bool = false

func get_prompt() -> String:
	return "" if is_open else prompt_text

func _perform_interaction(_interactor: Node) -> void:
	if is_open:
		return

	is_open = true
	var tween := create_tween()
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(self, "rotation:y", rotation.y + deg_to_rad(open_angle_degrees), open_duration)
