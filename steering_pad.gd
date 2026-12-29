extends Control
class_name SteeringPad

signal steering_changed(value: float)
var active := false
var center_x := 0.0

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_STOP
    queue_redraw()

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch or event is InputEventMouseButton:
        if event.pressed:
            active = true
            center_x = size.x * 0.5
            _update_steer(event.position.x)
        else:
            active = false
            steering_changed.emit(0.0)
    elif event is InputEventScreenDrag or event is InputEventMouseMotion:
        if active:
            _update_steer(event.position.x)

func _update_steer(x: float) -> void:
    steering_changed.emit(clampf((x - center_x) / (size.x * 0.42), -1.0, 1.0))
    queue_redraw()

func _draw() -> void:
    var c := size * 0.5
    draw_circle(c, minf(size.x, size.y) * 0.39, Color(0.03, 0.06, 0.1, 0.48))
    draw_arc(c, minf(size.x, size.y) * 0.39, 0, TAU, 48, Color(0.72, 0.82, 1.0, 0.85), 5.0)
    draw_line(c + Vector2(-size.x * 0.28, 0), c + Vector2(size.x * 0.28, 0), Color(0.85, 0.9, 1.0, 0.8), 6.0)
    draw_line(c + Vector2(0, -size.y * 0.25), c + Vector2(0, size.y * 0.25), Color(0.85, 0.9, 1.0, 0.8), 6.0)
