extends Node3D

var dia_actual = 1
var hora = 8
var tiempo_transcurrido = 0.0
var dia_tiempo = 60.0
var velocidad = 20.0
var cerca_cama = false
var cerca_banio = false
var cerca_habitacion = false
var cerca_balkon = false

func _ready():
	var j = get_node_or_null("CharacterBody3D")
	if j:
		j.position = Vector3(0, 0.5, 0)
	actualizar_ui()
	mostrar_mensaje("WASD=Mover | ESPACIO=Accion")

func _physics_process(delta):
	var j = get_node_or_null("CharacterBody3D")
	if not j:
		return
		
	var direccion = Vector3.ZERO
	
	if Input.is_action_pressed("ui_up"):
		direccion.z -= 1
	if Input.is_action_pressed("ui_down"):
		direccion.z += 1
	if Input.is_action_pressed("ui_left"):
		direccion.x -= 1
	if Input.is_action_pressed("ui_right"):
		direccion.x += 1
	
	if direccion != Vector3.ZERO:
		direccion = direccion.normalized()
		j.position = j.position + direccion * velocidad * delta
	
	j.position.x = clamp(j.position.x, -150.0, 20.0)
	j.position.z = clamp(j.position.z, -150, 150)
	
	# Camara sigue al jugador
	var cam = get_node_or_null("Camera3D")
	if cam:
		cam.position = Vector3(j.position.x, j.position.y + 15, j.position.z + 15)
	
	verificar_cercania(j.position)

func _process(delta):
	tiempo_transcurrido += delta
	var tiempo_por_hora = dia_tiempo / 24.0
	hora = int(tiempo_transcurrido / tiempo_por_hora) + 6
	if hora >= 24:
		hora = hora - 24
		dia_actual += 1
		tiempo_transcurrido = 0.0
	
	actualizar_color_dia()
	actualizar_ui()

func _unhandled_input(event):
	if event.is_action_pressed("ui_accept"):
		if cerca_cama:
			dormir()
		elif cerca_banio:
			ir_banio()
		elif cerca_habitacion:
			entrar_habitacion()
		elif cerca_balkon:
			salir_balkon()

func verificar_cercania(pos):
	var pos_cama = Vector3(-30, 0.5, 0)
	var pos_banio = Vector3(-15, 1.5, 0)
	var pos_habitacion = Vector3(0, 2, 0)
	var pos_balkon = Vector3(15, -0.15, 0)
	
	var label = get_node_or_null("CanvasLayer/LabelAccion")
	
	if pos.distance_to(pos_cama) < 4:
		cerca_cama = true
		if label:
			label.text = "Presiona ESPACIO para DORMIR"
	elif pos.distance_to(pos_banio) < 4:
		cerca_banio = true
		if label:
			label.text = "Presiona ESPACIO para BANIO"
	elif pos.distance_to(pos_habitacion) < 5:
		cerca_habitacion = true
		if label:
			label.text = "Presiona ESPACIO para ENTRAR"
	elif pos.distance_to(pos_balkon) < 4:
		cerca_balkon = true
		if label:
			label.text = "Presiona ESPACIO para BALCON"
	else:
		cerca_cama = false
		cerca_banio = false
		cerca_habitacion = false
		cerca_balkon = false
		if label:
			label.text = ""

func dormir():
	var j = get_node_or_null("CharacterBody3D")
	dia_actual += 1
	tiempo_transcurrido = 0.0
	hora = 8
	if j:
		j.position = Vector3(-30, 0.5, 0)
	mostrar_mensaje("Dormiste! Dia: " + str(dia_actual))

func ir_banio():
	var j = get_node_or_null("CharacterBody3D")
	if j:
		j.position = Vector3(-15, 0.5, 0)
	mostrar_mensaje("Estas en el bano")

func entrar_habitacion():
	var j = get_node_or_null("CharacterBody3D")
	if j:
		j.position = Vector3(0, 0.5, 0)
	mostrar_mensaje("Estas en la habitacion 2!")

func salir_balkon():
	var j = get_node_or_null("CharacterBody3D")
	if j:
		j.position = Vector3(15, 0.5, 0)
	mostrar_mensaje("Estas en el balcon!")

func actualizar_ui():
	var ld = get_node_or_null("CanvasLayer/LabelDia")
	var lh = get_node_or_null("CanvasLayer/LabelHora")
	if ld:
		ld.text = "Dia: " + str(dia_actual)
	if lh:
		lh.text = get_periodo_dia() + " - " + str(hora) + ":00"

func get_periodo_dia() -> String:
	if hora >= 6 and hora < 12:
		return "Manana"
	elif hora >= 12 and hora < 18:
		return "Tarde"
	else:
		return "Noche"

func actualizar_color_dia():
	var o = get_node_or_null("CanvasLayer/Overlay")
	if not o:
		return
		
	var color = Color(1, 1, 1, 0)
	
	if hora >= 6 and hora < 12:
		color = Color(1, 0.95, 0.8, 0.3)
	elif hora >= 12 and hora < 18:
		color = Color(1, 1, 0.9, 0.1)
	elif hora >= 18 and hora < 22:
		color = Color(0.2, 0.2, 0.4, 0.5)
	else:
		color = Color(0.1, 0.1, 0.2, 0.7)
	
	o.color = color

func mostrar_mensaje(texto):
	var m = get_node_or_null("CanvasLayer/Mensaje")
	if m:
		m.text = texto
		await get_tree().create_timer(3.0).timeout
		m.text = ""
