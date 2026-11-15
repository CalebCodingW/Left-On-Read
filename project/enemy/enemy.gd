extends CharacterBody3D


const SPEED = 1.5

@export var direction := Vector3(1,0,0)

func _physics_process(delta: float) -> void:
	
	velocity.x = SPEED * direction.x
	velocity.z = SPEED * direction.z
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta


	move_and_slide()
