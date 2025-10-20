extends Node

# Skill tree structure
const SKILL_TREES = {
    "combat": {
        "name": "Combat",
        "description": "Physical combat skills to enhance attacks and defenses",
        "skills": {
            "basic_combo": {
                "name": "Basic Combo",
                "description": "Learn a basic three-hit combo attack",
                "effects": {
                    "combo_attacks": 3
                },
                "cost": 1,
                "icon": "res://assets/ui/skills/basic_combo.svg",
                "position": Vector2(100, 100),
                "dependencies": []
            },
            "advanced_combo": {
                "name": "Advanced Combo",
                "description": "Extend your combo with two additional hits",
                "effects": {
                    "combo_attacks": 5
                },
                "cost": 2,
                "icon": "res://assets/ui/skills/advanced_combo.svg",
                "position": Vector2(200, 100),
                "dependencies": ["basic_combo"]
            },
            "power_attack": {
                "name": "Power Attack",
                "description": "Deal 20% more damage with charged attacks",
                "effects": {
                    "charge_damage_bonus": 0.2
                },
                "cost": 1,
                "icon": "res://assets/ui/skills/power_attack.svg",
                "position": Vector2(100, 200),
                "dependencies": []
            },
            "critical_strike": {
                "name": "Critical Strike",
                "description": "10% chance to deal double damage",
                "effects": {
                    "critical_chance": 0.1,
                    "critical_multiplier": 2.0
                },
                "cost": 2,
                "icon": "res://assets/ui/skills/critical_strike.svg",
                "position": Vector2(200, 200),
                "dependencies": ["power_attack"]
            }
        }
    },
    "magic": {
        "name": "Magic",
        "description": "Abilities to harness the aether and cast powerful spells",
        "skills": {
            "spirit_bolt": {
                "name": "Spirit Bolt",
                "description": "Cast a bolt of spirit energy",
                "effects": {
                    "unlocks_spell": "spirit_bolt",
                    "spell_damage": 15
                },
                "cost": 1,
                "icon": "res://assets/ui/skills/spirit_bolt.svg",
                "position": Vector2(100, 100),
                "dependencies": []
            },
            "aether_shield": {
                "name": "Aether Shield",
                "description": "Create a shield that absorbs damage",
                "effects": {
                    "unlocks_spell": "aether_shield",
                    "shield_strength": 30
                },
                "cost": 1,
                "icon": "res://assets/ui/skills/aether_shield.svg",
                "position": Vector2(100, 200),
                "dependencies": []
            },
            "dimension_shift": {
                "name": "Dimension Shift",
                "description": "Briefly phase through objects and attacks",
                "effects": {
                    "unlocks_spell": "dimension_shift",
                    "shift_duration": 0.5
                },
                "cost": 2,
                "icon": "res://assets/ui/skills/dimension_shift.svg",
                "position": Vector2(200, 150),
                "dependencies": ["spirit_bolt", "aether_shield"]
            }
        }
    },
    "survival": {
        "name": "Survival",
        "description": "Skills to enhance your durability and resource management",
        "skills": {
            "increased_vitality": {
                "name": "Increased Vitality",
                "description": "Increase maximum health by 20%",
                "effects": {
                    "health_bonus_percent": 0.2
                },
                "cost": 1,
                "icon": "res://assets/ui/skills/increased_vitality.svg",
                "position": Vector2(100, 100),
                "dependencies": []
            },
            "aether_affinity": {
                "name": "Aether Affinity",
                "description": "Increase maximum mana by 20%",
                "effects": {
                    "mana_bonus_percent": 0.2
                },
                "cost": 1,
                "icon": "res://assets/ui/skills/aether_affinity.svg",
                "position": Vector2(100, 200),
                "dependencies": []
            },
            "soul_harvest": {
                "name": "Soul Harvest",
                "description": "Gain health when defeating enemies",
                "effects": {
                    "health_on_kill": 5
                },
                "cost": 2,
                "icon": "res://assets/ui/skills/soul_harvest.svg",
                "position": Vector2(200, 150),
                "dependencies": ["increased_vitality", "aether_affinity"]
            }
        }
    },
    "spirit": {
        "name": "Spirit",
        "description": "Skills related to the spirit realm and otherworldly connections",
        "skills": {
            "spirit_sight": {
                "name": "Spirit Sight",
                "description": "See hidden spirits and treasures",
                "effects": {
                    "reveals_hidden": true
                },
                "cost": 1,
                "icon": "res://assets/ui/skills/spirit_sight.svg",
                "position": Vector2(100, 100),
                "dependencies": []
            },
            "soul_link": {
                "name": "Soul Link",
                "description": "Form a connection with spirits to gain insights",
                "effects": {
                    "unlocks_dialogue": true
                },
                "cost": 2,
                "icon": "res://assets/ui/skills/soul_link.svg",
                "position": Vector2(200, 100),
                "dependencies": ["spirit_sight"]
            },
            "dimension_attunement": {
                "name": "Dimension Attunement",
                "description": "Take less damage from dimensional anomalies",
                "effects": {
                    "dimensional_resistance": 0.2
                },
                "cost": 2,
                "icon": "res://assets/ui/skills/dimension_attunement.svg",
                "position": Vector2(100, 200),
                "dependencies": []
            }
        }
    }
}

