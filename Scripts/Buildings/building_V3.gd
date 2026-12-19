extends Node3D
class_name Building_V3

var levels: Array[Building_Chunk] = []

var damage_zone: ShapeCast3D = null
var building_bounds: Vector2 = Vector2.ZERO

var effects_manager: Effects_Manager = null

var physics_tick_counter: float = 0.0
@export var crush_update_frequency: float = 0.05

var destroyed: bool = false


@export var inner_pref_mesh_instance: MeshInstance3D
@export var pref_mesh: Mesh



@export var side_pref_mesh_instance: MeshInstance3D
var side_pref_mesh: Mesh



@export var corner_pref_mesh_instance: MeshInstance3D
var corner_pref_mesh: Mesh



@export var street_pref_mesh_instance: MeshInstance3D
var street_pref_mesh: Mesh

@export var roof_pref_mesh_instance: MeshInstance3D
var roof_pref_mesh: Mesh

@export var roof_corner_pref_mesh_instance: MeshInstance3D
var roof_corner_pref_mesh: Mesh

@export var roof_side_pref_mesh_instance: MeshInstance3D
var roof_side_pref_mesh: Mesh

signal got_destroyed

var col_size_x: int = 0
var col_size_y: int = 0
var col_size_z: int = 0

var lowest_height: float = INF

var combiner: CSGCombiner3D = null

var material: Material = null

var csg_active: bool = true
var see_trough: bool = false

var player_ref: Vehicle_Rigid = null
var max_shake_distance: float = 10.0

var ignore_player_shake: bool = false

var vis_ref: MeshInstance3D = null

var counter_blocks: int = 0

@export var grid_map: GridMap = null
var mesh_library: MeshLibrary = null
var using_preexisting_grid: bool = false
var grid_offset: Vector3i = Vector3i.ONE

var ghost_colission: Area3D = null


#var occlusion_node: DistanceOccluder = DistanceOccluder.new(self)

var color = Color(randf_range(170,240)/255.0, randf_range(170,240)/255.0, randf_range(170,240)/255.0)

@export var building_base: Building_Base = null


var building_radius: float = 0.0
var building_radius_squared: float = 0.0



var infantry: Infantry_AI = null
signal hit_check(damage: int, point: Vector3, radius: float)

var use_stencil: bool = false
var stencil_material: StandardMaterial3D = null
#var stencil_material: ShaderMaterial = null

@export var auto_scale_meshes: bool = true
@export var original_model_size: Vector3 = Vector3(2.0,2.0,2.0)
@export var base_grid_offset: Vector3 = Vector3(1.0,3.0,1.0)


