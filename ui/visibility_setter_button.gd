extends Button

@export var set_visibility_to: bool
@export var target: Node

func _ready() -> void:
	pressed.connect(_on_pressed)

func _on_pressed():
	target.visible = set_visibility_to
