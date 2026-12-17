extends Node3D
class_name Turret_Weapon


var current_rotation: float = 0
var final_rotation: float = 0
@export var turret_turning_speed: float = 0.025

var turret_pos_2d: Vector2 = Vector2.ZERO


@export var barrel_upper_limit: float = 30
@export var barrel_lower_limit: float = -10
@export var side_angle_limit: float = 30

signal recoil(dir: Vector3, force: float)

var ignore = []


enum Projectile_Type {HE, AP, MACHINE_GUN, NUKE, FLAK, INCINERATOR, SLUG, LASER, RAILGUN, GRENADE, FLAMETHROWER}
enum Fire_Mode {SEMI, AUTO, BURST}


@export var projectile_type: Projectile_Type = Projectile_Type.AP
var fire_mode: Fire_Mode = Fire_Mode.SEMI
var projectile_prefab = preload("res://Prefabs/Test/projectile.tscn")
var case_prefab = preload("res://Prefabs/Test/case.tscn")
var projectile: Projectile
var case: Case

var origin: Vehicle_Rigid

var projectile_pool: Array[Projectile] = []
var projectile_active: Array[Projectile] = []

var case_pool: Array[Case] = []
var case_active: Array[Case] = []



signal shoot_recharge(charge: float, is_reloading: bool)
@export var muzzle_pos: Vector3 = Vector3.ZERO
var time_controller: Time_Controller
@export var fire_rate_prim: float = 2
var original_fire_rate_prim: float = 2.0
var last_shoot_prim: float = -10

var time_passed: float = 0


@export var max_heat: float = 100.0
var original_max_heat: float = 100.0
var current_heat: float = 0.0
@export var cooling_factor: float = 10.0
var original_cooling_factor: float = 10.0
var overheat: bool = false

var original_side_angle: float = 0.0

signal aim_point(point: Vector3)

var aim_point_normal: Vector3 = Vector3.ZERO
var aim_limited: bool = false

var recoil_force: float = 1.0
var heat: float = 1.0


var static_model: bool = false

var percent: float = 100.0

signal shakes_on_shoot(intensity: float, duration: float)

var effects_manager: Effects_Manager = null
var heat_effect: GPUParticles3D = null

var meshes: Array[MeshInstance3D] = []
var override: StandardMaterial3D = null
var stencil_color: Color = Color.WHITE

var meshes_original_pos: PackedVector3Array = PackedVector3Array()
var meshes_max_pos: PackedVector3Array = PackedVector3Array()


enum RecoilTypes {None, Backwards, Rotation}
@export var recoil_type: RecoilTypes = RecoilTypes.Backwards
@export var recover_recoil_time: float = 1.0
@export var visual_recoil_limit: float = 0.05
@export var visual_recoil_factor: float = 0.05

var use_emmisions: bool = false
signal overheat_signal

