extends CharacterBody3D
## Người chơi góc nhìn thứ nhất: mắt cao 1,68 m, tự bước lên bậc tới 0,32 m.

const MAT: float = 1.68
const CAO: float = 1.76
const BK: float = 0.24
const BAC: float = 0.32
var cam: Camera3D
var nhay_chuot: float = 0.0022
var nhay_doc: float = 1.0          ## tỉ lệ nhìn dọc, âm = đảo chiều
var muot: bool = false
var _du: Vector2 = Vector2.ZERO


func _ready() -> void:
	var c: CollisionShape3D = CollisionShape3D.new()
	var s: CapsuleShape3D = CapsuleShape3D.new()
	s.radius = BK
	s.height = CAO
	c.shape = s
	c.position.y = CAO / 2.0
	add_child(c)
	cam = Camera3D.new()
	cam.position.y = MAT
	cam.fov = 70.0
	cam.near = 0.04
	cam.far = 400.0
	add_child(cam)
	cam.make_current()
	floor_max_angle = deg_to_rad(48.0)
	floor_snap_length = 0.3


func dat(p: Vector3, nhin: Vector3) -> void:
	global_position = p + Vector3(0, 0.03, 0)
	velocity = Vector3.ZERO
	var d: Vector3 = nhin - p
	rotation.y = atan2(-d.x, -d.z)
	cam.rotation.x = -0.06


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif ev is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if muot:
			_du += ev.screen_relative
		else:
			_quay(ev.screen_relative)


func _quay(d: Vector2) -> void:
	rotation.y -= d.x * nhay_chuot
	cam.rotation.x = clampf(cam.rotation.x - d.y * nhay_chuot * nhay_doc, -1.45, 1.45)


func _process(dt: float) -> void:
	if _du != Vector2.ZERO:
		var d: Vector2 = _du * (1.0 - exp(-28.0 * dt)) if muot else _du
		_du -= d
		_quay(d)
		if _du.length() < 0.05:
			_du = Vector2.ZERO


func _huong() -> Vector3:
	var x: float = float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
	var z: float = float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
	return (transform.basis * Vector3(x, 0, z)).normalized()


func _physics_process(dt: float) -> void:
	di(_huong(), 4.4 if Input.is_physical_key_pressed(KEY_SHIFT) else 2.2, dt)


func di(h: Vector3, toc: float, dt: float) -> void:
	var v: Vector3 = Vector3(velocity.x, 0, velocity.z).move_toward(h * toc, 18.0 * dt)
	velocity = Vector3(v.x, velocity.y - 14.0 * dt if not is_on_floor() else -0.5, v.z)
	if is_on_floor() and h != Vector3.ZERO:
		_len_bac(Vector3(velocity.x, 0, velocity.z) * dt)
	move_and_slide()


func _len_bac(m: Vector3) -> void:
	var t: Transform3D = global_transform
	if not test_move(t, m):
		return
	t.origin.y += BAC
	if test_move(global_transform, Vector3(0, BAC, 0)):
		return
	var xa: Vector3 = m.normalized() * maxf(m.length(), 0.06)
	if test_move(t, xa):
		return
	t.origin += xa
	var kq: KinematicCollision3D = KinematicCollision3D.new()
	if test_move(t, Vector3(0, -BAC - 0.02, 0), kq) and kq.get_normal().y > 0.7:
		global_position = t.origin + kq.get_travel() + Vector3(0, 0.005, 0)
