extends Node2D

# Signal emitted when the effect finishes playing
signal effect_finished

# Reference to the animation player
onready var animation_player = $AnimationPlayer
onready var particles = $Particles2D

# Effect types
enum EffectType {
    HIT_NORMAL,
    HIT_CRITICAL,
    BLOCK,
    DODGE,
    HEAL,
    BUFF,
    DEBUFF
}

# Dictionary of effect colors
const EFFECT_COLORS = {
    EffectType.HIT_NORMAL: Color(1.0, 0.7, 0.2),
    EffectType.HIT_CRITICAL: Color(1.0, 0.2, 0.2),
    EffectType.BLOCK: Color(0.2, 0.6, 1.0),
    EffectType.DODGE: Color(0.2, 1.0, 0.6),
    EffectType.HEAL: Color(0.2, 1.0, 0.2),
    EffectType.BUFF: Color(0.8, 0.8, 0.2),
    EffectType.DEBUFF: Color(0.8, 0.2, 0.8)
}

func _ready():
    # Connect animation finished signal
    animation_player.connect("animation_finished", self, "_on_animation_finished")
    
    # Don't start automatically
    particles.emitting = false

# Play the effect
func play(effect_type = EffectType.HIT_NORMAL, scale_multiplier = 1.0):
    # Set the particle color based on effect type
    if EFFECT_COLORS.has(effect_type):
        particles.self_modulate = EFFECT_COLORS[effect_type]
    
    # Scale the effect
    scale = Vector2(scale_multiplier, scale_multiplier)
    
    # Choose the appropriate animation based on effect type
    var anim_name = "hit"
    match effect_type:
        EffectType.HIT_NORMAL:
            anim_name = "hit"
        EffectType.HIT_CRITICAL:
            anim_name = "critical_hit"
        EffectType.BLOCK:
            anim_name = "block"
        EffectType.DODGE:
            anim_name = "dodge"
        EffectType.HEAL:
            anim_name = "heal"
        EffectType.BUFF:
            anim_name = "buff"
        EffectType.DEBUFF:
            anim_name = "debuff"
    
    # Start particle emission
    particles.emitting = true
    
    # Play the animation
    animation_player.play(anim_name)

# Called when the animation finishes
func _on_animation_finished(_anim_name):
    # Emit the finished signal
    emit_signal("effect_finished")
    
    # Queue free the effect
    queue_free()