# Signals
signal skill_unlocked(skill_id)
signal skill_tree_updated(tree_id)

func _ready():
    pass

# Check if a skill can be unlocked
func can_unlock_skill(tree_id, skill_id):
    if not tree_id in SKILL_TREES:
        return false
        
    if not skill_id in SKILL_TREES[tree_id]["skills"]:
        return false
        
    # Check if the skill is already unlocked
    if GameManager.unlocked_skills.has(skill_id):
        return false
        
    # Check if player has enough skill points
    var skill = SKILL_TREES[tree_id]["skills"][skill_id]
    if GameManager.player_stats["skill_points"] < skill["cost"]:
        return false
        
    # Check dependencies
    for dependency in skill["dependencies"]:
        if not GameManager.unlocked_skills.has(dependency):
            return false
            
    return true

# Unlock a skill
func unlock_skill(tree_id, skill_id):
    if can_unlock_skill(tree_id, skill_id):
        var skill = SKILL_TREES[tree_id]["skills"][skill_id]
        
        # Spend skill points
        GameManager.player_stats["skill_points"] -= skill["cost"]
        
        # Add to unlocked skills
        GameManager.unlocked_skills.append(skill_id)
        
        # Apply skill effects
        apply_skill_effects(skill)
        
        # Signal
        emit_signal("skill_unlocked", skill_id)
        emit_signal("skill_tree_updated", tree_id)
        
        return true
        
    return false

# Apply the effects of a skill
func apply_skill_effects(skill):
    var effects = skill["effects"]
    
    # Process different effect types
    for effect_key in effects:
        var effect_value = effects[effect_key]
        
        match effect_key:
            "health_bonus_percent":
                var new_max = GameManager.player_stats["max_health"] * (1 + effect_value)
                GameManager.update_player_stat("max_health", new_max)
                GameManager.update_player_stat("health", new_max)
            
            "mana_bonus_percent":
                var new_max = GameManager.player_stats["max_mana"] * (1 + effect_value)
                GameManager.update_player_stat("max_mana", new_max)
                GameManager.update_player_stat("mana", new_max)
            
            # More effects would be handled here
    
    # TO DO: Process more effects

# Get all skills for a tree
func get_skills_for_tree(tree_id):
    if tree_id in SKILL_TREES:
        return SKILL_TREES[tree_id]["skills"]
    return {}

# Get info about a specific skill
func get_skill_info(tree_id, skill_id):
    if tree_id in SKILL_TREES and skill_id in SKILL_TREES[tree_id]["skills"]:
        return SKILL_TREES[tree_id]["skills"][skill_id]
    return null

# Get all available trees
func get_all_trees():
    return SKILL_TREES.keys()

# Check if a skill is unlocked
func is_skill_unlocked(skill_id):
    return GameManager.unlocked_skills.has(skill_id)

# Get all unlocked skills in a specific tree
func get_unlocked_skills_in_tree(tree_id):
    var result = []
    
    if not tree_id in SKILL_TREES:
        return result
        
    for skill_id in SKILL_TREES[tree_id]["skills"]:
        if GameManager.unlocked_skills.has(skill_id):
            result.append(skill_id)
            
    return result