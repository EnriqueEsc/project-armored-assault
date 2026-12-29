extends CharacterBody3D
class_name  Vehicle_Rigid

var current_team: Basic_AI.Team = Basic_AI.Team.ENEMY
@export var vehicle_pilot_name: String = "VEHICLES.VEHICLE"

signal gets_enabled
signal gets_disabled
signal hp_changed (hp: int)
signal score_changed (score: int)
signal ap_percent (ap: float)

var damage_effect: Fire_Effect = null

@export var max_speed: float = 3.0
@export var acceleration: float = 5.0
@export var turn_speed: float = 1.0

@export var boost_speed: float = 5.0
@export var boost_cooldown: float = 5.0
var boost_last_use: float = 5.0

@export var turning_velocity: float = 0
@export var turning_acceleration: float = 0.2
var max_turn_velocity: float = 0.0

@export var is_player: bool = false

@export var current_speed = max_speed
var score: int = 0
@export var friction: float = 1

var direction: Vector3 = Vector3.ZERO

@onready var collision = $CollisionShape3D
@export var vehicle_turrets: Array[Vehicle_turret] = []

@export var max_armor_points: int = 40
var armor_points: int = 40


signal shoot_recharge(charge: float, is_reloading: bool)
signal velocimeter(velocity: float)
signal got_hit(source: Vehicle_Rigid, impact_point: Vector3)
signal shoot_signal()

@export var allign_speed: float = 3

var last_building_impact: float = 0


var collision_shape: BoxShape3D = null

@export var attachment: Attachment = null

signal hits_enemy()
signal shakes(shake_time: float, intensity: float)
signal embraces_damage(damage: int)
signal gets_crushed()

@export var model: Array[MeshInstance3D] = []
var material: BaseMaterial3D = null

var tick: float = 1.0
var last_tick: float = 0.0



var move_effect: GPUParticles3D = null
var original_effect_time: float = 0.0
var current_effect_time: float = 0.0

var static_model: bool = false


var stagger_max_time: float = 5.0
var stagger_timer: float = 5.0
var staggered: bool = false

var is_destroyed: bool = false

var map_icon: Sprite3D = null
var icon_pref = preload("res://Sprites/Test/1771646306126.png")

var ingame_data:NodeInGameData = null

enum StatusEffects {NONE, BURNING, PEM}
var current_status_effect: StatusEffects = StatusEffects.NONE
var status_effect_buildup: float = 0.0
var status_effect_res: float = 100.0
var status_effect_ticks: float = 0.0
var status_effect_max_tick: int = 5
@export var status_effect_recovery: float = 5.0

var collision_lenght: float = 0.0
var collision_radius_squared: float = 0.0

var consumable: Consumable = null

var allign_tick: float = 0.01
var allign_counter: float = 0.0

var effects_manager: Effects_Manager = null

var infantry: Infantry_AI = null
signal hit_check(damage: int, point: Vector3, radius: float)

@export var animation_players: Array[AnimationPlayer] = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	if static_model:
		collision.queue_free()
		set_process(false)
		set_physics_process(false)
		return
	
	ingame_data = NodeInGameData.new(self)
	call_deferred("add_child",ingame_data)
	if ingame_data:
		gets_enabled.connect(ingame_data.activate)
		gets_disabled.connect(ingame_data.deactivate)
		#ingame_data.activate()
	
	
	#if tank_Data:
	#	tank_Data._apply_values(self)
	
	if vehicle_turrets.is_empty():
		for c in get_children():
			if c is Vehicle_turret and not vehicle_turrets.has(c):
				vehicle_turrets.append(c)
	
	for t in vehicle_turrets:
		if not is_instance_valid(t):
			continue
		t.recoil.connect(recoil.bind(true))
		#t.recoil.connect(recoil)
		t.shakes_on_shoot.connect(shakes.emit)
		t.origin = self
		await t.create_projectiles(current_team)
		
		for c in self.get_children():
			if c is Node3D:
				t.ignore.append(c as Node3D)
		
		shoot_signal.connect(t.shoot)
		t.shoot_recharge.connect(shoot_recharge.emit)
	
	
	if attachment:
		attachment.master_vehicle = self
		attachment.shakes.connect(shakes.emit)
	
	effects_manager = Effects_Manager.INSTANCE
	
	
	infantry = Infantry_AI.INSTANCE
	if infantry:
		hit_check.connect(check_infantry)
	
	
	initialize_effects()
	
	ap_percent.emit(float(armor_points)/float(max_armor_points) * 100.0)
	
	max_turn_velocity = 1.2 * turn_speed
	
	initialize_stencil()
	
	await get_tree().physics_frame
	
	
	
	if material:
		#print("ANTES: ", name, " ", material.get_instance_id())

		material = material.duplicate(true) as BaseMaterial3D
		material.stencil_outline_thickness = 0.05
		material.disable_receive_shadows = true
		
		#print("DESPUÉS: ", name, " ", material.get_instance_id())
		update_stencil(2)
	
	for c in get_children():
		
		if c is CollisionShape3D and c.shape is BoxShape3D:
			collision_shape = c.shape
			break
	boost_last_use = boost_cooldown
	
	calculate_collision_lenght()
	


