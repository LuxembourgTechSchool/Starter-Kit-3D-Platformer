class_name ItemSlot
extends Area3D

signal item_inserted(item: ItemData)

@export var required_item: ItemData
@export var tween_duration: float = 0.5

@onready var slot_start: Marker3D = $Slot_Start
@onready var slot_end: Marker3D = $Slot_End

var player: Player
var inserted_item: Node3D
var occupied: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		if try_insert_item():
			print('Insert OK')
			get_viewport().set_input_as_handled()
		else:
			print('Insert FAILED')


func try_insert_item() -> bool:
	if occupied or not is_instance_valid(player):
		print('1')
		return false

	if required_item == null:
		print('2')
		return false

	if required_item.world_scene == null:
		print('3')
		return false

	if not player.inventory.has_item(required_item.id):
		print('4')
		return false

	var instance := required_item.world_scene.instantiate()
	if instance is Item:
		var item: Item = instance
		item.inactive = true
	var visual := instance as Node3D

	if visual == null:
		instance.free()
		return false

	if not player.inventory.remove_item(required_item.id):
		visual.free()
		return false

	occupied = true
	inserted_item = visual

	add_child(inserted_item)
	inserted_item.global_transform = slot_start.global_transform

	var tween := create_tween()

	tween.tween_property(
		inserted_item,
		"global_transform",
		slot_end.global_transform,
		tween_duration
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	tween.finished.connect(_on_insertion_finished)

	return true


func _on_insertion_finished() -> void:
	item_inserted.emit(required_item)


func _on_body_entered(body: Node3D) -> void:
	var entering_player := body as Player

	if entering_player:
		player = entering_player


func _on_body_exited(body: Node3D) -> void:
	if body == player:
		player = null
