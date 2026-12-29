class_name GameCore
extends Node

# INFO: Exported variables
@export var starting_scene: PackedScene

@onready var game_layer: CanvasLayer = $GameLayer
@onready var animation_player: AnimationPlayer = $AnimationPlayer

## INFO: Other variables
var current_area_name: String = "GameArea"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_goto_area(starting_scene.resource_path)

#region Area Change Functions
## First is path.
func _goto_area(path: String) -> void:
	if ResourceLoader.exists(path):
		call_deferred("_deferred_change_area", path)
	
## Changes scene. Deferred JUST IN CASE.
func _deferred_change_area(path: String) -> void:
	# bc global @export var current_scene at top of file
	# unless want to rename ofc xD
	@warning_ignore("shadowed_variable")
	
	var current_scene = game_layer.get_node(current_area_name)
	var new_scene = ResourceLoader.load(path)
	
	#print("DEBUG: Deleting other Map Event Base")
	#for map_event_base: MapEventBase in current_scene.find_children("*", "MapEventBase"):
		#map_event_base.input_pickable = false
	for node: Node in current_scene.find_children("*"):
		node.set_process_input(false)
	
	await _fade_out_from_scene(current_scene)
	
	#print("Previous Scene: ", current_area_name)
	current_scene.free()
	current_scene = new_scene.instantiate()
	
	# Add child...
	game_layer.add_child(current_scene)
	
	# Before naming it...!
	current_area_name = current_scene.name
	
	#print("DEBUG: Deactivating Map Event Base")
	#_enable_map_interactivity(false)
	
	# New scene must always be the second one.
	game_layer.move_child(current_scene, 1)
	
	await _fade_in_to_scene(current_scene)
	
	#print("DEBUG: Activating Map Event Base")
	#_enable_map_interactivity(true)
	
	#Events.area_change_completed.emit()
	
#endregion

func _fade_out_from_scene(new_area: Node2D) -> void:
	animation_player.play("fade_to_black")
	await animation_player.animation_finished
	# Make tween for fade out
	#var tween = create_tween().set_parallel(true)
	#tween.set_ease(Tween.EASE_IN_OUT)
	#tween.tween_property(new_area, "modulate", Color.BLACK, 0.5)
	#await tween.finished

func _fade_in_to_scene(new_area: Node2D) -> void:
	animation_player.play_backwards("fade_to_black")
	await animation_player.animation_finished
		# Then fade in again.
	#var new_tween = create_tween().set_parallel(true)
	#new_tween.set_ease(Tween.EASE_IN_OUT)
	#new_tween.tween_property(new_area, "modulate", Color.WHITE, 0.5)
	#await new_tween.finished
