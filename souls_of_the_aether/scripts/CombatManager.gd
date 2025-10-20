extends Node

# Combat constants
const CRITICAL_CHANCE_BASE = 0.05
const CRITICAL_DAMAGE_MULTIPLIER = 1.5
const COMBO_WINDOW = 1.0  # Time window to continue a combo
const MAX_COMBO_MULTIPLIER = 1.5

# Damage types
enum DamageType {
    PHYSICAL,
    MAGIC,
    SPIRIT,
    DIMENSIONAL
}

# Hit effect types
enum HitEffectType {
    NORMAL,
    CRITICAL,
    BLOCK,
    DODGE
}

# Current player combo
var current_combo = 0
var combo_timer = 0.0
var combo_multiplier = 1.0

# Stats
var player_damage_bonus = 0.0
var enemy_damage_bonus = 0.0
var player_critical_chance = CRITICAL_CHANCE_BASE
var player_critical_multiplier = CRITICAL_DAMAGE_MULTIPLIER

# Signals
signal hit_landed(attacker, target, damage, effect_type)
signal combo_updated(combo_count, time_remaining)
signal experience_gained(amount)

func _ready():
    pass

func _process(delta):
    # Update combo timer
    if current_combo > 0:
        combo_timer -= delta
        if combo_timer <= 0:
            reset_combo()
        emit_signal("combo_updated", current_combo, combo_timer)

# Calculate damage for an attack
func calculate_damage(base_damage, attacker_type, target_type, damage_type = DamageType.PHYSICAL):
    var final_damage = base_damage
    var effect_type = HitEffectType.NORMAL
    
    # Apply damage bonus
    if attacker_type == "player":
        final_damage += base_damage * player_damage_bonus
        
        # Check for critical hit
        if randf() < player_critical_chance:
            final_damage *= player_critical_multiplier
            effect_type = HitEffectType.CRITICAL
        
        # Apply combo multiplier
        final_damage *= combo_multiplier
    elif attacker_type == "enemy":
        final_damage += base_damage * enemy_damage_bonus
    
    # TO DO: Apply resistances based on damage type and target
    
    return {
        "damage": int(final_damage),
        "effect_type": effect_type
    }

# Process a hit between attacker and target
func process_hit(attacker, target, base_damage, damage_type = DamageType.PHYSICAL):
    var attacker_type = "enemy"
    var target_type = "enemy"
    
    if attacker.is_in_group("player"):
        attacker_type = "player"
    if target.is_in_group("player"):
        target_type = "player"
    
    # Calculate damage
    var hit_result = calculate_damage(base_damage, attacker_type, target_type, damage_type)
    var damage = hit_result["damage"]
    var effect_type = hit_result["effect_type"]
    
    # Apply damage to target
    if target.has_method("take_damage"):
        target.take_damage(damage)
    
    # Update combo if player is attacking
    if attacker_type == "player":
        increment_combo()
    
    # Emit hit signal
    emit_signal("hit_landed", attacker, target, damage, effect_type)
    
    # Create visual effects
    if effect_type == HitEffectType.CRITICAL:
        # Critical hits get screen shake
        EffectsManager.screen_shake(0.3, 0.2)
    
    # Spawn appropriate hit effect
    EffectsManager.create_hit_effect(target, effect_type)
    
    # Grant experience if an enemy is killed
    if target_type == "enemy" and target.health <= 0:
        var xp_reward = 10 + target.get("level", 1) * 5
        emit_signal("experience_gained", xp_reward)
        GameManager.add_experience(xp_reward)
    
    return damage

# Increment combo counter
func increment_combo():
    current_combo += 1
    combo_timer = COMBO_WINDOW
    
    # Increase combo multiplier (capped at max)
    combo_multiplier = min(1.0 + (current_combo * 0.1), MAX_COMBO_MULTIPLIER)
    
    emit_signal("combo_updated", current_combo, combo_timer)

# Reset combo counter
func reset_combo():
    current_combo = 0
    combo_timer = 0
    combo_multiplier = 1.0
    
    emit_signal("combo_updated", current_combo, combo_timer)

# Apply skill effects to combat stats
func apply_combat_skill_effects(skill_effects):
    # Process skill effects related to combat
    for effect_key in skill_effects:
        match effect_key:
            "critical_chance":
                player_critical_chance += skill_effects[effect_key]
            "critical_multiplier":
                player_critical_multiplier += skill_effects[effect_key]
            # Process more combat effects
    
    # Clamp values to reasonable ranges
    player_critical_chance = clamp(player_critical_chance, 0.0, 1.0)