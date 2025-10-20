extends Node

# Morality thresholds
const DARK_THRESHOLD = -50
const LIGHT_THRESHOLD = 50

# Morality paths
enum MoralityPath {
    NEUTRAL,
    LIGHT,
    DARK
}

# Current morality path based on player's morality score
var current_path = MoralityPath.NEUTRAL

# Dictionary of all moral choices made by the player
var moral_choices = {}

# Signal for path changes
signal morality_path_changed(new_path)

func _ready():
    # Connect to the player stats changed signal
    GameManager.connect("player_stats_changed", self, "_check_morality_path")

# Record a moral choice
func record_choice(choice_id, choice_value):
    moral_choices[choice_id] = choice_value
    GameManager.update_morality(choice_value)

# Get the player's current morality value
func get_morality_value():
    return GameManager.player_stats["morality"]

# Check if player's morality path has changed
func _check_morality_path():
    var morality = GameManager.player_stats["morality"]
    var new_path
    
    if morality <= DARK_THRESHOLD:
        new_path = MoralityPath.DARK
    elif morality >= LIGHT_THRESHOLD:
        new_path = MoralityPath.LIGHT
    else:
        new_path = MoralityPath.NEUTRAL
    
    if new_path != current_path:
        current_path = new_path
        emit_signal("morality_path_changed", new_path)

# Get the current path name as a string
func get_path_name():
    match current_path:
        MoralityPath.DARK:
            return "Dark"
        MoralityPath.LIGHT:
            return "Light"
        _:
            return "Neutral"

# Get special dialogue based on morality path
func get_morality_dialogue(neutral_text, light_text, dark_text):
    match current_path:
        MoralityPath.DARK:
            return dark_text
        MoralityPath.LIGHT:
            return light_text
        _:
            return neutral_text

# Apply morality effects to player stats
func apply_morality_effects():
    match current_path:
        MoralityPath.DARK:
            # Dark path bonuses and penalties
            pass
        MoralityPath.LIGHT:
            # Light path bonuses and penalties
            pass
        _:
            # Neutral effects
            pass