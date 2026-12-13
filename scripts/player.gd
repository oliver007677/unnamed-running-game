extends CharacterBody2D

@onready var gancho = preload("res://gancho.tscn")

@onready var animation_sprite: AnimatedSprite2D = $animation_sprite
@onready var animaciones_armas: AnimatedSprite2D = $arma/animaciones_armas

@onready var arma = $arma
@onready var punto_arma: Marker2D = $arma/Marker2D

@onready var grapple = $arma/RayCast2D
@onready var grapple_visible: Line2D = $arma/grapple_visible

@onready var bazooka_label: Label = $CanvasLayer/bazooka_label

@onready var dash_timer: Timer = $dash_timer

@onready var jumps_particles: CPUParticles2D = $jumps_particles
#timers
@onready var grapple_timer: Timer = $grapple_timer
@onready var bazooka_timer: Timer = $bazooka_timer

@onready var particles_timer: Timer = $particles_timer

@onready var bazooka_bullet_preload = preload("res://scenes/bazooka_bullet.tscn")

#doble salto
var got_double_jump = true
var jumps_left = 2
#dash
var ultima_direccion = 1
var is_dashing = false
var can_dash = true
var got_dash = true
#paraguas
var got_paraguas = true
#bazooka
var bazooka_bullets_left = 3
var got_bazooka = true
#grapple
var got_grapple = true
var can_grapple = true

var gravity = 600

const SPEED = 500
const JUMP_VELOCITY = -400.0

func _ready() -> void:
	grapple_visible.add_point(Vector2(0,0))
	$Sprite2D.visible = false

func _physics_process(delta: float) -> void:

	_arma_mirar()
	_move()
	_jump()
	_gravity(delta)
	_grapple()
	_bazooka()
	_bazooka_label_update()
	_paraguas()

	move_and_slide()

func _move():
	var direction_lr := Input.get_axis("left", "right")

	if direction_lr != 0:
		ultima_direccion = direction_lr

	if Input.is_action_just_pressed("dash") and got_dash and can_dash:
		if ultima_direccion > 0:
			animation_sprite.flip_h = false
		else:
			animation_sprite.flip_h = true
		animation_sprite.play("dash")
		is_dashing = true
		can_dash = false
		dash_timer.start()

	if is_dashing:
		velocity.x = ultima_direccion * SPEED * 2

	elif direction_lr != 0:
		if direction_lr > 0:
			animation_sprite.flip_h = false
		elif direction_lr < 0:
			animation_sprite.flip_h = true
		animation_sprite.play("correr")
		velocity.x = direction_lr * SPEED

func _jump():
	if is_on_floor():
		jumps_left = 2

	if Input.is_action_just_pressed("jump"):
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
			jumps_left -= 1

		elif jumps_left > 0 and got_double_jump:
			if jumps_left == 1:
				jumps_particles.emitting = true
				particles_timer.start()

			velocity.y = JUMP_VELOCITY
			jumps_left -= 1

func _gravity(delta):
	if not is_on_floor():
		velocity.y += gravity * delta

func _arma_mirar():
	arma.look_at(get_global_mouse_position())

func _grapple():
	if Input.is_action_just_pressed("graple") and can_grapple and got_grapple:
		#grapple.target_position = grapple.to_local(get_global_mouse_position())
		grapple_visible.clear_points()
		grapple_visible.add_point(
			grapple_visible.to_local(arma.global_position)
		)

		grapple_visible.add_point(
			grapple_visible.to_local(grapple.to_global(grapple.target_position))
		)
		
		can_grapple = false
		
		if grapple.is_colliding():
			grapple_visible.clear_points()
			var gancho_instanciado = gancho.instantiate()
			get_tree().current_scene.add_child(gancho_instanciado)
			gancho_instanciado.rotation = arma.rotation
			gancho_instanciado.global_position = grapple.get_collision_point()
			global_position = grapple.get_collision_point()
			can_grapple = true
		if grapple.is_colliding() == false:
			grapple_timer.start()
			can_grapple = false

func _on_grapple_timer_timeout() -> void:
	grapple_visible.clear_points()
	can_grapple = true

func _bazooka():
	if Input.is_action_just_pressed("bazooka") and got_bazooka and bazooka_bullets_left > 0:
		var instancia_bazooka_bullet = bazooka_bullet_preload.instantiate()
		get_tree().current_scene.add_child(instancia_bazooka_bullet)
		instancia_bazooka_bullet.global_position = punto_arma.global_position
		instancia_bazooka_bullet.rotation = arma.rotation
		instancia_bazooka_bullet.direction = Vector2.RIGHT.rotated(arma.global_rotation)
		
		velocity -= instancia_bazooka_bullet.direction * 650
		
		bazooka_bullets_left -= 1

func _bazooka_label_update():
	if is_on_floor() and bazooka_bullets_left < 3:
		if bazooka_bullets_left < 3:
			bazooka_bullets_left += 1
		elif bazooka_bullets_left < 2:
			bazooka_bullets_left += 1
		elif bazooka_bullets_left < 1:
			bazooka_bullets_left += 3
	
	if got_bazooka:
		bazooka_label.visible = true
		bazooka_label.text = str(bazooka_bullets_left)
	if got_bazooka == false:
		bazooka_label.visible = false

func _paraguas():
	if got_paraguas and Input.is_action_pressed("paraguas"):
		$Sprite2D.visible = true
		if velocity.y > 0:
			velocity.y = gravity / 6
	if got_paraguas and not Input.is_action_pressed("paraguas"):
		$Sprite2D.visible = false

func _on_dash_timer_timeout() -> void:
	var direction_lr := Input.get_axis("left", "right")
	
	is_dashing = false
	can_dash = true
	velocity.x = direction_lr * SPEED

func _on_particles_timer_timeout() -> void:
	jumps_particles.emitting = false
