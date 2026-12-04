class_name Inventory
extends RefCounted

signal changed

var items: Dictionary[StringName, InventorySlot] = {}


func add_item(item: ItemData, quantity: int = 1) -> void:
	if item == null or quantity <= 0:
		return

	if items.has(item.id):
		items[item.id].quantity += quantity
	else:
		items[item.id] = InventorySlot.new(item, quantity)

	changed.emit()


func remove_item(id: StringName, quantity: int = 1) -> bool:
	if quantity <= 0 or not has_item(id, quantity):
		return false

	items[id].quantity -= quantity

	if items[id].quantity <= 0:
		items.erase(id)

	changed.emit()
	return true


func has_item(id: StringName, quantity: int = 1) -> bool:
	return items.has(id) and items[id].quantity >= quantity


func get_item(id: StringName) -> InventorySlot:
	return items.get(id)


func get_quantity(id: StringName) -> int:
	if not items.has(id):
		return 0

	return items[id].quantity


func clear() -> void:
	items.clear()
	changed.emit()


func is_empty() -> bool:
	return items.is_empty()
