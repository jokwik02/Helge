extends CharacterBody3D


var speed = 2.5
var player_hit = false
@export var direction := Vector3(1,0,0)
@export var hud : CanvasLayer

func _physics_process(delta: float) -> void:
	
	var target :CharacterBody3D = get_tree().get_first_node_in_group("Character")
	direction = (target.position - global_position).normalized()
	velocity.x = speed * direction.x
	velocity.z = speed * direction.z
	
	$Armature.look_at(Vector3(target.global_position.x, $Armature.global_position.y, target.global_position.z), Vector3.UP, true)
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		

	move_and_slide()
	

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
