extends Node
class_name Effects_Manager

static var INSTANCE: Effects_Manager = null

var max_particle_emmiters: int = 30

var global_active: Array[GPUParticles3D] = []

var explosion_prefab = load("res://Prefabs/Effects/explosion.tscn")
var explosion_pool: Array[GPUParticles3D] = []
var explosion_active: Array[GPUParticles3D] = []


var explo_wave_prefab = load("res://Prefabs/Effects/explo_wave.tscn")
var explo_wave_pool: Array[GPUParticles3D] = []
var explo_wave_active: Array[GPUParticles3D] = []

var collapse_prefab = load("res://Prefabs/Effects/collapse.tscn")
var collapse_pool: Array[GPUParticles3D] = []
var collapse_active: Array[GPUParticles3D] = []



var sparks_prefab = load("res://Prefabs/Effects/sparks.tscn")
var sparks_pool: Array[GPUParticles3D] = []
var sparks_active: Array[GPUParticles3D] = []


var failed_sparks_prefab = load("res://Prefabs/Effects/failed_sparks.tscn")
var failed_sparks_pool: Array[GPUParticles3D] = []
var failed_sparks_active: Array[GPUParticles3D] = []


var debris_prefab = load("res://Prefabs/Effects/debris.tscn")
var debris_pool: Array[GPUParticles3D] = []
var debris_active: Array[GPUParticles3D] = []


var fire_prefab = load("res://Prefabs/Effects/fire.tscn")
var fire_pool: Array[Fire_Effect] = []
var fire_active: Array[Fire_Effect] = []


var heat_prefab = load("res://Prefabs/Effects/ground_trail.tscn")
var heat_pool: Array[GPUParticles3D] = []
var heat_active: Array[GPUParticles3D] = []

var marker_prefab = load("res://Sprites/Test/lock_on.png")
var marker_pool: Array[Sprite_Effect] = []
var marker_active: Array[Sprite_Effect] = []

var shoot_prefab = load("res://Prefabs/Effects/shoot_effect.tscn")
var shoot_pool: Array[Sprite_Effect] = []
var shoot_active: Array[Sprite_Effect] = []




var shoot_3d_prefab = load("res://Prefabs/Effects/shoot_3d.tscn")
var shoot_3d_pool: Array[GPUParticles3D] = []
var shoot_3d_active: Array[GPUParticles3D] = []





var explosion_3d_prefab = load("res://Prefabs/Effects/explosion_3d.tscn")
var explosion_3d_pool: Array[GPUParticles3D] = []
var explosion_3d_active: Array[GPUParticles3D] = []


var fake_light_prefab = load("res://Prefabs/Effects/fake_light.tscn")
var fake_light_pool: Array[MeshInstance3D] = []
var fake_light_active: Array[MeshInstance3D] = []

var splat_prefab = load("res://Prefabs/Effects/splat_effect.tscn")
var splat_pool: Array[Decal_Effect] = []
var splat_active: Array[Decal_Effect] = []


var spill_prefab = load("res://Prefabs/Effects/spill.tscn")
var spill_pool: Array[GPUParticles3D] = []
var spill_active: Array[GPUParticles3D] = []

@export var tick: float = 0.2
var time_since_last_tick: float = 1.0

var decal_tick: float = 120.0
var time_since_last_decal: float = 0.0

var sprites_auto_clear: Array[Sprite_Effect] = []

var meshes_auto_clear: Array[MeshInstance3D] = []

var Decal_Effect_auto_clear: Array[Decal_Effect] = []

var enable_emission: bool = true

var cam: Tank_camera = null

var use_decals: bool = false

func _ready() -> void:
	singleton()
	
	create_effects()
	
	cam = Tank_camera.INSTANCE
	
func singleton() -> void:
	if(Effects_Manager.INSTANCE != null):
		queue_free()
		return
	Effects_Manager.INSTANCE = self
	
	time_since_last_tick = tick

