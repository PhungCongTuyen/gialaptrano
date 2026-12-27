class_name HinhDo
extends RefCounted
## Hình các món đồ ở chỗ tay cầm (hệ của món, gốc = đáy giữa), để BanTay khép ngón đúng mặt đồ

static func _h(p: Vector3, nua: Vector3, bo_: float = 0.002) -> Array:
	return ["hop", Transform3D(Basis(), p), nua, bo_]


static var BANG: Dictionary = {
	"qt_coc": [["tru", Vector3.ZERO, Vector3(0, 0.150, 0), 0.0255, 0.0392]],
	"qt_chai": [["tru", Vector3.ZERO, Vector3(0, 0.144, 0), 0.031, 0.031], ["tru", Vector3(0, 0.144, 0), Vector3(0, 0.198, 0), 0.0285, 0.017], ["tru", Vector3(0, 0.198, 0), Vector3(0, 0.206, 0), 0.0135, 0.0135], ["tru", Vector3(0, 0.206, 0), Vector3(0, 0.224, 0), 0.0147, 0.0147]],
	"qt_nap": [["tru", Vector3.ZERO, Vector3(0, 0.018, 0), 0.0147, 0.0147], ["tru", Vector3(0, -0.062, 0), Vector3(0, -0.008, 0), 0.0285, 0.0170]],
	"qt_muoi": [["ong", [Vector3(0, 0, -0.075), Vector3(0, 0.002, 0), Vector3(0, 0, 0.055), Vector3(0, -0.010, 0.080)], 0.0060]],
	"qt_am": [["ong", [Vector3(0, 0.284, -0.046), Vector3(0, 0.289, -0.024), Vector3(0, 0.290, 0), Vector3(0, 0.289, 0.024), Vector3(0, 0.284, 0.046)], 0.0085], ["ong", [Vector3(0, 0.284, 0.046), Vector3(0, 0.250, 0.066), Vector3(0, 0.195, 0.072)], 0.0032], ["ong", [Vector3(0, 0.284, -0.046), Vector3(0, 0.250, -0.066), Vector3(0, 0.195, -0.072)], 0.0032], ["tru", Vector3(0, 0.05, 0), Vector3(0, 0.150, 0), 0.083, 0.060], ["tru", Vector3(0, 0.15, 0), Vector3(0, 0.212, 0), 0.045, 0.010]],
	"khan_nam": [["tru", Vector3(-0.055, -0.005, 0), Vector3(0.055, -0.005, 0), 0.0165, 0.0165]],
	"khan_lot": [["hop", Transform3D(Basis(), Vector3(0, 0.0055, 0)), Vector3(0.056, 0.0062, 0.070), 0.004], ["hop", Transform3D(Basis(), Vector3(0, -0.02, 0)), Vector3(0.4, 0.02, 0.4), 0.0]],
	"qt_o": [["tru", Vector3(0, 0.02, 0), Vector3(0, 2.3, 0), 0.0185, 0.0185]],
	"o_con_chay": [["tru", Vector3(0, -0.6, 0), Vector3(0, 0.6, 0), 0.0185, 0.0185]],
	"tay_cua": [["ong", [Vector3(0, -0.10, 0), Vector3(0, 0.10, 0)], 0.0080]],
	"qt_ban": [["hop", Transform3D(Basis(), Vector3(0, 0.449, 0)), Vector3(0.525, 0.011, 0.300), 0.004], ["hop", Transform3D(Basis(), Vector3(0, 0.415, 0)), Vector3(0.476, 0.022, 0.262), 0.003]],
	"qt_ban_nhua": [["hop", Transform3D(Basis(), Vector3(0, 0.409, 0)), Vector3(0.269, 0.0135, 0.269), 0.006], ["hop", Transform3D(Basis(), Vector3(0, 0.340, 0)), Vector3(0.251, 0.060, 0.251), 0.02]],
	"ghe_thap": [["hop", Transform3D(Basis(), Vector3(0, 0.200, 0)), Vector3(0.127, 0.0685, 0.127), 0.020]],
	"qt_thau": [["ong", [], 0.0045]],
	"qt_xo_da": [["ong", [Vector3(-0.139, 0.195, 0.030), Vector3(-0.160, 0.190, 0.028), Vector3(-0.160, 0.190, -0.028), Vector3(-0.139, 0.195, -0.030)], 0.0062], ["ong", [Vector3(0.139, 0.195, 0.030), Vector3(0.160, 0.190, 0.028), Vector3(0.160, 0.190, -0.028), Vector3(0.139, 0.195, -0.030)], 0.0062], ["tru", Vector3(0, 0.008, 0), Vector3(0, 0.224, 0), 0.114, 0.146]],
	"qt_khay": [["hop", Transform3D(Basis(), Vector3(0, 0.008, 0)), Vector3(0.184, 0.008, 0.124), 0.004]],
	"qt_hang": [["hop", Transform3D(Basis(), Vector3(0, 0.008, 0)), Vector3(0.315, 0.009, 0.135), 0.004]],
	"qt_ket": [["hop", Transform3D(Basis(), Vector3(0, 0.055, 0)), Vector3(0.179, 0.061, 0.139), 0.006]],
	"qt_gio": [["ong", [Vector3(0.116, 0.125, -0.035), Vector3(0.140, 0.160, -0.030), Vector3(0.148, 0.172, 0), Vector3(0.140, 0.160, 0.030), Vector3(0.116, 0.125, 0.035)], 0.0062], ["ong", [Vector3(-0.116, 0.125, -0.035), Vector3(-0.140, 0.160, -0.030), Vector3(-0.148, 0.172, 0), Vector3(-0.140, 0.160, 0.030), Vector3(-0.116, 0.125, 0.035)], 0.0062], ["tru", Vector3.ZERO, Vector3(0, 0.176, 0), 0.118, 0.122]],
	"khay_nho": [["tru", Vector3.ZERO, Vector3(0, 0.011, 0), 0.090, 0.101]],
}


static func cua(ten: String) -> Array:
	if ten.begins_with("qt_chai"):
		return BANG["qt_chai"]
	if ten.begins_with("qt_khay_"):
		return BANG["khay_nho"]
	if ten == "qt_thau" and (BANG[ten][0][1] as Array).is_empty():
		var v: Array = []
		for i in 33:
			v.append(Vector3(cos(i * TAU / 32.0) * 0.199, 0.114, sin(i * TAU / 32.0) * 0.199))
		BANG[ten] = [["ong", v, 0.0046], ["tru", Vector3(0, 0.0, 0), Vector3(0, 0.108, 0), 0.132, 0.186]]
	return BANG.get(ten, [])
