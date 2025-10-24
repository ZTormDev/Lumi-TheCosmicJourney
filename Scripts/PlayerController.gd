# Este script debe ser adjuntado a un nodo CharacterBody2D.
extends CharacterBody2D
class_name PlayerController
# --- Variables de Movimiento ---

# Exportar la variable clave para cambiar de modo
# Si es 'true', se usa la física espacial (sin gravedad, impulso en 4 direcciones).
# Si es 'false', se usa la física de plataformas (gravedad, salto).
@export var is_in_space: bool = true

# --- Variables de Modo Plataformas ---
@export var speed: float = 300.0
@export var jump_velocity: float = -400.0
# La gravedad se obtiene de la configuración del proyecto por defecto.
var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")

# --- Variables de Modo Espacial ---
@export var space_thrust: float = 300.0      # Fuerza de aceleración en el espacio
@export var space_max_speed: float = 300.0  # Velocidad máxima en el espacio
@export var space_friction: float = 0.96    # Fricción espacial (0.0 = parada total, 1.0 = sin fricción)


func _physics_process(delta: float) -> void:
	
	# Llama a la función de movimiento correspondiente basada en el estado
	if is_in_space:
		move_space(delta)
	else:
		move_platformer(delta)

	# La función que aplica el movimiento
	move_and_slide()


# --- Lógica de Movimiento de Plataformas ---
func move_platformer(delta: float) -> void:
	# Añadir gravedad si no está en el suelo
	if not is_on_floor():
		velocity.y += gravity * delta

	# Manejar el salto
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	# Obtener la dirección de entrada horizontal (izquierda/derecha)
	# Asume que tienes "move_left" y "move_right" en tu Input Map
	var direction: float = Input.get_axis("move_left", "move_right")

	# Aplicar movimiento horizontal
	if direction:
		velocity.x = direction * speed
	else:
		# Frenar si no hay entrada (sensación más "responsiva")
		velocity.x = move_toward(velocity.x, 0, speed)


# --- Lógica de Movimiento Espacial ---
func move_space(delta: float) -> void:
	# No hay gravedad en el espacio
	
	# Obtener el vector de entrada 2D (arriba/abajo/izquierda/derecha)
	# Asume que tienes "move_up" y "move_down" en tu Input Map
	var input_direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	# Aplicar aceleración (impulso)
	if input_direction != Vector2.ZERO:
		velocity += input_direction * space_thrust * delta
	else:
		# Aplicar fricción solo si no se está acelerando
		velocity *= space_friction

	# Limitar la velocidad máxima
	if velocity.length() > space_max_speed:
		velocity = velocity.limit_length(space_max_speed)
		

# --- Función para Cambiar de Modo ---
# Puedes llamar a esta función desde otro script o una señal
# (por ejemplo, al entrar en un Area2D que es "espacio")
func set_space_mode(in_space: bool) -> void:
	is_in_space = in_space
	
	# Opcional: Si quieres que el jugador se detenga al cambiar de modo
	# velocity = Vector2.ZERO
