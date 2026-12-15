extends Node3D
class_name Infantry_AI

var multimesh_instance: MultiMeshInstance3D = null
var infantry_dictionary: Dictionary = {}

var tick: float = 0.01
var counter: float = 0.0

static var INSTANCE: Infantry_AI = null

var caster: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.new()

@export var units: int = 5
@export var move_speed: float = 1.0
@export var unit_spacing: float = 1.0
@export var max_vertical_move: float = 0.2

var unit_spacing_squared: float = 1.0

var debug_line: Line2D = null

@export var unit_radius: float = 1.0
var unit_radius_squared: float = 1.0
var max_aproximation_dist_squared: float = 1.0

var navmap: RID = RID()
var path_update_timer: float = 0.0
var path_update_tick: float = 0.25

var effects_manager: Effects_Manager = null

var cam: Tank_camera = null

var attack_range: float = 25.0

var attack_tick: float = 0.05
var attack_timer: float = 0.0

var ray_result: PhysicsIntersectRayResult3D = PhysicsIntersectRayResult3D.new()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	if singleton():
		return
	
	
	for i in 30:
		await get_tree().process_frame
	navmap = get_world_3d().get_navigation_map()
	
	cam = Tank_camera.INSTANCE
	
	unit_radius_squared = unit_radius * unit_radius
	max_aproximation_dist_squared = unit_radius_squared * 2.0
	unit_spacing_squared = unit_spacing * unit_spacing
	
	_set_raycast()
	#_init_debug()
	
	multimesh_instance = MultiMeshInstance3D.new()
	var mm: MultiMesh = MultiMesh.new()
	#var mesh: CapsuleMesh = CapsuleMesh.new()
	var mesh = load("res://Meshes/Infantry.tres")
	mesh = mesh as Mesh
	
	var mat: StandardMaterial3D = mesh.surface_get_material(0)
	mat.stencil_mode = BaseMaterial3D.STENCIL_MODE_OUTLINE
	mat.stencil_outline_thickness = 0.1
	mesh.surface_set_material(0,mat)
	
	mm.mesh = mesh
	mm.transform_format = MultiMesh.TRANSFORM_3D
	multimesh_instance.multimesh = mm
	
	effects_manager = Effects_Manager.INSTANCE
	
	get_tree().current_scene.call_deferred("add_child",multimesh_instance)
	
	multimesh_instance.multimesh.instance_count = units
	for i in units:
		add_infantry(i)
	
	#for d in infantry_dictionary:
	#	print("INFANTRY ",d," ",infantry_dictionary[d])

func add_infantry(id: int) -> void:
	var transform: Transform3D = Transform3D.IDENTITY
	var factor: float = 1.0/3.0
	transform *= factor
	transform = transform.rotated(Vector3.UP, randf_range(0.0, TAU))
	transform.origin = Vector3(randf_range(- 10.0, 10.0),1.0 - (0.5 * factor),randf_range(- 10.0, 10.0))
	
	var dict: Dictionary = {"id":id,
	"transform":transform,
	"position":transform.origin,
	"path": PackedVector3Array(),
	"path_index": 0
	}
	if not infantry_dictionary.has(id):
		infantry_dictionary[id] = {}
	infantry_dictionary[id] = dict
	
	multimesh_instance.multimesh.set_instance_transform(id,transform)
	#var factor: float = 1.0/3.0
	#target_position = Vector3(randf_range(- 10.0, 10.0),1.0 - (0.5 * factor),randf_range(- 10.0, 10.0))
	

