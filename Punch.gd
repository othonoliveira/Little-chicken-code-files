extends State

func enter():
	super.enter()
	animation.play("punch")

func transition():
	if owner.movement_vector.length() > 100:
		get_parent().change_state("Walk")

func _on_animation_player_animation_finished(anim_name):
	if anim_name == 'punch':
		owner.player.take_damage(Vector2(position.x, position.y))
