@tool
extends BaseUIView

@export var ship_bp: ShipBlueprint

func _ready() -> void:
	if Engine.is_editor_hint():
		var inspector = EditorInspector.new()
		inspector.edit(ship_bp)
		add_child(inspector)