func move_unit(id: int, delta: float) -> void:
	var unit: Dictionary = infantry_dictionary[id]
	var path: PackedVector3Array = unit["path"]
	var index: int = unit["path_index"]
	
	if path.is_empty() or index >= path.size():
		return
	var current_pos: Vector3 = unit["position"]
	var target_pos: Vector3 = path[index]
	
	var flat_current: Vector3 = Vector3(current_pos.x,0.0,current_pos.z)
	var flat_target: Vector3 = Vector3(target_pos.x,0.0,target_pos.z)
	
	if flat_current.distance_squared_to(flat_target) > 250.0:
		return
	if flat_current.distance_squared_to(flat_target) < 0.05:
		unit["path_index"] += 1
		if unit["path_index"] >= path.size():
			return
		target_pos = path[unit["path_index"]]
	
	var next_pos: Vector3 = current_pos.move_toward(target_pos, move_speed * delta)
	var transform: Transform3D = unit["transform"]
	
	var dir: Vector3 = Vector3(target_pos.x - current_pos.x,0.0,target_pos.z - current_pos.z)
	if dir.length_squared() > 0.001:
		var mov_dir: Vector3 = dir.normalized()
		var scale_vec: Vector3 = transform.basis.get_scale()
		transform.basis = Basis.looking_at(dir.normalized(),Vector3.UP).scaled(scale_vec)
		if _is_bloqued_by_ally(id, current_pos, mov_dir):
			infantry_dictionary[id]["transform"] = transform
			multimesh_instance.multimesh.set_instance_transform(id, transform)
			return
	_check_raycast_move(id,transform,current_pos,next_pos)


func _physics_process(delta: float) -> void:
	if not navmap.is_valid() or infantry_dictionary.is_empty():
		return
	var target: Vector3 = cam.player.global_position
	path_update_timer += delta
	if path_update_timer > path_update_tick:
		path_update_timer = 0.0
		for id in infantry_dictionary:
			var unit: Dictionary = infantry_dictionary[id]
			unit["path"] = NavigationServer3D.map_get_path(navmap, unit["position"],target,true)
			unit["path_index"] = 1 if unit["path"].size() > 1 else 0
		
	attack_timer += delta
	for id in infantry_dictionary:
		move_unit(id,delta)
		_shoot(id,target)
	if attack_timer > attack_tick:
		attack_timer = 0.0

'''
func move(id: int, delta: float) -> void:
	#target_position = 
	if not infantry_dictionary.has(id) or infantry_dictionary.is_empty():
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
	
	_check_raycast_move(id, transform, current_pos, transform.origin)
	

func move_old(id: int, delta: float) -> void:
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
	
	_check_raycast(current_pos, transform.origin)
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	counter += delta
	if counter > tick:
		counter = 0.0
		target_position = Tank_camera.INSTANCE.player.global_position
		move(randi_range(0,units -1),delta)
'''
func singleton() -> bool:
	if(Infantry_AI.INSTANCE != null):
		queue_free()
		return true
	Infantry_AI.INSTANCE = self
	return false

func take_damage(damage: int, point: Vector3, radius: float = 1.0) -> void:
	if infantry_dictionary.is_empty():
		return
		radius += radius
	var id_affected: Array[int] = []
	for i in infantry_dictionary:
		if infantry_dictionary[i]["position"].distance_squared_to(point) < radius:
			id_affected.append(i)
			pass
	
	for i in id_affected:
		apply_damage(i)

func apply_damage(id: int) -> void:
	if not infantry_dictionary.has(id):
		return
	var transform: Transform3D = infantry_dictionary[id]["transform"]
	transform.basis = Basis.from_scale(Vector3.ZERO)
	multimesh_instance.multimesh.set_instance_transform(id, transform)
	
	if effects_manager:
		effects_manager.splat_from_pool(transform.origin,Color.RED,0.5)
		effects_manager.spill_from_pool(transform.origin, Color.RED)
	
	infantry_dictionary.erase(id)
	
	if infantry_dictionary.is_empty():
		if debug_line:
			debug_line.queue_free()
		multimesh_instance.queue_free()
		queue_free()
	

func _set_raycast() -> void:
	caster.collide_with_areas = false
	caster.collide_with_bodies = true

func _check_raycast(from: Vector3, to: Vector3) -> void:
	var space_state = get_world_3d().direct_space_state
	var direction: Vector3 = from.direction_to(to)
	var middle: Vector3 = from + (direction * unit_radius)
	var end: Vector3 = from + (direction * unit_radius * 2.0)
	caster.from = from
	caster.to = end
	
	var cam: Tank_camera = Tank_camera.INSTANCE
	'''
	var hits = space_state.intersect_ray(caster)
	
	if not hits.is_empty():
		var pos: Vector3 = hits.position
		if from.distance_squared_to(pos) < max_aproximation_dist_squared:
			end = pos
			#print("SEGSS ",hits)
	'''
	
	
	
	
	
	if space_state.intersect_ray_into(caster,ray_result):
		var pos: Vector3 = ray_result.position
		if from.distance_squared_to(pos) < max_aproximation_dist_squared:
			end = pos
			#print("SEGSS ",hits)
	
	if debug_line and cam:
		debug_line.set_point_position(0,cam.unproject_position(from))
		debug_line.set_point_position(1,cam.unproject_position(end))


