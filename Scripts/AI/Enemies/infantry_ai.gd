extends NavigationAgent3D
class_name Infantry_AI

var multimesh_instance: MultiMeshInstance3D = null
var infantry_dictionary: Dictionary = {}

var tick: float = 0.01
var counter: float = 0.0

static var INSTANCE: Infantry_AI = null

@export var units: int = 5

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	if singleton():
		return
	
	multimesh_instance = MultiMeshInstance3D.new()
	var mm: MultiMesh = MultiMesh.new()
	var mesh: CapsuleMesh = CapsuleMesh.new()
	mm.mesh = mesh
	mm.transform_format = MultiMesh.TRANSFORM_3D
	multimesh_instance.multimesh = mm
	
	call_deferred("add_child",multimesh_instance)
	
	multimesh_instance.multimesh.instance_count = units
	for i in units:
		add_infantry(i)
	
	for d in infantry_dictionary:
		print("INFANTRY ",d," ",infantry_dictionary[d])

func add_infantry(id: int) -> void:
	var transform: Transform3D = Transform3D.IDENTITY
	var factor: float = 1.0/3.0
	transform *= factor
	transform = transform.rotated(Vector3.UP, randf_range(0.0, TAU))
	transform.origin = Vector3(randf_range(- 10.0, 10.0),1.0 - (0.5 * factor),randf_range(- 10.0, 10.0))
	
	var dict: Dictionary = {"id":id,"transform":transform,"position":transform.origin}
	if not infantry_dictionary.has(id):
		infantry_dictionary[id] = {}
	infantry_dictionary[id] = dict
	
	multimesh_instance.multimesh.set_instance_transform(id,transform)
	#var factor: float = 1.0/3.0
	target_position = Vector3(randf_range(- 10.0, 10.0),1.0 - (0.5 * factor),randf_range(- 10.0, 10.0))
	

func move(id: int, delta: float) -> void:
	#target_position = 
	
	if is_navigation_finished():
		return
	var next_pos: Vector3 = get_next_path_position()
	if not infantry_dictionary.has(id):
		return
	var transform: Transform3D = infantry_dictionary[id]["transform"]
	var current_pos: Vector3 = infantry_dictionary[id]["position"]
	var dir_to_path = current_pos.direction_to(next_pos)
	dir_to_path.y = 0.0
	dir_to_path = dir_to_path.normalized()
	
	var forward = transform.basis.z.normalized()
	transform.origin = lerp(current_pos, target_position, 1.0 * delta)
	infantry_dictionary[id]["position"] = transform.origin
	infantry_dictionary[id]["transform"] = transform
	
	multimesh_instance.multimesh.set_instance_transform(id, transform)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	counter += delta
	if counter > tick:
		counter = 0.0
		target_position = Tank_camera.INSTANCE.player.global_position
		move(randi_range(0,units -1),delta)

func singleton() -> bool:
	if(Infantry_AI.INSTANCE != null):
		queue_free()
		return false
	Infantry_AI.INSTANCE = self
	return false

func take_damage(damage: int, point: Vector3, radius: float = 1.0) -> void:
	if infantry_dictionary.is_empty():
		return
		radius += radius
	for i in infantry_dictionary:
		if infantry_dictionary[i]["position"].distance_squared_to(point) < radius:
			
			apply_damage(infantry_dictionary[i]["id"])
			pass

func apply_damage(id: int) -> void:
	if not infantry_dictionary.has(id):
		return
	var transform: Transform3D = infantry_dictionary[id]["transform"]
	transform.basis = Basis.from_scale(Vector3.ZERO)
	multimesh_instance.multimesh.set_instance_transform(id, transform)
	
	infantry_dictionary.erase(id)
	