func _ready() -> void:
	
	#if occlusion_node:
	#	get_tree().current_scene.call_deferred("add_child",occlusion_node)
	
	
	var occlusion_manager: OcclusionManager = OcclusionManager.INSTANCE
	if occlusion_manager:
		var dict: Dictionary = {
			"parent_node": self,
			"max_render_distance": 1000.0,
			"max_process_distance": 2000.0,
			"node_type": occlusion_manager.NodeTypes.Building
		}
		
		occlusion_manager.add_to_occlusion(dict)
	
	csg_active = Settings_Manager.INSTANCE.use_csg
	see_trough = Settings_Manager.INSTANCE.see_trough_buildings
	
	mesh_library = MeshLibrary.new()
	
	
	if inner_pref_mesh_instance:
		inner_pref_mesh_instance = inner_pref_mesh_instance.duplicate()
		pref_mesh = inner_pref_mesh_instance.mesh.duplicate()
	
	if side_pref_mesh_instance:
		side_pref_mesh_instance = side_pref_mesh_instance.duplicate()
		side_pref_mesh = side_pref_mesh_instance.mesh.duplicate()
	else:
		side_pref_mesh = pref_mesh
	
	if corner_pref_mesh_instance:
		corner_pref_mesh_instance = corner_pref_mesh_instance.duplicate()
		corner_pref_mesh = corner_pref_mesh_instance.mesh.duplicate()
	else:
		corner_pref_mesh = pref_mesh
		
	if street_pref_mesh_instance:
		street_pref_mesh_instance = street_pref_mesh_instance.duplicate()
		street_pref_mesh = street_pref_mesh_instance.mesh.duplicate()
	else:
		street_pref_mesh = pref_mesh
		
	if roof_pref_mesh_instance:
		roof_pref_mesh_instance = roof_pref_mesh_instance.duplicate()
		roof_pref_mesh = roof_pref_mesh_instance.mesh.duplicate()
	else:
		roof_pref_mesh = pref_mesh
		
	if roof_corner_pref_mesh_instance:
		roof_corner_pref_mesh_instance = roof_corner_pref_mesh_instance.duplicate()
		roof_corner_pref_mesh = roof_corner_pref_mesh_instance.mesh.duplicate()
	else:
		roof_corner_pref_mesh = pref_mesh
	
	
	if roof_side_pref_mesh_instance:
		roof_side_pref_mesh_instance = roof_side_pref_mesh_instance.duplicate()
		roof_side_pref_mesh = roof_side_pref_mesh_instance.mesh.duplicate()
	else:
		roof_side_pref_mesh = pref_mesh
	
	
	if use_stencil:
		stencil_material = StandardMaterial3D.new()
		stencil_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		stencil_material.albedo_color = Color(1,1,1,0)
		stencil_material.stencil_mode = BaseMaterial3D.STENCIL_MODE_OUTLINE
		stencil_material.stencil_color = Color.BLACK
		stencil_material.stencil_outline_thickness = 0.02
		#stencil_material.render_priority = 0
		#stencil_material.stencil_reference = 2
		
		'''
		stencil_material = ShaderMaterial.new()
		stencil_material.shader = load("res://Shaders/building_stencil.gdshader")
		stencil_material.set_shader_parameter("outline_color",Color.BLACK)
		stencil_material.set_shader_parameter("outline_thickness",0.02)
		stencil_material.render_priority = 0
		'''
		if inner_pref_mesh_instance:
			pref_mesh = prepare_mesh_stencil(inner_pref_mesh_instance,null)
		side_pref_mesh = prepare_mesh_stencil(side_pref_mesh_instance,pref_mesh)
		corner_pref_mesh = prepare_mesh_stencil(corner_pref_mesh_instance,pref_mesh)
		street_pref_mesh = prepare_mesh_stencil(street_pref_mesh_instance,pref_mesh)
		roof_pref_mesh = prepare_mesh_stencil(roof_pref_mesh_instance,pref_mesh)
		roof_corner_pref_mesh = prepare_mesh_stencil(roof_corner_pref_mesh_instance,pref_mesh)
		roof_side_pref_mesh = prepare_mesh_stencil(roof_side_pref_mesh_instance,pref_mesh)
	
	var item_id = Building_Block_V2.Block_Types.INNER
	var item_name = "Inner"
	mesh_library.create_item(item_id)
	mesh_library.set_item_name(item_id, item_name)
	mesh_library.set_item_mesh(item_id, pref_mesh)
	
	
	item_id = Building_Block_V2.Block_Types.SIDE
	item_name = "Side"
	mesh_library.create_item(item_id)
	mesh_library.set_item_name(item_id, item_name)
	mesh_library.set_item_mesh(item_id, side_pref_mesh)
	
	item_id = Building_Block_V2.Block_Types.CORNER
	item_name = "Corner"
	mesh_library.create_item(item_id)
	mesh_library.set_item_name(item_id, item_name)
	mesh_library.set_item_mesh(item_id, corner_pref_mesh)
	
	item_id = Building_Block_V2.Block_Types.STREET
	item_name = "Street"
	mesh_library.create_item(item_id)
	mesh_library.set_item_name(item_id, item_name)
	mesh_library.set_item_mesh(item_id, street_pref_mesh)
	
	item_id = Building_Block_V2.Block_Types.ROOF
	item_name = "Roof"
	mesh_library.create_item(item_id)
	mesh_library.set_item_name(item_id, item_name)
	mesh_library.set_item_mesh(item_id, roof_pref_mesh)
	
	item_id = Building_Block_V2.Block_Types.ROOF_CORNER
	item_name = "Roof_Corner"
	mesh_library.create_item(item_id)
	mesh_library.set_item_name(item_id, item_name)
	mesh_library.set_item_mesh(item_id, roof_corner_pref_mesh)
	
	item_id = Building_Block_V2.Block_Types.ROOF_SIDE
	item_name = "Roof_SIDE"
	mesh_library.create_item(item_id)
	mesh_library.set_item_name(item_id, item_name)
	mesh_library.set_item_mesh(item_id, roof_side_pref_mesh)
	
	
	if csg_active:
		combiner = CSGCombiner3D.new()
		add_child(combiner)
		combiner.use_collision = false
	else:
		pass
	
	for c in get_children():
		if c is MeshInstance3D:
			vis_ref = c
		if c is Building_Chunk:
			levels.append(c)
			c.got_destroyed.connect(destroy_chunk.bind(c))
	if not levels.is_empty():
		levels[0].got_destroyed.connect(destroy_basement)
		building_bounds = levels[0].building_bounds
		set_shape_cast()
		set_ghost_colission()
	set_physics_process(false)
	
	if vis_ref:
		vis_ref.visible = false
	
	for i in 10:
		await get_tree().physics_frame
	
	effects_manager = Effects_Manager.INSTANCE
	
	
	if not player_ref:
		for c in get_tree().get_nodes_in_group("Player"):
			if c is Tank_player_controller:
				player_ref = c.tank_rigid as Vehicle_Rigid
	
	
	using_preexisting_grid = is_instance_valid(grid_map)
	
	if not using_preexisting_grid:
		grid_map = GridMap.new()
		add_child(grid_map)
		#grid_map.position -= Vector3(0,1.0,0)
		#grid_map.position -= Vector3(0.5,1.75,0.5)
		#grid_map.position -= base_grid_offset
	
	
	infantry = Infantry_AI.INSTANCE
	if infantry:
		hit_check.connect(check_infantry)
	
	material = Settings_Manager.INSTANCE.Building_Shader_Material
	
	init_grid()
	create_building_base()


