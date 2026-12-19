extends Node3D

const ENEMY_SCENE = preload("res://enemy.tscn")
const MAX_ENEMIES = 6
const SPAWN_EVERY = 4.0

var timer = 0.0
@onready var player = $Player

func _ready():
	randomize()
	for i in range(6):
		spawn_pickup(random_point(10, 40), "chest")

func random_point(min_d, max_d) -> Vector3:
	var angle = randf() * TAU
	var d = randf_range(min_d, max_d)
	return Vector3(cos(angle) * d, 0, sin(angle) * d)

func _process(delta):
	timer -= delta
	if timer <= 0:
		timer = SPAWN_EVERY
		if get_tree().get_nodes_in_group("enemy").size() < MAX_ENEMIES:
			var e = ENEMY_SCENE.instantiate()
			add_child(e)
			var pos = player.global_position + random_point(15, 25)
			pos.x = clamp(pos.x, -45, 45)
			pos.z = clamp(pos.z, -45, 45)
			pos.y = 0
			e.global_position = pos

func pickup_color(kind) -> Color:
	if kind == "chest":
		return Color(1.0, 0.8, 0.1)
	if kind == "health":
		return Color(1.0, 0.3, 0.5)
	if kind == "ammo":
		return Color(0.3, 0.6, 1.0)
	return Color(0.6, 0.7, 0.8)

func spawn_pickup(pos: Vector3, kind: String):
	var area = Area3D.new()
	add_child(area)
	area.global_position = pos + Vector3(0, 0.5, 0)
	var shape = CollisionShape3D.new()
	var box = BoxShape3D.new()
	box.size = Vector3(1.2, 1.2, 1.2)
	shape.shape = box
	area.add_child(shape)
	var mi = MeshInstance3D.new()
	var bm = BoxMesh.new()
	bm.size = Vector3(0.6, 0.6, 0.6)
	var mat = StandardMaterial3D.new()
	mat.albedo_color = pickup_color(kind)
	bm.material = mat
	mi.mesh = bm
	area.add_child(mi)
	area.body_entered.connect(_on_pickup.bind(area, kind))

func _on_pickup(body, area, kind):
	if body.is_in_group("player"):
		body.collect(kind)
		area.queue_free()