func create_effects() -> void:
	max_particle_emmiters = Settings_Manager.INSTANCE.max_effects
	enable_emission = Settings_Manager.INSTANCE.enable_emmisions
	use_decals = Settings_Manager.INSTANCE.use_decals
	
	for i in max_particle_emmiters:
		
		var explosion = explosion_prefab.instantiate() as GPUParticles3D
		get_tree().current_scene.call_deferred("add_child",explosion)
		explosion.finished.connect(explosion_to_pool.bind(explosion))
		explosion.finished.connect(remove_from_global_active.bind(explosion))
		deactivate_effect(explosion)
		explosion_pool.append(explosion)
		
		var explo_wave = explo_wave_prefab.instantiate() as GPUParticles3D
		get_tree().current_scene.call_deferred("add_child",explo_wave)
		explo_wave.finished.connect(explo_wave_to_pool.bind(explo_wave))
		explo_wave.finished.connect(remove_from_global_active.bind(explo_wave))
		deactivate_effect(explo_wave)
		explo_wave_pool.append(explo_wave)
		set_emission_in_gpu_particles(explo_wave)
		
		var collapse = collapse_prefab.instantiate() as GPUParticles3D
		get_tree().current_scene.call_deferred("add_child",collapse)
		collapse.finished.connect(collapse_to_pool.bind(collapse))
		collapse.finished.connect(remove_from_global_active.bind(collapse))
		deactivate_effect(collapse)
		collapse_pool.append(collapse)
		
		
		var sparks = sparks_prefab.instantiate() as GPUParticles3D
		get_tree().current_scene.call_deferred("add_child",sparks)
		sparks.finished.connect(sparks_to_pool.bind(sparks))
		sparks.finished.connect(remove_from_global_active.bind(sparks))
		deactivate_effect(sparks)
		sparks_pool.append(sparks)
		set_emission_in_gpu_particles(sparks)
		
		
		var failed_sparks = failed_sparks_prefab.instantiate() as GPUParticles3D
		get_tree().current_scene.call_deferred("add_child",failed_sparks)
		failed_sparks.finished.connect(failed_sparks_to_pool.bind(failed_sparks))
		failed_sparks.finished.connect(remove_from_global_active.bind(failed_sparks))
		deactivate_effect(failed_sparks)
		failed_sparks_pool.append(failed_sparks)
		set_emission_in_gpu_particles(failed_sparks)
		
		
		var debris = debris_prefab.instantiate() as GPUParticles3D
		get_tree().current_scene.call_deferred("add_child",debris)
		debris.finished.connect(debris_to_pool.bind(debris))
		debris.finished.connect(remove_from_global_active.bind(debris))
		deactivate_effect(debris)
		debris_pool.append(debris)
		
		
		var fire = fire_prefab.instantiate() as Fire_Effect
		get_tree().current_scene.call_deferred("add_child",fire)
		fire.one_shot = true
		#fire.lifetime = 10
		fire.finished.connect(fire_to_pool.bind(fire))
		deactivate_effect(fire)
		fire_pool.append(fire)
		
		var heat = heat_prefab.instantiate() as GPUParticles3D
		get_tree().current_scene.call_deferred("add_child",heat)
		heat.one_shot = false
		#heat.lifetime = 10
		#heat.finished.connect(heat_to_pool.bind(heat))
		deactivate_effect(heat)
		heat_pool.append(heat)
		
		
		
		var marker = Sprite_Effect.new()
		marker.texture = marker_prefab
		get_tree().current_scene.call_deferred("add_child",marker)
		marker.no_depth_test = true
		marker.modulate = Color.RED
		marker.modulate.a = 0.5
		marker.render_priority = 90
		marker.rotation_degrees.x = 90
		deactivate_sprite(marker)
		marker_pool.append(marker)
	
	
		var fake_light = fake_light_prefab.instantiate() as Mesh_Instance_3D_Effect
		#fake_light.texture = fake_light_prefab
		get_tree().current_scene.call_deferred("add_child",fake_light)
		#fake_light.no_depth_test = true
		#fake_light.modulate = Color.RED
		#fake_light.modulate.a = 0.5
		#fake_light.render_priority = 90
		#fake_light.rotation_degrees.x = 90
		var shader = fake_light.material_override as ShaderMaterial
		if shader:
			shader = shader.duplicate() as ShaderMaterial
			fake_light.material_override = shader
		if fake_light.mesh:
			fake_light.mesh = fake_light.mesh.duplicate()
		deactivate_mesh_instance_3d(fake_light)
		#fake_light.visible = false
		fake_light_pool.append(fake_light)
		#set_emission_in_gpu_particles(fake_light)
		
		var shoot = shoot_prefab.instantiate() as Sprite_Effect
		get_tree().current_scene.call_deferred("add_child",shoot)
		#shoot.no_depth_test = true
		shoot.modulate = Color.YELLOW
		shoot.modulate.a = 0.5
		shoot.render_priority = 90
		shoot.rotation_degrees.x = 90
		deactivate_sprite(shoot)
		shoot_pool.append(shoot)
		
		#continue
		
		var shoot_3d = shoot_3d_prefab.instantiate() as GPUParticles3D
		get_tree().current_scene.call_deferred("add_child",shoot_3d)
		shoot_3d.finished.connect(shoot_3d_to_pool.bind(shoot_3d))
		shoot_3d.finished.connect(remove_from_global_active.bind(shoot_3d))
		var proc_mat: ParticleProcessMaterial = shoot_3d.process_material
		if proc_mat:
			proc_mat = proc_mat.duplicate()
			shoot_3d.process_material = proc_mat
		var mat = shoot_3d.draw_pass_1.surface_get_material(0) as StandardMaterial3D
		if mat:
			mat.stencil_color = Color.YELLOW
			mat.stencil_mode = BaseMaterial3D.STENCIL_MODE_XRAY
		deactivate_effect(shoot_3d)
		shoot_3d_pool.append(shoot_3d)
		set_emission_in_gpu_particles(shoot_3d)
		
		
		
		var explosion_3d = explosion_3d_prefab.instantiate() as GPUParticles3D
		get_tree().current_scene.call_deferred("add_child",explosion_3d)
		explosion_3d.finished.connect(explosion_3d_to_pool.bind(explosion_3d))
		explosion_3d.finished.connect(remove_from_global_active.bind(explosion_3d))
		proc_mat = explosion_3d.process_material
		if proc_mat:
			proc_mat = proc_mat.duplicate()
			explosion_3d.process_material = proc_mat
		deactivate_effect(explosion_3d)
		explosion_3d_pool.append(explosion_3d)
		set_emission_in_gpu_particles(explosion_3d)
		
		
		
		
		var spill = spill_prefab.instantiate() as GPUParticles3D
		get_tree().current_scene.call_deferred("add_child",spill)
		spill.finished.connect(spill_to_pool.bind(spill))
		spill.finished.connect(remove_from_global_active.bind(spill))
		deactivate_effect(spill)
		spill_pool.append(spill)
		
		
		if use_decals:
			var splat = splat_prefab.instantiate() as Decal_Effect
			get_tree().current_scene.call_deferred("add_child",splat)
			splat.finished.connect(splat_to_pool.bind(splat))
			#splat.finished.connect(remove_from_global_active.bind(splat))
			deactivate_decal_effect(splat)
			splat_pool.append(splat)
			#set_emission_in_gpu_particles(splat)



