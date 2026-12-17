extends Interactable
class_name TerminalInteractable

func _perform_interaction(interactor: Node) -> void:
	var terminal := get_tree().get_first_node_in_group("computer_terminal")
	if terminal:
		terminal.open(interactor)
