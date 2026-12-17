extends CanvasLayer

# To add a view: add an entry here and list its id in the "items" of a parent view.
const PAGES: Dictionary = {
	"main": {"title": "TERMINAL 01", "text": "SYSTEM READY.", "items": ["status", "messages", "files"]},
	"status": {"title": "SYSTEM STATUS", "text": "TERMINAL: ONLINE\nCONNECTION: ACTIVE\nUSER: UNKNOWN\nACCESS LEVEL: 01\n\nSYSTEM TIME: 08:42:17\nLAST SYNC: 08:42:17\n\nALL SYSTEMS OPERATIONAL.", "items": []},
	"messages": {"title": "MESSAGES", "text": "NO MESSAGES.", "items": []},
	"files": {"title": "FILES", "text": "NO FILES.", "items": []},
}

@onready var screen: RichTextLabel = $Background/Screen

var _player: Node
var _page_id: String = "main"
var _selection: int = 0
var _history: Array[Dictionary] = []

func open(player: Node) -> void:
	if visible or get_tree().paused:
		return

	_player = player
	_player.set_input_locked(true)
	_page_id = "main"
	_selection = 0
	_history.clear()
	_render()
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
	if not visible:
		return

	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
		return

	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return

	match key.keycode:
		KEY_UP:
			_move_selection(-1)
		KEY_DOWN:
			_move_selection(1)
		KEY_ENTER, KEY_KP_ENTER:
			_open_selected()
		KEY_BACKSPACE:
			_go_back()
		_:
			return

	get_viewport().set_input_as_handled()

func _exit_tree() -> void:
	close()

func _move_selection(step: int) -> void:
	var items: Array = PAGES[_page_id]["items"]
	if items.is_empty():
		return

	_selection = wrapi(_selection + step, 0, items.size())
	_render()

func _open_selected() -> void:
	var items: Array = PAGES[_page_id]["items"]
	if items.is_empty():
		return

	_history.append({"page_id": _page_id, "selection": _selection})
	_page_id = items[_selection]
	_selection = 0
	_render()

func _go_back() -> void:
	if _history.is_empty():
		return

	var previous: Dictionary = _history.pop_back()
	_page_id = previous["page_id"]
	_selection = previous["selection"]
	_render()

func _render() -> void:
	var page: Dictionary = PAGES[_page_id]
	var items: Array = page["items"]
	var lines: PackedStringArray = [page["title"], "", page["text"], ""]

	for index in items.size():
		var title: String = PAGES[items[index]]["title"]
		if index == _selection:
			lines.append("[bgcolor=#33e659][color=#000000]> %s [/color][/bgcolor]" % title)
		else:
			lines.append("  %s" % title)

	lines.append("")
	lines.append("")
	if not items.is_empty():
		lines.append("[lb]UP/DOWN] SELECT   [lb]ENTER] OPEN")
	if not _history.is_empty():
		lines.append("[lb]BACKSPACE] BACK")
	lines.append("[lb]ESC] CLOSE")

	screen.text = "\n".join(lines)
