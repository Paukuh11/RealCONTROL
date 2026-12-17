extends StaticBody3D
class_name Interactable

signal interacted(interactor: Node)

@export var prompt_text: String = "E - Interact"
@export_multiline var response_text: String = "Nothing happens."
@export var message_duration: float = 4.0

func get_prompt() -> String:
	return prompt_text

func interact(interactor: Node) -> void:
	_perform_interaction(interactor)
	interacted.emit(interactor)

# Override this in subclasses to add other interaction types.
func _perform_interaction(interactor: Node) -> void:
	if interactor.has_method("show_message"):
		interactor.show_message(response_text, message_duration)
