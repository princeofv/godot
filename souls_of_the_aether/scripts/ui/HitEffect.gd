extends Control

# References to child nodes
onready var effect_label = $EffectLabel
onready var animation_player = $AnimationPlayer

# Set the text and color of the effect
func set_text(text, color = Color(1, 1, 1)):
    effect_label.text = text
    effect_label.add_color_override("font_color", color)
    
    # Start the animation
    animation_player.play("float_fade")
    
    # Queue free after animation completes
    yield(animation_player, "animation_finished")
    queue_free()