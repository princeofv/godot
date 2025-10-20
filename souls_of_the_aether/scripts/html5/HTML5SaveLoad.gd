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
    if not is_html5 or not HTML5Helper:
        return
        
    print("Saving game to HTML5 local storage")
    
    # Convert game data to JSON
    var save_data = {
        "player_stats": player_stats,
        "dimensions_discovered": dimensions_discovered,
        "inventory": _serialize_inventory(),
        "equipped_items": _serialize_equipped_items(),
        "unlocked_skills": unlocked_skills,
        "completed_quests": _serialize_quests(completed_quests),
        "active_quests": _serialize_quests(active_quests),
        "settings": _get_game_settings()
    }
    
    var json_data = JSON.print(save_data)
    
    # Save to local storage
    HTML5Helper.save_to_local_storage("souls_of_the_aether_save", json_data)
    print("Game saved to HTML5 local storage")
    
    return true

# Load game data from HTML5 local storage
func _load_html5_save_data():
    if not is_html5 or not HTML5Helper:
        return
    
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
    
    if save_data.has("inventory"):
        inventory = _deserialize_inventory(save_data.inventory)
    
    if save_data.has("equipped_items"):
        equipped_items = _deserialize_equipped_items(save_data.equipped_items)
    
    if save_data.has("unlocked_skills"):
        unlocked_skills = save_data.unlocked_skills
    
    if save_data.has("completed_quests"):
        completed_quests = _deserialize_quests(save_data.completed_quests)
    
    if save_data.has("active_quests"):
        active_quests = _deserialize_quests(save_data.active_quests)
    
    if save_data.has("settings"):
        _apply_game_settings(save_data.settings)
    
    print("Game loaded from HTML5 local storage")
    emit_signal("player_stats_changed")
    emit_signal("inventory_changed")
    
    return true

# Helper function to serialize inventory items
func _serialize_inventory():
    var serialized = []
    for item in inventory:
        serialized.append({
            "id": item.id,
            "name": item.name,
            "type": item.type,
            "quantity": item.quantity,
            "stats": item.stats
        })
    return serialized

# Helper function to deserialize inventory items
func _deserialize_inventory(data):
    var deserialized = []
    for item_data in data:
        var item = {
            "id": item_data.id,
            "name": item_data.name,
            "type": item_data.type,
            "quantity": item_data.quantity,
            "stats": item_data.stats
        }
        deserialized.append(item)
    return deserialized

# Helper function to serialize equipped items
func _serialize_equipped_items():
    var serialized = {}
    for slot in equipped_items:
        if equipped_items[slot] != null:
            serialized[slot] = {
                "id": equipped_items[slot].id,
                "name": equipped_items[slot].name,
                "type": equipped_items[slot].type,
                "stats": equipped_items[slot].stats
            }
        else:
            serialized[slot] = null
    return serialized

# Helper function to deserialize equipped items
func _deserialize_equipped_items(data):
    var deserialized = {}
    for slot in data:
        if data[slot] != null:
            deserialized[slot] = {
                "id": data[slot].id,
                "name": data[slot].name,
                "type": data[slot].type,
                "stats": data[slot].stats
            }
        else:
            deserialized[slot] = null
    return deserialized

# Helper function to serialize quests
func _serialize_quests(quest_list):
    var serialized = []
    for quest in quest_list:
        serialized.append({
            "id": quest.id,
            "title": quest.title,
            "description": quest.description,
            "progress": quest.progress,
            "objectives": quest.objectives
        })
    return serialized

# Helper function to deserialize quests
func _deserialize_quests(data):
    var deserialized = []
    for quest_data in data:
        var quest = {
            "id": quest_data.id,
            "title": quest_data.title,
            "description": quest_data.description,
            "progress": quest_data.progress,
            "objectives": quest_data.objectives
        }
        deserialized.append(quest)
    return deserialized

# Helper function to get game settings
func _get_game_settings():
    return {
        "sound_volume": AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master")),
        "music_volume": AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")),
        "sfx_volume": AudioServer.get_bus_volume_db(AudioServer.get_bus_index("SFX")),
        "fullscreen": OS.window_fullscreen,
        "vsync": OS.vsync_enabled
    }

# Helper function to apply game settings
func _apply_game_settings(settings):
    if settings.has("sound_volume"):
        AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), settings.sound_volume)
    
    if settings.has("music_volume"):
        AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), settings.music_volume)
    
    if settings.has("sfx_volume"):
        AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), settings.sfx_volume)
    
    if settings.has("fullscreen") and not is_html5:
        OS.window_fullscreen = settings.fullscreen
    
    if settings.has("vsync"):
        OS.vsync_enabled = settings.vsync