extends Node2D

@onready var colorRect = $ColorRect

var spaceMat: ShaderMaterial
var screenSize: Vector2
var cameraPos: Vector2

func _ready() -> void:
	# Asegúrate de que el material sea un ShaderMaterial
	if colorRect.material is ShaderMaterial:
		spaceMat = colorRect.material
	

func _process(_delta: float) -> void:
	# Obtener la cámara 2D actual del viewport
	var camera = get_viewport().get_camera_2d()
	if not camera:
		return # Salir si no hay cámara

	cameraPos = camera.global_position
	
	# --- ¡AQUÍ ESTÁ LA CORRECCIÓN! ---
	# get_visible_rect().size te da el tamaño del mundo visible, que cambia con el zoom.
	# Para obtener el tamaño real de la pantalla (como si el zoom fuera 1.0),
	# debemos tomar el tamaño visible y dividirlo por el zoom actual de la cámara.
	var visible_size = get_viewport().get_visible_rect().size
	var current_zoom = camera.zoom
	screenSize = visible_size / current_zoom
	# --- FIN DE LA CORRECCIÓN ---
	
	if colorRect:
		# Ajustar el tamaño del ColorRect para que llene la vista
		colorRect.size = screenSize
		# Centrar el ColorRect en la cámara
		colorRect.global_position = cameraPos - (screenSize / 2)
	
	if spaceMat:
		# Enviar la posición de la cámara al shader (para el efecto parallax)
		spaceMat.set_shader_parameter("offset", cameraPos)
