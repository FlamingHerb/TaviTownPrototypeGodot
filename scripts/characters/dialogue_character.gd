class_name DialogueCharacter
extends Control

@export_category("Required")
## Emotions that will be portrayed. Must have a proper string.
##
## [important]Must be properly named![/important]
@export var emotions: Array[CharacterEmotion]

signal dialogue_character_ready

@onready var character_context		:	DialogueStateContext	= $DialogueStateContext
@onready var character_image_node	:	TextureRect  			= $CharacterImage

const FRAME_WIDTH := 1600
const GAP := 10

var processed_emotions: Dictionary[String, Texture2D]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hide()
	
	# Then, set up for dialogue processing.
	if is_instance_valid(DialogueManager):
		DialogueManager.got_dialogue.connect(_process_dialogue_line)
	
	# Then process emotions.
	_process_emotions()
	
	#print(processed_emotions)
	
	dialogue_character_ready.emit()
	
# Process emotions.
func _process_emotions() -> void:
	for emotion: CharacterEmotion in emotions:
		processed_emotions[emotion.emotion] = emotion.image
	
func show_character(char_position: Events.BustPosition) -> void:
	var actual_frame_width := FRAME_WIDTH / len(Events.BustPosition)
	# Calculate position.
	var layer_position_x := (
		(char_position * actual_frame_width)	# calc relative
		+ ((size.x - FRAME_WIDTH) / 2)			# then w/e width
		+ (char_position * GAP)					# then gap
		+ (actual_frame_width / 2)				# Then half of the frame.
	)
	
	# Set position.
	position.x = layer_position_x - (size.x / 2)
	
	# Then, set emotion properly.
	show_emotion("default")
	
	show()
	
	#print(position.x)

# Change emotion of the character.
func show_emotion(emotion: String) -> void:
	if not processed_emotions.has(emotion):
		push_warning("There is no emotion called " + emotion + " for " + character_context.alias)
		return
	
	# Change emotion sprite.
	character_image_node.texture = processed_emotions[emotion]

# Process dialogue line.
func _process_dialogue_line(line: DialogueLine) -> void:
	# If the character is talking, then move this character to the front.
	if not line.character.to_lower() == character_context.alias.to_lower():
		return
	
	print(line.character + " is talking!")
	get_parent().move_child(self, -1) # By telling their estranged parent to do so.		
	
	# If there is a tag, let's process it.
	var emotion_line := line.get_tag_value("emotion")
	if emotion_line:
		show_emotion(emotion_line)
