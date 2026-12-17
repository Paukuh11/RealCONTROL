extends CanvasLayer

# To add a view: add an entry here and list its id in the "items" of a parent view.
const PAGES: Dictionary = {
	"main": {"title": "TERMINAL 01", "text": "SYSTEM READY.", "items": ["status", "messages", "files", "tasks"]},
	"status": {"title": "SYSTEM STATUS", "text": "TERMINAL: ONLINE\nCONNECTION: ACTIVE\nUSER: 0274\nACCESS LEVEL: 01\n\nSYSTEM TIME: 08:42:17\nLAST SYNC: 08:42:17\n\nALL SYSTEMS OPERATIONAL.", "items": []},
	"messages": {"title": "MESSAGES", "text": "INBOX", "items": ["message_assignment", "message_staff_meeting", "message_inspection"]},
	"message_staff_meeting": {
		"title": "MESSAGE",
		"from": "Office Administration",
		"subject": "Weekly Staff Meeting",
		"date": "Monday, 08:15",
		"text": "Good morning,\n\nThis is a reminder that the weekly staff meeting will take place on Friday at 09:00.\nPlease make sure to arrive on time.\n\nBest regards,\nOffice Administration",
		"items": [],
	},
	"message_inspection": {
		"title": "MESSAGE",
		"from": "IT Department",
		"subject": "Equipment Inspection",
		"date": "Tuesday, 10:30",
		"text": "Hello,\n\nWe will check all office computers on Thursday between 13:00 and 16:00.\nPlease save your work and close open programs before 13:00.\n\nThank you,\nIT Department",
		"items": [],
	},
	"message_confirmation": {
		"title": "MESSAGE",
		"from": "Office Administration",
		"subject": "Meeting Confirmation",
		"date": "Monday, 08:42",
		"text": "Good morning,\n\nThank you for your confirmation, received at 08:42.\nThe weekly staff meeting takes place on Friday at 09:00.\n\nBest regards,\nOffice Administration",
		"items": [],
	},
	"message_assignment": {
		"title": "MESSAGE",
		"from": "Office Administration",
		"subject": "First Assignment",
		"date": "Monday, 08:30",
		"text": "Good morning,\n\nPlease send us your confirmation of the weekly staff meeting time today.\nYou will find the assignment under TASKS.\nThe weekly schedule is available under FILES.\n\nThank you,\nOffice Administration",
		"items": [],
	},
	"tasks": {"title": "TASKS", "text": "ASSIGNMENT: CONFIRM STAFF MEETING\n\nCheck WEEKLY_SCHEDULE.txt under FILES.\nThen select the meeting time and press ENTER.", "items": ["answer_thursday", "answer_friday", "answer_friday_late"]},
	"answer_thursday": {"title": "THURSDAY 09:00", "correct": false, "items": []},
	"answer_friday": {"title": "FRIDAY 09:00", "correct": true, "items": []},
	"answer_friday_late": {"title": "FRIDAY 10:00", "correct": false, "items": []},
	"files": {"title": "FILES", "text": "DIRECTORY", "items": ["file_welcome", "file_office_rules", "file_schedule", "file_equipment"]},
	"file_welcome": {
		"title": "WELCOME.txt",
		"type": "TEXT FILE",
		"text": "WELCOME TO THE OFFICE\n\nWelcome to the company.\nWe are pleased to have you as part of our team.\n\nPlease remember to:\n* Arrive on time.\n* Keep your workspace organized.\n* Follow internal procedures.\n* Contact Office Administration if you need assistance.\n\nWe wish you a productive working experience.\nOffice Administration",
		"items": [],
	},
	"file_office_rules": {
		"title": "OFFICE_RULES.txt",
		"type": "TEXT FILE",
		"text": "OFFICE RULES\n\n* Record your working hours daily.\n* Report absences before 09:00.\n* Lock your computer when leaving your desk.\n* Keep confidential documents out of sight.\n* Leave shared rooms clean.",
		"items": [],
	},
	"file_schedule": {
		"title": "WEEKLY_SCHEDULE.txt",
		"type": "TEXT FILE",
		"text": "WEEKLY SCHEDULE\n\nMonday - Thursday    08:00 - 17:00\nFriday               08:00 - 15:00\nLunch break          12:00 - 12:45\n\nFriday, 09:00        Weekly staff meeting",
		"items": [],
	},
	"file_equipment": {
		"title": "EQUIPMENT.txt",
		"type": "TEXT FILE",
		"text": "OFFICE EQUIPMENT\n\n* Computer: Shut down at the end of the day.\n* Keyboard: Keep food and drinks away.\n* Printer: Refill paper when the tray is empty.\n* Telephone: Note missed calls.\n\nReport defects to the IT Department.",
		"items": [],
	},
}

