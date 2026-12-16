extends State

@onready var detection_shape = $"../../DetectionArea/DetectionShape"
@onready var progress_bar = owner.find_child("ProgressBar")

var player_entered = false:
	set(value):
		player_entered = value
		detection_shape.set_deferred("disabled", value)
		progress_bar.set_deferred("visible", value)

func transition():
	if player_entered:
		get_parent().change_state("Walk")

func _on_detection_area_body_entered(body):
	if body.is_in_group("Player"):
		player_entered = true
