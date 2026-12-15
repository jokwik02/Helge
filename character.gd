extends CharacterBody3D


const SPEED = 5.0
const JUMP_VELOCITY = 12

var xform : Transform3D

var was_on_floor = false
var align = false
var play_fall_animation = true


func _physics_process(delta: float) -> void:
	
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	#Play animations
	play_animations(input_dir)
	
	#Rotate Camera left and right
	if Input.is_action_just_pressed("cam_left"):
		$Camera_Controller.rotate_y(deg_to_rad(-30))
	if Input.is_action_just_pressed("cam_right"):
		$Camera_Controller.rotate_y(deg_to_rad(30))
		
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	#New vector3 direction, taking into account the user arrow inputs and the camera rotation
	var direction = ($Camera_Controller.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	#Rotate character towards the way the camera is facing
	if input_dir != Vector2(0,0):
		$Armature.rotation_degrees.y = $Camera_Controller.rotation_degrees.y - rad_to_deg(input_dir.angle()) - 90
		
		
	#Rotate character to align with floor
	if (is_on_floor() and input_dir != Vector2(0,0)) or align:
		align_with_floor($RayCast3D.get_collision_normal())
		global_transform = global_transform.interpolate_with(xform, 0.3)
	elif not is_on_floor():
		align_with_floor(Vector3.UP)
		global_transform = global_transform.interpolate_with(xform, 0.3)
		
		
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
	
	#Camera Controller match position of character
	$Camera_Controller.position = lerp($Camera_Controller.position, position, 0.10)
	
	#Tells the code to align with floor in edge cases
	if is_on_floor() and not was_on_floor:
		align = true
	if input_dir != Vector2(0,0) or not is_on_floor():
		align = false
		
	
	was_on_floor = is_on_floor()
	
func align_with_floor(floor_normal):
	xform = global_transform
	xform.basis.y = floor_normal
	xform.basis.x = -xform.basis.z.cross(floor_normal)
	xform.basis = xform.basis.orthonormalized()
	
func play_animations(input_dir):
	if is_on_floor():
		play_fall_animation = true
	if Input.is_action_just_pressed("punch"):
		$AnimationPlayer.play("Attack")
		$Armature/Skeleton3D/HeadBone/Antlers.set_collision_mask_value(4, true)
		print($Armature/Skeleton3D/HeadBone/Antlers.get_collision_mask_value(4))
	elif $AnimationPlayer.current_animation == "Attack":
		pass
	elif Input.is_action_just_pressed("ui_accept") and is_on_floor():
		$AnimationPlayer.play("Jump")
	elif is_on_floor() and input_dir != Vector2(0,0):
		$AnimationPlayer.play("Running")
	elif is_on_floor() and input_dir == Vector2(0,0):
		$AnimationPlayer.play("Idle")
	elif not is_on_floor() and play_fall_animation and not $AnimationPlayer.current_animation == "Jump":
		$AnimationPlayer.play("Falling")
		play_fall_animation = false
		
func bounce():
	velocity.y = JUMP_VELOCITY * 0.5
	
func flash():
	for i in range(5):
		$Armature.visible = false
		await get_tree().create_timer(0.1).timeout
		$Armature.visible = true
		await get_tree().create_timer(0.1).timeout
	


func _on_fall_zone_body_entered(body: Node3D) -> void:
	get_tree().change_scene_to_file("res://level_1.tscn")


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "Attack":
		$Armature/Skeleton3D/HeadBone/Antlers.set_collision_mask_value(4, false)


func _on_antlers_body_entered(body: Node3D) -> void:
	body.die()
