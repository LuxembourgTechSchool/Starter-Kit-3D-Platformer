class_name Item
extends Node3D

@export var item : ItemData
@export var quantity: int = 1

var inactive = false
var consumed: bool = false

func _ready() -> void:
	$Area3D.body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if consumed or inactive:
		return
	var player = body as Player
	if player:
		consumed = true
		player.inventory.add_item(item, quantity)
		queue_free()
