class_name CameraZone
extends Node3D

@onready var camera: Camera3D = $Camera3D
@onready var preview := $Camera3D/CameraPreview

func _ready() -> void:
	preview.queue_free()	
	$TriggerZone.body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	var player := body as Player
	if player:
		camera.make_current()
		player.view = self
