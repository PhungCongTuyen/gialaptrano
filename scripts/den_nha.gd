extends Node3D
## Đèn trong nhà dân (map/den_nha.json): mỗi phòng một bóng, bật tắt theo giờ, cùng số ngẫu nhiên với phòng nhìn từ xa.
## Chỉ sáng thật trong tầm gần; xa hơn thì ô cửa dùng phòng giả (shaders/trong_nha.gdshader).

var ds: Array = []


func dung(chup: Array) -> void:
	for d in JSON.parse_string(FileAccess.get_file_as_string("res://map/den_nha.json")):
		var l: OmniLight3D = OmniLight3D.new()
		l.position = Vector3(d[0], d[1], d[2])
		l.omni_range = 4.6
		l.omni_attenuation = 0.9
		l.light_size = 0.0
		l.light_specular = 0.0
		l.light_color = Color(0.90, 0.95, 1.0) if d[4] == 1 or fposmod(float(d[3]) * 5.3, 1.0) > 0.55 else Color(1.0, 0.82, 0.60)
		l.shadow_enabled = false
		l.distance_fade_enabled = true
		l.distance_fade_begin = 20.0
		l.distance_fade_length = 6.0
		l.light_volumetric_fog_energy = 0.0
		l.visible = false
		add_child(l)
		var c: MeshInstance3D = chup[ds.size()]
		c.set_instance_shader_parameter("mau_den", l.light_color)
		ds.append([l, float(d[3]), c])


## toi 0..1: trời tối; ban ngày chỉ vài phòng sâu bên trong bật đèn.
func dat(toi: float, gio: float) -> void:
	var khuya: float = clampf((gio - 21.0) / 3.0, 0.0, 1.0) if gio > 12.0 else 1.0
	var ti: float = lerpf(0.62, 0.14, khuya)
	for x in ds:
		var l: OmniLight3D = x[0]
		var bat: bool = (toi > 0.05 and float(x[1]) < ti) or (toi <= 0.05 and float(x[1]) < 0.45)
		l.visible = bat
		(x[2] as MeshInstance3D).set_instance_shader_parameter("bat", (2.6 if toi > 0.05 else 1.6) if bat else 0.0)
		l.light_energy = lerpf(0.55, 0.85, toi)


func sang(i: int) -> bool:
	return (ds[i][0] as OmniLight3D).visible