func initialize_stencil() -> void:
	material = StandardMaterial3D.new()
	if not model.is_empty():
		for m in model:
			if is_instance_valid(m):
				var albedo_texture = null
				var albedo_color: Color = Color.WHITE
				var aux = m.get_active_material(0).duplicate()
				if aux is StandardMaterial3D:
					albedo_texture = aux.albedo_texture
					albedo_color = aux.albedo_color
				var override = Settings_Manager.INSTANCE.Vehicle_Material_Override.duplicate() if Settings_Manager.INSTANCE else null
				var overlay = Settings_Manager.INSTANCE.Vehicle_Material_Overlay.duplicate() if Settings_Manager.INSTANCE else null
				if override:
					if albedo_texture:
						override.albedo_texture = albedo_texture
						override.albedo_color = albedo_color
					m.material_override = override
				if overlay:
					material = overlay.duplicate()
					m.material_overlay = material
				
				

func update_stencil(stencil_mode: BaseMaterial3D.StencilMode) -> void:
	
	if not material:
		return
	if stencil_mode == material.stencil_mode:
		return
	if not model.is_empty():
		#material.stencil_mode = stencil_mode
		for m in model:
			if is_instance_valid(m):
				#print("sssss ",m," ",material.stencil_mode)
				#m.material_override = material
				#m.material_override = m.get_active_material(0).duplicate()
				if not m.material_overlay:
					continue
				var mat = m.material_overlay.stencil_mode
				if mat == stencil_mode:
					continue
				material.stencil_mode = stencil_mode
				m.material_overlay.stencil_mode = stencil_mode

func update_stencil_color(color: Color) -> void:
	if not material:
		return
	if material.stencil_color == color:
		return
	if not model.is_empty():
		material.stencil_color = color
		for m in model:
			if is_instance_valid(m):
				#print("sssss ",m," ",material.stencil_mode)
				#m.material_override = material
				#m.material_override = m.get_active_material(0).duplicate()
				var mat = m.material_overlay.stencil_color
				if mat == material.stencil_color:
					continue
				m.material_overlay.stencil_color = material.stencil_color
	ingame_data.update_color(color)


func initialize_effects() -> void:
	var damage_prefab = load("res://Prefabs/Effects/fire.tscn")
	if damage_prefab:
		damage_effect = damage_prefab.instantiate() as Fire_Effect
		add_child(damage_effect)
		damage_effect.one_shot = false
		damage_effect.emitting = false
		damage_effect.amount = 1
		damage_effect.hide()
		damage_effect.process_mode = Node.PROCESS_MODE_DISABLED
		if damage_effect.fake_light_effect:
			#damage_effect.fake_light_effect.mesh.size = Vector2.ZERO
			damage_effect.fake_light_effect.scale = Vector3.ZERO
	
	var move_trail_prefab = load("res://Prefabs/Effects/ground_trail.tscn")
	if move_trail_prefab:
		move_effect = move_trail_prefab.instantiate() as GPUParticles3D
		add_child(move_effect)
		move_effect.one_shot = false
		move_effect.show()
		move_effect.process_mode = Node.PROCESS_MODE_INHERIT
		original_effect_time = move_effect.lifetime
		velocimeter.connect(show_move_effects)
		#print("col ",collision.shape.size)
		move_effect.position -= Vector3(0,collision.shape.size.y/4,collision.shape.size.z/4)
	
	armor_points = max_armor_points
	
	ap_percent.connect(show_visual_damage)


