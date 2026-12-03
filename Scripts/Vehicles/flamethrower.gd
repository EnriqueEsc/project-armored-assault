extends Projectile
class_name Flamethrower

@onready var collision: CollisionShape3D = $CollisionShape3D
@export var lifetime: float = 1.0
var life_timer: float = 1.0

#var origin_point: Vector3 = Vector3.ZERO
var end_point: Vector3 = Vector3.ZERO
var middle_point: Vector3 = Vector3.ZERO

var original_proj_size: float = 0.0
var original_proj_width: float = 0.0
var original_fake_light_width: float = 0.4
var original_fake_light_size: float = 0.8

var aux_ignore: Array[RID] = []

var query_size: Vector2 = Vector2.ZERO
var next_pos: Vector3 = Vector3.ZERO

func _additional_setup() -> void:
	#proy = proy.duplicate()
	
	proy.mesh = proy.mesh.duplicate()
	
	original_proj_size = proy.scale.z
	original_proj_width = proy.scale.x
	
	query.shape = query.shape.duplicate()
	query_size = Vector2(query.shape.height,query.shape.radius)
	
	# vvv Esto se arregla poniendo el fake light como recurso local a su escena
	#original_fake_light_size = fake_light.mesh.size.y
	
	life_timer = lifetime
	
	range = sqrt(range)
	original_range = range
	
	if is_instance_valid(self):
		pass
		#aux_ignore.append(self.get_rid())
	if is_instance_valid(origin):
		aux_ignore.append(origin.get_rid())
	#if is_instance_valid(fixated_ignore):
	#	raycast.exclude.append(fixated_ignore)
	for i in fixated_ignore:
		if is_instance_valid(i):
			var rid_i = i.get_rid() if i.has_method("get_rid") else i
			aux_ignore.append(rid_i)
	for i in ignore:
		if is_instance_valid(i):
			var rid_i = i.get_rid() if i.has_method("get_rid") else i
			aux_ignore.append(rid_i)
	
	var mat = proy.material_override as StandardMaterial3D
	if mat and fake_light:
		fake_light.set_instance_shader_parameter("light_color",mat.emission)
	if mat:
		mat.disable_receive_shadows = true
		proy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#return
	if visible:
		life_timer += delta
		tick += delta
		if tick < 0.01:
			return
		tick = 0.0
		stretch()
		move(delta)
		
		if life_timer >= lifetime:
			deactivate()

func _additional_shoot_process() -> void:
	stretch()

func shoot(pos: Vector3, rot: Vector2, pot: bool = false, mult: float = 2.0) -> void:
	activate()
	
	tick = 0.0
	life_timer = 0.0
	
	proy.scale = Vector3(original_proj_width,original_fake_light_width,original_fake_light_size)
	fake_light.mesh.size = Vector2(original_fake_light_width,original_fake_light_size)
	
	if pot:
		power_multiplier = mult
		change_material_color(Color.BLUE)
	else:
		power_multiplier = 1.0
	
	life_timer = 0.0
	
	var overlay = proy.material_overlay
	if overlay and proy.material_overlay.stencil_color != stencil_color:
		proy.material_overlay.stencil_color = stencil_color
		
	current_pos = pos
	position = current_pos
	rotation.y = rot.y
	rotation.x = rot.x
	direction = Vector3(1,0,0)
	
	origin_point = global_position
	end_point = origin_point + (global_basis.z * range)
	
	#line.points = [Tank_camera.INSTANCE.unproject_position(origin_point), Tank_camera.INSTANCE.unproject_position(end_point)]
	
	
	shoot_laser()
	
	_additional_shoot_process()
	
	if slugs.is_empty():
		return
		
	for s in slugs:
		#s.ignore = (fixated_ignore.duplicate())
		#s.ignore.append_array(ignore)
		
		s.shoot(origin_point,Vector2(rotation.x + deg_to_rad(randf_range(vertical_disp.x,vertical_disp.y)),rotation.y + deg_to_rad(randf_range(horizontal_disp.x,horizontal_disp.y))))


func shoot_laser() -> void:
	var space = get_world_3d().direct_space_state
	var raycast = PhysicsRayQueryParameters3D.create(origin_point, end_point)
				
	raycast.exclude = []
	
	var aux: Array[RID] = aux_ignore
	#aux.append_array(ignore)
	#raycast.exclude = [self.get_rid(), origin.get_rid()]
	raycast.exclude = aux
				
	#raycast.collide_with_areas = true
	raycast.collide_with_areas = false
	raycast.collide_with_bodies = true
				
	#raycast.hit_from_inside = true 
				
	var res = space.intersect_ray(raycast)
	
	
	if res.is_empty():
		stretch()
		return
	
	var body = res.collider
	
	end_point = res.position
	
	'''
	if body == origin:
		return
	
	if ignore.has(body):
		return
	'''
	
	stretch()
	
	#print(body)
	

func stretch() -> void:
	var factor: float = (life_timer/lifetime) + 0.1
	#var factor: float = clampf((life_timer/lifetime),0.0,1.0) + 0.1
	var dist = (4.5 * factor)
	middle_point = lerp(origin_point,end_point,0.5)
	#print("DIST ",dist," ",middle_point," ",origin_point," ",end_point)
	
	
	var width: float = (dist / 2.0)
	#global_position = middle_point
	
	query.shape.radius = query_size.y * width
	query.shape.height = query_size.x * dist
	#caster.shape.height = dist
	#collision.shape.size.z = dist
	#width *= original_proj_width
	proy.scale.z = original_proj_size * dist
	proy.scale.x = dist * 2.0 * original_proj_width
	proy.scale.y = dist * 2.0 * original_proj_width
	
	#print("SCALE ",proy.scale, " ",factor," ",dist)
	
	fake_light.mesh.size.x = dist * 2.0 * original_fake_light_width
	fake_light.mesh.size.y = original_fake_light_size * dist

