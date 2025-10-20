extends Control

# Reference to the fullscreen button
onready var fullscreen_button = $FullscreenButton

func _ready():
    # Hide button by default and only show on HTML5
    fullscreen_button.visible = false
    
    # Check if running in HTML5
    if OS.get_name() == "HTML5":
        # Show the fullscreen button only in HTML5 mode
        fullscreen_button.visible = true
        
        # Connect the button pressed signal
        fullscreen_button.connect("pressed", self, "_on_FullscreenButton_pressed")

func _on_FullscreenButton_pressed():
    # Call the HTML5Helper to toggle fullscreen
    HTML5Helper.toggle_fullscreen()