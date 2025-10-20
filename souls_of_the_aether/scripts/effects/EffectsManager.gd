extends Node2D

# Script that spawns visual combat effects in the game world
# Used by the CombatManager to create effects at hit positions

# Preload effect scenes
const CombatEffectScene = preload("res://scenes/effects/CombatEffect.tscn")

# Create a hit effect at the target position
func create_hit_effect(target, effect_type):
    var effect = CombatEffectScene.instance()
    get_tree().current_scene.add_child(effect)
    
    # Position the effect at the target position
    effect.global_position = target.global_position
    
    # Map CombatManager.HitEffectType to CombatEffect.EffectType
    var combat_effect_type
    match effect_type:
        CombatManager.HitEffectType.NORMAL:
            combat_effect_type = effect.EffectType.HIT_NORMAL
        CombatManager.HitEffectType.CRITICAL:
            combat_effect_type = effect.EffectType.HIT_CRITICAL
        CombatManager.HitEffectType.BLOCK:
            combat_effect_type = effect.EffectType.BLOCK
        CombatManager.HitEffectType.DODGE:
            combat_effect_type = effect.EffectType.DODGE
        _:
            combat_effect_type = effect.EffectType.HIT_NORMAL
    
    # Play the effect
    effect.play(combat_effect_type)
    
    return effect

# Create a buff/debuff effect on a character
func create_status_effect(target, is_buff = true):
    var effect = CombatEffectScene.instance()
    target.add_child(effect)
    
    # Position effect at the center of the target
    effect.position = Vector2.ZERO
    
    # Set effect type
    var effect_type = effect.EffectType.BUFF if is_buff else effect.EffectType.DEBUFF
    
    # Play the effect
    effect.play(effect_type, 0.75)
    
    return effect

# Create a healing effect
func create_heal_effect(target):
    var effect = CombatEffectScene.instance()
    target.add_child(effect)
    
    # Position effect at the center of the target
    effect.position = Vector2.ZERO
    
    # Play the effect
    effect.play(effect.EffectType.HEAL, 0.8)
    
    return effect

# Screen shake effect (call this for heavy hits)
func screen_shake(intensity = 0.5, duration = 0.2):
    # Find the camera and apply screen shake if it has the method
    var camera = get_viewport().get_camera()
    if camera and camera.has_method("shake"):
        camera.shake(intensity, duration)