func explosion_from_pool(position: Vector3, radius: float, wave_scale: int = -1) -> void:
	#var cam = Tank_camera.INSTANCE
	if cam and cam.is_outside_camera_range(position):
		return
	
	var explosion: GPUParticles3D = null
	if explosion_pool.size() <= 0:
		explosion = explosion_active.pop_front()
	else:
		explosion = explosion_pool.pop_front()
	if explosion:
		explosion_active.push_back(explosion)
		
		to_global_active(explosion)
		
		explosion.lifetime = radius * 0.15
		explosion.process_mode = Node.PROCESS_MODE_PAUSABLE
		explosion.global_position = position
		explosion.show()
		explosion.restart()
		
		
		explo_wave_from_pool(position, radius, wave_scale)
		fake_light_from_pool(position, Vector2.ONE * radius)

func explosion_to_pool(explosion: GPUParticles3D) -> void:
	explosion_active.erase(explosion)
	explosion_pool.push_back(explosion)
	deactivate_effect(explosion)


func explo_wave_from_pool(position: Vector3, radius: float, wave_scale: int = -1, color: Color = Color.YELLOW) -> void:
	#var cam = Tank_camera.INSTANCE
	if cam and cam.is_outside_camera_range(position):
		return
	var explo_wave: GPUParticles3D = null
	if explo_wave_pool.size() <= 0:
		explo_wave = explo_wave_active.pop_front()
	else:
		explo_wave = explo_wave_pool.pop_front()
	if explo_wave:
		explo_wave_active.push_back(explo_wave)
		
		to_global_active(explo_wave)
		
		if wave_scale <= 0:
			wave_scale = radius
		
		#print("WAVE SCALE ",wave_scale)
		
		var p = explo_wave.draw_pass_1
		if p:
			#print("COSO COSO ",wave_scale)
			p.radius = wave_scale
			p.height = wave_scale * 2
			
			var mat = p.material as StandardMaterial3D
			if mat:
				mat.emission = color
				mat.albedo_color = color
				mat.albedo_color.a = 0.06
		
		
		explo_wave.process_mode = Node.PROCESS_MODE_PAUSABLE
		explo_wave.global_position = position
		explo_wave.show()
		explo_wave.restart()
		
		#fake_light_from_pool(position, Vector2.ONE * radius)

