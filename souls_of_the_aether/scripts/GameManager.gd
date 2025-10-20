extends Node

# Game state constants
enum GameState {
    MAIN_MENU,
    GAMEPLAY,
    DIALOGUE,
    INVENTORY,
    SKILL_TREE,
    PAUSE
}

# Platform detection
var is_html5 = false

# Player stats
var player_stats = {
    "health": 100,
    "max_health": 100,
    "mana": 50,
    "max_mana": 50,
    "experience": 0,
    "level": 1,
    "skill_points": 0,
    "morality": 0  # -100 to 100, negative is dark, positive is light
}

# Current game state
var current_state = GameState.MAIN_MENU

# Dimensions discovered
var dimensions_discovered = []

# Inventory items
var inventory = []

# Equipped items
var equipped_items = {
    "weapon": null,
    "armor": null,
    "accessory": null
}

# Unlocked skills
var unlocked_skills = []

# Completed quests
var completed_quests = []

# Active quests
var active_quests = []

# Companions
var companions = []

# Current dimension
var current_dimension = "spirit_realm"

# Signal for game state changes
signal game_state_changed(new_state)
signal player_stats_changed
signal inventory_changed
signal quest_updated(quest_id, status)

func _ready():
    # Initialize game
    
    # Detect platform
    is_html5 = OS.get_name() == "HTML5"
    
    # Connect to HTML5Helper signals if available
    if is_html5 and has_node("/root/HTML5Helper"):
        HTML5Helper.connect("html5_ready", self, "_on_html5_ready")
        
        # Load saved game data from local storage in HTML5
        yield(HTML5Helper, "html5_ready")
        _load_html5_save_data()
    
    # Initialize HTML5 UI controls if needed
    if is_html5:
        var html5_controls = load("res://scenes/ui/HTML5Controls.tscn").instance()
        get_tree().get_root().call_deferred("add_child", html5_controls)

# Change the game state
func change_game_state(new_state):
    var old_state = current_state
    current_state = new_state
    emit_signal("game_state_changed", new_state)
    
    # Handle state transition logic
    match new_state:
        GameState.GAMEPLAY:
            Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
        GameState.PAUSE:
            # Pause game logic
            get_tree().paused = true
        GameState.DIALOGUE:
            # Dialogue mode specific setup
            pass
    
    # Handle exiting previous state
    match old_state:
        GameState.PAUSE:
            get_tree().paused = false

# Add item to inventory
func add_item_to_inventory(item):
    inventory.append(item)
    emit_signal("inventory_changed")

# Remove item from inventory
func remove_item_from_inventory(item):
    inventory.erase(item)
    emit_signal("inventory_changed")

# Equip item
func equip_item(item, slot):
    if equipped_items[slot] != null:
        # Return previous item to inventory
        inventory.append(equipped_items[slot])
    
    equipped_items[slot] = item
    # Remove from inventory
    inventory.erase(item)
    emit_signal("inventory_changed")

# Update player stats
func update_player_stat(stat_name, value):
    if stat_name in player_stats:
        player_stats[stat_name] = value
        emit_signal("player_stats_changed")

# Add experience to player
func add_experience(amount):
    player_stats["experience"] += amount
    
    # Check for level up
    var experience_for_next_level = calculate_experience_for_level(player_stats["level"] + 1)
    
    if player_stats["experience"] >= experience_for_next_level:
        level_up()
    
    emit_signal("player_stats_changed")

# Level up the player
func level_up():
    player_stats["level"] += 1
    player_stats["skill_points"] += 1
    
    # Increase base stats
    player_stats["max_health"] += 10
    player_stats["health"] = player_stats["max_health"]
    player_stats["max_mana"] += 5
    player_stats["mana"] = player_stats["max_mana"]
    
    # TO DO: Play level up animation/sound

# Calculate experience needed for a given level
func calculate_experience_for_level(level):
    return 100 * (level - 1) * (level - 1)

# Update morality based on choices
func update_morality(value):
    player_stats["morality"] += value
    
    # Clamp morality between -100 and 100
    player_stats["morality"] = clamp(player_stats["morality"], -100, 100)
    emit_signal("player_stats_changed")

# Add new quest
func add_quest(quest):
    active_quests.append(quest)
    emit_signal("quest_updated", quest.id, "started")

