extends Control

func _ready():
    # Start intro animation
    $AnimationPlayer.play("fade_in")

func _on_NextButton_pressed():
    # Fade out
    var tween = Tween.new()
    add_child(tween)
    
    tween.interpolate_property(
        $IntroText,
        "modulate",
        Color(1, 1, 1, 1),
        Color(1, 1, 1, 0),
        1.5,
        Tween.TRANS_SINE,
        Tween.EASE_IN
    )
    
    tween.interpolate_property(
        $NextButton,
        "modulate",
        Color(1, 1, 1, 1),
        Color(1, 1, 1, 0),
        1.0,
        Tween.TRANS_SINE,
        Tween.EASE_IN
    )
    
    tween.start()
    
    # Change to first level after fade
    yield(tween, "tween_completed")
    get_tree().change_scene("res://scenes/levels/SpiritRealm.tscn")

# Skip intro with spacebar or escape
func _input(event):
    if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel"):
        if $AnimationPlayer.is_playing():
            $AnimationPlayer.seek(3.0)
        else:
            _on_NextButton_pressed()