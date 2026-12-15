extends CharacterBody3D


var speed = 3

@export var direction := Vector3(1,0,0)
@export var turns_around_at_edges := true
var turning = false
var player_hit = false
@export var hud : CanvasLayer

func _physics_process(delta: float) -> void:
	
	velocity.x = speed * direction.x
	velocity.z = speed * direction.z
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		

	move_and_slide()
	
	if is_on_wall() and not turning:
		turn_around()
		
	if not $RayCast3D.is_colliding() and is_on_floor() and not turning and turns_around_at_edges:
		turn_around()

func turn_around():
	turning = true
	var dir = direction
	direction = Vector3.ZERO
	var turn_tween = create_tween()
	turn_tween.tween_property(self, "rotation_degrees", Vector3(0,180,0), 0.6).as_relative()
	await get_tree().create_timer(0.6).timeout
	direction = dir 
	direction *= -1 
	turning = false
	
func die():
	$AnimationPlayer.play("squash")
	$TopChecker.set_collision_mask_value(1, false)
	$SidesChecker.set_collision_mask_value(1, false)
	direction = Vector3.ZERO
	speed = 0
	await get_tree().create_timer(0.7).timeout
	queue_free()

func _on_sides_checker_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		player_hit = true
		Global.health -= 1
		if Global.health == 2:
			hud.get_node("Hearts/Heart1").hide()
		elif Global.health == 1:
			hud.get_node("Hearts/Heart2").hide()
		if(Global.health < 1):
			get_tree().change_scene_to_file("res://level_1.tscn")
		else:
			body.flash()
			await get_tree().create_timer(1.0).timeout
			player_hit = false


func _on_top_checker_body_entered(body: Node3D) -> void:
	if not player_hit:
		body.bounce()
		die()
	
