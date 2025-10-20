extends CanvasLayer

# This script provides virtual touchscreen controls for mobile devices in HTML5

# Joystick properties
export var joystick_size = 100
export var dead_zone = 0.2

# Action button properties
export var action_button_size = 80

# Reference to touch controls container
onready var touch_controls = $TouchControls
onready var joystick = $TouchControls/Joystick
onready var joystick_background = $TouchControls/Joystick/Background
onready var joystick_knob = $TouchControls/Joystick/Knob
onready var action_buttons = $TouchControls/ActionButtons

# Current joystick state
var joystick_active = false
var joystick_origin = Vector2.ZERO
var joystick_direction = Vector2.ZERO
var current_joystick_touch_idx = -1

# Button tracking
var button_states = {
    "jump": false,
    "attack": false,
    "interact": false
}

func _ready():
    # Only show touch controls on mobile devices in HTML5
    var is_mobile = false
    
    if OS.get_name() == "HTML5":
        # Check if HTML5Helper is available and knows if it's mobile
        if has_node("/root/HTML5Helper") and HTML5Helper.is_mobile:
            is_mobile = true
    
    # Hide touch controls by default on non-mobile devices
    touch_controls.visible = is_mobile
    
    # Setup joystick size
    joystick_background.rect_min_size = Vector2(joystick_size, joystick_size)
    joystick_background.rect_size = Vector2(joystick_size, joystick_size)
    joystick_knob.rect_min_size = Vector2(joystick_size * 0.6, joystick_size * 0.6)
    joystick_knob.rect_size = Vector2(joystick_size * 0.6, joystick_size * 0.6)
    
    # Setup buttons
    for button in action_buttons.get_children():
        button.rect_min_size = Vector2(action_button_size, action_button_size)
        button.rect_size = Vector2(action_button_size, action_button_size)
        button.connect("button_down", self, "_on_action_button_down", [button.name])
        button.connect("button_up", self, "_on_action_button_up", [button.name])

func _process(_delta):
    # Process joystick input
    if joystick_active:
        # Convert joystick direction to input actions
        _handle_joystick_input()

func _input(event):
    if not touch_controls.visible:
        return
    
    # Handle touch events for the joystick
    if event is InputEventScreenTouch:
        # Check if touch is within the joystick area
        if _is_point_inside_joystick_area(event.position) and event.pressed and current_joystick_touch_idx == -1:
            # Begin tracking this touch for the joystick
            joystick_active = true
            current_joystick_touch_idx = event.index
            joystick_origin = event.position
            joystick.rect_global_position = joystick_origin - joystick_background.rect_size / 2
        
        # Handle touch release for tracked joystick touch
        elif not event.pressed and event.index == current_joystick_touch_idx:
            # Stop tracking this touch
            _reset_joystick()
    
    # Handle touch drag for the joystick
    elif event is InputEventScreenDrag and event.index == current_joystick_touch_idx:
        var drag_position = event.position
        var joystick_vector = (drag_position - joystick_origin).normalized()
        var distance = joystick_origin.distance_to(drag_position)
        
        # Limit distance to joystick size
        distance = min(distance, joystick_size / 2)
        
        # Position the joystick knob
        var new_knob_position = joystick_vector * distance
        joystick_knob.rect_position = joystick_background.rect_size / 2 - joystick_knob.rect_size / 2 + new_knob_position
        
        # Update joystick direction
        joystick_direction = joystick_vector
        
        # Apply deadzone
        if joystick_direction.length() < dead_zone:
            joystick_direction = Vector2.ZERO

# Check if a point is inside the joystick area
func _is_point_inside_joystick_area(point):
    var joystick_rect = Rect2(joystick.rect_global_position, joystick_background.rect_size)
    return joystick_rect.has_point(point)

# Reset joystick position and state
func _reset_joystick():
    joystick_active = false
    current_joystick_touch_idx = -1
    joystick_direction = Vector2.ZERO
    joystick_knob.rect_position = joystick_background.rect_size / 2 - joystick_knob.rect_size / 2

# Convert joystick direction to input actions
func _handle_joystick_input():
    # Create synthetic input events based on joystick position
    if joystick_direction.x > dead_zone:
        # Right movement
        _simulate_key_press("move_right")
        _simulate_key_release("move_left")
    elif joystick_direction.x < -dead_zone:
        # Left movement
        _simulate_key_press("move_left")
        _simulate_key_release("move_right")
    else:
        # No horizontal movement
        _simulate_key_release("move_right")
        _simulate_key_release("move_left")

# Simulate key press
func _simulate_key_press(action_name):
    if not Input.is_action_pressed(action_name):
        var event = InputEventAction.new()
        event.action = action_name
        event.pressed = true
        Input.parse_input_event(event)

# Simulate key release
func _simulate_key_release(action_name):
    if Input.is_action_pressed(action_name):
        var event = InputEventAction.new()
        event.action = action_name
        event.pressed = false
        Input.parse_input_event(event)

# Handle button press
func _on_action_button_down(button_name):
    var action_name = _get_action_name_from_button(button_name)
    if action_name:
        button_states[action_name] = true
        _simulate_key_press(action_name)

# Handle button release
func _on_action_button_up(button_name):
    var action_name = _get_action_name_from_button(button_name)
    if action_name:
        button_states[action_name] = false
        _simulate_key_release(action_name)

# Map button names to action names
func _get_action_name_from_button(button_name):
    match button_name:
        "JumpButton":
            return "jump"
        "AttackButton":
            return "attack"
        "InteractButton":
            return "interact"
        _:
            return null