func prepare_mesh_stencil(mesh_instance: MeshInstance3D, fallback: Mesh) -> Mesh:
	if not mesh_instance:
		return fallback
		
	if not stencil_material:
		return mesh_instance.mesh
	
	var new_mesh: Mesh = mesh_instance.mesh.duplicate()
	var active_material = mesh_instance.get_active_material(0)
	
	if not active_material:
		active_material = StandardMaterial3D.new()
	
	if active_material:
		var aux = active_material.duplicate()
		if aux is BaseMaterial3D:
			aux.stencil_mode = BaseMaterial3D.STENCIL_MODE_CUSTOM
			aux.stencil_flags = BaseMaterial3D.STENCIL_FLAG_WRITE
			aux.stencil_compare = BaseMaterial3D.STENCIL_COMPARE_ALWAYS
			aux.stencil_reference = 2
		aux.next_pass = stencil_material
		new_mesh.surface_set_material(0,aux)
	return new_mesh

func init_grid() -> void:
	if levels.is_empty():
		return
	
	for b in levels[0].blocks:
		if b.block_type == b.Block_Types.SIDE:
			b.block_type = b.Block_Types.STREET
	
	for b in levels[levels.size()-1].blocks:
		if b.block_type == b.Block_Types.SIDE:
			b.block_type = b.Block_Types.ROOF_SIDE
		if b.block_type == b.Block_Types.CORNER:
			b.block_type = b.Block_Types.ROOF_CORNER
		if b.block_type == b.Block_Types.INNER:
			b.block_type = b.Block_Types.ROOF
		#b.block_type = b.Block_Types.ROOF
	
	lowest_height = levels[0].lowest_height
	
	col_size_x = levels[0].building_bounds.x
	col_size_y = levels.size()
	col_size_z = levels[0].building_bounds.y
	
	var radious = ((building_bounds.x+building_bounds.y)/2.0) * 3
	max_shake_distance = radious * levels.size()
	max_shake_distance *= max_shake_distance
	#print("SAAAAAAAAAAAAA ",max_shake_distance)
	
	
	if using_preexisting_grid:
		for l in levels:
			for b in l.blocks:
				b.got_destroyed.connect(destroy_block.bind(0))
		return
	
	grid_map.mesh_library = mesh_library
	grid_map.cell_size = Vector3.ONE
	grid_map.collision_layer = 0
	grid_map.collision_mask = 0
	
	if not levels[0].blocks.is_empty():
		var block_shape = levels[0].blocks[0].shape as BoxShape3D
		if block_shape:
			apply_mesh_scale(block_shape.size)
	
	if not csg_active:
		#print("ola")
		if see_trough:
			apply_shader_to_prefab(pref_mesh)
			apply_shader_to_prefab(side_pref_mesh)
			apply_shader_to_prefab(corner_pref_mesh)
			apply_shader_to_prefab(street_pref_mesh)
			apply_shader_to_prefab(roof_pref_mesh)
			apply_shader_to_prefab(roof_corner_pref_mesh)
			apply_shader_to_prefab(roof_side_pref_mesh)
		
		
	var start_x = -col_size_x * 0.5 + 1 * 0.5
	var start_y = 1 * 0.0
	var start_z = -col_size_z * 0.5 + 1 * 0.5

	var street_counter = 0
	var counter = 0
	var side_counter = 0
	var corner_counter = 0
	var roof_counter = 0
	var roof_corner_counter = 0
	var roof_side_counter = 0
	
	for c in levels:
		c.damage_zone = damage_zone
		c.building_half_extents = damage_zone.shape.size / 2.0
		c.building_max_radius = c.building_half_extents.length()
		building_radius = c.building_max_radius
		building_radius_squared = building_radius * building_radius * 1.2
		for b in c.blocks:
			var pos = Vector3(b.position.x,b.global_position.y - global_position.y,b.position.z)

			var transform = Transform3D.IDENTITY

			#transform = transform.rotated(Vector3.UP,randf_range(0.0, TAU))
			transform.origin = pos
			
			if csg_active:
				var blok: CSGBox3D = CSGBox3D.new()
				blok.size = Vector3(2,2,1)
				if see_trough:
					blok.material = material
				combiner.add_child(blok)
				blok.position = pos
				b.got_destroyed.connect(destroy_b.bind(blok))
			else:
				#print(b.block_type)
				transform.basis = Basis.from_euler(Vector3(0.0, deg_to_rad(b.block_visual_rotation), 0.0))
				if b.block_type == b.Block_Types.STREET:
					#street_multimesh.set_instance_transform(street_counter, transform)
					b.id = street_counter
					b.got_destroyed.connect(destroy_block.bind(street_counter))
					street_counter += 1
					var local_pos_in_grid = grid_map.to_local(b.global_position)
					var cell_pos: Vector3i = grid_map.local_to_map(local_pos_in_grid)
					grid_map.set_cell_item(cell_pos,b.block_type,grid_map.get_orthogonal_index_from_basis(transform.basis))
					#grid_map.set_cell_item(Vector3i(b.position.x,b.global_position.y,b.position.z),b.block_type,grid_map.get_orthogonal_index_from_basis(transform.basis))
				if b.block_type == b.Block_Types.INNER:
					b.id = counter
					b.got_destroyed.connect(destroy_block.bind(counter))
					counter += 1
					var local_pos_in_grid = grid_map.to_local(b.global_position)
					var cell_pos: Vector3i = grid_map.local_to_map(local_pos_in_grid)
					grid_map.set_cell_item(cell_pos,b.block_type,grid_map.get_orthogonal_index_from_basis(transform.basis))
					#grid_map.set_cell_item(Vector3i(b.position.x,b.global_position.y,b.position.z),b.block_type,grid_map.get_orthogonal_index_from_basis(transform.basis))
				if b.block_type == b.Block_Types.SIDE:
					b.id = side_counter
					b.got_destroyed.connect(destroy_block.bind(side_counter))
					side_counter += 1
					var local_pos_in_grid = grid_map.to_local(b.global_position)
					var cell_pos: Vector3i = grid_map.local_to_map(local_pos_in_grid)
					grid_map.set_cell_item(cell_pos,b.block_type,grid_map.get_orthogonal_index_from_basis(transform.basis))
					#grid_map.set_cell_item(Vector3i(b.position.x,b.global_position.y,b.position.z),b.block_type,grid_map.get_orthogonal_index_from_basis(transform.basis))
				if b.block_type == b.Block_Types.CORNER:
					b.id = corner_counter
					b.got_destroyed.connect(destroy_block.bind(corner_counter))
					corner_counter += 1
					var local_pos_in_grid = grid_map.to_local(b.global_position)
					var cell_pos: Vector3i = grid_map.local_to_map(local_pos_in_grid)
					grid_map.set_cell_item(cell_pos,b.block_type,grid_map.get_orthogonal_index_from_basis(transform.basis))
					#grid_map.set_cell_item(Vector3i(b.position.x,b.global_position.y,b.position.z),b.block_type,grid_map.get_orthogonal_index_from_basis(transform.basis))
				if b.block_type == b.Block_Types.ROOF:
					b.id = roof_counter
					b.got_destroyed.connect(destroy_block.bind(roof_counter))
					roof_counter += 1
					var local_pos_in_grid = grid_map.to_local(b.global_position)
					var cell_pos: Vector3i = grid_map.local_to_map(local_pos_in_grid)
					grid_map.set_cell_item(cell_pos,b.block_type,grid_map.get_orthogonal_index_from_basis(transform.basis))
					#grid_map.set_cell_item(Vector3i(b.position.x,b.global_position.y,b.position.z),b.block_type,grid_map.get_orthogonal_index_from_basis(transform.basis))
						
				if b.block_type == b.Block_Types.ROOF_CORNER:
					b.id = roof_corner_counter
					b.got_destroyed.connect(destroy_block.bind(roof_corner_counter))
					roof_corner_counter += 1
					var local_pos_in_grid = grid_map.to_local(b.global_position)
					var cell_pos: Vector3i = grid_map.local_to_map(local_pos_in_grid)
					grid_map.set_cell_item(cell_pos,b.block_type,grid_map.get_orthogonal_index_from_basis(transform.basis))
					#grid_map.set_cell_item(Vector3i(b.position.x,b.global_position.y,b.position.z),b.block_type,grid_map.get_orthogonal_index_from_basis(transform.basis))
			
				if b.block_type == b.Block_Types.ROOF_SIDE:
					b.id = roof_side_counter
					b.got_destroyed.connect(destroy_block.bind(roof_side_counter))
					roof_side_counter += 1
					var local_pos_in_grid = grid_map.to_local(b.global_position)
					var cell_pos: Vector3i = grid_map.local_to_map(local_pos_in_grid)
					grid_map.set_cell_item(cell_pos,b.block_type,grid_map.get_orthogonal_index_from_basis(transform.basis))
					#grid_map.set_cell_item(Vector3i(b.position.x,b.global_position.y,b.position.z),b.block_type,grid_map.get_orthogonal_index_from_basis(transform.basis))
			#b.queue_free()
			#var tree: Tree_data = Tree_data.new(1,counter, multimesh_instance.to_global(transform.origin) ,Vector2i(x,z))
			#tree.got_destroyed.connect(destroy_tree)
			#tree.got_burnt.connect(burn_tree)
			#tree_grid[x][z] = tree
			#print("[",x,"][",z,"]"," ",tree_grid[x][z])

	
	counter_blocks = counter
	#active_count = counter
	if not csg_active:
		#print("adio")
		pass

