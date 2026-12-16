extends CharacterBody2D

@onready var interact_ui = $InteractUI
@onready var animationTree := $AnimationTree
@onready var inventory_ui = $InventoryUI
@onready var footstep = $footstep

var movement_vector = Vector2.ZERO
var paused = false
var weapon := "knife"
var SPEED = 200
const ACCELERATION = 1500
const FRICTION = 600
var is_attacking = false
var hurt = false
var health = 8
var item
var strength = 0
#signal health_change(value)

func _ready():
	animationTree.active = true
	Global.set_player_reference(self)

func _physics_process(delta):
	if !paused:
		if health <= 0:
			animationTree.set('parameters/conditions/dead', true)
		else:
			player_movement(delta)
			mouse_locantion_handler()
			update_animation()

func get_input():
	movement_vector.x = int(Input.is_action_pressed("move_right")) - int(Input.is_action_pressed("move_left"))
	movement_vector.y = int(Input.is_action_pressed("move_down")) - int(Input.is_action_pressed("move_up"))
	return movement_vector.normalized()
	footstep.play()

func mouse_locantion_handler():
	var direction = get_global_mouse_position() - global_position
	var angle = direction.angle()
	global_rotation = lerp_angle(global_rotation, angle + 1.58, .05)

func update_animation():
	match weapon:
		'':
			$NoWeaponSprite2D.visible = true
			$KnifeSprite2D.visible = false
			animationTree.change_state_no_weapon()
		'knife':
			$KnifeSprite2D.visible = true
			$NoWeaponSprite2D.visible = false
			animationTree.change_state_knife()
	
	if velocity == Vector2.ZERO:
		animationTree.set("parameters/conditions/idle", true)
		animationTree.set('parameters/conditions/is_moving', false)
	else:
		animationTree.set("parameters/conditions/idle", false)
		animationTree.set('parameters/conditions/is_moving', true)
		
	if Input.is_action_just_pressed("hit"):
		is_attacking = true
		$AttackArea/CollisionShape2D.disabled = false
		animationTree.set('parameters/conditions/hiting', true)
	else:
		animationTree.set('parameters/conditions/hiting', false)

func player_movement(delta):
	if !hurt:
		movement_vector = get_input()
	
	if movement_vector == Vector2.ZERO:
		$footstep.stop()
		velocity = Vector2.ZERO
		animationTree.set('parameters/idle/blend_position', velocity)
	else:
		velocity += (movement_vector * ACCELERATION * delta)
		velocity = velocity.limit_length(SPEED)
		animationTree.set('parameters/walk/blend_position', velocity)
		move_and_slide()

func take_damage(enemy):
	health -= 1
	print(health)
	var hit_direction = Vector2(position.x - enemy.x, position.y - enemy.y)
	velocity -= hit_direction.normalized() * 300
	hurt = true
	$DamageTimer.start()
	$playerHit.play()
	#emit_signal("health_change", health)

func _on_animation_tree_animation_finished(anim_name):
	if anim_name.contains('hit'):
		is_attacking = false
		$AttackArea/CollisionShape2D.disabled = true

func _on_damage_timer_timeout():
	hurt = false

# Show inventory menu on "I" pressed
func _input(event):
	if event.is_action_pressed("ui_inventory"):
		inventory_ui.visible = !inventory_ui.visible
		paused = !paused
		get_tree().paused = !get_tree().paused

# Apply the effect of the item (if possible)
func apply_item_effect(item):
	match item["effect"]:
		"speed":
			SPEED  += 50
			
		"Strength":
			strength += 10
			
		"Health":
			health += 3
			
		"Weakness":
			strength -= 10

func _on_area_2d_body_entered(body):
	get_tree().change_scene_to_file("res://Scene/Levels/level_2.tscn")

func play_footstep_audio():
	$footstep.play()

func play_hit_audio():
	$swordhit.play()

func play_idle():
	animationTree.set("parameters/conditions/idle", true)
	animationTree.set('parameters/conditions/is_moving', false)

func _on_exit_lvl_2_body_entered(body):
	get_tree().change_scene_to_file("res://Scene/Levels/level_3.tscn")

func _on_exit_lvl_3_body_entered(body):
	get_tree().change_scene_to_file("res://Scene/Levels/boss_room.tscn")