@onready var screen: RichTextLabel = $Background/Screen

var _player: Node
var _page_id: String = "main"
var _selection: int = 0
var _history: Array[Dictionary] = []
# Not cleared in open(), so the read status lasts for the whole game session.
var _read_messages: Dictionary = {}
# Task progress also lasts for the whole game session.
var _task_done: bool = false
var _task_failed: bool = false

func open(player: Node) -> void:
	if visible or get_tree().paused:
		return

	_player = player
	_player.set_input_locked(true)
	_page_id = "main"
	_selection = 0
	_history.clear()
	_task_failed = false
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
	var items: Array = _items()
	if items.is_empty():
		return

	_selection = wrapi(_selection + step, 0, items.size())
	_render()

func _open_selected() -> void:
	var items: Array = _items()
	if items.is_empty():
		return

	if PAGES[items[_selection]].has("correct"):
		_submit_answer(PAGES[items[_selection]]["correct"])
		return

	_history.append({"page_id": _page_id, "selection": _selection})
	_page_id = items[_selection]
	_selection = 0
	if PAGES[_page_id].has("from"):
		_read_messages[_page_id] = true
	_render()

func _go_back() -> void:
	if _history.is_empty():
		return

	_task_failed = false
	var previous: Dictionary = _history.pop_back()
	_page_id = previous["page_id"]
	_selection = previous["selection"]
	_render()

func _render() -> void:
	var page: Dictionary = PAGES[_page_id]
	var items: Array = _items()
	var lines: PackedStringArray = [page["title"], ""]
	if page.has("from"):
		lines.append("FROM: %s" % page["from"])
		lines.append("SUBJECT: %s" % page["subject"])
		lines.append("DATE: %s" % page["date"])
		lines.append("")
	lines.append(_page_text())
	lines.append("")

	for index in items.size():
		var title: String = _item_label(items[index])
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

func _item_label(page_id: String) -> String:
	var page: Dictionary = PAGES[page_id]
	if page.has("type"):
		return "%-22s %s" % [page["title"], page["type"]]
	if not page.has("from"):
		return page["title"]

	var status: String = "READ" if _read_messages.has(page_id) else "UNREAD"
	return "%-8s %s - %s" % [status, page["from"], page["subject"]]

func _items() -> Array:
	if _page_id == "tasks" and _task_done:
		return []
	if _page_id == "messages" and _task_done:
		# Arrives once the first assignment is completed.
		return ["message_confirmation"] + PAGES[_page_id]["items"]
	return PAGES[_page_id]["items"]

func _submit_answer(correct: bool) -> void:
	_task_done = correct
	_task_failed = not correct
	if correct:
		_selection = 0
	_render()

func _page_text() -> String:
	if _page_id != "tasks":
		return PAGES[_page_id]["text"]
	if _task_done:
		return "ASSIGNMENT COMPLETED\n\nThank you. The meeting time has been confirmed.\nEmployee: 0274\n\nPrevious confirmation on file: 08:42."
	if _task_failed:
		return PAGES[_page_id]["text"] + "\n\nNOT CONFIRMED. Please check the schedule."
	return PAGES[_page_id]["text"]