func _on_body_entered(body):
	#print(body.collider.get_parent.name)
	
	#print(body == origin)
	
	if body == origin:
		return
	
	if ignore.has(body):
		return
	
	if body is Flamethrower or body is Building_Base:
		return
	#print(body)
	
	if body is Building or body is Building_Chunk:
		deactivate()
		return
	
	if body is Vehicle_Rigid or body is Emplacement:
		hits_enemy.emit()
	
	
	if body.has_method("take_fire"):
		body.take_fire(damage * power_multiplier * 10, global_position, blast_rad)
		deactivate()
		return
	elif body.has_method("take_damage"):
		#direction = Vector3.ZERO
		#origin.projectile_to_pool(self)
		body.take_damage(damage * power_multiplier, origin, global_position, status_effect)
		#origin.get_score(damage)
	elif body.has_method("detonate"):
		#direction = Vector3.ZERO
		body.detonate()
	else:
		#direction = Vector3.ZERO
		if is_explosive:
			detonate()
		else:
			deactivate()
		return
	
	#direction = Vector3.ZERO
	if is_explosive:
		detonate()




func detonate() -> void:
	if detonated:
		return
	
	detonated = true
	
	if not is_explosive:
		return
	
	
	if effects_manager:
		effects_manager.explosion_from_pool(end_point,blast_rad)
	
	explodes.emit(end_point,blast_rad,blast_damage * power_multiplier)
	
	
	var explosion = SphereShape3D.new()
	explosion.radius = blast_rad
	
	var query = PhysicsShapeQueryParameters3D.new()
	query.shape = explosion
	query.transform = Transform3D(Basis(), global_position)
	query.collision_mask = 1
	query.collide_with_areas = false
	query.collide_with_bodies = true
	
	#query.exclude = [self.get_rid()] 
	
	var space = get_world_3d().direct_space_state
	
	var targets = space.intersect_shape(query,blast_det_max_entities)
	
	var hitted_enemies = []
	
	var ray_origin = global_position + Vector3(0.0, 0.5, 0.0)
	
	for t in targets:
		var current_collider = t.collider
		
		if current_collider and not hitted_enemies.has(current_collider):
			
			#print("boom ",current_collider)
			
			if current_collider.has_method("take_explosion") or current_collider.has_method("detonate"):
				#current_collider.take_explosion(blast_damage, origin, global_position, blast_rad)
				hitted_enemies.append(current_collider)
				continue
			
			if current_collider.has_method("take_damage"):
				
				var target_center = current_collider.global_position + Vector3(0.0, 0.5, 0.0)
				var raycast = PhysicsRayQueryParameters3D.create(ray_origin, target_center)
				
				#raycast.exclude = [self.get_rid()]
				
				for h in hitted_enemies:
					raycast.exclude.append(h)
				
				#raycast.collide_with_areas = true
				raycast.collide_with_areas = false
				raycast.collide_with_bodies = true
				
				raycast.hit_from_inside = true 
				
				var res = space.intersect_ray(raycast)
				
				
				if res and res.collider == current_collider:
					Effects_Manager.INSTANCE.sparks_from_pool(res.position)
					hitted_enemies.append(current_collider)
					#print(current_collider)
					if current_collider.has_method("take_damage"):
						pass
						#current_collider.take_damage(blast_damage, origin, global_position)
				
	for t in hitted_enemies:
		#Effects_Manager.INSTANCE.sparks_from_pool(t.global_position)
		
		if (t is Vehicle_Rigid and t != origin) or t is Emplacement:
			hits_enemy.emit()
			
		
		#print("olaaaa ",t," | ",hits_enemy.is_connected(origin.send_hit_signal))
		if t.has_method("take_explosion"):
			t.call_deferred("take_explosion", blast_damage * power_multiplier, origin, end_point, blast_rad)
			
			print(t)
			continue
	
		if t.has_method("take_damage"):
			t.call_deferred("take_damage", blast_damage * power_multiplier, origin, end_point, status_effect)
			
		if t.has_method("recoil"):
			#print(t)
			t.shakes.emit(0.4,0.6)
			t.call_deferred("recoil",global_position.direction_to(end_point),blast_rad * blast_damage)
		
			
		if t.has_method("detonate"):
			t.call_deferred("detonate")
			continue
	#deactivate()

func move(delta: float) -> void:
	if direction == Vector3.ZERO:
		return
	
	if origin_point.distance_squared_to(global_position) > range:
		deactivate()
		return
	
	#var current_pos_2d: Vector2 = (Vector2(0,1).rotated(-rotation.y))
	#var dist: float = speed * delta
	var mov: Vector3 = global_basis.z * (speed * delta)
	next_pos = global_position + mov
	
	
	query.transform = global_transform * shape_transform
	query.transform.origin = next_pos
	var space_state = get_world_3d().direct_space_state
	
	
	var hits = space_state.intersect_shape(query,20)
	
	if not hits.is_empty():
		for i in range(hits.size()):
			var col = hits[i].collider
			if is_instance_valid(col):
				body_entered.emit(col)
	
	'''
	caster.target_position = Vector3(0,0,dist)
	caster.force_shapecast_update()
	
	if caster.is_colliding():
		for i in range(caster.get_collision_count()):
			var col = caster.get_collider(i)
			if is_instance_valid(col):
				body_entered.emit(col)
	'''
	
	global_position = next_pos
