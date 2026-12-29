extends Node

signal s_character_add_bust(character: String, position: String)

func _ready() -> void:
	pass

func add_character_bust() -> void:
	s_character_add_bust.emit()