func create_building_base() -> void:
	if building_base:
		building_base.got_destroyed.connect(destroy_basement)
		return
	
	if levels.is_empty() or levels[0].blocks.is_empty():
		return
	var min_pos: Vector3 = Vector3(INF,INF,INF)
	var max_pos: Vector3 = Vector3(-INF,-INF,-INF)
	
	for b in levels[0].blocks:
		if not is_instance_valid(b):
			continue
		var box = b.shape as BoxShape3D
		if not box:
			continue
		
		var center: Vector3 = to_local(b.global_position)
		var half_size: Vector3 = box.size / 2.0
		
		min_pos.x = minf(min_pos.x,center.x - half_size.x)
		min_pos.y = minf(min_pos.y,center.y - half_size.y)
		min_pos.z = minf(min_pos.z,center.z - half_size.z)
		
		max_pos.x = maxf(max_pos.x, center.x + half_size.x)
		max_pos.z = maxf(max_pos.z, center.z + half_size.z)
	
	var base_height: float = 5.0
	var size: Vector3 = Vector3(max_pos.x - min_pos.x,base_height,max_pos.z - min_pos.z)
	var base_pos: Vector3 = Vector3((min_pos.x + max_pos.x)/2.0,min_pos.y-(base_height/2.0),(min_pos.z + max_pos.z)/2.0)
	
	var shape = BoxShape3D.new()
	#var size = Vector3(col_size_x,5,col_size_z)
	shape.size = size
	var collider = Building_Base.new()
	var col = Building_Block_V2.new()
	#collider.blocks.clear()
	col.shape = shape
	call_deferred("add_child",collider)
	#collider.call_deferred("set_global_position",Vector3(global_position.x,-2.75,global_position.z))
	collider.call_deferred("set_position",base_pos)
	collider.call_deferred("add_child",col)
	collider.collision = col
	
	shape = BoxMesh.new()
	shape.size = size
	var mesh = MeshInstance3D.new()
	mesh.mesh = shape
	mesh.mesh = prepare_mesh_stencil(mesh,null)
	collider.mesh = mesh
	
	collider.call_deferred("add_child",mesh)
	collider.got_destroyed.connect(destroy_basement)
	building_base = collider
	#mesh.call_deferred("set_global_position",Vector3(global_position.x,-2.5,global_position.z))
	

