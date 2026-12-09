extends Vehicle_Rigid
class_name Drone_Rigid

@export var distance_to_ground: float = 3.0
var corr = 0

@export var is_kamikaze: bool = false
var is_armed: bool = false
var detonated: bool = false
@export var blast_rad: float = 3.0
@export var blast_damage: int = 20

signal explodes(pos: Vector3, blast_rad: float, blast_damage: float)

var objective: Vector3 = Vector3.ZERO


func _physics_process(delta: float) -> void:
	
	#print(check_distance_from_ground())
	
	if is_kamikaze and is_armed and not detonated:
		kamikaze_move(delta)
		if check_distance_from_ground() < 1.0:
			print("Boom")
			detonate()
		return
	
	check_distance_from_ground()
	
	#velocity.y += corr * delta
	#global_position.y = distance_to_ground
	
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
	
	#print(global_position.y)
	if not staggered:
		if not is_equal_approx(global_position.y , distance_to_ground):
			#global_position.y = lerpf(global_position.y,distance_to_ground,delta * 3.0)
			
			#print(delta)
			global_position.y = lerpf(global_position.y, distance_to_ground, delta * 3.0)
			
			velocity.y = minf(velocity.y, 0.0)
			velocity.y = 0.0
			
			#print(" ",global_position.y," ",distance_to_ground," ",lerpf(global_position.y,distance_to_ground,delta * 3.0))
			#print(global_position.y)
	else:
		if not is_on_floor():
			velocity += get_gravity() * delta
	
	move_and_slide()
	
	#print("AAAAAAAAAAAAAAAAAA ",is_kamikaze,is_armed,not detonated)
	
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
		
		#if impact < 2.0 and turning_velocity != 0:
		#print(impact, " ",turning_velocity * 50.0)
		impact += abs(turning_velocity * 50.0)
		#print(impact)
		
		if impact > 2.0:
			#print("CHI")
			
			if collider is RigidBody3D:
				var push = -normal * impact
				collider.apply_central_force(push)
			
			#if collider is Building:
			if collider.has_method("calculate_impact_chunk"):
				var impact_damage = (armor_points/20.0) * impact
				collider.calculate_impact_chunk(impact_damage, self, global_position)
		
			
			elif collider.has_method("take_damage"):
				var impact_damage = (armor_points/20.0) * impact
				collider.take_damage(impact_damage, self, global_position)
			
		#print(last_building_impact)
		if last_building_impact < 1:
			return
		
		#Para seguir desgastando las estructuras si se sigue avanzando
		if collider is Building:
			collider.calculate_impact_chunk(5 ,self, global_position)
			last_building_impact = 0


func move(move: Vector2, delta: float, lateral_move: float = 0.0, plane_move: Vector3 = Vector3.ZERO) -> void:
	#rotate_y(-move.x * turn_speed * delta)
	if staggered:
		return
	
	turning_velocity = lerpf(turning_velocity, -move.x * turn_speed, turning_acceleration * delta)
	
	direction = transform.basis.z * move.y
	
	var speed = clampf(velocity.dot(global_basis.z) / current_speed,-1.0,1.0)
	
	if abs(speed) < 0.8:
		speed = 0.0
	
	#print(direction, " ",transform.basis.z," ",direction.z - transform.basis.z.z)
	var target = deg_to_rad(25.0 * speed)
	model[0].rotation.x = lerp_angle(model[0].rotation.x,target,delta)
	#rotation.z = lerp_angle(rotation.z,rotation.z + deg_to_rad(25.0 * direction.x - transform.basis.z.y),1.0 * delta * allign_speed)
	model[0].rotation.x = clampf(model[0].rotation.x,-deg_to_rad(25.0),deg_to_rad(25.0))
	
	#var current_pos_2d: Vector2 = (Vector2(0,move.y).rotated(-rotation.y))
	#position += Vector3(current_pos_2d.x,0,current_pos_2d.y) * current_speed




func set_distance_to_ground(dis: float, delta: float) -> void:
	pass
	#distance_to_ground += dis * delta
	#print(distance_to_ground)

func check_distance_from_ground() -> float:
	var space = get_world_3d().direct_space_state
	var raycast = PhysicsRayQueryParameters3D.create(global_position, Vector3(global_position.y,-global_position.y*100,global_position.z))
	
	raycast.collide_with_bodies = true
	var res = space.intersect_ray(raycast)
	var correction: float = 0.0
	if res:
		correction = global_position.distance_to(res.position)
	
	if correction > distance_to_ground:
		#print("Abajo")
		corr = -1
	if correction < distance_to_ground:
		#print("Arriba")
		corr = 1
	#print(correction)
	return correction


