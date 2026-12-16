extends State

func enter():
	super.enter()
	owner.set_physics_process(true)
	animation.play("walk")
	$"../../Timer".start()

func exit():
	super.exit()
	owner.set_physics_process(false)

func transition():
	var movement_vector = owner.movement_vector.length()
	
	if movement_vector < 100:
		get_parent().change_state("Punch")

func _on_timer_timeout():
	if !owner.is_summoning && owner.alive:
		get_parent().change_state("Dash")
