class_name CharacterBustsLayer
extends Control
## Layer where the character busts will be. Can be accessed by the Dialogue
## Manager.
##
## This layer is where all the character busts will be added in and not be added
## in. Whenever a character is talking, it will push itself
##

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	DialogueManager.got_dialogue.connect(_process_character_bust)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

# Process dialogue for busts.
func _process_character_bust(line: DialogueLine) -> void:
	print(line)
