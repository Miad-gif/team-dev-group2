extends CharacterBody3D

const SPEED = 3.0
var hp = 40
var attack_cd = 0.0
var dead = false
var player: Node3D

func _ready():
	add_to_group("enemy")
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta
	if player != null and not player.dead:
		var dir = player.global_position - global_position
		dir.y = 0
		var dist = dir.length()
		if dist > 1.8:
			dir = dir.normalized()
			velocity.x = dir.x * SPEED
			velocity.z = dir.z * SPEED
		else:
			velocity.x = 0
			velocity.z = 0
			attack_cd -= delta
			if attack_cd <= 0:
				attack_cd = 1.0
				player.take_damage(5)
	else:
		velocity.x = 0
		velocity.z = 0
	move_and_slide()

func take_damage(amount):
	if dead:
		return
	hp -= amount
	if hp <= 0:
		die()

func die():
	dead = true
	if player != null:
		player.add_kill()
	var main = get_tree().current_scene
	if randf() < 0.35 and main.has_method("spawn_pickup"):
		main.spawn_pickup(global_position, ["health", "ammo", "armor"].pick_random())
	var p = CPUParticles3D.new()
	main.add_child(p)
	p.global_position = global_position + Vector3(0, 1, 0)
	p.amount = 30
	p.lifetime = 1.2
	p.one_shot = true
	p.explosiveness = 0.9
	p.direction = Vector3.UP
	p.spread = 40
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 3.0
	p.gravity = Vector3(0, 0.5, 0)
	var sphere = SphereMesh.new()
	sphere.radius = 0.25
	sphere.height = 0.5
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.05, 0.05, 0.05)
	sphere.material = mat
	p.mesh = sphere
	p.emitting = true
	main.get_tree().create_timer(2.0).timeout.connect(p.queue_free)
	queue_free()
