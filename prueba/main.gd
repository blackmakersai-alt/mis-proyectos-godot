extends Node3D

# Minijuego: Hacker Camera Hack
# El jugador debe hackear una camara de seguridad

var camera_hacked = false
var hack_progress = 0.0
var hack_speed = 0.5
var is_hacking = false

# Movimiento del jugador
var speed = 5.0
var direction = Vector3.ZERO

@onready var player = $Player
@onready var monitor = $Monitor
@onready var progress_bar = $CanvasLayer/ProgressBar
@onready var label = $CanvasLayer/Label

func _ready():
	# Configurar camara inicial
	$Camera3D.position = Vector3(0, 2, 5)
	$Camera3D.rotation_degrees = Vector3(-15, 0, 0)
	
	# UI inicial
	if label:
		label.text = "WASD para moverte\nESPACIO para hackear la camara"
	if progress_bar:
		progress_bar.value = 0

func _process(delta):
	# Movimiento del jugador
	direction = Vector3.ZERO
	
	if Input.is_key_pressed(KEY_W):
		direction.z -= 1
	if Input.is_key_pressed(KEY_S):
		direction.z += 1
	if Input.is_key_pressed(KEY_A):
		direction.x -= 1
	if Input.is_key_pressed(KEY_D):
		direction.x += 1
	
	if direction != Vector3.ZERO:
		direction = direction.normalized()
		player.position += direction * speed * delta
	
	# Hackeo
	if is_hacking:
		hack_progress += delta * hack_speed
		if progress_bar:
			progress_bar.value = hack_progress * 100
		
		if hack_progress >= 1.0:
			win_game()

func _input(event):
	if event.is_action_pressed("ui_accept"):  # Espacio
		is_hacking = true
		if label:
			label.text = "Hackeando... " + str(int(hack_progress * 100)) + "%"
	
	if event.is_action_released("ui_accept"):
		is_hacking = false
		if label:
			label.text = "Hackeo en progreso: " + str(int(hack_progress * 100)) + "%"

func win_game():
	camera_hacked = true
	is_hacking = false
	if label:
		label.text = "HACKEO EXITOSO!\nHas hackeado la camara de seguridad!"
