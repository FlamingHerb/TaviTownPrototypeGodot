class_name DialogueCharacter
extends Control

@export_category("Required")
## Emotions that will be portrayed. Must have a proper string.
##
## [important]Must be properly named![/important]
@export var emotions: Array[CharacterEmotion]

@onready var character_context		:	DialogueStateContext	= $DialogueStateContext
@onready var character_image_node	:	TextureRect  			= $CharacterImage

const FRAME_WIDTH := 1600
const GAP := 10

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Then, set up for dialogue processing.
	if is_instance_valid(DialogueManager):
		DialogueManager.got_dialogue.connect(_process_dialogue_line)
	
func show_character(char_position: Events.BustPosition) -> void:
	var actual_frame_width := FRAME_WIDTH / len(Events.BustPosition)
	# Calculate position.
	var layer_position_x := (
		(char_position * actual_frame_width)	# calc relative
		+ ((size.x - FRAME_WIDTH) / 2)			# then w/e width
		+ (char_position * GAP)					# then gap
		+ (actual_frame_width / 2)				# Then half of the frame.
	)
	
	position.x = layer_position_x - (size.x / 2)
	
	print(position.x)

# Process dialogue line.
func _process_dialogue_line(line: DialogueLine) -> void:
	# If the character is talking, then move this character to the front.
	line.character
