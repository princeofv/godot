extends Panel

# Signal when slot is selected
signal slot_selected

var slot_name = ""
var is_empty = false

# UI references
onready var slot_name_label = $HBoxContainer/VBoxContainer/SlotName
onready var level_value = $HBoxContainer/VBoxContainer/Info/LevelValue
onready var dimension_value = $HBoxContainer/VBoxContainer/Info/DimensionValue
onready var date_label = $HBoxContainer/VBoxContainer/Date
onready var empty_label = $HBoxContainer/VBoxContainer/EmptyLabel
onready var info_container = $HBoxContainer/VBoxContainer/Info
onready var load_button = $HBoxContainer/Button

# Initialize with save data
func initialize(save_info):
    slot_name = save_info["slot_name"]
    slot_name_label.text = "Save Slot: " + slot_name
    level_value.text = str(save_info["level"])
    dimension_value.text = save_info["current_dimension"].capitalize().replace("_", " ")
    date_label.text = save_info["date"]
    
    # Show info, hide empty label
    info_container.visible = true
    empty_label.visible = false
    load_button.text = "Load"
    is_empty = false

# Set as empty slot
func set_empty(empty = true):
    is_empty = empty
    
    if empty:
        slot_name_label.text = "New Game"
        info_container.visible = false
        empty_label.visible = true
        load_button.text = "Create"

func _on_Button_pressed():
    emit_signal("slot_selected")