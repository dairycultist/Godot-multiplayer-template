extends Node
class_name Client

var local_pdo: Network.PDO
var remote_pdo: Dictionary[int, Network.PDO]

var _connected := false

func _process(_delta: float) -> void:
	
	if not _connected:
		return
	
	if Input.is_action_just_pressed("escape"):
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			$CanvasLayer/EscapeMenu.visible = false
		else:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			$CanvasLayer/EscapeMenu.visible = true

func _on_peer_connected(_id: int):
	# TODO send our player data object to the newly connected user
	pass

func _on_peer_disconnected(_id: int):
	# TODO deregister that player's data object
	pass

func _on_connected_to_server():
	_connected = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	$CanvasLayer/AwaitingServerMenu.queue_free()

func _on_connection_failed():
	Network.leave_server("Server did not respond.")

func _on_server_disconnected():
	Network.leave_server("Server shut down by itself.")
