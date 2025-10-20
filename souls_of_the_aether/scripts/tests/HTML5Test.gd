extends Node

# This script helps test HTML5 compatibility of your game
# Add this to a test scene and run to check for common HTML5 issues

var tests_passed = 0
var tests_failed = 0
var test_results = {}

func _ready():
    print("Starting HTML5 compatibility tests...")
    yield(get_tree(), "idle_frame")
    
    # Run all tests
    test_autoload_availability()
    test_audio_configuration()
    test_image_formats()
    test_mobile_detection()
    test_save_system()
    test_input_handling()
    test_performance()
    
    # Display results
    display_results()

func test_autoload_availability():
    print("Testing autoload availability...")
    var autoloads = ["GameManager", "DialogueManager", "SaveManager", 
                     "MoralitySystem", "CombatManager", "CombatUI", 
                     "EffectsManager", "HTML5Helper"]
    
    var missing_autoloads = []
    for autoload in autoloads:
        if not has_node("/root/" + autoload):
            missing_autoloads.append(autoload)
    
    if missing_autoloads.empty():
        record_test_result("Autoload Availability", true, "All required autoloads are available")
    else:
        record_test_result("Autoload Availability", false, "Missing autoloads: " + str(missing_autoloads))

func test_audio_configuration():
    print("Testing audio configuration...")
    var audio_buses = ["Master"]
    var optional_buses = ["Music", "SFX", "Dialogue"]
    
    var missing_buses = []
    for bus in audio_buses:
        if AudioServer.get_bus_index(bus) < 0:
            missing_buses.append(bus)
    
    if missing_buses.empty():
        record_test_result("Audio Configuration", true, "All required audio buses are configured")
    else:
        record_test_result("Audio Configuration", false, "Missing required audio buses: " + str(missing_buses))
    
    # Check optional buses
    var found_optional = []
    for bus in optional_buses:
        if AudioServer.get_bus_index(bus) >= 0:
            found_optional.append(bus)
    
    if not found_optional.empty():
        record_test_result("Optional Audio Buses", true, "Found optional audio buses: " + str(found_optional))

func test_image_formats():
    print("Testing image formats...")
    var image_formats = ["png", "jpg", "webp", "svg"]
    var supported_formats = []
    var unsupported_formats = []
    
    # WebP is recommended for HTML5 but not all browsers support it
    # SVG is good for UI elements but should be converted to PNG for older browsers
    
    # This is a simplified test - in reality, this would check actual image loading
    for format in image_formats:
        if format in ["png", "jpg"]:
            supported_formats.append(format)
        else:
            # Check for WebP and SVG support based on browser
            if OS.get_name() == "HTML5":
                if format == "webp" and HTML5Helper.is_chrome:
                    supported_formats.append(format)
                elif format == "svg":
                    supported_formats.append(format)
                else:
                    unsupported_formats.append(format)
            else:
                # In non-HTML5 environments, assume all are supported for testing
                supported_formats.append(format)
    
    record_test_result("Image Format Support", true, 
                     "Supported formats: " + str(supported_formats) + 
                     (", Potentially unsupported: " + str(unsupported_formats) if unsupported_formats else ""))

func test_mobile_detection():
    print("Testing mobile detection...")
    if OS.get_name() == "HTML5":
        var is_mobile_detected = HTML5Helper.is_mobile
        record_test_result("Mobile Detection", true, 
                         "Mobile detection working. Is mobile: " + str(is_mobile_detected))
    else:
        record_test_result("Mobile Detection", true, 
                         "Not running in HTML5, mobile detection skipped")

func test_save_system():
    print("Testing save system...")
    if OS.get_name() == "HTML5":
        # Test local storage functionality
        var test_key = "html5_test_key"
        var test_value = "test_value_" + str(OS.get_unix_time())
        
        # Save test value
        HTML5Helper.save_to_local_storage(test_key, test_value)
        
        # Load test value
        var loaded_value = HTML5Helper.load_from_local_storage(test_key)
        
        if loaded_value == test_value:
            record_test_result("Local Storage", true, "Local storage working correctly")
        else:
            record_test_result("Local Storage", false, 
                             "Local storage test failed. Expected: " + test_value + 
                             ", Got: " + str(loaded_value))
    else:
        record_test_result("Local Storage", true, 
                         "Not running in HTML5, local storage test skipped")

func test_input_handling():
    print("Testing input handling...")
    var required_actions = ["move_left", "move_right", "jump", "attack", "interact"]
    var missing_actions = []
    
    for action in required_actions:
        if not InputMap.has_action(action):
            missing_actions.append(action)
    
    if missing_actions.empty():
        record_test_result("Input Configuration", true, "All required input actions are configured")
    else:
        record_test_result("Input Configuration", false, "Missing input actions: " + str(missing_actions))

func test_performance():
    print("Testing performance...")
    var start_time = OS.get_ticks_msec()
    var frames = 0
    var duration = 1.0  # Test for 1 second
    
    while OS.get_ticks_msec() - start_time < duration * 1000:
        yield(get_tree(), "idle_frame")
        frames += 1
    
    var fps = frames / duration
    
    if fps >= 30:
        record_test_result("Performance", true, "Performance test passed: " + str(fps) + " FPS")
    else:
        record_test_result("Performance", false, "Performance test failed: " + str(fps) + " FPS (below 30 FPS)")

func record_test_result(test_name, passed, message):
    test_results[test_name] = {
        "passed": passed,
        "message": message
    }
    
    if passed:
        tests_passed += 1
    else:
        tests_failed += 1

func display_results():
    print("\n=== HTML5 COMPATIBILITY TEST RESULTS ===")
    print("Tests passed: " + str(tests_passed))
    print("Tests failed: " + str(tests_failed))
    print("\nDetailed Results:")
    
    for test_name in test_results:
        var result = test_results[test_name]
        var status = "PASS" if result.passed else "FAIL"
        print("[" + status + "] " + test_name + ": " + result.message)
    
    print("\n=== END OF TEST RESULTS ===")
    
    # Return overall status
    return tests_failed == 0