func spawn() -> void:
	
	if static_model:
		return
	
	

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	if static_model:
		return
	
	
	
	
	original_cooling_factor = cooling_factor
	original_fire_rate_prim = fire_rate_prim
	original_max_heat = max_heat
	
	
	
	#projectile = projectile_prefab.instantiate() as Projectile
	#projectile.deactivate()
	#get_tree().root.call_deferred("add_child",projectile)
	
	#case = case_prefab.instantiate() as Case
	#case.deactivate()
	#get_tree().root.call_deferred("add_child",case)
	
	
	
	match projectile_type:
		Projectile_Type.HE:
			projectile_prefab = load("res://Prefabs/Test/projectile_he.tscn")
			case_prefab = load("res://Prefabs/Test/case.tscn")
		Projectile_Type.AP:
			projectile_prefab = load("res://Prefabs/Test/projectile.tscn")
			case_prefab = load("res://Prefabs/Test/case.tscn")
		Projectile_Type.MACHINE_GUN:
			projectile_prefab = load("res://Prefabs/Test/machine_gun_bullet.tscn")
			case_prefab = load("res://Prefabs/Test/machine_gun_case.tscn")
		Projectile_Type.NUKE:
			projectile_prefab = load("res://Prefabs/Test/nuke.tscn")
		Projectile_Type.FLAK:
			projectile_prefab = load("res://Prefabs/Test/flak_bullet.tscn")
			case_prefab = load("res://Prefabs/Test/case.tscn")
			#case_prefab = load("res://Prefabs/Test/machine_gun_case.tscn")
		Projectile_Type.INCINERATOR:
			projectile_prefab = load("res://Prefabs/Test/incinerator.tscn")
		Projectile_Type.SLUG:
			projectile_prefab = load("res://Prefabs/Test/slug.tscn")
			case_prefab = load("res://Prefabs/Test/case.tscn")
		Projectile_Type.LASER:
			projectile_prefab = load("res://Prefabs/Test/laser.tscn")
			case_prefab = null
		Projectile_Type.RAILGUN:
			projectile_prefab = load("res://Prefabs/Test/railgun.tscn")
			case_prefab = null
		Projectile_Type.GRENADE:
			projectile_prefab = load("res://Prefabs/Test/grenade.tscn")
		Projectile_Type.FLAMETHROWER:
			projectile_prefab = load("res://Prefabs/Test/flamethrower.tscn")
			case_prefab = null
		_:
			projectile_prefab = load("res://Prefabs/Test/projectile.tscn")
		
	original_side_angle = rotation.y
	#spawn()
	ignore.append(self)
	ignore.append(get_parent_node_3d())
	
	time_controller = Time_Controller.INSTANCE
	
	time_passed = fire_rate_prim
	
	aim_limited = Settings_Manager.INSTANCE.aim_limited
	
	
	effects_manager = Effects_Manager.INSTANCE
	
	shoot_recharge.connect(show_heat_effects)
	
	set_fire_mode(fire_mode)
	
	use_emmisions = Settings_Manager.INSTANCE.enable_emmisions
	
	if recoil_type != RecoilTypes.None:
		recoil.connect(instant_recoil)
	
	if not use_emmisions:
		meshes.clear()
		meshes_original_pos.clear()
		meshes_max_pos.clear()
		return
	
	for i in 30:
		await get_tree().process_frame
	
	var proj = projectile_prefab.instantiate() as Projectile
	for c in get_children():
		if c is MeshInstance3D:
			meshes.append(c)
			meshes_original_pos.append(c.position)
			var aux =  visual_recoil_limit
			if is_instance_valid(proj):
				aux *= proj.recoil_force
			meshes_max_pos.append(c.basis.z * aux)
			if not override:
				if not c.get_active_material(0):
					continue
				override = c.get_active_material(0)
	if not override:
		override = StandardMaterial3D.new()
	if proj:
		proj.free()
		#override.albedo_color.a = 0.0
		#override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	override.emission_enabled = true
	override.emission = Color.ORANGE_RED
	override.emission_energy_multiplier = 0.0
	for m in meshes:
		m.material_override = override
		#override = m.material_override
	
	#muzzle_pos = global_position + muzzle_pos
	pass


func modify_parameters(rate: float = 1.0, heat: float = 1.0, cooling: float = 1.0,spd: float = 1.0, dmg: float = 1.0, rang: float = 1.00)  -> void:
	cooling_factor = original_cooling_factor * cooling
	#print("FIRE RATE ",fire_rate_prim)
	fire_rate_prim = original_fire_rate_prim / rate
	#print("FIRE RATE ",fire_rate_prim," ",original_fire_rate_prim," ",rate)
	
	max_heat = original_max_heat * heat
	
	print("HEAT ",current_heat)
	
	for b in projectile_active:
		b.modify_parameters(spd,dmg,rang)
	for b in projectile_pool:
		b.modify_parameters(spd,dmg,rang)
	
	match fire_mode:
		Fire_Mode.AUTO:
			current_heat = max_heat * (percent/100.0)
			print("HEAT ",current_heat," ",max_heat," ",percent)
		_:
			pass

func show_heat_effects(vel: float, is_reloading: bool = true) -> void:
	if effects_manager and (overheat and not heat_effect):
		heat_effect = effects_manager.heat_from_pool(to_global(muzzle_pos))
		if heat_effect:
			if heat_effect.finished.is_connected(disconnect_heat_effect):
				heat_effect.finished.disconnect(disconnect_heat_effect)
			heat_effect.finished.connect(disconnect_heat_effect)
		return
	
	if heat_effect:
		heat_effect.global_position = to_global(muzzle_pos)
	
	if not overheat and heat_effect:
		heat_effect.one_shot = true
		pass
	
	
	#print(vel," ",heat_effect.lifetime," ",original_effect_time," ",max_speed)

