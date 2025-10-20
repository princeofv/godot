extends KinematicBody2D

# Enemy stats
export var max_health = 50
export var health = 50
export var attack_damage = 5
export var movement_speed = 150
export var detection_radius = 350
export var attack_range = 50
export var attack_cooldown = 1.2

# Behavior states
enum Behavior {PASSIVE, AGGRESSIVE}
export(Behavior) var default_behavior = Behavior.PASSIVE

# Movement states
enum State {IDLE, PATROL, CHASE, ATTACK, HURT, DEAD}
var current_state = State.IDLE
var previous_state = State.IDLE

# Navigation
var path = []
var path_index = 0
var velocity = Vector2.ZERO
var gravity = 1200

# Target and detection
var player = null
var player_detected = false
var can_attack = true
var behavior = Behavior.PASSIVE

# Patrolling
export var patrol_points = []
var current_patrol_point = 0

# References
onready var sprite = $Sprite
onready var animation_player = $AnimationPlayer
onready var detection_area = $DetectionArea
onready var attack_timer = $AttackTimer
onready var attack_area = $AttackArea
onready var nav_agent = $NavigationAgent2D
onready var hit_flash_timer = $HitFlashTimer
onready var behavior_timer = $BehaviorTimer

# Signals
signal health_changed(new_health, max_health)
signal enemy_died(enemy)

func _ready():
    # Setup
    behavior = default_behavior
    detection_area.connect("body_entered", self, "_on_DetectionArea_body_entered")
    detection_area.connect("body_exited", self, "_on_DetectionArea_body_exited")
    attack_area.connect("body_entered", self, "_on_AttackArea_body_entered")
    attack_timer.connect("timeout", self, "_on_AttackTimer_timeout")
    behavior_timer.connect("timeout", self, "_on_BehaviorTimer_timeout")
    
    # Set up collision shape for detection area
    var detection_shape = CircleShape2D.new()
    detection_shape.radius = detection_radius
    $DetectionArea/CollisionShape2D.shape = detection_shape
    
    # Set initial state
    _change_state(State.IDLE)

func _physics_process(delta):
    # Apply gravity
    velocity.y += gravity * delta
    
    # State-specific behavior
    match current_state:
        State.IDLE:
            _idle_state(delta)
        State.PATROL:
            _patrol_state(delta)
        State.CHASE:
            _chase_state(delta)
        State.ATTACK:
            _attack_state(delta)
        State.HURT:
            _hurt_state(delta)
        State.DEAD:
            _dead_state(delta)
    
    # Apply movement
    velocity = move_and_slide(velocity, Vector2.UP)
    
    # Update animations
    _update_animations()

# State management
func _change_state(new_state):
    previous_state = current_state
    current_state = new_state
    
    # State entry actions
    match new_state:
        State.IDLE:
            velocity.x = 0
        State.PATROL:
            if patrol_points.size() > 0:
                _set_patrol_target()
        State.CHASE:
            pass
        State.ATTACK:
            velocity.x = 0
            _perform_attack()
        State.HURT:
            velocity.x = 0
        State.DEAD:
            velocity = Vector2.ZERO
            set_physics_process(false)
            $CollisionShape2D.disabled = true
            emit_signal("enemy_died", self)

# State behaviors
func _idle_state(delta):
    # Randomly decide to patrol
    if behavior == Behavior.PASSIVE and patrol_points.size() > 0 and randf() < 0.01:
        _change_state(State.PATROL)
    
    # If player is detected, chase them based on behavior
    if player_detected and behavior == Behavior.AGGRESSIVE:
        _change_state(State.CHASE)

func _patrol_state(delta):
    if patrol_points.size() == 0:
        _change_state(State.IDLE)
        return
        
    var target_position = patrol_points[current_patrol_point]
    var direction = (target_position - global_position).normalized()
    
    # Move towards patrol point
    velocity.x = direction.x * movement_speed
    
    # Update sprite direction
    if direction.x > 0:
        sprite.flip_h = false
    elif direction.x < 0:
        sprite.flip_h = true
    
    # Check if we've reached the patrol point
    if global_position.distance_to(target_position) < 10:
        current_patrol_point = (current_patrol_point + 1) % patrol_points.size()
        _change_state(State.IDLE)
    
    # If player is detected, chase them based on behavior
    if player_detected and behavior == Behavior.AGGRESSIVE:
        _change_state(State.CHASE)

func _chase_state(delta):
    if player == null or not player_detected:
        _change_state(State.IDLE)
        return
    
    # Calculate direction to player
    var direction = (player.global_position - global_position).normalized()
    
    # Check if within attack range
    if global_position.distance_to(player.global_position) < attack_range and can_attack:
        _change_state(State.ATTACK)
        return
    
    # Update sprite direction
    if direction.x > 0:
        sprite.flip_h = false
    elif direction.x < 0:
        sprite.flip_h = true
    
    # Move towards player
    velocity.x = direction.x * movement_speed