func explo_wave_to_pool(explo_wave: GPUParticles3D) -> void:
	explo_wave_active.erase(explo_wave)
	explo_wave_pool.push_back(explo_wave)
	deactivate_effect(explo_wave)




func explosion_3d_from_pool(position: Vector3, scale: float = -1, color: Color = Color.BLACK) -> void:
	#var cam = Tank_camera.INSTANCE
	if cam and cam.is_outside_camera_range(position):
		return
	
	explosion_from_pool(position,scale,scale)
	
	var explosion_3d: GPUParticles3D = null
	if explosion_3d_pool.size() <= 0:
		explosion_3d = explosion_3d_active.pop_front()
	else:
		explosion_3d = explosion_3d_pool.pop_front()
	if explosion_3d:
		explosion_3d_active.push_back(explosion_3d)
		
		to_global_active(explosion_3d)
		#scale *= 10.0
		if scale < 0:
			scale = 1
		var mat = explosion_3d.process_material as ParticleProcessMaterial
		mat.scale_max = scale
		mat.scale_min = scale / 5.0
		#print("WAVE SCALE ",wave_scale)
		'''
		var p = explosion_3d.draw_pass_1
		if p:
			p.radius = wave_scale
			p.height = wave_scale * 2
		'''
		if color != Color.BLACK:
			mat = explosion_3d.draw_pass_1.surface_get_material(0) as StandardMaterial3D
			if mat:
				mat.emission = color
				mat.albedo_color = color
				#mat.albedo_color.a = 0.06
		
		explosion_3d.process_mode = Node.PROCESS_MODE_PAUSABLE
		explosion_3d.global_position = position
		explosion_3d.show()
		explosion_3d.restart()
		#fake_light_from_pool(position, Vector2.ONE * radius)
		return
	

func explosion_3d_to_pool(explosion_3d: GPUParticles3D) -> void:
	explosion_3d_active.erase(explosion_3d)
	explosion_3d_pool.push_back(explosion_3d)
	deactivate_effect(explosion_3d)

