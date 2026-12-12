
extends VehicleBody3D

var speed = 500.0
var brake_power = 80.0
var downforce = 100.0
var steering_limit = 25.0

func _physics_process(delta: float) -> void:

	var input = Input.get_vector(
		"steer_right",
		"steer_left",
		"brake",
        "accelerate"
	)

	# Acceleration
	engine_force = input.y * speed

	# Smoother steering
	var target_steering = input.x * deg_to_rad(steering_limit)
	steering = move_toward(steering, target_steering, 2.0 * delta)

	# Speed-based downforce
	var vel_forward = linear_velocity.length()
	apply_central_force(Vector3.DOWN * vel_forward * downforce)

	# Jump
	if Input.is_action_just_pressed("ui_up"):
		apply_central_impulse(Vector3.UP * 500.0)

	# Handbrake
	if Input.is_action_pressed("handbrake"):
		brake = brake_power
	else:
		brake = 0.0
	if Input.is_action_just_pressed("reset"):
		global_position.y += 2.0
		rotation = Vector3.ZERO
		linear_velocity = Vector3.ZERO
		angular_velocity = Vector3.ZERO
		
	# Anti-roll and anti-flip resistance
	var roll_strength = 800.0
	var pitch_strength = 800.0

	var local_rotation = global_transform.basis.inverse() * angular_velocity

	# Resist sideways rolling
	var roll_torque = global_transform.basis.z * -local_rotation.z * roll_strength

	# Resist forward/backward flipping
	var pitch_torque = global_transform.basis.x * -local_rotation.x * pitch_strength

	apply_torque(roll_torque + pitch_torque)
