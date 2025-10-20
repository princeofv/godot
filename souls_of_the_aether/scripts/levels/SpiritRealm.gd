extends Node2D

# UI references
onready var health_bar = $UI/HealthBar
onready var health_label = $UI/HealthBar/HealthLabel
onready var mana_bar = $UI/ManaBar
onready var mana_label = $UI/ManaBar/ManaLabel
onready var pause_menu = $UI/PauseMenu
onready var resume_button = $UI/PauseMenu/VBoxContainer/ResumeButton
onready var save_button = $UI/PauseMenu/VBoxContainer/SaveButton
onready var options_button = $UI/PauseMenu/VBoxContainer/OptionsButton
onready var quit_button = $UI/PauseMenu/VBoxContainer/QuitButton

# Dimension properties
var realm_name = "Spirit Realm"
var ambient_sound_volume = -10.0
var ambient_sound_pitch = 0.9

# Level references
onready var player = $Player
onready var dimension_rift = $DimensionRift

func _ready():
    # Set the game state to gameplay
    GameManager.change_game_state(GameManager.GameState.GAMEPLAY)
    
    # Connect buttons
    resume_button.connect("pressed", self, "_on_resume_button_pressed")
    save_button.connect("pressed", self, "_on_save_button_pressed")
    options_button.connect("pressed", self, "_on_options_button_pressed")
    quit_button.connect("pressed", self, "_on_quit_button_pressed")
    
    # Connect game state changes
    GameManager.connect("game_state_changed", self, "_on_game_state_changed")
    GameManager.connect("player_stats_changed", self, "_update_ui")
    
    # Connect player signals
    player.connect("health_changed", self, "_on_player_health_changed")
    
    # Initialize UI
    _update_ui()
    
    # Pulse dimension rift effect
    dimension_rift.pulse(2.0, 1.5)

# Update UI with current player stats
func _update_ui():
    # Set health bar
    var health = GameManager.player_stats["health"]
    var max_health = GameManager.player_stats["max_health"]
    health_bar.max_value = max_health
    health_bar.value = health
    health_label.text = "Health: %d/%d" % [health, max_health]
    
    # Set mana bar
    var mana = GameManager.player_stats["mana"]
    var max_mana = GameManager.player_stats["max_mana"]
    mana_bar.max_value = max_mana
    mana_bar.value = mana
    mana_label.text = "Mana: %d/%d" % [mana, max_mana]

# Handle game state changes
func _on_game_state_changed(new_state):
    match new_state:
        GameManager.GameState.PAUSE:
            pause_menu.visible = true
        GameManager.GameState.GAMEPLAY:
            pause_menu.visible = false

# Handle player input
func _input(event):
    if event.is_action_pressed("pause"):
        if GameManager.current_state == GameManager.GameState.GAMEPLAY:
            GameManager.change_game_state(GameManager.GameState.PAUSE)
        elif GameManager.current_state == GameManager.GameState.PAUSE:
            GameManager.change_game_state(GameManager.GameState.GAMEPLAY)

# Pause menu buttons
func _on_resume_button_pressed():
    GameManager.change_game_state(GameManager.GameState.GAMEPLAY)

func _on_save_button_pressed():
    # Create a save slot with a timestamp
    var datetime = OS.get_datetime()
    var save_name = "save_%04d%02d%02d_%02d%02d%02d" % [
        datetime["year"], datetime["month"], datetime["day"],
        datetime["hour"], datetime["minute"], datetime["second"]
    ]
    
    if SaveManager.save_game(save_name):
        # Show saved message
        var label = Label.new()
        label.text = "Game Saved!"
        label.align = Label.ALIGN_CENTER
        label.rect_position = Vector2(540, 300)
        add_child(label)
        
        # Remove after a few seconds
        yield(get_tree().create_timer(2.0), "timeout")
        label.queue_free()

func _on_options_button_pressed():
    # TO DO: Show options menu
    pass

func _on_quit_button_pressed():
    # Return to main menu
    get_tree().change_scene("res://scenes/ui/MainMenu.tscn")

# Player events
func _on_player_health_changed(new_health):
    _update_ui()