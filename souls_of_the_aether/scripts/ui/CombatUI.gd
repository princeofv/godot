extends CanvasLayer

# References to UI elements
onready var combo_label = $ComboContainer/ComboLabel
onready var combo_timer = $ComboContainer/ComboTimer
onready var combo_container = $ComboContainer
onready var hit_effect_container = $HitEffectContainer

# Preload the hit effect scene
const HitEffect = preload("res://scenes/ui/HitEffect.tscn")

func _ready():
    # Hide combo counter initially
    combo_container.visible = false
    
    # Connect to combat manager signals
    CombatManager.connect("combo_updated", self, "_on_combo_updated")
    CombatManager.connect("hit_landed", self, "_on_hit_landed")

func _on_combo_updated(combo_count, time_remaining):
    if combo_count > 0:
        # Show and update combo counter
        combo_container.visible = true
        combo_label.text = str(combo_count) + "x Combo"
        
        # Update combo timer progress bar
        combo_timer.value = (time_remaining / CombatManager.COMBO_WINDOW) * 100
        
        # Make combo label pulse on hit
        var tween = Tween.new()
        add_child(tween)
        tween.interpolate_property(
            combo_label,
            "rect_scale",
            Vector2(1.2, 1.2),
            Vector2(1.0, 1.0),
            0.2,
            Tween.TRANS_BACK,
            Tween.EASE_OUT
        )
        tween.start()
        
        # Clean up tween when done
        yield(tween, "tween_completed")
        tween.queue_free()
    else:
        # Hide combo counter when combo ends
        combo_container.visible = false

func _on_hit_landed(attacker, target, damage, effect_type):
    # Create hit effect at the target's position
    var hit_effect = HitEffect.instance()
    hit_effect_container.add_child(hit_effect)
    
    # Position the hit effect
    hit_effect.rect_position = get_viewport().canvas_transform.xform(target.global_position)
    hit_effect.rect_position.y -= 30  # Position above the target
    
    # Set the effect based on hit type
    match effect_type:
        CombatManager.HitEffectType.NORMAL:
            hit_effect.set_text(str(damage))
        CombatManager.HitEffectType.CRITICAL:
            hit_effect.set_text("CRIT " + str(damage) + "!", Color(1, 0.2, 0.2))
        CombatManager.HitEffectType.BLOCK:
            hit_effect.set_text("BLOCK", Color(0.2, 0.6, 1.0))
        CombatManager.HitEffectType.DODGE:
            hit_effect.set_text("DODGE", Color(0.2, 1.0, 0.6))

# Create a floating damage text
func create_damage_text(position, text, color = Color(1, 1, 1)):
    var label = Label.new()
    hit_effect_container.add_child(label)
    
    # Set label properties
    label.text = text
    label.add_color_override("font_color", color)
    label.rect_position = position
    
    # Add animation tween
    var tween = Tween.new()
    label.add_child(tween)
    
    # Float up and fade out
    tween.interpolate_property(
        label,
        "rect_position",
        label.rect_position,
        label.rect_position - Vector2(0, 50),
        1.0,
        Tween.TRANS_CUBIC,
        Tween.EASE_OUT
    )
    
    tween.interpolate_property(
        label,
        "modulate",
        Color(1, 1, 1, 1),
        Color(1, 1, 1, 0),
        1.0,
        Tween.TRANS_CUBIC,
        Tween.EASE_OUT
    )
    
    tween.start()
    
    # Remove after animation
    yield(tween, "tween_completed")
    label.queue_free()