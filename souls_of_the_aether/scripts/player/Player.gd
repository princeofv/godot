extends KinematicBody2D

# Movement variables
export var speed = 300.0
export var jump_strength = 600.0
export var gravity = 1200.0

# Combat variables
export var attack_damage = 10
export var attack_cooldown = 0.5

# Character state
enum State {IDLE, RUNNING, JUMPING, FALLING, ATTACKING, HURT, DEAD}
var current_state = State.IDLE
var previous_state = State.IDLE

# Movement tracking
var velocity = Vector2.ZERO
var facing_right = true
var can_attack = true
var is_attacking = false

# Nodes
onready var sprite = $Sprite
onready var animation_player = $AnimationPlayer
onready var attack_timer = $AttackCooldown
onready var attack_hitbox = $AttackHitbox

# Signals
signal health_changed(new_health)
signal state_changed(new_state)

func _ready():
    # Initialize the attack hitbox
    attack_hitbox.monitoring = false
    
    # Connect the attack cooldown timer
    attack_timer.connect("timeout", self, "_on_attack_cooldown_timeout")

func _physics_process(delta):
    # Apply gravity
    velocity.y += gravity * delta
    
    # Handle movement input
    _handle_movement_input()
    
    # Apply movement
    velocity = move_and_slide(velocity, Vector2.UP)
    
    # Update player state
    _update_state()
    
    # Update animations
    _update_animation()

func _handle_movement_input():
    # Reset horizontal velocity
    velocity.x = 0
    
    # Left/Right movement
    if Input.is_action_pressed("move_right"):
        velocity.x += speed
        facing_right = true
    if Input.is_action_pressed("move_left"):
        velocity.x -= speed
        facing_right = false
    
    # Jumping
    if is_on_floor() and Input.is_action_just_pressed("jump"):
        velocity.y = -jump_strength
    
    # Attack
    if Input.is_action_just_pressed("attack") and can_attack:
        _attack()

func _update_state():
    previous_state = current_state
    
    # Determine the current state
    if is_attacking:
        current_state = State.ATTACKING
    elif not is_on_floor():
        current_state = State.JUMPING if velocity.y < 0 else State.FALLING
    elif abs(velocity.x) > 10:
        current_state = State.RUNNING
    else:
        current_state = State.IDLE
    
    # Emit state change signal if needed
    if current_state != previous_state:
        emit_signal("state_changed", current_state)

func _update_animation():
    # Flip the sprite based on facing direction
    sprite.flip_h = !facing_right
    
    # Update attack hitbox position based on facing direction
    var hitbox_position = attack_hitbox.position
    hitbox_position.x = abs(hitbox_position.x) if facing_right else -abs(hitbox_position.x)
    attack_hitbox.position = hitbox_position
    
    # Play the appropriate animation based on state
    match current_state:
        State.IDLE:
            animation_player.play("idle")
        State.RUNNING:
            animation_player.play("run")
        State.JUMPING:
            animation_player.play("jump")
        State.FALLING:
            animation_player.play("fall")
        State.ATTACKING:
            if previous_state != State.ATTACKING:
                animation_player.play("attack")
        State.HURT:
            animation_player.play("hurt")
        State.DEAD:
            animation_player.play("death")

func _attack():
    is_attacking = true
    can_attack = false
    
    # Start attack cooldown
    attack_timer.start(attack_cooldown)
    
    # Enable hitbox for a short time
    attack_hitbox.monitoring = true
    yield(get_tree().create_timer(0.2), "timeout")
    attack_hitbox.monitoring = false
    
    # Attack finished
    is_attacking = false

func _on_attack_cooldown_timeout():
    can_attack = true

func take_damage(amount):
    var current_health = GameManager.player_stats["health"]
    current_health -= amount
    GameManager.update_player_stat("health", current_health)
    
    emit_signal("health_changed", current_health)
    
    if current_health <= 0:
        die()
    else:
        current_state = State.HURT

func die():
    current_state = State.DEAD
    # Disable player input
    set_physics_process(false)
    # Wait for death animation
    yield(animation_player, "animation_finished")
    # Game over logic
    GameManager.change_game_state(GameManager.GameState.MAIN_MENU)

func _on_AttackHitbox_body_entered(body):
    if body.has_method("take_damage") and body != self:
        # Use CombatManager to process hit
        CombatManager.process_hit(self, body, attack_damage)

# Apply stat bonuses from equipment and skills
func apply_stat_bonuses():
    # TO DO: Calculate bonus damage, speed, etc. from equipped items and skills
    pass