func detonate() -> void:
	if not is_kamikaze:
		return
		
	if detonated:
		return
	
	
	
	take_damage(999,self,global_position)
	
	detonated = true
	
	
	explodes.emit(global_position,blast_rad,blast_damage)
	
	
	if effects_manager:
		effects_manager.explosion_3d_from_pool(global_position,blast_rad)
	
	
	
	var explosion = SphereShape3D.new()
	explosion.radius = blast_rad
	
	var query = PhysicsShapeQueryParameters3D.new()
	query.collision_mask = 1
	query.shape = explosion
	query.transform = Transform3D(Basis(), global_position)
	query.collision_mask = 1
	query.collide_with_areas = false
	query.collide_with_bodies = true
	
	query.exclude = [self.get_rid()] 
	
	hit_check.emit(blast_damage, query.transform.origin, blast_rad * blast_rad)
	
	
	#query.exclude = [self.get_rid()] 
	
	var space = get_world_3d().direct_space_state
	
	var targets = space.intersect_shape(query)
	
	var hitted_enemies = []
	
	var ray_origin = global_position + Vector3(0.0, 0.5, 0.0)
	
	for t in targets:
		var current_collider = t.collider
		
		if current_collider and not hitted_enemies.has(current_collider):
			
			#print("boom ",current_collider)
			
			if current_collider.has_method("take_explosion") or current_collider.has_method("detonate"):
				#current_collider.take_explosion(blast_blast_damage, origin, global_position, blast_rad)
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
						#current_collider.take_damage(blast_blast_damage, origin, global_position)
				
	for t in hitted_enemies:
		#Effects_Manager.INSTANCE.sparks_from_pool(t.global_position)
		
			
		#print("SEXOOO ",t)
		#print("olaaaa ",t," | ",hits_enemy.is_connected(origin.send_hit_signal))
		if t.has_method("take_explosion"):
			t.call_deferred("take_explosion", blast_damage, null, global_position, blast_rad)
			
			#print(t)
			#continue
	
		if t.has_method("take_damage"):
			t.call_deferred("take_damage", blast_damage, null, global_position)
			
		if t.has_method("recoil"):
			#print(t)
			t.shakes.emit(0.4,0.6)
			t.call_deferred("recoil",global_position.direction_to(t.global_position),blast_rad * blast_damage)
		
			
		if t.has_method("detonate"):
			t.call_deferred("detonate")
			continue
	deactivate()


'''
func detonate() -> void:
	if not is_kamikaze:
		return
	
	if detonated:
		return
	
	take_damage(999,self,global_position)
	
	detonated = true
	
	
	explodes.emit(global_position,blast_rad,blast_damage)
	
	if effects_manager:
		effects_manager.explosion_from_pool(global_position,blast_rad)
	
	var explosion = SphereShape3D.new()
	explosion.radius = blast_rad
	
	var query = PhysicsShapeQueryParameters3D.new()
	query.shape = explosion
	query.transform = Transform3D(Basis(), global_position)
	query.collision_mask = 1
	query.collide_with_areas = false
	query.collide_with_bodies = true
	
	
	hit_check.emit(blast_damage, query.transform.origin, blast_rad)
	
	
	query.exclude = [self.get_rid()] 
	
	var space = get_world_3d().direct_space_state
	
	var targets = space.intersect_shape(query, 32)
	
	var hitted_enemies = []
	
	var ray_origin = global_position + Vector3(0.0, 0.5, 0.0)
	
	for t in targets:
		var current_collider = t.collider
		
		if current_collider and not hitted_enemies.has(current_collider):
			
			
			if current_collider.has_method("take_explosion") or current_collider.has_method("detonate"):
				#current_collider.take_explosion(blast_damage, origin, global_position, blast_rad)
				hitted_enemies.append(current_collider)
				continue
			
			if current_collider.has_method("take_damage"):
				
				
				var target_center = current_collider.global_position + Vector3(0.0, 0.5, 0.0)
				var raycast = PhysicsRayQueryParameters3D.create(ray_origin, target_center)
				
				raycast.exclude = [self.get_rid()]
				
				for h in hitted_enemies:
					raycast.exclude.append(h)
				
				raycast.collide_with_areas = true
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
		if t.has_method("take_explosion"):
			t.call_deferred("take_explosion", blast_damage, self, global_position, blast_rad)
			continue
			
		if t.has_method("detonate"):
			t.call_deferred("detonate")
			continue
	
		if t.has_method("take_damage"):
			t.call_deferred("take_damage", blast_damage, self, global_position)
		
		if t.has_method("recoil"):
			#print(t)
			t.shakes.emit(0.5,0.8)
			t.call_deferred("recoil",global_position.direction_to(t.global_position),blast_rad)
	deactivate()
'''

func kamikaze_move(delta: float) -> void:
	var target_direction = global_position.direction_to(objective)
	
	if global_position.distance_to(objective) < 1.0:
		take_damage(999,self,global_position)
		detonate()
		return
	
	if target_direction == Vector3.ZERO:
		return

	var current_forward = global_basis.z.normalized()

		
	var corrected_direction = current_forward.slerp(target_direction,clamp(4 * delta, 0.0, 1.0)).normalized()

	look_at(global_position - corrected_direction, Vector3.UP)
	#print(current_forward.angle_to(target_direction))
	
	
	global_position += global_basis.z * current_speed * 4 * delta



func allign_with_floor(delta: float) -> void:
	if staggered:
		return
	
	var normal: Vector3 = Vector3.UP
	
	if is_on_floor():
		normal = get_floor_normal()
	var current_transform = global_transform
	var current_right = current_transform.basis.x
	var forward = current_right.cross(normal).normalized()
	var right = normal.cross(forward).normalized()
	var target_basis = Basis(right,normal,forward)
	var new_basis = current_transform.basis.slerp(target_basis, allign_speed * delta)
	global_transform.basis = new_basis.orthonormalized()