func shoot_3d_from_pool(position: Vector3, rotation: Vector3 = Vector3.ZERO, scale: float = -1, color: Color = Color.BLACK) -> void:
	#var cam = Tank_camera.INSTANCE
	if cam and cam.is_outside_camera_range(position):
		return
	
	
	var shoot_3d: GPUParticles3D = null
	if shoot_3d_pool.size() <= 0:
		shoot_3d = shoot_3d_active.pop_front()
	else:
		shoot_3d = shoot_3d_pool.pop_front()
	if shoot_3d:
		shoot_3d_active.push_back(shoot_3d)
		
		to_global_active(shoot_3d)
		scale *= 10.0
		if scale < 0:
			scale = 1
		var mat = shoot_3d.process_material as ParticleProcessMaterial
		mat.scale_max = scale
		mat.scale_min = scale / 5.0
		#print("WAVE SCALE ",wave_scale)
		'''
		var p = shoot_3d.draw_pass_1
		if p:
			p.radius = wave_scale
			p.height = wave_scale * 2
		'''
		if color != Color.BLACK:
			mat = shoot_3d.draw_pass_1.surface_get_material(0) as StandardMaterial3D
			if mat:
				mat.emission = color
				mat.albedo_color = color
				#mat.albedo_color.a = 0.06
		
		shoot_3d.process_mode = Node.PROCESS_MODE_PAUSABLE
		shoot_3d.global_position = position
		shoot_3d.global_rotation = rotation
		shoot_3d.rotate_object_local(Vector3.RIGHT,deg_to_rad(90))
		#shoot.rotation_degrees.x += 90
		#shoot.rotation.y = deg_to_rad(randi_range(0,180))
		shoot_3d.rotate_object_local(Vector3.UP,randf_range(0.0, TAU))
		#print(shoot.rotation)
		#shoot_3d.scale = Vector3.ONE * scale * randf_range(0.7,1.3)
		shoot_3d.show()
		shoot_3d.restart()
		#fake_light_from_pool(position, Vector2.ONE * radius)
		return
	
	shoot_from_pool(position,rotation,scale)

func shoot_3d_to_pool(shoot_3d: GPUParticles3D) -> void:
	shoot_3d_active.erase(shoot_3d)
	shoot_3d_pool.push_back(shoot_3d)
	deactivate_effect(shoot_3d)



func sparks_from_pool(position: Vector3) -> void:
	#var cam = Tank_camera.INSTANCE
	if cam and cam.is_outside_camera_range(position):
		return
	
	var sparks: GPUParticles3D = null
	if sparks_pool.size() <= 0:
		sparks = sparks_active.pop_front()
	else:
		sparks = sparks_pool.pop_front()
	if sparks:
		sparks_active.push_back(sparks)
		
		to_global_active(sparks)
		
		
		sparks.process_mode = Node.PROCESS_MODE_PAUSABLE
		sparks.global_position = position
		sparks.show()
		sparks.restart()
		
		var emission = get_emission_in_gpu_particles(sparks)
		if emission != Color.BLACK:
			fake_light_from_pool(position,Vector2(1.5,1.5),emission)
		else:
			fake_light_from_pool(position,Vector2(1.5,1.5))

func sparks_to_pool(sparks: GPUParticles3D) -> void:
	sparks_active.erase(sparks)
	sparks_pool.push_back(sparks)
	deactivate_effect(sparks)


func failed_sparks_from_pool(position: Vector3) -> void:
	#var cam = Tank_camera.INSTANCE
	if cam and cam.is_outside_camera_range(position):
		return
	
	var failed_sparks: GPUParticles3D = null
	if failed_sparks_pool.size() <= 0:
		failed_sparks = failed_sparks_active.pop_front()
	else:
		failed_sparks = failed_sparks_pool.pop_front()
	if failed_sparks:
		failed_sparks_active.push_back(failed_sparks)
		
		to_global_active(failed_sparks)
		
		
		failed_sparks.process_mode = Node.PROCESS_MODE_PAUSABLE
		failed_sparks.global_position = position
		failed_sparks.show()
		failed_sparks.restart()
		
		var emission = get_emission_in_gpu_particles(failed_sparks)
		if emission != Color.BLACK:
			fake_light_from_pool(position,Vector2(0.5,0.5),emission)
		else:
			fake_light_from_pool(position,Vector2(0.5,0.5))

func failed_sparks_to_pool(failed_sparks: GPUParticles3D) -> void:
	failed_sparks_active.erase(failed_sparks)
	failed_sparks_pool.push_back(failed_sparks)
	deactivate_effect(failed_sparks)





