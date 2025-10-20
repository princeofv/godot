extends Node2D

# Types of effects
enum EffectType {AETHER_PARTICLES, SPIRIT_MIST, DIMENSION_RIFT}

# Current effect type
export(EffectType) var effect_type = EffectType.AETHER_PARTICLES

# Effect properties
export var particle_color = Color(0.6, 0.4, 0.8, 0.7)  # Purple/blue for aether
export var emission_rate = 20
export var particle_lifetime = 3.0
export var particle_velocity = Vector2(0, -20)
export var particle_spread = 30.0  # Degrees
export var particle_scale = 1.0
export var intensity = 1.0

# Nodes
onready var particles = $Particles2D
onready var light = $Light2D

func _ready():
    # Apply settings based on effect type
    match effect_type:
        EffectType.AETHER_PARTICLES:
            setup_aether_particles()
        EffectType.SPIRIT_MIST:
            setup_spirit_mist()
        EffectType.DIMENSION_RIFT:
            setup_dimension_rift()
    
    # Apply emission rate and particle lifetime
    particles.amount = emission_rate
    particles.lifetime = particle_lifetime
    
    # Apply particle scale and color
    var process_material = particles.process_material
    process_material.scale = particle_scale
    process_material.color = particle_color
    
    # Apply intensity to light
    light.energy = intensity * 0.5
    light.texture_scale = intensity * 0.7

# Set up for aether particles
func setup_aether_particles():
    # Aether particles float upward slowly
    var process_material = particles.process_material
    
    # Vertical movement
    process_material.initial_velocity = 20.0
    process_material.gravity = Vector3(0, -20, 0)
    
    # Small particles
    process_material.scale = 0.5
    
    # Purple/blue color
    process_material.color = Color(0.6, 0.4, 0.8, 0.7)
    
    # Softer light
    light.texture = preload("res://assets/particles/soft_light.png")
    light.color = Color(0.4, 0.3, 0.7, 0.7)
    light.energy = 0.6

# Set up for spirit mist
func setup_spirit_mist():
    # Spirit mist flows horizontally
    var process_material = particles.process_material
    
    # Horizontal drift
    process_material.initial_velocity = 10.0
    process_material.gravity = Vector3(10, 0, 0)
    
    # Larger particles
    process_material.scale = 1.2
    
    # Pale blue/white color
    process_material.color = Color(0.8, 0.9, 1.0, 0.5)
    
    # Wider spread
    process_material.spread = 45.0
    
    # Soft light
    light.texture = preload("res://assets/particles/wide_light.png")
    light.color = Color(0.7, 0.8, 0.9, 0.6)
    light.energy = 0.4

# Set up for dimension rift
func setup_dimension_rift():
    # Dimension rift has chaotic movement
    var process_material = particles.process_material
    
    # Random movement
    process_material.initial_velocity = 50.0
    process_material.gravity = Vector3(0, 0, 0)
    process_material.orbit_velocity = 0.2
    
    # Varied particles
    process_material.scale = 0.8
    process_material.scale_random = 0.5
    
    # Glowing color
    process_material.color = Color(1.0, 0.3, 0.5, 0.8)
    
    # Strong light
    light.texture = preload("res://assets/particles/hard_light.png")
    light.color = Color(0.9, 0.4, 0.6, 0.8)
    light.energy = 1.0

# Change effect intensity
func set_intensity(value):
    intensity = value
    
    # Apply to particles
    particles.amount = emission_rate * intensity
    
    # Apply to light
    light.energy = intensity * 0.5
    light.texture_scale = intensity * 0.7

# Pulse effect
func pulse(duration = 1.0, strength = 2.0):
    var original_energy = light.energy
    var original_scale = light.texture_scale
    
    # Increase intensity
    light.energy = original_energy * strength
    light.texture_scale = original_scale * (1.0 + (strength - 1.0) * 0.5)
    
    # Create tween for pulsing
    var tween = Tween.new()
    add_child(tween)
    
    # Pulse up
    tween.interpolate_property(
        light, "energy",
        light.energy, original_energy,
        duration, Tween.TRANS_SINE, Tween.EASE_OUT
    )
    
    tween.interpolate_property(
        light, "texture_scale",
        light.texture_scale, original_scale,
        duration, Tween.TRANS_SINE, Tween.EASE_OUT
    )
    
    tween.start()
    
    # Clean up tween after animation
    yield(tween, "tween_completed")
    tween.queue_free()

# Make the effect follow a target node
func follow_target(target_node, offset = Vector2(0, 0)):
    # Keep updating position to follow target
    set_process(true)
    
    # Store target and offset
    self.target = target_node
    self.follow_offset = offset

# Target to follow
var target = null
var follow_offset = Vector2.ZERO

func _process(delta):
    # Update position if following a target
    if target and is_instance_valid(target):
        global_position = target.global_position + follow_offset