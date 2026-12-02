extends Node3D
## Gương phẳng phản chiếu thật: một camera phụ đặt ở vị trí đối xứng của mắt người chơi qua mặt gương,
## chiếu lệch tâm (frustum) đúng qua bốn mép gương, vẽ vào SubViewport rồi dán lên mặt gương (lật ngang).
## Node này: tâm mặt gương, trục +Z là pháp tuyến hướng ra phòng. Thân góc thứ nhất (lớp 3) không vẽ,
## thân đủ đầu (lớp 2) có vẽ -> thấy nhân vật trong gương.

var rong: float = 0.28
var cao: float = 0.4
var nguon: Camera3D = null          # camera người chơi
var _vp: SubViewport
var _cam: Camera3D
var _mat: MeshInstance3D


func _ready() -> void:
	_vp = SubViewport.new()
	var px: int = 640
	_vp.size = Vector2i(int(px * rong / cao), px)
	_vp.msaa_3d = Viewport.MSAA_2X
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_vp)
	_cam = Camera3D.new()
	_cam.projection = Camera3D.PROJECTION_FRUSTUM
	_cam.keep_aspect = Camera3D.KEEP_HEIGHT
	_cam.cull_mask = 0xFFFFF & ~4
	_vp.add_child(_cam)
	_mat = MeshInstance3D.new()
	var q: QuadMesh = QuadMesh.new()
	q.size = Vector2(rong, cao)
	_mat.mesh = q
	_mat.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sh: Shader = Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, cull_back;
uniform sampler2D anh : source_color, filter_linear;
void fragment() {
	vec3 c = texture(anh, vec2(1.0 - UV.x, UV.y)).rgb;
	ALBEDO = c * 0.93 + vec3(0.012, 0.015, 0.015);
}
"""
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("anh", _vp.get_texture())
	_mat.material_override = sm
	add_child(_mat)


func _process(_d: float) -> void:
	if nguon == null or not is_visible_in_tree():
		_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		return
	var l: Vector3 = global_transform.affine_inverse() * nguon.global_position   # mắt trong toạ độ gương
	if l.z < 0.03 or l.length() > 7.0:
		_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		return
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var pr: Vector3 = Vector3(l.x, l.y, -l.z)          # mắt đối xứng sau gương
	var b: Basis = global_transform.basis.orthonormalized() * Basis(Vector3.UP, PI)   # nhìn theo +Z của gương
	_cam.global_transform = Transform3D(b, global_transform * pr)
	# tâm gương trong toạ độ camera: (l.x, -l.y, -l.z) -> lệch (l.x, -l.y), mặt phẳng gần = khoảng cách tới gương
	_cam.set_frustum(cao, Vector2(l.x, -l.y), l.z, 60.0)