func recoil(dir: Vector3, force: float = 1.0,rot: bool = false) -> void:
	
	if rot:
		var compensation = velocity.length_squared() / max_speed
		compensation = clampf(compensation,0.0,1.0)
		compensation = 1.0 - compensation
		if is_zero_approx(compensation):
			return
		var horizontal_dir = Vector3(dir.x, 0.0, dir.z).normalized()
		if horizontal_dir.is_zero_approx():
			return
		var rotation_axis = Vector3.UP.cross(horizontal_dir).normalized()
		var current_rotation = global_basis.get_rotation_quaternion()
		var limit = clampf(10*force*compensation,0.0,10.0)
		var recoil_rotation = Quaternion(rotation_axis, deg_to_rad(limit))
		global_basis = Basis(recoil_rotation * current_rotation)
		var push = Vector3.ZERO.move_toward(dir, friction)
		#push = Vector3(push.x, 0 ,push.z)
		velocity += push * (force / 1.5) * compensation
		return
	force = 1
	var push = Vector3.ZERO.move_toward(dir, friction)
	#push = Vector3(push.x, 0 ,push.z)
	velocity += push * force
	
	return
	var lateral_force = push.dot(transform.basis.x)
	turning_velocity += lateral_force * 0.05
	


func boost(force: float) -> void:
	var dir = direction.normalized()
	if dir == Vector3.ZERO:
		dir = global_basis.z
	var push = Vector3.ZERO.move_toward(dir, friction)
	#push = Vector3(push.x, 0 ,push.z)
	velocity += push * force
	effects_manager.fake_light_from_pool(attachment.global_position,Vector2.ONE * velocity.length() * 0.3,Color.BLUE_VIOLET)
	effects_manager.shoot_from_pool(attachment.global_position, attachment.global_rotation - Vector3(0,deg_to_rad(180),0), velocity.length() * 0.02)


func quick_boost() -> void:
	if boost_last_use < boost_cooldown:
		return
	
	var dir = direction.normalized()
	if dir == Vector3.ZERO:
		dir = global_basis.z
	var push = Vector3.ZERO.move_toward(dir, friction)
	#push = Vector3(push.x, 0 ,push.z)
	velocity += push * max_speed * boost_speed
	boost_last_use = 0.0
	if effects_manager:
		effects_manager.fake_light_from_pool(global_position, Vector2.ONE * velocity.length() * 0.2,Color.ORANGE)
		effects_manager.shoot_from_pool(global_position, global_rotation - Vector3(0,deg_to_rad(180),0), velocity.length() * 0.02)

func allign_with_floor(delta: float) -> void:
	allign_counter += delta
	if allign_counter < allign_tick:
		return
	var elapsed: float = allign_counter
	allign_counter = 0.0
	
	if not is_on_floor():
		return
	
	var normal: Vector3 = get_floor_normal()
	
	var forward: Vector3 = -global_basis.z
	forward = forward.slide(normal).normalized()
	
	if forward.is_zero_approx():
		return
	
	var right: Vector3 = forward.cross(normal).normalized()
	forward = normal.cross(right).normalized()
	
	var target_basis: Basis = Basis(right, normal, -forward)
	var current_basis: Basis = global_basis.orthonormalized()
	
	var weight: float = 1.0 - exp(-allign_speed * elapsed)
	
	global_basis = current_basis.slerp(target_basis,weight).orthonormalized()
	
	var angle_to_floor: float = rad_to_deg(acos(clampf(normal.dot(Vector3.UP),-1.0,1.0)))
	if angle_to_floor > 40.0:
		var factor: float = clampf(angle_to_floor/40.0,0.0,1.0) * 5.0
		velocity += get_gravity() * elapsed * factor * abs(velocity)

