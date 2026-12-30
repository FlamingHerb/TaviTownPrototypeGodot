class_name DialogueCharacter
extends Control

@export_category("Required")
## Emotions that will be portrayed. Must have a proper string.
##
## [important]Must be properly named![/important]
@export var emotions: Array[CharacterEmotion]

@onready var character_context		:	DialogueStateContext	= $DialogueStateContext
@onready var character_image_node	:	TextureRect  			= $CharacterImage

const FRAME_WIDTH := 1900
const GAP := 30

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Then, set up for dialogue processing.
	if is_instance_valid(DialogueManager):
		DialogueManager.got_dialogue.connect(_process_dialogue_line)
	
	show_character(Events.BustPosition.LEFTMOST)
	show_character(Events.BustPosition.LEFT)
	show_character(Events.BustPosition.CENTER)
	show_character(Events.BustPosition.RIGHT)
	show_character(Events.BustPosition.RIGHTMOST)

func show_character(char_position: Events.BustPosition) -> void:
	# Calculate position.
	var layer_position_x := (
		(char_position * (FRAME_WIDTH / len(Events.BustPosition)))	# calc relative
		+ ((size.x - FRAME_WIDTH) / 2)								# then w/e width
		+ (char_position * GAP)										# then gap
	)
	
	print(layer_position_x)

# Process dialogue line.
func _process_dialogue_line(line: DialogueLine) -> void:
	# If the character is talking, then move this character to the front.
	line.character
