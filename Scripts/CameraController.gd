# Este script debe ser adjuntado a un nodo Camera2D.
extends Camera2D
class_name CameraController

@export var target: Node2D

@export var default_zoom: float = 1.0

# --- Configuración de Suavizado ---
@export var smooth_speed: float = 5.0 # Más alto = más rápido.

# --- Configuración de Zoom ---
# Cantidad de "aire" o espacio (en píxeles) que se deja alrededor de los objetivos
# al encuadrar a múltiples objetivos.
@export var padding_pixels: float = 150.0

# --- Configuración Inicial ---
@export var is_active: bool = true # ¿Es esta la cámara principal?
# Si es true, buscará un nodo en el grupo "player" al iniciar.
@export var auto_find_player: bool = true
@export var player_group: String = "player"

# Almacena el vector de zoom que la cámara intentará alcanzar.
var _target_zoom_vector := Vector2.ONE


func _ready():
	# Establece el zoom inicial al valor mínimo por defecto.
	_target_zoom_vector = Vector2(default_zoom, default_zoom)
	
	if is_active:
		make_current()
	
	if auto_find_player:
		# Espera un frame para que el árbol de escenas esté listo
		await get_tree().process_frame
		var player_node = get_tree().get_first_node_in_group(player_group)
		if player_node and player_node is Node2D:
			set_target(player_node)
		else:
			printerr("CameraController: No se pudo encontrar un nodo en el grupo '%s'" % player_group)


func _process(delta: float) -> void:
	if not is_active:
		return

	# 1. Si no hay objetivos, no hacer nada.
	if target == null:
		return

	var target_position: Vector2 = target.global_position

	# 2. El zoom objetivo ya está definido en _target_zoom_vector
	# por las funciones set_zoom() o reset_zoom().

	# 3. Aplicar la posición y el zoom con suavizado (lerp)
	global_position = global_position.lerp(target_position, smooth_speed * delta)
	zoom = zoom.lerp(_target_zoom_vector, smooth_speed * delta)


# --- Funciones Públicas para controlar la cámara ---

# Establece un único objetivo, borrando los anteriores.
func set_target(new_target: Node2D) -> void:
	target = new_target

# Quita un objetivo de la lista.
func remove_target() -> void:
	target = null

# --- FUNCIONES NUEVAS ---

## Establece un nivel de zoom personalizado.
func set_camera_zoom(new_zoom_level: float) -> void:
	#print(new_zoom_level)
	_target_zoom_vector = Vector2(new_zoom_level, new_zoom_level)

## Restablece el zoom al valor mínimo por defecto (min_zoom).
func reset_camera_zoom() -> void:
	_target_zoom_vector = Vector2(default_zoom, default_zoom)
