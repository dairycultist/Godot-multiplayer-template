extends CharacterBody2D

var is_local: bool

func _enter_tree() -> void:
	
	# identify who this player belongs to
	# TODO we're not gonna do it this way anymore since we're initializing
	# TODO player actors based on PDOs we have locally, not through RPCs
	var player_id := name.substr("Player".length()).to_int()
	
	# give the correct player authority
	set_multiplayer_authority(player_id)
	
	# identify if this is the local player
	is_local = player_id == multiplayer.get_unique_id()

func _ready() -> void:

	# if player is on the server, make it invisible + uninteractable
	# as to not mess with the local client
	if multiplayer.is_server():
		visible = false
		collision_layer = 0
		collision_mask = 0
		return
	
	if is_local:
		$Camera.make_current()
		$Username.text = Network.client_local_pdo.username
	else:
		$Username.text = Network.client_remote_pdo.get(get_multiplayer_authority())

func _physics_process(_delta: float) -> void:
	
	if not is_local:
		return
		
	var move := Vector2.ZERO

	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		move = Input.get_vector("move_left", "move_right", "move_up", "move_down").normalized()
	
	velocity = 100.0 * move

	move_and_slide()
