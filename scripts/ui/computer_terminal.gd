extends CanvasLayer

var _player: Node

func open(player: Node) -> void:
	if visible or get_tree().paused:
		return

	_player = player
	_player.set_input_locked(true)
	visible = true

func close() -> void:
	if not visible:
		return

	visible = false
	if is_instance_valid(_player):
		_player.set_input_locked(false)
	_player = null

# _input() runs before the pause menu's _unhandled_input().
func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()

func _exit_tree() -> void:
	close()
