extends Control

@onready var letters : PanelContainer = $tabs/qwerty
@onready var numbers : PanelContainer = $"tabs/123"
@onready var anim : AnimationPlayer = $anim
var text_box : LineEdit
var prev_focus : Control
var button_coordinates : Vector2i


func get_button_coordinates(button : Button) -> Vector2i:
	var parent : HBoxContainer = button.get_parent()
	var row : int = parent.get_parent().get_children().find(parent)
	var column : int = parent.get_children().find(button)
	return Vector2i(column, row)


func find_button_from_coordinates(coordinates : Vector2i) -> Button:
	var button : Button
	if numbers.visible:
		var row : HBoxContainer = numbers.get_child(coordinates.y)
		button = row.get_child(coordinates.x)
	elif letters.visible:
		var row : HBoxContainer = letters.get_child(coordinates.y)
		button = row.get_child(coordinates.x)
	return button


func _ready() -> void:
	var l_vbox : VBoxContainer = letters.get_child(0)
	for i : int in range(l_vbox.get_child_count()):
		if i == 0: continue
		var hbox : HBoxContainer = l_vbox.get_child(i)
		for j : int in range(hbox.get_child_count()):
			var key : Button = hbox.get_child(j)
			key.pressed.connect(func() -> void: ## dont connect it directly to the signal so i can pass in the key
				_on_virtual_key_pressed(key))
	var n_vbox : VBoxContainer = numbers.get_child(0)
	var rows : int = n_vbox.get_child_count()
	for i : int in range(n_vbox.get_child_count()):
		if i == 0: continue
		var hbox : HBoxContainer = n_vbox.get_child(i)
		var keys : int = hbox.get_child_count()
		for j : int in range(keys):
			var key : Button = hbox.get_child(j)
			key.set_focus_neighbor(SIDE_LEFT, key.get_path_to(hbox.get_child((j - 1) % keys)))
			key.set_focus_neighbor(SIDE_RIGHT, key.get_path_to(hbox.get_child((j + 1) % keys)))
			var top_hbox : HBoxContainer = n_vbox.get_child((i - 1) % rows)
			key.set_focus_neighbor(SIDE_TOP, key.get_path_to(top_hbox.get_child(mini(j, top_hbox.get_child_count() - 1))))
			var bottom_hbox : HBoxContainer = n_vbox.get_child((i + 1) % rows)
			key.set_focus_neighbor(SIDE_BOTTOM, key.get_path_to(bottom_hbox.get_child(mini(j, bottom_hbox.get_child_count() - 1))))
			key.pressed.connect(func() -> void: ## dont connect it directly to the signal so i can pass in the key
				_on_virtual_key_pressed(key))


func _on_virtual_key_pressed(key : Button) -> void:
	if not text_box: return
	text_box.text = str(text_box.text + key.text)


func _input(event: InputEvent) -> void:
	if not event is InputEventJoypadButton: return
	match event.button_index:
		JOY_BUTTON_B:
			if not visible: return
			anim.play("close")
			prev_focus.grab_focus()
		
		JOY_BUTTON_A:
			if visible || not text_box: return
			anim.play("open")
			show()
			numbers.call_deferred("grab_focus")


func _on_back_pressed() -> void:
	if not text_box: return
	text_box.text = text_box.text.erase(text_box.text.length() - 1)


func _on_dot_pressed() -> void:
	if not text_box: return
	text_box.text = str(text_box.text + ".")