func _check_raycast_move(id:int, transform: Transform3D, from: Vector3, to: Vector3) -> void:
	
	if not infantry_dictionary.has(id) or infantry_dictionary.is_empty():
		return
	var space_state = get_world_3d().direct_space_state
	var direction: Vector3 = from.direction_to(to)
	var middle: Vector3 = from + (direction * unit_radius)
	var end: Vector3 = from + (direction * unit_radius * 2.0)
	caster.from = from
	caster.to = end
	
	
	
	
	if space_state.intersect_ray_into(caster,ray_result):
		var pos: Vector3 = ray_result.position
		if from.distance_squared_to(pos) < max_aproximation_dist_squared:
			end = pos
			#transform.origin = end
			transform.origin = from
			if debug_line:
				debug_line.modulate = Color.RED
			#print("SEGSS ",hits)
		else:
			if debug_line:
				debug_line.modulate = Color.GREEN
			transform.origin = to
	else:
		if debug_line:
			debug_line.modulate = Color.GREEN
		transform.origin = to
	
	var ground_start: Vector3 = transform.origin + (Vector3.UP * unit_radius)
	var ground_end: Vector3 = transform.origin + (Vector3.DOWN * unit_radius * 2.0)
	
	caster.from = ground_start
	caster.to = ground_end
	
	
	if space_state.intersect_ray_into(caster,ray_result):
		var aux: float = 1.0 / 3.0
		var target_y: float = ray_result.position.y + aux
		
		if (target_y - from.y) < max_vertical_move:
			transform.origin.y = target_y
		else:
			transform.origin.y = from.y
		#transform.origin.y = hits.position.y + aux
	
	if debug_line and cam:
		debug_line.set_point_position(0,cam.unproject_position(from))
		debug_line.set_point_position(1,cam.unproject_position(end))
	
	if not infantry_dictionary.has(id) or infantry_dictionary.is_empty():
		return
	infantry_dictionary[id]["position"] = transform.origin
	infantry_dictionary[id]["transform"] = transform
	multimesh_instance.multimesh.set_instance_transform(id, transform)


func _is_bloqued_by_ally(id: int, current_pos: Vector3, move_dir: Vector3) -> bool:
	for i in infantry_dictionary:
		if i == id:
			continue
		var pos: Vector3 = infantry_dictionary[i]["position"]
		var to: Vector3 = pos - current_pos
		if to.length_squared() < unit_spacing_squared and to.dot(move_dir) > 0.0:
			return true
	
	return false


func _init_debug() -> void:
	debug_line = Line2D.new()
	debug_line.name = "SEGS"
	debug_line.add_point(Vector2.ZERO)
	debug_line.add_point(Vector2.ZERO)
	debug_line.width = 2.0
	get_tree().current_scene.call_deferred("add_child",debug_line)


func _shoot(id: int, target: Vector3 = Vector3.ZERO) -> bool:
	if attack_timer < attack_tick:
		return false
	if randi_range(0,100) > 20:
		return false
	if not infantry_dictionary.has(id):
		return false
	var pos: Vector3 = infantry_dictionary[id]["position"]
	var factor: float = randf_range(0.7,1.3)
	if pos.distance_squared_to(target) > attack_range * factor:
		return false
	var transform: Transform3D = infantry_dictionary[id]["transform"]
	var space_state = get_world_3d().direct_space_state
	
	
	caster.from = pos
	caster.to = target
	
	
	
	var hits = space_state.intersect_ray(caster)
	if hits.is_empty():
		return false
	
	var rotation: Vector3 = transform.basis.orthonormalized().rotated(Vector3.UP, PI).get_euler()
	
	rotation *= factor

	var col = hits.collider
	if effects_manager:
		effects_manager.shoot_3d_from_pool(pos,rotation,0.2)
		
	if col.has_method("take_damage"):
		if randi_range(0,100) > 90:
			col.take_damage(1, null, pos)
		if effects_manager:
			effects_manager.failed_sparks_from_pool(hits.position)
	
	return false