func apply_shader_to_prefab(target_mesh: Mesh) -> void:
	if not target_mesh:
		return
		
	var original_material = target_mesh.surface_get_material(0)
	if not original_material:
		return
		
	var texture: Texture2D = null
	
	
	if original_material is StandardMaterial3D:
		texture = original_material.albedo_texture
	elif original_material is ShaderMaterial:
		texture = original_material.get_shader_parameter("texture_albedo")
		
	var new_material = material.duplicate() as ShaderMaterial
	new_material.set_shader_parameter("texture_albedo", texture)
	new_material.set_shader_parameter("albedo", color)
	
	if use_stencil and stencil_material:
		new_material.next_pass = original_material.next_pass
	
	target_mesh.surface_set_material(0, new_material)

func set_ghost_colission() -> void:
	var min_pos: Vector3 = Vector3.INF
	var max_pos: Vector3 = -Vector3.INF
	
	for l in levels:
		for b in l.blocks:
			var center = to_local(b.global_position)
			var box = b.shape as BoxShape3D
			var half_size = box.size / 2.0
			
			min_pos.x = min(min_pos.x, center.x - half_size.x)
			min_pos.y = min(min_pos.y, center.y - half_size.y)
			min_pos.z = min(min_pos.z, center.z - half_size.z)
			
			max_pos.x = max(max_pos.x, center.x + half_size.x)
			max_pos.y = max(max_pos.y, center.y + half_size.y)
			max_pos.z = max(max_pos.z, center.z + half_size.z)
	
	var ghost_size = max_pos - min_pos
	var ghost_center = (min_pos + max_pos) / 2.0
	
	ghost_colission = Area3D.new()
	
	var cube = BoxShape3D.new()
	cube.size = ghost_size
	
	var col = CollisionShape3D.new()
	col.shape = cube
	
	#damage_zone.collide_with_areas = true
	
	#col.shape.size = Vector3(building_bounds.x,5,building_bounds.y)
	
	call_deferred("add_child",ghost_colission)
	ghost_colission.call_deferred("add_child",col)
	ghost_colission.position = ghost_center
	ghost_colission.add_to_group("Terrain")


