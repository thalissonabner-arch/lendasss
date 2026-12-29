extends RigidBody3D

@export var engine_force := 10500.0
@export var brake_force := 14500.0
@export var max_speed_kmh := 165.0
@export var steering_torque := 5200.0
@export var lateral_grip := 5.8
var throttle := 0.0
var brake := 0.0
var steering := 0.0
var _rpm := 900
var _gear := 1

func set_drive_input(gas_value: float, brake_value: float, steer_value: float) -> void:
    throttle = clampf(gas_value, 0.0, 1.0)
    brake = clampf(brake_value, 0.0, 1.0)
    steering = clampf(steer_value, -1.0, 1.0)

func _physics_process(delta: float) -> void:
    var forward_speed := linear_velocity.dot(-global_basis.z)
    var speed_kmh := linear_velocity.length() * 3.6
    if throttle > 0.0 and speed_kmh < max_speed_kmh:
        apply_central_force(-global_basis.z * engine_force * throttle)
    if brake > 0.0 and linear_velocity.length() > 0.1:
        apply_central_force(-linear_velocity.normalized() * brake_force * brake)

    var local_velocity := global_basis.inverse() * linear_velocity
    var lateral := global_basis.x * local_velocity.x
    apply_central_force(-lateral * mass * lateral_grip)

    var steer_factor := lerpf(0.28, 1.0, clampf(speed_kmh / 45.0, 0.0, 1.0))
    var direction_sign := 1.0 if forward_speed >= -0.1 else -1.0
    apply_torque(Vector3.UP * steering * steering_torque * steer_factor * direction_sign)

    var drag := 0.42 if throttle > 0.01 else 1.4
    linear_velocity *= 1.0 / (1.0 + drag * delta)
    angular_velocity *= 1.0 / (1.0 + 2.8 * delta)

    _gear = clampi(1 + int(speed_kmh / 34.0), 1, 6)
    _rpm = clampi(int(900 + throttle * 1800 + (speed_kmh / max_speed_kmh) * 4700), 850, 7600)

func get_rpm() -> int:
    return _rpm

func get_gear() -> int:
    return _gear
