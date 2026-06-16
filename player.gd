extends CharacterBody3D

@onready var head: Node3D = $Node3D
@onready var ray: RayCast3D = $Node3D/RayCast3D
@onready var hand: Node3D = $Node3D/hand

@export_group("Player")
@export var gravity: float = 98
@export var speed: float = 25
@export var sens: float = 0.003

var the_pickup = preload("res://pickup.tscn")
var held = false

func pickup_setter(obj: Node):
	var pickup_inst = the_pickup.instantiate()
	if Input.is_action_just_pressed("pickup") and held == false:
				hand.add_child(pickup_inst)
				pickup_inst.global_position = hand.global_position
				pickup_inst.gravity_scale = 0
				pickup_inst.freeze = true
				pickup_inst.linear_velocity = Vector3.ZERO
				pickup_inst.angular_velocity = Vector3.ZERO
				var pickup_collider = pickup_inst.get_node("CollisionShape3D")
				pickup_collider.disabled = true
				held = true

				obj.queue_free()

func ray_check():
	if ray.is_colliding():
		var obj = ray.get_collider()
		if obj.is_in_group("pickup"):
			pickup_setter(obj)
	else:
		return

func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("lmb"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if Input.is_action_just_pressed("esc"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		head.rotation.x -= event.relative.y * sens
		head.rotation.y -= event.relative.x * sens
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-80), deg_to_rad(80))

func _process(delta: float) -> void:
	ray_check()

func _physics_process(delta: float) -> void:
	velocity.y -= gravity * delta

	var inpt = Input.get_vector("left", "right", "up", "down")
	var direction = (head.transform.basis * Vector3(inpt.x, 0, inpt.y).normalized())

	velocity.z = direction.z * speed
	velocity.x = direction.x * speed

	move_and_slide()
