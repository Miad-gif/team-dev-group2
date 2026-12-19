extends CharacterBody3D

const SPEED = 6.0
const JUMP_VELOCITY = 5.0
const MOUSE_SENS = 0.003

var hp = 100
var armor = 0
var ammo = 6
var max_ammo = 6
var reserve = 12
var kills = 0
var dead = false
var gun_damage = 8
var sword_damage = 10
var gun_cd = 0.0
var sword_cd = 0.0

@onready var head: Node3D = $Head
@onready var ray: RayCast3D = $Head/RayCast3D
@onready var melee: Area3D = $Head/MeleeArea
@onready var hud: Label = $"../HUD/Label"

func _ready():
	add_to_group("player")
	ray.add_exception(self)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	update_hud()

func _unhandled_input(event):
	if dead:
		if event is InputEventKey and event.pressed and (event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER):
			get_tree().reload_current_scene()
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * MOUSE_SENS)
		head.rotate_x(-event.relative.y * MOUSE_SENS)
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-80), deg_to_rad(80))
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif event.keycode == KEY_R:
			reload()
	if event is InputEventMouseButton and event.pressed:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		elif event.button_index == MOUSE_BUTTON_LEFT:
			shoot()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			slash()

func _physics_process(delta):
	if dead:
		return
	gun_cd -= delta
	sword_cd -= delta
	if not is_on_floor():
		velocity += get_gravity() * delta
	if Input.is_physical_key_pressed(KEY_SPACE) and is_on_floor():
		velocity.y = JUMP_VELOCITY
	var input_dir = Vector2(
		float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	velocity.x = direction.x * SPEED
	velocity.z = direction.z * SPEED
	move_and_slide()

func shoot():
	if gun_cd > 0 or ammo <= 0:
		return
	ammo -= 1
	gun_cd = 0.3
	ray.force_raycast_update()
	if ray.is_colliding():
		var c = ray.get_collider()
		if c and c.is_in_group("enemy"):
			c.take_damage(gun_damage)
	update_hud()

func slash():
	if sword_cd > 0:
		return
	sword_cd = 0.6
	for b in melee.get_overlapping_bodies():
		if b.is_in_group("enemy"):
			b.take_damage(sword_damage)

func reload():
	var need = max_ammo - ammo
	var take = min(need, reserve)
	ammo += take
	reserve -= take
	update_hud()

func add_kill():
	kills += 1
	update_hud()

func collect(kind):
	if kind == "chest":
		kind = ["health", "ammo", "armor"].pick_random()
	if kind == "health":
		hp = min(hp + 25, 100)
	elif kind == "ammo":
		reserve += 12
	elif kind == "armor":
		armor = min(armor + 30, 100)
	update_hud()

func take_damage(amount):
	if dead:
		return
	if armor > 0:
		var absorbed = min(armor, amount)
		armor -= absorbed
		amount -= absorbed
	hp -= amount
	if hp <= 0:
		hp = 0
		die()
	update_hud()

func die():
	dead = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hud.text = "YOU DIED\nKills: %d\nPress Enter to play again" % kills

func update_hud():
	if dead:
		hud.text = "YOU DIED\nKills: %d\nPress Enter to play again" % kills
		return
	hud.text = "HP %d    Armor %d    Kills %d\nAmmo %d/%d (reserve %d)\nLeft click: gun   Right click: katana   R: reload" % [hp, armor, kills, ammo, max_ammo, reserve]