func debris_from_pool(position: Vector3) -> void:
	#var cam = Tank_camera.INSTANCE
	if cam and cam.is_outside_camera_range(position):
		return
	
	var debris: GPUParticles3D = null
	if debris_pool.size() <= 0:
		debris = debris_active.pop_front()
	else:
		debris = debris_pool.pop_front()
	if debris:
		debris_active.push_back(debris)
		
		to_global_active(debris)
		
		
		debris.process_mode = Node.PROCESS_MODE_PAUSABLE
		debris.global_position = position
		debris.show()
		debris.restart()

func debris_to_pool(debris: GPUParticles3D) -> void:
	debris_active.erase(debris)
	debris_pool.push_back(debris)
	deactivate_effect(debris)


func collapse_from_pool(position: Vector3) -> void:
	#var cam = Tank_camera.INSTANCE
	if cam and cam.is_outside_camera_range(position):
		return
	
	
	print(position)
	var collapse: GPUParticles3D
	if collapse_pool.size() <= 0:
		collapse = collapse_active.pop_front()
	else:
		collapse = collapse_pool.pop_front()
	if collapse:
		collapse_active.push_back(collapse)
		
		to_global_active(collapse)
		
		
		collapse.process_mode = Node.PROCESS_MODE_PAUSABLE
		collapse.global_position = position
		collapse.show()
		collapse.restart()

func collapse_to_pool(collapse: GPUParticles3D) -> void:
	collapse_active.erase(collapse)
	collapse_pool.push_back(collapse)
	deactivate_effect(collapse)


func fire_from_pool(position: Vector3, size: Vector3 = Vector3.ONE) -> Fire_Effect:
	#var cam = Tank_camera.INSTANCE
	if cam and cam.is_outside_camera_range(position):
		return
	#print("SCAASASFASF ",size)
	#print("EXP ",position)
	#print("Efectos activos: ",fire_active.size())
	var fire: Fire_Effect
	if fire_pool.size() <= 0:
		fire = fire_active.pop_front()
	else:
		fire = fire_pool.pop_front()
	if fire:
		fire_active.push_back(fire)
		fire.process_mode = Node.PROCESS_MODE_PAUSABLE
		fire.global_position = position
		fire.counter = 0.0
		if fire.fake_light_effect:
			fire.fake_light_effect.scale = Vector3.ONE
		fire.show_fire(size)
		fire.restart_fire()
		#fake_light_from_pool(position, Vector2.ONE * 2.0)
	return fire

func fire_to_pool(fire: Fire_Effect) -> void:
	fire_active.erase(fire)
	fire_pool.push_back(fire)
	deactivate_effect(fire)




func heat_from_pool(position: Vector3) -> GPUParticles3D:
	#print("EXP ",position)
	#print("Efectos activos: ",heat_active.size())
	var heat: GPUParticles3D
	if heat_pool.size() <= 0:
		heat = heat_active.pop_front()
	else:
		heat = heat_pool.pop_front()
	if heat:
		heat_active.push_back(heat)
		heat.process_mode = Node.PROCESS_MODE_PAUSABLE
		heat.global_position = position
		heat.finished.emit()
		heat.one_shot = false
		heat.show()
		heat.restart()
	
	#print("HEAT")
	return heat

func heat_to_pool(heat: GPUParticles3D) -> void:
	heat_active.erase(heat)
	heat_pool.push_back(heat)
	deactivate_effect(heat)




func marker_from_pool(position: Vector3) -> Sprite_Effect:
	#print("EXP ",position)
	#print("Efectos activos: ",marker_active.size())
	var marker: Sprite_Effect
	if marker_pool.size() <= 0:
		marker = marker_active.pop_front()
	else:
		marker = marker_pool.pop_front()
	if marker:
		marker_active.push_back(marker)
		marker.visible = true
		marker.finished.emit()
		marker.global_position = position
	
	#print("marker")
	return marker

