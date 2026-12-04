class_name ItemData
extends Resource

enum ItemType {
	KEY,
	QUEST,
	COLLECTIBLE
}

@export var id: StringName
@export var name: String
@export_multiline var description: String
@export var icon: Texture2D
@export var type: ItemType

@export_group("World")
@export var world_scene: PackedScene