func _attack_state(delta):
    # Attack animation and logic handled in _perform_attack()
    # Return to chase after attack animation finishes
    pass

func _hurt_state(delta):
    # Hurt state - wait for animation to finish
    pass

func _dead_state(delta):
    # Dead state - no movement, physics disabled
    pass

# Helper functions
func _perform_attack():
    # Start attack animation
    animation_player.play("attack")
    
    # Enable attack hitbox briefly
    attack_area.monitoring = true
    yield(get_tree().create_timer(0.3), "timeout")
    attack_area.monitoring = false
    
    # Attack cooldown
    can_attack = false
    attack_timer.start(attack_cooldown)
    
    # Go back to chase after attack animation
    yield(animation_player, "animation_finished")
    if current_state == State.ATTACK:
        _change_state(State.CHASE)

func _update_animations():
    match current_state:
        State.IDLE:
            animation_player.play("idle")
        State.PATROL, State.CHASE:
            if abs(velocity.x) > 10:
                animation_player.play("walk")
            else:
                animation_player.play("idle")
        # Attack, hurt and death animations are triggered elsewhere
    
    # Update sprite direction based on velocity
    if velocity.x > 0:
        sprite.flip_h = false
    elif velocity.x < 0:
        sprite.flip_h = true

func _set_patrol_target():
    if patrol_points.size() > 0:
        current_patrol_point = current_patrol_point % patrol_points.size()

# React to player detection
func _on_DetectionArea_body_entered(body):
    if body.is_in_group("player"):
        player = body
        player_detected = true
        
        # React based on behavior
        if behavior == Behavior.AGGRESSIVE:
            _change_state(State.CHASE)

func _on_DetectionArea_body_exited(body):
    if body.is_in_group("player") and body == player:
        player_detected = false
        # Return to patrol or idle
        if current_state == State.CHASE:
            if patrol_points.size() > 0:
                _change_state(State.PATROL)
            else:
                _change_state(State.IDLE)

# Attack hitbox connected with player
func _on_AttackArea_body_entered(body):
    if body.is_in_group("player") and body.has_method("take_damage"):
        # Use CombatManager to process hit
        CombatManager.process_hit(self, body, attack_damage)

# Attack cooldown finished
func _on_AttackTimer_timeout():
    can_attack = true
    # If in chase state and close enough to player, attack again
    if current_state == State.CHASE and player_detected and player != null:
        if global_position.distance_to(player.global_position) < attack_range:
            _change_state(State.ATTACK)

# Take damage
func take_damage(amount):
    if current_state == State.DEAD:
        return
        
    health -= amount
    emit_signal("health_changed", health, max_health)
    
    # Flash effect
    modulate = Color(1, 0.5, 0.5)
    hit_flash_timer.start(0.2)
    
    # Change behavior to aggressive when hit
    if behavior == Behavior.PASSIVE:
        behavior = Behavior.AGGRESSIVE
        if player_detected:
            _change_state(State.CHASE)
    
    # Interrupt current action and play hurt animation
    _change_state(State.HURT)
    animation_player.play("hurt")
    
    # Check for death
    if health <= 0:
        die()
    else:
        # Return to previous state after hurt animation
        yield(animation_player, "animation_finished")
        if current_state == State.HURT:
            if player_detected:
                _change_state(State.CHASE)
            else:
                _change_state(State.IDLE)

# Flash effect reset
func _on_HitFlashTimer_timeout():
    modulate = Color(1, 1, 1)

# Die
func die():
    _change_state(State.DEAD)
    animation_player.play("death")
    # Item drops and XP handled after death animation
    # yield(animation_player, "animation_finished")
    # _drop_items()

# Drop items and rewards
func _drop_items():
    # TO DO: Implement loot drops
    pass

# Change behavior periodically
func _on_BehaviorTimer_timeout():
    # Randomly switch between passive and aggressive behavior
    if randf() < 0.3:  # 30% chance to switch behavior
        if behavior == Behavior.PASSIVE:
            behavior = Behavior.AGGRESSIVE
            if player_detected:
                _change_state(State.CHASE)
        else:
            behavior = Behavior.PASSIVE
            if current_state == State.CHASE:
                _change_state(State.IDLE)

# Add a patrol point
func add_patrol_point(point):
    patrol_points.append(point)

# Clear patrol points
func clear_patrol_points():
    patrol_points.clear()
    
# Set behavior
func set_behavior(new_behavior):
    behavior = new_behavior
    
    if behavior == Behavior.AGGRESSIVE and player_detected:
        _change_state(State.CHASE)