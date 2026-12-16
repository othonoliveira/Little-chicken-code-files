extends State

var can_transition = false

func enter():
	super.enter()
	animation.play("dash")
	print('dash')
	#await $"../../DashTimer".start()
	await dash()
	can_transition = true

func dash():
	var tween = create_tween()
	tween.tween_property(owner, "position", player.position , .8)
	await tween.finished

func transition():
	if can_transition:
		can_transition = false
		get_parent().change_state("Walk")
