"""Ghi UV2.x = 1 ở phần thân (không phải tay) cho áo và da người trong dong.glb: chỗ duy nhất được ép bụng khi đứng (shader vai / da).
python3 mat_na_bung.py <dong.glb>  (chạy sau xuat_mat.py và va_co.py)"""
import json, struct, sys, numpy as np
f = sys.argv[1]; b = open(f, "rb").read(); n = struct.unpack("<I", b[12:16])[0]; j = json.loads(b[20:20 + n]); B = bytearray(b[28 + n:])
def acc(i):
    a = j["accessors"][i]; v = j["bufferViews"][a["bufferView"]]; t = {5126: np.float32, 5125: np.uint32, 5123: np.uint16, 5121: np.uint8}[a["componentType"]]; c = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}[a["type"]]
    return np.frombuffer(bytes(B), t, a["count"] * c, v.get("byteOffset", 0) + a.get("byteOffset", 0)).reshape(-1, c)
for x in j["nodes"]:
    if x.get("name") not in ("Than", "Ao", "Quan"): continue
    ten = [j["nodes"][k]["name"] for k in j["skins"][x["skin"]]["joints"]]; tay = np.array([any(k in t for k in ("arm", "hand", "index", "middle", "ring", "pinky", "thumb", "clavicle")) for t in ten])
    for p in j["meshes"][x["mesh"]]["primitives"]:
        A = p["attributes"]; W = acc(A["WEIGHTS_0"]).astype(float); W = W / W.sum(1, keepdims=True); m = 1 - (W * tay[acc(A["JOINTS_0"])]).sum(1); m = np.clip((m - .5) * 2, 0, 1)
        d = np.stack([m, m * 0], 1).astype("<f4").tobytes()
        while len(B) % 4: B.append(0)
        if "TEXCOORD_1" in A: a = j["accessors"][A["TEXCOORD_1"]]; v = j["bufferViews"][a["bufferView"]]; B[v["byteOffset"]:v["byteOffset"] + len(d)] = d
        else: j["bufferViews"].append({"buffer": 0, "byteOffset": len(B), "byteLength": len(d)}); j["accessors"].append({"bufferView": len(j["bufferViews"]) - 1, "componentType": 5126, "count": len(m), "type": "VEC2"}); A["TEXCOORD_1"] = len(j["accessors"]) - 1; B += d
        print(x["name"], len(m), "thân %.2f" % m.mean())
j["buffers"][0]["byteLength"] = len(B); t = json.dumps(j, separators=(",", ":")).encode(); t += b" " * (-len(t) % 4)
while len(B) % 4: B.append(0)
open(f, "wb").write(struct.pack("<III", 0x46546C67, 2, 28 + len(t) + len(B)) + struct.pack("<II", len(t), 0x4E4F534A) + t + struct.pack("<II", len(B), 0x004E4942) + bytes(B))