func set_shape_cast() -> void:
	damage_zone = ShapeCast3D.new()
	
	var cube = BoxShape3D.new()
	damage_zone.shape = cube
	
	#damage_zone.collide_with_areas = true
	
	damage_zone.shape.size = Vector3(building_bounds.x,5,building_bounds.y)
	
	get_tree().current_scene.call_deferred("add_child",damage_zone)
	if not levels.is_empty():
		damage_zone.call_deferred("set_global_position", levels[0].global_position)
	else:
		damage_zone.call_deferred("set_global_position", global_position)
	#print(damage_zone.global_position)
	#damage_zone.global_position = global_position
	damage_zone.enabled = false



func crush_below() -> void:
	ignore_player_shake = false
	damage_zone.force_shapecast_update()
	
	
	if infantry:
		hit_check.emit(1,global_position)
	
	for i in damage_zone.get_collision_count():
		#print(i)
		var collider = damage_zone.get_collider(i)
		if collider:
			if collider.has_method("take_damage"):
				#print(collider)
				collider.take_damage(10,null,collider.global_position)
			if collider.has_method("detonate"):
				collider.detonate()
			if collider is Vehicle_Rigid:
				ignore_player_shake = collider == player_ref
				collider.gets_crushed.emit()
				collider.shakes.emit(1.0,1.0)
			if collider is Deformable_Terrain_V3:
				#print("UY")
				collider.take_explosion(10,null,global_position,building_radius,false)
				

func shake_player() -> void:
	if not player_ref:
		return
	#print("OLA",damage_zone.global_position.distance_to(player_ref.global_position))
	var distance = damage_zone.global_position.distance_squared_to(player_ref.global_position)
	if distance < max_shake_distance:
		var factor: float = (max_shake_distance - distance) / max_shake_distance
		#print("ADIO")
		player_ref.shakes.emit(1.0,(1.0 * factor))

func _physics_process(delta: float) -> void:
	
	
	if not destroyed:
		return
	
	global_position -= global_basis.y * delta * 2
	
	physics_tick_counter += delta
	if physics_tick_counter >= crush_update_frequency:
		physics_tick_counter = 0.0
		destruction()