func _physics_process(delta: float) -> void:
	
	if static_model:
		return

	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if last_building_impact <= 1:
		last_building_impact += delta
	
	allign_with_floor(delta)
	
	if direction:
		velocity.x = lerpf(velocity.x, direction.x * current_speed, acceleration * delta)
		velocity.z = lerpf(velocity.z, direction.z * current_speed, acceleration * delta)
	else:
		velocity.x = lerpf(velocity.x, 0.0, friction * delta)
		velocity.z = lerpf(velocity.z, 0.0, friction * delta)
	
	velocimeter.emit(velocity.length())
	
	turning_velocity = lerpf(turning_velocity,0,friction * 5 * delta)
	rotate_y(turning_velocity)
	
	var pre_impact_vel: Vector3 = velocity
	
	move_and_slide()
	
	if infantry:
		hit_check.emit(1,global_position)
	
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		
		'''
		if collider is RigidBody3D:
			var dir = -collision.get_normal()
			var push = dir * velocity.length()
			
			collider.apply_central_force(push)
		'''
		
		var normal = collision.get_normal()
		var impact = pre_impact_vel.dot(-normal)
		
		if impact > 2.0:
			if collider is RigidBody3D:
				var push = -normal * impact
				collider.apply_central_force(push)
			
			#if collider is Building:
			if collider.has_method("calculate_impact_chunk"):
				var impact_damage = (armor_points/20.0) * impact
				collider.calculate_impact_chunk(impact_damage, self, global_position)
				if effects_manager:
					effects_manager.sparks_from_pool(global_position)
		
			
			elif (not collider is Deformable_Terrain) and collider.has_method("take_damage"):
				var impact_damage = (armor_points/20.0) * impact
				collider.take_damage(impact_damage, self, global_position)
				if effects_manager:
					effects_manager.sparks_from_pool(global_position)
				
			
		#print(last_building_impact)
		if last_building_impact < 1:
			return
		
		
		#Para seguir desgastando las estructuras si se sigue avanzando
		if collider is Building:
			collider.calculate_impact_chunk(5 ,self, global_position)
			last_building_impact = 0
			if effects_manager:
				effects_manager.failed_sparks_from_pool(global_position)

func stagger() -> void:
	staggered = true
	direction = Vector3.ZERO
	stagger_timer = 0.0

func show_move_effects(vel: float) -> void:
	if not is_on_floor():
		if move_effect.emitting:
			move_effect.emitting = false
			move_effect.hide()
			move_effect.process_mode = Node.PROCESS_MODE_DISABLED
			
		return
	if vel < 0.1:
		if move_effect.emitting:
			move_effect.emitting = false
			move_effect.hide()
			move_effect.process_mode = Node.PROCESS_MODE_DISABLED
		return
	if vel < 0.3:
		if not move_effect.one_shot:
			move_effect.one_shot = true
		return
	
	if not move_effect.emitting:
		move_effect.emitting = true
		move_effect.show()
		move_effect.process_mode = Node.PROCESS_MODE_PAUSABLE
	
	if move_effect.one_shot:
		move_effect.one_shot = false
	
	current_effect_time = ((vel/max_speed) * original_effect_time ) + 0.1
	if is_equal_approx(move_effect.lifetime, current_effect_time):
		return
	move_effect.lifetime = current_effect_time
	
	#print(vel," ",move_effect.lifetime," ",original_effect_time," ",max_speed)
	
	

func move(move: Vector2, delta: float, lateral_move: float = 0.0, plane_move: Vector3 = Vector3.ZERO) -> void:
	#rotate_y(-move.x * turn_speed * delta)
	if staggered:
		return
	
	turning_velocity = lerpf(turning_velocity, -move.x * turn_speed, turning_acceleration * delta)
	
	direction = transform.basis.z * move.y
	
	#var current_pos_2d: Vector2 = (Vector2(0,move.y).rotated(-rotation.y))
	#position += Vector3(current_pos_2d.x,0,current_pos_2d.y) * current_speed

func shoot() -> void:
	shoot_signal.emit()



func get_aim_point_3d(turret_index: int, distance: float) -> Vector3:
	return vehicle_turrets[turret_index].get_aim_point_3d(distance)
	