func marker_to_pool(marker: Sprite_Effect) -> void:
	marker_active.erase(marker)
	marker_pool.push_back(marker)
	deactivate_sprite(marker)



func fake_light_from_pool(position: Vector3, scale: Vector2 = Vector2.ONE, color: Color = Color.YELLOW, autoclear: bool = true) -> Mesh_Instance_3D_Effect:
	#var cam = Tank_camera.INSTANCE
	if cam and cam.is_outside_camera_range(position):
		return
	
	#print("EXP ",position)
	#print("Efectos activos: ",fake_light_active.size())
	var fake_light: Mesh_Instance_3D_Effect
	if fake_light_pool.size() <= 0:
		fake_light = fake_light_active.pop_front()
	else:
		fake_light = fake_light_pool.pop_front()
	if fake_light:
		fake_light_active.push_back(fake_light)
		
		fake_light.scale = Vector3.ONE * Vector3(scale.x,scale.y,1.0) * randf_range(0.7,1.3)
		
		fake_light.set_instance_shader_parameter("light_color",color)
		
		fake_light.visible = true
		fake_light.finished.emit()
		fake_light.global_position = position
		if autoclear:
			meshes_auto_clear.append(fake_light)
			#print(position, " ",fake_light.mesh.size," ",color)
	
	#print("fake_light")
	return fake_light

func fake_light_to_pool(fake_light: Mesh_Instance_3D_Effect) -> void:
	fake_light_active.erase(fake_light)
	fake_light_pool.push_back(fake_light)
	#fake_light.visible = false
	deactivate_mesh_instance_3d(fake_light)



func shoot_from_pool(position: Vector3, rotation: Vector3 = Vector3.ZERO, scale: float = 1.0, alligment:float = 90.0) -> Sprite_Effect:
	#var cam = Tank_camera.INSTANCE
	if cam and cam.is_outside_camera_range(position):
		return
	
	#print("EXP ",position)
	#print("Efectos activos: ",shoot_active.size())
	var shoot: Sprite_Effect
	if shoot_pool.size() <= 0:
		shoot = shoot_active.pop_front()
	else:
		shoot = shoot_pool.pop_front()
	if shoot:
		shoot_active.push_back(shoot)
		shoot.visible = true
		shoot.finished.emit()
		shoot.global_position = position
		shoot.global_rotation = rotation
		shoot.rotate_object_local(Vector3.RIGHT,deg_to_rad(alligment))
		#shoot.rotation_degrees.x += 90
		#shoot.rotation.y = deg_to_rad(randi_range(0,180))
		shoot.rotate_object_local(Vector3.UP,randf_range(0.0, TAU))
		#print(shoot.rotation)
		shoot.scale = Vector3.ONE * scale * randf_range(0.7,1.3)
		sprites_auto_clear.append(shoot)
		fake_light_from_pool(position,Vector2.ONE * scale * 2.5, shoot.modulate)
	
	#print("shoot")
	return shoot

func shoot_to_pool(shoot: Sprite_Effect) -> void:
	shoot_active.erase(shoot)
	shoot_pool.push_back(shoot)
	deactivate_sprite(shoot)


func splat_from_pool(position: Vector3, color: Color,  scale: float = 1.0, alligment:float = 90.0) -> Decal_Effect:
	#var cam = Tank_camera.INSTANCE
	if cam and cam.is_outside_camera_range(position):
		return
	
	#print("EXP ",position)
	#print("Efectos activos: ",splat_active.size())
	var splat: Decal_Effect
	if splat_pool.size() <= 0:
		splat = splat_active.pop_front()
	else:
		splat = splat_pool.pop_front()
	if splat:
		splat_active.push_back(splat)
		splat.process_mode = Node.PROCESS_MODE_INHERIT
		splat.visible = true
		splat.finished.emit()
		splat.global_position = position
		#splat.rotation_degrees.x += 90
		splat.rotation.y = deg_to_rad(randi_range(0,360))
		#print("SEXO ",splat.rotation," ",splat.rotation_degrees)
		#print(splat.rotation)
		splat.scale = Vector3.ONE * scale * randf_range(0.7,1.3)
		splat.scale.y = 1.0
		splat.global_position.y = splat.global_position.y - (splat.scale.y * 0.9)
		splat.modulate = color
		Decal_Effect_auto_clear.append(splat)
	
	#print("splat")
	return splat

