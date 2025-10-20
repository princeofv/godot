extends Node

# This script handles HTML5-specific functionality and compatibility

signal html5_ready
signal fullscreen_changed(is_fullscreen)

# Browser detection variables
var is_html5 = false
var is_chrome = false
var is_firefox = false
var is_safari = false
var is_mobile = false

# HTML5 configuration
var enable_fullscreen_button = true
var enable_mobile_touch_controls = true
var adjust_audio_for_html5 = true

func _ready():
    # Detect if running in HTML5
    is_html5 = OS.get_name() == "HTML5"
    
    if is_html5:
        print("Running in HTML5 mode")
        _setup_html5_environment()
        emit_signal("html5_ready")
    
    # Connect to the tree to handle going back online after losing connection
    get_tree().connect("connection_failed", self, "_on_connection_failed")

func _setup_html5_environment():
    # Detect browser type using JavaScript
    _detect_browser()
    
    # Add fullscreen button if enabled
    if enable_fullscreen_button:
        _setup_fullscreen_button()
    
    # Configure audio for HTML5
    if adjust_audio_for_html5:
        _configure_audio_for_html5()
    
    # Setup mobile controls if on mobile device
    if is_mobile and enable_mobile_touch_controls:
        _setup_mobile_controls()
    
    # Add event listener for window focus/blur to pause game
    _add_focus_handlers()

func _detect_browser():
    if not is_html5:
        return
    
    # Use JavaScript to detect browser
    JavaScript.eval("""
        if (/Android|webOS|iPhone|iPad|iPod|BlackBerry|IEMobile|Opera Mini/i.test(navigator.userAgent)) {
            window.is_mobile = true;
        } else {
            window.is_mobile = false;
        }
        
        if (/Chrome/i.test(navigator.userAgent)) {
            window.is_chrome = true;
        } else {
            window.is_chrome = false;
        }
        
        if (/Firefox/i.test(navigator.userAgent)) {
            window.is_firefox = true;
        } else {
            window.is_firefox = false;
        }
        
        if (/Safari/i.test(navigator.userAgent) && !/Chrome/i.test(navigator.userAgent)) {
            window.is_safari = true;
        } else {
            window.is_safari = false;
        }
    """)
    
    # Get results from JavaScript
    is_mobile = JavaScript.eval("window.is_mobile")
    is_chrome = JavaScript.eval("window.is_chrome")
    is_firefox = JavaScript.eval("window.is_firefox")
    is_safari = JavaScript.eval("window.is_safari")
    
    print("Browser detection - Mobile: ", is_mobile, ", Chrome: ", is_chrome, 
          ", Firefox: ", is_firefox, ", Safari: ", is_safari)

func _setup_fullscreen_button():
    if not is_html5:
        return
    
    # Add fullscreen toggle function using JavaScript
    JavaScript.eval("""
        window.toggle_fullscreen = function() {
            if (!document.fullscreenElement) {
                document.documentElement.requestFullscreen();
            } else {
                if (document.exitFullscreen) {
                    document.exitFullscreen();
                }
            }
        }
        
        document.addEventListener('fullscreenchange', function() {
            if (document.fullscreenElement) {
                window.godot_is_fullscreen = true;
            } else {
                window.godot_is_fullscreen = false;
            }
        });
    """)

# Call this method to toggle fullscreen
func toggle_fullscreen():
    if is_html5:
        JavaScript.eval("window.toggle_fullscreen()")

func is_fullscreen():
    if is_html5:
        return JavaScript.eval("window.godot_is_fullscreen == true")
    return false

func _configure_audio_for_html5():
    if not is_html5:
        return
    
    # Configure audio for better HTML5 compatibility
    JavaScript.eval("""
        // Unlock audio on first user interaction (required for iOS Safari)
        document.addEventListener('click', function() {
            if (typeof AudioContext !== 'undefined') {
                var context = new AudioContext();
                var silence = context.createBuffer(1, 1, 22050);
                var source = context.createBufferSource();
                source.buffer = silence;
                source.connect(context.destination);
                source.start(0);
            }
        }, { once: true });
    """)
    
    # Set audio mixing mode for better browser compatibility
    AudioServer.set_bus_layout(ResourceLoader.load("res://resources/audio/default_bus_layout.tres"))

func _setup_mobile_controls():
    if not is_html5 or not is_mobile:
        return
    
    # Add mobile touch controls to the scene
    print("Mobile device detected - enabling touch controls")
    var mobile_controls = load("res://scenes/ui/MobileControls.tscn").instance()
    get_tree().get_root().call_deferred("add_child", mobile_controls)

func _add_focus_handlers():
    if not is_html5:
        return
    
    # Add event handlers for window focus/blur to pause game when tab is inactive
    JavaScript.eval("""
        window.is_focused = true;
        window.addEventListener('focus', function() {
            window.is_focused = true;
        });
        window.addEventListener('blur', function() {
            window.is_focused = false;
        });
    """)

func _process(_delta):
    # Check if we're in HTML5 and if the window has focus
    if is_html5:
        var has_focus = JavaScript.eval("window.is_focused")
        
        # Pause the game if window loses focus
        if not has_focus and get_tree().paused == false:
            get_tree().paused = true
        # Resume the game if window gains focus and game was auto-paused
        elif has_focus and get_tree().paused == true:
            # Only unpause if the game isn't paused for other reasons
            # You might need to keep track of why the game is paused
            get_tree().paused = false

func _on_connection_failed():
    if is_html5:
        # Handle connection failures in HTML5
        print("Connection failed, attempting to reconnect...")
        
        # Add reconnection logic here
        yield(get_tree().create_timer(2.0), "timeout")
        # Attempt to reconnect

# Save data to HTML5 local storage
func save_to_local_storage(key, value):
    if is_html5:
        JavaScript.eval("localStorage.setItem('" + key + "', '" + value + "');")

# Load data from HTML5 local storage
func load_from_local_storage(key):
    if is_html5:
        return JavaScript.eval("localStorage.getItem('" + key + "');")
    return null

# Clear all data from HTML5 local storage
func clear_local_storage():
    if is_html5:
        JavaScript.eval("localStorage.clear();")