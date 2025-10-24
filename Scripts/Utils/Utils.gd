# Utils.gd
extends Node

# Función para esperar una cantidad de segundos.
# Devuelve la señal 'timeout' para que pueda ser esperada con 'await'.
func wait(seconds: float):
	print("Waiting %ss..." % seconds)
	await get_tree().create_timer(seconds).timeout
