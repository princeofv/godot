extends Node

# Save file constants
const SAVE_DIR = "user://saves/"
const SAVE_FILE_EXTENSION = ".json"
const SAVE_GAME_VERSION = 1

func _ready():
    # Create save directory if it doesn't exist
    var dir = Directory.new()
    if !dir.dir_exists(SAVE_DIR):
        dir.make_dir_recursive(SAVE_DIR)

# Save the current game state
func save_game(slot_name):
    var save_path = SAVE_DIR + slot_name + SAVE_FILE_EXTENSION
    var save_data = _collect_save_data()
    
    # Create save file
    var file = File.new()
    var error = file.open(save_path, File.WRITE)
    
    if error == OK:
        file.store_line(to_json(save_data))
        file.close()
        return true
    else:
        print("Error saving game: " + str(error))
        return false

# Load a saved game
func load_game(slot_name):
    var save_path = SAVE_DIR + slot_name + SAVE_FILE_EXTENSION
    var file = File.new()
    
    if !file.file_exists(save_path):
        print("Save file not found: " + save_path)
        return false
    
    var error = file.open(save_path, File.READ)
    if error != OK:
        print("Error opening save file: " + str(error))
        return false
    
    var save_data_json = file.get_as_text()
    file.close()
    
    var save_data = parse_json(save_data_json)
    if save_data:
        _apply_save_data(save_data)
        return true
    else:
        print("Invalid save data")
        return false

# Collect all game data for saving
func _collect_save_data():
    var save_data = {
        "version": SAVE_GAME_VERSION,
        "timestamp": OS.get_unix_time(),
        "player_stats": GameManager.player_stats,
        "inventory": GameManager.inventory,
        "equipped_items": GameManager.equipped_items,
        "dimensions_discovered": GameManager.dimensions_discovered,
        "unlocked_skills": GameManager.unlocked_skills,
        "completed_quests": GameManager.completed_quests,
        "active_quests": GameManager.active_quests,
        "companions": GameManager.companions,
        "current_dimension": GameManager.current_dimension,
        "moral_choices": MoralitySystem.moral_choices,
        # Add any other game state you want to save
    }
    
    return save_data

# Apply loaded data to the game state
func _apply_save_data(save_data):
    # Check version compatibility
    if "version" in save_data and save_data["version"] <= SAVE_GAME_VERSION:
        # Apply player stats
        if "player_stats" in save_data:
            GameManager.player_stats = save_data["player_stats"]
        
        # Apply inventory
        if "inventory" in save_data:
            GameManager.inventory = save_data["inventory"]
        
        # Apply equipped items
        if "equipped_items" in save_data:
            GameManager.equipped_items = save_data["equipped_items"]
        
        # Apply dimensions
        if "dimensions_discovered" in save_data:
            GameManager.dimensions_discovered = save_data["dimensions_discovered"]
        
        # Apply skills
        if "unlocked_skills" in save_data:
            GameManager.unlocked_skills = save_data["unlocked_skills"]
        
        # Apply quests
        if "completed_quests" in save_data:
            GameManager.completed_quests = save_data["completed_quests"]
        
        if "active_quests" in save_data:
            GameManager.active_quests = save_data["active_quests"]
        
        # Apply companions
        if "companions" in save_data:
            GameManager.companions = save_data["companions"]
        
        # Apply current dimension
        if "current_dimension" in save_data:
            GameManager.current_dimension = save_data["current_dimension"]
        
        # Apply moral choices
        if "moral_choices" in save_data:
            MoralitySystem.moral_choices = save_data["moral_choices"]
        
        # Check morality path
        MoralitySystem._check_morality_path()
        
        # Notify that player stats have changed
        GameManager.emit_signal("player_stats_changed")
        GameManager.emit_signal("inventory_changed")
        
        return true
    else:
        print("Save version incompatible")
        return false

# Get a list of all save slots
func get_save_slots():
    var save_slots = []
    var dir = Directory.new()
    
    if dir.open(SAVE_DIR) == OK:
        dir.list_dir_begin(true, true)
        var file_name = dir.get_next()
        
        while file_name != "":
            if file_name.ends_with(SAVE_FILE_EXTENSION):
                # Remove extension
                var slot_name = file_name.substr(0, file_name.length() - SAVE_FILE_EXTENSION.length())
                save_slots.append(slot_name)
            file_name = dir.get_next()
    
    return save_slots

# Get save info without loading the full game
func get_save_info(slot_name):
    var save_path = SAVE_DIR + slot_name + SAVE_FILE_EXTENSION
    var file = File.new()
    
    if !file.file_exists(save_path):
        return null
    
    var error = file.open(save_path, File.READ)
    if error != OK:
        return null
    
    var save_data = parse_json(file.get_as_text())
    file.close()
    
    if save_data:
        # Return only the metadata, not the full save
        var save_info = {
            "slot_name": slot_name,
            "timestamp": save_data.get("timestamp", 0),
            "level": save_data.get("player_stats", {}).get("level", 1),
            "current_dimension": save_data.get("current_dimension", ""),
            "play_time": save_data.get("play_time", 0)
        }
        
        # Convert timestamp to readable date
        var datetime = OS.get_datetime_from_unix_time(save_info["timestamp"])
        save_info["date"] = "%04d/%02d/%02d %02d:%02d" % [
            datetime["year"], 
            datetime["month"], 
            datetime["day"],
            datetime["hour"],
            datetime["minute"]
        ]
        
        return save_info
    
    return null

# Delete a save slot
func delete_save(slot_name):
    var save_path = SAVE_DIR + slot_name + SAVE_FILE_EXTENSION
    var dir = Directory.new()
    
    if dir.file_exists(save_path):
        var error = dir.remove(save_path)
        if error == OK:
            return true
    
    return false