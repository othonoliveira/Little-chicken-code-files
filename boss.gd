extends CharacterBody2D

@onready var player = get_parent().find_child("Player")
@onready var sprite = $Sprite2D
@onready var progress_bar = $UI/ProgressBar
@export var sb: PackedScene
var movement_vector
var is_summoning: bool = false
var idle = false
var summon = true
var invensible = false
var alive = true
var DEF = 0
var summon_offset = 1908

var health = 20:
	set(value):
		health = value
		progress_bar.value = value
		if value <= 0:
			progress_bar.visible = false
			find_child('StateMachine').change_state('Death')

func _ready():
	set_physics_process(false)

func _process(delta):
	if get_tree().get_nodes_in_group('Enemies').size() == 0:
		is_summoning = false
		invensible = false
	if health == 12 && summon:
		movement_vector = Vector2(position.x - 250, position.y + summon_offset)
		find_child('StateMachine').change_state('Summoning')
		invensible = true
		summon = false
	else:
		movement_vector = player.position - position
	if alive:
		look_at(player.position)
		rotation_degrees -= 90

func _physics_process(delta):
	velocity = movement_vector.normalized() * 100
	move_and_collide(velocity * delta)

func take_damage():
	if !invensible:
		health -= 1

func _on_hit_box_area_entered(area):
	if area.is_in_group('Attack'):
		take_damage()
