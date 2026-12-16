extends StaticBody3D
class_name Interactable

@export var prompt_text: String = "E - Interact"
@export_multiline var response_text: String = "Nothing happens."

func get_prompt() -> String:
	return prompt_text

func interact() -> String:
	return response_text
