extends Node

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	Network.client_server_disconnected.connect(_on_server_disconnected)
	
	# "spawn player actors" when the map is loaded (for PDOs that are already registered)
	_refresh_player_list()
	
	# "spawn player actors" when we receive a new PDO
	Network.remote_pdo_registered.connect(_refresh_player_list)
	Network.remote_pdo_deregistered.connect(_refresh_player_list)

func _process(_delta: float) -> void:
	
	if Input.is_action_just_pressed("escape"):
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			$CanvasLayer/EscapeMenu.visible = false
		else:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			$CanvasLayer/EscapeMenu.visible = true

func _on_server_disconnected():
	Network.leave_server("Server shut down by itself.")

func _refresh_player_list(_unused1 = 0, _unused2 = 0):
	
	$CanvasLayer/PlayerList.text = Network.local_pdo.get("username") + " (YOU)"
	
	for key in Network.remote_pdo.keys():
		$CanvasLayer/PlayerList.text += "\n" + Network.remote_pdo.get(key).get("username")
