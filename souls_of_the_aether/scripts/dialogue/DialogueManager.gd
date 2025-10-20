extends Node

# Structure of a dialogue entry:
# {
#   "id": "unique_dialogue_id",
#   "speaker": "Character Name", 
#   "portrait": "res://assets/portraits/character.svg",
#   "text": "Dialogue text",
#   "choices": [
#     {
#       "text": "Choice 1",
#       "next_id": "next_dialogue_id_1",
#       "morality_change": 10
#     },
#     {
#       "text": "Choice 2",
#       "next_id": "next_dialogue_id_2",
#       "morality_change": -5
#     }
#   ],
#   "next_id": "next_dialogue_id" // Used if no choices
# }

# Dictionary of all loaded dialogues
var dialogues = {}

# Current active dialogue
var current_dialogue = null
var current_dialogue_id = ""

# Signal when dialogue is ready to be displayed
signal dialogue_ready(dialogue_entry)
signal dialogue_ended

func _ready():
    # Load dialogue data
    _load_dialogues()

# Load all dialogue files
func _load_dialogues():
    var dialogue_files = _get_dialogue_files()
    
    for file_path in dialogue_files:
        var dialogue_data = _load_dialogue_file(file_path)
        
        # Add dialogues to the main dictionary
        for dialogue_id in dialogue_data:
            dialogues[dialogue_id] = dialogue_data[dialogue_id]

# Get all dialogue JSON files
func _get_dialogue_files():
    var files = []
    var dir = Directory.new()
    
    if dir.open("res://assets/dialogues") == OK:
        dir.list_dir_begin(true, true)
        var file_name = dir.get_next()
        
        while file_name != "":
            if file_name.ends_with(".json"):
                files.append("res://assets/dialogues/" + file_name)
            file_name = dir.get_next()
    
    return files

# Load a single dialogue file
func _load_dialogue_file(file_path):
    var file = File.new()
    var dialogue_data = {}
    
    if file.open(file_path, File.READ) == OK:
        var text = file.get_as_text()
        file.close()
        
        var json_result = JSON.parse(text)
        if json_result.error == OK:
            dialogue_data = json_result.result
    
    return dialogue_data

# Start a dialogue by ID
func start_dialogue(dialogue_id):
    if dialogue_id in dialogues:
        GameManager.change_game_state(GameManager.GameState.DIALOGUE)
        current_dialogue_id = dialogue_id
        current_dialogue = dialogues[dialogue_id]
        emit_signal("dialogue_ready", current_dialogue)
    else:
        print("Dialogue not found: " + dialogue_id)

# Advance dialogue to next dialogue or make a choice
func advance_dialogue(choice_index = -1):
    var next_id = ""
    
    if choice_index >= 0 and "choices" in current_dialogue and choice_index < current_dialogue["choices"].size():
        # Process choice
        var choice = current_dialogue["choices"][choice_index]
        next_id = choice["next_id"]
        
        # Apply morality change if specified
        if "morality_change" in choice:
            MoralitySystem.record_choice(current_dialogue_id, choice["morality_change"])
    elif "next_id" in current_dialogue:
        # Move to next dialogue without choice
        next_id = current_dialogue["next_id"]
    
    # Check if dialogue ends
    if next_id == "" or not next_id in dialogues:
        end_dialogue()
        return
    
    # Set next dialogue
    current_dialogue_id = next_id
    current_dialogue = dialogues[next_id]
    emit_signal("dialogue_ready", current_dialogue)

# End current dialogue
func end_dialogue():
    current_dialogue = null
    current_dialogue_id = ""
    GameManager.change_game_state(GameManager.GameState.GAMEPLAY)
    emit_signal("dialogue_ended")

# Check if a dialogue has been seen before (for conditional logic)
func has_seen_dialogue(dialogue_id):
    # TO DO: Implement dialogue history tracking
    return false

# Get a dialogue entry without starting a conversation (for previews)
func get_dialogue(dialogue_id):
    if dialogue_id in dialogues:
        return dialogues[dialogue_id]
    return null
    
# Create a procedural dialogue based on parameters
func create_procedural_dialogue(speaker, text, choices = []):
    var dialogue_id = "procedural_" + str(OS.get_unix_time())
    
    var dialogue_entry = {
        "id": dialogue_id,
        "speaker": speaker,
        "text": text
    }
    
    if choices.size() > 0:
        dialogue_entry["choices"] = choices
    
    dialogues[dialogue_id] = dialogue_entry
    return dialogue_id