func splat_to_pool(splat: Decal_Effect) -> void:
	splat_active.erase(splat)
	splat_pool.push_back(splat)
	#deactivate_decal_effect(splat)





func spill_from_pool(position: Vector3, color: Color = Color.WHITE) -> void:
	#var cam = Tank_camera.INSTANCE
	if cam and cam.is_outside_camera_range(position):
		return
	
	#print("AAAAAAAAAAAAAAAAAAAHHHH")
	
	var spill: GPUParticles3D = null
	if spill_pool.size() <= 0:
		spill = spill_active.pop_front()
	else:
		spill = spill_pool.pop_front()
	if spill:
		spill_active.push_back(spill)
		
		to_global_active(spill)
		
		
		var mat = spill.draw_pass_1.surface_get_material(0) as StandardMaterial3D
		if mat and mat.albedo_color != color:
			mat.albedo_color = color
			#mat.albedo_color.a = 0.06
		spill.process_mode = Node.PROCESS_MODE_PAUSABLE
		spill.global_position = position
		spill.show()
		spill.restart()
		

func spill_to_pool(spill: GPUParticles3D) -> void:
	spill_active.erase(spill)
	spill_pool.push_back(spill)
	deactivate_effect(spill)





func get_emission_in_gpu_particles(ef: GPUParticles3D) -> Color:
	for n in ef.draw_passes:
		var mesh = ef.get_draw_pass_mesh(n)
		if not mesh:
			continue
		var mat = mesh.surface_get_material(0) as StandardMaterial3D
		if mat.emission_enabled:
			return mat.emission
	return Color.BLACK

func set_emission_in_gpu_particles(ef: GPUParticles3D) -> void:
		for n in ef.draw_passes:
			var mesh = ef.get_draw_pass_mesh(n)
			if not mesh:
				continue
			var mat = mesh.surface_get_material(0) as StandardMaterial3D
			if mat:
				mat.emission_enabled = enable_emission
				if not enable_emission:
					mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED




func deactivate_effect(ef: GPUParticles3D) -> void:
	ef.emitting = false
	ef.hide()
	ef.process_mode = Node.PROCESS_MODE_DISABLED


func deactivate_sprite(ef: Sprite_Effect) -> void:
	ef.deactivate()
	
func deactivate_mesh_instance_3d(ef: Mesh_Instance_3D_Effect) -> void:
	ef.deactivate()
	
func deactivate_decal_effect(ef: Decal_Effect) -> void:
	ef.deactivate()

func to_global_active(ef: GPUParticles3D) -> void:
	var discard: GPUParticles3D = null
	global_active.push_back(ef)
	if global_active.size() > max_particle_emmiters:
		discard = global_active.pop_front()
	if discard:
		discard.emitting = false
		discard.finished.emit()
	#print("GLOBAL POOL ",global_active.size()," ")

func remove_from_global_active(ef: GPUParticles3D) -> void:
	if not global_active.has(ef):
		return
	global_active.erase(ef)

func _process(delta: float) -> void:
	
	time_since_last_decal += delta
	if time_since_last_decal > decal_tick:
		time_since_last_decal = 0.0
		while not Decal_Effect_auto_clear.is_empty():
			deactivate_decal_effect(Decal_Effect_auto_clear.pop_front())
	
	time_since_last_tick += delta
	if time_since_last_tick > tick:
		time_since_last_tick = 0
		
		while not sprites_auto_clear.is_empty():
			deactivate_sprite(sprites_auto_clear.pop_front())
			
		while not meshes_auto_clear.is_empty():
			deactivate_mesh_instance_3d(meshes_auto_clear.pop_front())
			
		#while not Decal_Effect_auto_clear.is_empty():
		#	deactivate_decal_effect(Decal_Effect_auto_clear.pop_front())
	