func get_aim_point_3d_normal(turret_index: int) -> Vector3:
	return vehicle_turrets[turret_index].aim_point_normal


func take_damage(damage: int, source: Vehicle_Rigid, impact_point: Vector3, status_effect: StatusEffects = StatusEffects.NONE) -> void:
	if armor_points < 1:
		return
	armor_points -= damage
	armor_points = clamp(armor_points,0,max_armor_points)
	
	#print("Salud ",armor_points)
	
	ap_percent.emit(float(armor_points)/float(max_armor_points) * 100.0)
	hp_changed.emit(armor_points)
	
	if status_effect != StatusEffects.NONE:
		status_buildup(damage * 10,status_effect)
	
	if armor_points <= 0:
		if source:
			source.get_score(max_armor_points * 4)
			
		#if is_player:
			#self.get_parent().get_parent().death_screen.visible = true
		deactivate() 
		return
	
	
	
	embraces_damage.emit(damage)
	got_hit.emit(source, impact_point)


func update_visual_damage_overlay() -> void:
	
	if not Settings_Manager.INSTANCE.enable_emmisions:
		return
		#overlay.emission_energy_multiplier = 10.0
	if not model.is_empty():
		for m in model:
			if is_instance_valid(m):
				if not is_instance_valid(m.material_overlay):
					continue
				#print("sssss ",m," ",material.stencil_mode)
				#m.material_override = material
				#m.material_override = m.get_active_material(0).duplicate()
				var percent = 1.0 - (float(armor_points) / float(max_armor_points))
				percent = clampf(remap(percent, 0.0, 0.7, 0.0, 1.0), 0.0, 1.0)
				#var mat = m.material.albedo_color.a
				if is_equal_approx(percent, m.material_overlay.albedo_color.a):
					continue
				m.material_overlay.albedo_color.a = percent

func take_heal(damage: int, source: Vehicle_Rigid, impact_point: Vector3) -> void:
	armor_points += damage
	armor_points = clamp(armor_points,0,max_armor_points)
	
	#print("Salud ",armor_points)
	
	ap_percent.emit(float(armor_points)/float(max_armor_points) * 100.0)
	hp_changed.emit(armor_points)
	
	
	#embraces_damage.emit(damage)
	#got_hit.emit(source, impact_point)

func get_ap_percent() -> float:
	return (float(armor_points)/float(max_armor_points) * 100.0)

func show_visual_damage(ap: float) -> void:
	update_visual_damage_overlay()
	if not damage_effect:
		return
	if ap >= 50.0:
		if damage_effect.emitting:
			damage_effect.emitting = false
			damage_effect.hide()
			damage_effect.process_mode = Node.PROCESS_MODE_DISABLED
	if ap <= 50.0:
		if not damage_effect.emitting:
			damage_effect.emitting = true
			damage_effect.show()
			damage_effect.process_mode = Node.PROCESS_MODE_PAUSABLE
			damage_effect.set_process(false)
		
		var particles_ammount:float = remap(ap, 50.0, 10.0, 1.0, 10)
		var final_particles: int = clampi(roundi(particles_ammount),1,10)
		#print("OLAAAAAA ",final_particles)
		if damage_effect.amount != final_particles:
			damage_effect.amount = final_particles

func activate() -> void:
	visible = true
	
	_switch_collision(true)
	
	gets_enabled.emit()
	hp_changed.emit(armor_points)
	score_changed.emit(score)

func deactivate() -> void:
	visible = false
	
	
	for t in vehicle_turrets:
		for w in t.turret_barrel:
			if is_instance_valid(w) and w.heat_effect:
				w.heat_effect.one_shot = true
	
	_switch_collision(false)
	
	if collision_lenght <= 0.0:
		calculate_collision_lenght()
	
	var scale: float = collision_lenght * 5
	var wave_scale: float = collision_lenght
	
	if effects_manager:
		effects_manager.explosion_from_pool(global_position, scale, wave_scale)
	
	gets_disabled.emit()
	

