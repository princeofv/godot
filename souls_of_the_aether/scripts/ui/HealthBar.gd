extends Control

# References to UI elements
onready var health_bar = $HealthBar
onready var health_text = $HealthText
onready var damage_bar = $DamageBar
onready var tween = $Tween

# Health bar properties
export var bar_colors = {
    "high": Color("2eff27"),  # Green
    "medium": Color("ffff00"),  # Yellow
    "low": Color("ff4f4f"),  # Red
    "damage": Color("950000")  # Dark Red
}

# Health thresholds
const MEDIUM_HEALTH_THRESHOLD = 0.6  # 60%
const LOW_HEALTH_THRESHOLD = 0.3  # 30%

# Current health values
var max_health = 100
var current_health = 100
var displayed_health = 100  # For smooth transitions

func _ready():
    # Initialize bars
    update_health_bar(current_health, max_health)
    
    # Connect to player health changed signal
    var player = get_tree().get_nodes_in_group("player")
    if player.size() > 0:
        player[0].connect("health_changed", self, "_on_player_health_changed")
        
        # Get initial health values from GameManager
        max_health = GameManager.player_stats["max_health"]
        current_health = GameManager.player_stats["health"]
        displayed_health = current_health
        
        # Update UI with initial values
        update_health_bar(current_health, max_health)

# Update health bar with new values
func update_health_bar(new_health, max_health):
    # Calculate health percentage
    var health_percent = float(new_health) / max_health
    
    # Update main health bar instantly
    health_bar.value = health_percent * 100
    
    # Update health text
    health_text.text = str(new_health) + " / " + str(max_health)
    
    # Change color based on health percentage
    if health_percent <= LOW_HEALTH_THRESHOLD:
        health_bar.self_modulate = bar_colors.low
    elif health_percent <= MEDIUM_HEALTH_THRESHOLD:
        health_bar.self_modulate = bar_colors.medium
    else:
        health_bar.self_modulate = bar_colors.high
    
    # If it's a damage event (health decreased)
    if new_health < displayed_health:
        # Set damage bar to the old value
        damage_bar.value = float(displayed_health) / max_health * 100
        
        # Animate damage bar down to current health
        tween.interpolate_property(
            damage_bar, 
            "value", 
            damage_bar.value, 
            health_percent * 100, 
            0.7, 
            Tween.TRANS_LINEAR, 
            Tween.EASE_IN
        )
        tween.start()
        
        # Add a small shake to the UI when hit
        shake_bar(0.1)
    
    # Update displayed health
    displayed_health = new_health

# Shake the health bar when taking damage
func shake_bar(intensity = 0.1):
    var initial_pos = rect_position
    
    # Create shake tween
    var shake_tween = Tween.new()
    add_child(shake_tween)
    
    # Shake effect - offset, then return to position
    shake_tween.interpolate_property(
        self,
        "rect_position",
        initial_pos + Vector2(rand_range(-5, 5) * intensity, rand_range(-5, 5) * intensity),
        initial_pos,
        0.2,
        Tween.TRANS_ELASTIC,
        Tween.EASE_OUT
    )
    shake_tween.start()
    
    # Remove the tween when finished
    yield(shake_tween, "tween_completed")
    shake_tween.queue_free()

# Called when player health changes
func _on_player_health_changed(new_health):
    update_health_bar(new_health, max_health)