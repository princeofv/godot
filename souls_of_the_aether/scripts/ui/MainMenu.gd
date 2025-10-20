extends Control

# References to UI elements
onready var new_game_button = $MainContainer/MenuButtons/NewGameButton
onready var load_game_button = $MainContainer/MenuButtons/LoadGameButton
onready var options_button = $MainContainer/MenuButtons/OptionsButton
onready var quit_button = $MainContainer/MenuButtons/QuitButton
onready var save_slots_container = $SaveSlotsPanel/ScrollContainer/SaveSlots
onready var save_slots_panel = $SaveSlotsPanel
onready var options_panel = $OptionsPanel
onready var title_label = $MainContainer/TitleLabel
onready var version_label = $VersionLabel
onready var background = $ParallaxBackground

# References to audio elements
onready var background_music = $BackgroundMusic
onready var button_sound = $ButtonSound

# Constants
const SAVE_SLOT_SCENE = preload("res://scenes/ui/SaveSlotItem.tscn")
const VERSION = "0.1.0"

func _ready():
    # Set version label
    version_label.text = "v" + VERSION
    
    # Connect button signals
    new_game_button.connect("pressed", self, "_on_NewGameButton_pressed")
    load_game_button.connect("pressed", self, "_on_LoadGameButton_pressed")
    options_button.connect("pressed", self, "_on_OptionsButton_pressed")
    quit_button.connect("pressed", self, "_on_QuitButton_pressed")
    
    # Hide panels
    save_slots_panel.visible = false
    options_panel.visible = false
    
    # Start background effects
    _animate_background()
    
    # Play background music
    background_music.play()

func _animate_background():
    # Animate the parallax background
    var tween = Tween.new()
    add_child(tween)
    
    # Continuous subtle movement
    tween.interpolate_property(
        background.get_node("ParallaxLayer"), 
        "motion_offset", 
        Vector2.ZERO, 
        Vector2(100, 50),
        20.0,
        Tween.TRANS_SINE,
        Tween.EASE_IN_OUT
    )
    tween.start()
    
    # Loop the animation
    yield(tween, "tween_completed")
    tween.interpolate_property(
        background.get_node("ParallaxLayer"),
        "motion_offset",
        Vector2(100, 50),
        Vector2.ZERO,
        20.0,
        Tween.TRANS_SINE,
        Tween.EASE_IN_OUT
    )
    tween.start()
    
    yield(tween, "tween_completed")
    _animate_background()

# Button handlers
func _on_NewGameButton_pressed():
    button_sound.play()
    # Start a new game
    _start_new_game()

func _on_LoadGameButton_pressed():
    button_sound.play()
    # Show save slots panel
    save_slots_panel.visible = true
    _populate_save_slots()

func _on_OptionsButton_pressed():
    button_sound.play()
    # Show options panel
    options_panel.visible = true

func _on_QuitButton_pressed():
    button_sound.play()
    # Quit the game
    get_tree().quit()

# Save slots
func _populate_save_slots():
    # Clear existing slots
    for child in save_slots_container.get_children():
        child.queue_free()
    
    # Get save slots
    var save_slots = SaveManager.get_save_slots()
    
    # Add empty slot for new game
    var new_slot = SAVE_SLOT_SCENE.instance()
    new_slot.set_empty(true)
    new_slot.connect("slot_selected", self, "_on_save_slot_selected", ["new"])
    save_slots_container.add_child(new_slot)
    
    # Add existing save slots
    for slot_name in save_slots:
        var save_info = SaveManager.get_save_info(slot_name)
        if save_info:
            var slot = SAVE_SLOT_SCENE.instance()
            slot.initialize(save_info)
            slot.connect("slot_selected", self, "_on_save_slot_selected", [slot_name])
            save_slots_container.add_child(slot)

func _on_save_slot_selected(slot_name):
    save_slots_panel.visible = false
    button_sound.play()
    
    if slot_name == "new":
        _start_new_game()
    else:
        _load_game(slot_name)

# Game start functions
func _start_new_game():
    # Create new game state
    GameManager.player_stats = {
        "health": 100,
        "max_health": 100,
        "mana": 50,
        "max_mana": 50,
        "experience": 0,
        "level": 1,
        "skill_points": 0,
        "morality": 0
    }
    
    GameManager.inventory = []
    GameManager.equipped_items = {
        "weapon": null,
        "armor": null,
        "accessory": null
    }
    GameManager.dimensions_discovered = ["spirit_realm"]
    GameManager.unlocked_skills = []
    GameManager.completed_quests = []
    GameManager.active_quests = []
    
    # Start the intro scene
    _transition_to_scene("res://scenes/levels/IntroScene.tscn")

func _load_game(slot_name):
    if SaveManager.load_game(slot_name):
        # Success - go to last dimension
        var dimension_scene = "res://scenes/levels/" + GameManager.current_dimension.capitalize() + ".tscn"
        _transition_to_scene(dimension_scene)
    else:
        # Failed to load
        print("Failed to load game")
        # Show error dialog
        
# Scene transition
func _transition_to_scene(scene_path):
    # Fade out music
    var music_tween = Tween.new()
    add_child(music_tween)
    music_tween.interpolate_property(
        background_music,
        "volume_db",
        0.0,
        -40.0,
        1.0,
        Tween.TRANS_SINE,
        Tween.EASE_IN
    )
    music_tween.start()
    
    # Fade out screen
    var fade = ColorRect.new()
    fade.color = Color(0, 0, 0, 0)
    fade.rect_size = Vector2(1280, 720)
    fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(fade)
    
    var tween = Tween.new()
    add_child(tween)
    tween.interpolate_property(
        fade,
        "color",
        Color(0, 0, 0, 0),
        Color(0, 0, 0, 1),
        1.0,
        Tween.TRANS_SINE,
        Tween.EASE_IN
    )
    tween.start()
    
    # Change scene after fade
    yield(tween, "tween_completed")
    get_tree().change_scene(scene_path)

func _on_back_button_pressed():
    button_sound.play()
    save_slots_panel.visible = false
    options_panel.visible = false