func calculate_collision_lenght() -> void:
	collision_lenght = 0.0
	
	for c in get_children():
		if c is CollisionShape3D and c.shape is BoxShape3D:
			collision_lenght += c.shape.size.length()
			if ingame_data and ingame_data.collision_lenght != collision_lenght:
				ingame_data.collision_lenght = collision_lenght
	collision_radius_squared = (collision_lenght * collision_lenght) / 2.0
	

func use_attachment(objective: Vector3 = get_aim_point_3d(0,100), node: Node3D = null) -> void:
	if attachment:
		attachment.set_objective(objective, node)
		attachment._use_attachment()

func get_score(score: int) -> void:
	self.score += score
	score_changed.emit(self.score)

func send_hit_signal() -> void:
	hits_enemy.emit()

func shake_vehicle(shake_time: float) -> void:
	shakes.emit(shake_time)

func _process(delta: float) -> void:
	
	if static_model:
		return
	
	last_tick += delta
	if last_tick > tick:
		update_stencil(2)
		last_tick = 0
	
	if status_effect_buildup > 0.0:
		status_effect_buildup -= status_effect_recovery * delta
		if status_effect_buildup < 0.0:
			status_effect_buildup = 0.0
		#print("BUILDUP ",status_effect_buildup)
	
	if current_status_effect != StatusEffects.NONE and status_effect_ticks < 1:
		status_effect_ticks += delta
		
		if status_effect_max_tick < 1:
			current_status_effect = StatusEffects.NONE
		
		if status_effect_ticks > 1:
			status_effect_ticks = 0.0
			status_effect_max_tick -= 1
			exec_status_effect()
	
	if stagger_timer < stagger_max_time:
		stagger_timer += delta
		if stagger_timer >= stagger_max_time:
			staggered = false
			status_effect_max_tick = 0.0
	
	if boost_last_use < boost_cooldown:
		boost_last_use += delta

func _switch_collision(b: bool) -> void:
	if b:
		process_mode = Node.PROCESS_MODE_INHERIT
	else:
		process_mode = Node.PROCESS_MODE_DISABLED
	
	is_destroyed = b
	static_model = b
	set_deferred("monitoring", b)
	set_deferred("monitorable", b)



func create_map_icon() -> Sprite3D:
	if static_model:
		return null
	if map_icon:
		return map_icon
	map_icon = Sprite3D.new()
	map_icon.texture = icon_pref
	
	call_deferred("add_child",map_icon)
	map_icon.call_deferred("set_rotation",Vector3(deg_to_rad(90),0,0))
	if collision_shape:
		map_icon.scale *= collision_shape.size.length()
	map_icon.no_depth_test = true
	map_icon.render_priority = 98
	map_icon.layers = 1 << 19
	return map_icon

func special_action() -> bool:
	pass
	return false

func status_buildup(value: float, status: StatusEffects) -> void:
	status_effect_buildup += value
	status_effect_buildup = clampf(status_effect_buildup,0.0,status_effect_res)
	#print("BUILDUP ",status," ",status_effect_buildup)
	if status_effect_buildup >= status_effect_res:
		current_status_effect = status
		status_effect_max_tick = 5
		status_effect_buildup = 0.0
		exec_status_effect()

func exec_status_effect() -> void:
	if current_status_effect == StatusEffects.NONE:
		return
	
	match current_status_effect:
		StatusEffects.BURNING:
			take_damage(max_armor_points * 0.10,self,global_position)
			if effects_manager:
				effects_manager.fire_from_pool(global_position,collision_shape.size)
			#print("ME QUEMO")
		StatusEffects.PEM:
			if effects_manager:
				if collision_lenght <= 0.0:
					calculate_collision_lenght()
				effects_manager.explo_wave_from_pool(global_position,collision_lenght * 1.2,collision_lenght * 1.2,Color.SKY_BLUE)
			#print("AY ME PARO")
			if not staggered:
				stagger()
				status_effect_max_tick = 999.0
		_:
			return

func use_consumable() -> void:
	if not consumable:
		return
	consumable.use_consumable()


func check_infantry(damage: int, point: Vector3, radius: float = collision_radius_squared) -> void:
	if is_instance_valid(infantry):
		#print("PENE ",radius," ",collision_lenght)
		infantry.take_damage(damage, point, radius)