# Complete quest
func complete_quest(quest_id):
    for i in range(active_quests.size()):
        if active_quests[i].id == quest_id:
            var completed_quest = active_quests[i]
            completed_quests.append(completed_quest)
            active_quests.remove(i)
            emit_signal("quest_updated", quest_id, "completed")
            return

# Unlock a new skill
func unlock_skill(skill_id):
    if player_stats["skill_points"] > 0 and not skill_id in unlocked_skills:
        unlocked_skills.append(skill_id)
        player_stats["skill_points"] -= 1
        emit_signal("player_stats_changed")
        return true
    return false

# Discover a new dimension
func discover_dimension(dimension_name):
    if not dimension_name in dimensions_discovered:
        dimensions_discovered.append(dimension_name)

# Change current dimension
func change_dimension(dimension_name):
    current_dimension = dimension_name
    # TO DO: Logic to handle dimension change (scene switch, etc)
    
# HTML5 specific save/load functions
func _on_html5_ready():
    print("HTML5 environment ready, initializing game for web")
    
    # Additional HTML5-specific initialization
    _initialize_html5_features()

func _initialize_html5_features():
    # Add HTML5-specific features
    print("Initializing HTML5 features")
    
    # Ensure proper touch controls are available if needed
    if HTML5Helper.is_mobile:
        # Setup mobile-specific features
        print("Mobile browser detected, setting up mobile UI")

# Save game data to HTML5 local storage
func save_game_html5():
    if not is_html5 or not has_node("/root/HTML5Helper"):
        return false
        
    print("Saving game to HTML5 local storage")
    
    # Convert game data to JSON
    var save_data = {
        "player_stats": player_stats,
        "dimensions_discovered": dimensions_discovered,
        "unlocked_skills": unlocked_skills,
        "settings": _get_game_settings()
    }
    
    var json_data = JSON.print(save_data)
    
    # Save to local storage
    HTML5Helper.save_to_local_storage("souls_of_the_aether_save", json_data)
    print("Game saved to HTML5 local storage")
    
    return true

# Load game data from HTML5 local storage
func _load_html5_save_data():
    if not is_html5 or not has_node("/root/HTML5Helper"):
        return false
    
    print("Loading game from HTML5 local storage")
    
    # Get data from local storage
    var json_data = HTML5Helper.load_from_local_storage("souls_of_the_aether_save")
    
    if json_data == null:
        print("No save data found in HTML5 local storage")
        return false
    
    # Parse JSON data
    var parse_result = JSON.parse(json_data)
    if parse_result.error != OK:
        print("Error parsing save data: ", parse_result.error_string)
        return false
    
    var save_data = parse_result.result
    
    # Load data into game
    if save_data.has("player_stats"):
        player_stats = save_data.player_stats
    
    if save_data.has("dimensions_discovered"):
        dimensions_discovered = save_data.dimensions_discovered
    
    if save_data.has("unlocked_skills"):
        unlocked_skills = save_data.unlocked_skills
    
    if save_data.has("settings"):
        _apply_game_settings(save_data.settings)
    
    print("Game loaded from HTML5 local storage")
    emit_signal("player_stats_changed")
    
    return true

# Helper function to get game settings
func _get_game_settings():
    var settings = {
        "sound_volume": AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master")),
        "fullscreen": OS.window_fullscreen,
        "vsync": OS.vsync_enabled
    }
    
    # Try to get the Music and SFX buses if they exist
    var music_idx = AudioServer.get_bus_index("Music")
    var sfx_idx = AudioServer.get_bus_index("SFX")
    
    if music_idx >= 0:
        settings["music_volume"] = AudioServer.get_bus_volume_db(music_idx)
    
    if sfx_idx >= 0:
        settings["sfx_volume"] = AudioServer.get_bus_volume_db(sfx_idx)
    
    return settings

# Helper function to apply game settings
func _apply_game_settings(settings):
    if settings.has("sound_volume"):
        AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), settings.sound_volume)
    
    if settings.has("music_volume") and AudioServer.get_bus_index("Music") >= 0:
        AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), settings.music_volume)
    
    if settings.has("sfx_volume") and AudioServer.get_bus_index("SFX") >= 0:
        AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), settings.sfx_volume)
    
    if settings.has("fullscreen") and not is_html5:
        OS.window_fullscreen = settings.fullscreen
    
    if settings.has("vsync"):
        OS.vsync_enabled = settings.vsync