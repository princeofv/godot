extends Camera2D

# Screen shake parameters
export var decay = 0.8  # How quickly the shake stops [0, 1]
export var max_offset = Vector2(100, 75)  # Maximum displacement in pixels
export var max_roll = 0.1  # Maximum rotation in radians (use very small values)

var trauma = 0.0  # Current shake strength [0, 1]
var trauma_power = 2  # Trauma exponent for screen shake falloff

# Add trauma to start screen shake
func add_trauma(amount):
    trauma = min(trauma + amount, 1.0)

# Screen shake with custom intensity and duration
func shake(intensity = 0.5, duration = 0.5):
    add_trauma(intensity)
    
    # Reset trauma after duration
    if duration > 0:
        yield(get_tree().create_timer(duration), "timeout")
        trauma = 0

func _process(delta):
    if trauma > 0:
        # Reduce trauma over time
        trauma = max(trauma - decay * delta, 0)
        
        # Calculate shake based on trauma
        shake_camera()

func shake_camera():
    # Calculate noise values based on time
    var amount = pow(trauma, trauma_power)
    
    # Using randomness instead of noise for simplicity
    var rand_x = rand_range(-1, 1)
    var rand_y = rand_range(-1, 1)
    var rand_angle = rand_range(-1, 1)
    
    # Apply shake to camera
    offset.x = max_offset.x * amount * rand_x
    offset.y = max_offset.y * amount * rand_y
    rotation = max_roll * amount * rand_angle