func destruction() -> void:
	var emmit_collapse_effect: bool = true
	
	var chunk: Array[Building_Block_V2] = []
	
	for l in levels:
		for b in l.blocks:
			if not is_instance_valid(b):
				continue
			if b.global_position.y <= lowest_height + 0.1:
				#b.got_destroyed.emit(b)
				#b.deactivate()
				#crush_below()
				emmit_collapse_effect = true
				chunk.append(b)
		
		if chunk.is_empty():
			return
		
		for c in chunk:
			c.got_destroyed.emit(c,c.block_type)
			c.deactivate()
		
	crush_below()
	
	if player_ref and not ignore_player_shake:
	#if player_ref:
		shake_player()
	
	if emmit_collapse_effect and effects_manager:
		effects_manager.collapse_from_pool(damage_zone.global_position)

func activate() -> void:
	visible = true
	process_mode = Node.PROCESS_MODE_INHERIT
	set_deferred("disabled",false)
	#set_deferred("monitoring", true)
	#set_deferred("monitorable", true)

func destroy_chunk(chunk: Building_Chunk) -> void:
	#print("EY")
	var aux_levels = levels.duplicate()
	
	levels.erase(chunk)
	
	
	if chunk != aux_levels[aux_levels.size()-1]:
		destroy_basement()
		return
	
	if levels.is_empty():
		for l in levels:
			l.deactivate_collisions()
		#damage_zone.enabled = true
		deactivate()
	
func destroy_basement() -> void:
	for l in levels:
		l.deactivate_collisions()
	if building_base:
		building_base.deactivate_collisions()
		building_base.deactivate_visuals()
	destroyed = true
	shake_player()
	set_physics_process(true)

func deactivate() -> void:
	got_destroyed.emit()
	#print("siuuuuuuu V2")
	damage_zone.queue_free()
	queue_free()
	visible = false
	process_mode = Node.PROCESS_MODE_DISABLED
	set_deferred("disabled",true)
	#set_deferred("monitoring", false)
	#set_deferred("monitorable", false)
	return
	
	for c in get_children():
		if c.has_method("deactivate"):
			c.deactivate()
	

func destroy_block(bld:Building_Block_V2, type: Building_Block_V2.Block_Types, id: int) -> void:
	var cell_pos: Vector3i = Vector3i.ZERO
	if using_preexisting_grid:
		cell_pos = grid_map.local_to_map(grid_map.to_local(bld.global_position))
		#grid_map.set_cell_item(Vector3i(bld.position.x,bld.position.y,bld.position.z)/ grid_offset, grid_map.INVALID_CELL_ITEM)
	else:
		cell_pos = grid_map.local_to_map(grid_map.to_local(bld.global_position))
		#grid_map.set_cell_item(Vector3i(bld.position.x,bld.global_position.y,bld.position.z), grid_map.INVALID_CELL_ITEM)
	grid_map.set_cell_item(cell_pos, grid_map.INVALID_CELL_ITEM)
	#print(Vector3i(bld.position.x,bld.position.y,bld.position.z))
	var counter: int = 0
	for l in levels:
		for c in l.blocks:
			counter += 1
	
	counter_blocks -= 1
	#print("Counter ",counter, " | ",counter_blocks)


func destroy_b(bld:Building_Block_V2, b: CSGBox3D) -> void:
	b.queue_free()

func get_score(score: int) -> void:
	self.score += score



func check_infantry(damage: int, point: Vector3, radius: float = building_radius_squared) -> void:
	if is_instance_valid(infantry):
		#print("PENE ",radius," ",building_radius," ",building_radius_squared)
		infantry.take_damage(damage, point, radius)


func apply_mesh_scale(target_size: Vector3) -> void:
	if not auto_scale_meshes:
		return
	var safe_fallback: Vector3 = Vector3(max(original_model_size.x,0.001),max(original_model_size.y,0.001),max(original_model_size.z,0.001))
	var scale_factor: Vector3 = target_size / safe_fallback
	var mesh_transform: Transform3D = Transform3D.IDENTITY.scaled(scale_factor)
	grid_map.cell_size = target_size
	for item_id in mesh_library.get_item_list():
		mesh_library.set_item_mesh_transform(item_id,mesh_transform)
	if not using_preexisting_grid:
		grid_map.position = -(base_grid_offset * scale_factor)
