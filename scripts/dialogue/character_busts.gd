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

## Add in character. Will search /scenes/characters/ folder.
func add_character(character: String, char_position: Events.BustPosition) -> void:
	# Check if character file exists.
	if not FileAccess.file_exists("res://scenes/characters/" + character + ".tscn"):
		push_warning("WARNING: " + character + " does not exist!")
		return
	
	# Check if the character is already in the busts.
	for child: DialogueCharacter in find_children("*", "DialogueCharacter"):
		if child.name.to_lower() == character.to_lower():
			push_error("WARNING: " + character + " already exists! Defaulting")
			print("WARNING: " + character + " already exists! Defaulting")
			child.show_character(char_position)
			return
	
	# Load character, instantiate, tell them you are the parent, and quit.
	var new_character = load("res://scenes/characters/" + character + ".tscn").instantiate()
	add_child(new_character)
	new_character.owner = self

	# Then, initiate the process.
	new_character.show_character(char_position)

# Process dialogue for busts.
func _process_character_bust(line: DialogueLine) -> void:
	pass
