@tool

class_name DialogueCharacter
extends Control

enum BustPosition {
	LEFTMOST,
	LEFT,
	CENTER,
	RIGHT,
	RIGHTMOST
}

@export_category("Required")
## The name used in dialogue to refer to the exposed target node.
##
## [important]Must be properly named![/important]
@export var character_name: String = "":
	set(value):
		character_name = value
		find_child("DialogueStateContext").alias = value
	get:
		return character_name
## Emotions that will be portrayed. Must have a proper string.
##
## [important]Must be properly named![/important]
@export var emotions: Array[CharacterEmotion]

@onready var dialogue_state_context	:	DialogueStateContext	= $DialogueStateContext
@onready var character_image_node	:	TextureRect  			= $CharacterImage


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Set context.
	dialogue_state_context.alias = character_name
	dialogue_state_context.target = self

	# Then, set up for dialogue processing.
	DialogueManager.got_dialogue.connect(_process_dialogue_line)

func show_character() -> void:
	pass

# Process dialogue line.
func _process_dialogue_line(line: DialogueLine) -> void:
	# If the character is talking, then move this character to the front.
	line.character