func disconnect_heat_effect() -> void:
	if not heat_effect:
		return
	if heat_effect.finished.is_connected(disconnect_heat_effect):
		heat_effect.finished.disconnect(disconnect_heat_effect)
	heat_effect = null



func rotate_weapon_to_point_3d(point: Vector3) -> void:
	if global_position.is_equal_approx(point):
		return
	
	var parent_basis: Basis = get_parent_node_3d().global_transform.basis
	var parent_inverse: Basis = parent_basis.inverse()
	
	var parent_up = get_parent_node_3d().global_transform.basis.y
	var target_global_transform = global_transform.looking_at(point, parent_up)
	var target_local_basis = parent_inverse * target_global_transform.basis
	var target_rot_euler = target_local_basis.get_euler()
	
	var target_y = lerp_angle(rotation.y, target_rot_euler.y - (PI), turret_turning_speed)
	if side_angle_limit < 360:
		
		var dif = clampf(angle_difference(original_side_angle, target_y), deg_to_rad(-side_angle_limit), deg_to_rad(side_angle_limit))
		
		target_y = original_side_angle + dif
	rotation.y = target_y
	
	
	var barrel_up =  get_parent_node_3d().global_transform.basis.y
	var barrel_target_transform = global_transform.looking_at(point, barrel_up)
	var barrel_local_basis =  parent_inverse * barrel_target_transform.basis
	var barrel_rot_euler = barrel_local_basis.get_euler()
	
	var target_x = lerp_angle(rotation.x, -barrel_rot_euler.x, turret_turning_speed)
	
	rotation.x = clampf(target_x, deg_to_rad(-barrel_upper_limit),deg_to_rad(-barrel_lower_limit))



func create_projectiles(team: Basic_AI.Team) -> void:
	for i in 27:
		projectile = projectile_prefab.instantiate() as Projectile
		projectile.deactivate()
		projectile.set_projectile_team(team)
		if origin:
			projectile.set_origin(origin)
		elif not ignore.is_empty():
			projectile.ignore = ignore
		projectile.deactivated.connect(projectile_to_pool)
		get_tree().current_scene.call_deferred("add_child",projectile)
		#get_tree().current_scene.add_child(projectile)
		projectile_pool.append(projectile)
		ignore.append(projectile)
	
	if not projectile_pool.is_empty():
		recoil_force = projectile_pool[0].recoil_force
		heat = projectile_pool[0].heat
	
	if origin:
		team = origin.current_team
	
	match team:
		Basic_AI.Team.ENEMY:
			stencil_color = Color.RED
		Basic_AI.Team.ALLY:
			stencil_color = Color.GREEN
	
	if projectile_type == Projectile_Type.INCINERATOR:
		return
	
	if case_prefab == null:
		return
	
	for i in Settings_Manager.INSTANCE.max_effects:
		
		case = case_prefab.instantiate() as Case
		case.deactivate()
		case.deactivated.connect(case_to_pool)
		get_tree().current_scene.call_deferred("add_child",case)
		#get_tree().current_scene.add_child(case)
		case_pool.append(case)
		ignore.append(case)

func shoot(shake_mult: float = 1.0) -> void:
	
	if not can_shoot():
		return
	
	var projectile: Projectile
	if projectile_pool.size() <= 0:
		projectile = projectile_active.pop_front()
	else:
		projectile = projectile_pool.pop_front()
	
	projectile_active.push_back(projectile)
	#projectile.shoot(global_position, Vector2(global_rotation.x, global_rotation.y))
	projectile.shoot(to_global(muzzle_pos), Vector2(global_rotation.x, global_rotation.y))
	
	var forward = global_basis * Vector3.FORWARD * 10
	
	var case: Case
	if case_pool.size() <= 0:
		case = case_active.pop_front()
	else:
		case = case_pool.pop_front()
	if case:
		case_active.push_back(case)
		case.recoil(global_position, forward)
	
	#rotation.y = lerp_angle(rotation.y,rotation.y+randf_range(deg_to_rad(-10),deg_to_rad(10)),1)
	
	last_shoot_prim = time_controller.running_time if is_instance_valid(time_controller) else 0.0
	if effects_manager and projectile_type != Projectile_Type.INCINERATOR and projectile_type != Projectile_Type.RAILGUN:
		#effects_manager.shoot_from_pool(to_global(muzzle_pos), global_rotation, projectile.muzzle_flash_scale)
		effects_manager.shoot_3d_from_pool(to_global(muzzle_pos), global_rotation,projectile.muzzle_flash_scale)
	
	#recoil.emit(forward,recoil_force)
	recoil.emit(forward,projectile.recoil_force * shake_mult/2.0)
	
	shakes_on_shoot.emit(0.2,projectile.recoil_force * shake_mult/2.0)
	
	if fire_mode == Fire_Mode.AUTO:
		current_heat += heat
		if current_heat >= max_heat:
			overheat = true
			overheat_signal.emit(overheat)
	
	time_passed = 0



func projectile_to_pool(current_projectile: Projectile) -> void:
	projectile_active.erase(current_projectile)
	projectile_pool.push_back(current_projectile)
	#current_projectile.deactivate()


func case_to_pool(current_case: Case) -> void:
	case_active.erase(current_case)
	case_pool.push_back(current_case)
	#current_projectile.deactivate()

func _process(delta: float) -> void:
	cooling(delta)
	calculate_charge(delta)
	recoil_process(delta)
	#print("HEAT ",current_heat," ",overheat)

func instant_recoil(dir: Vector3, force: float) -> void:
	if recoil_type != RecoilTypes.Backwards:
		return
	var aux: float = visual_recoil_factor * force
	
	for i in meshes.size():
		var mesh: MeshInstance3D = meshes[i]
		var target: Vector3 = meshes_original_pos[i] - mesh.basis.z * aux
		mesh.position = target

func recoil_process(delta: float) -> void:
	if recoil_type != RecoilTypes.Backwards:
		return
	for i in range(meshes.size()):
		var pos = meshes[i].position
		var target = meshes_original_pos[i]
		if pos.is_equal_approx(target):
			continue
		var aux = lerp(pos,target, recover_recoil_time * delta)
		meshes[i].position = aux

func cooling(delta: float) -> void:
	if current_heat <= 0:
		return
	
	current_heat = maxf(0.0, current_heat - cooling_factor * delta)
	
	if not overheat:
		return
	
	if current_heat <= 0:
		overheat = false
		overheat_signal.emit(overheat)

func set_fire_mode(mode: Fire_Mode) -> void:
	fire_mode = mode
	
	return
	if fire_mode == Fire_Mode.AUTO:
		set_process(true)
	else:
		set_process(false)

func can_shoot() -> bool:
	if overheat:
		return false
	if not is_instance_valid(time_controller):
		return true
	return last_shoot_prim + fire_rate_prim < time_controller.running_time


func calculate_charge(delta: float) -> void:
	#print("ASGAGASGASGASGASGASGASGA")
	var is_reloading: bool = false
	match fire_mode:
		Fire_Mode.SEMI:
			time_passed += delta
			percent = time_passed / fire_rate_prim
			percent = clampf(percent,0,1)
			percent *= 100
			if percent < 99.0:
				is_reloading = true
		Fire_Mode.AUTO:
			percent = (current_heat / max_heat) * 100
			is_reloading = overheat
			for m in meshes:
				var value: float = 0.0
				if percent < 50.0 and not overheat:
					value = 0.0
				elif not overheat:
					value = (percent - 50.0)/ 100.0
				else:
					value = (percent) / 100.0
				value *= 5.0
				#value = clampf(value,0.0,3.0)
				var mult = m.material_override.emission_energy_multiplier
				if value >= 0.0 and not is_equal_approx(mult, value):
					m.material_override.emission_energy_multiplier = value
			
		
	shoot_recharge.emit(percent, is_reloading)

func discard_projectiles() -> void:
	for c in case_active:
		c.queue_free()
	for c in case_pool:
		c.queue_free()
	for c in projectile_active:
		c.queue_free()
	for c in projectile_pool:
		c.queue_free()
