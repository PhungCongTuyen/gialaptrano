"""Lấy điểm da từng đốt ngón và lòng bàn tay từ dong.glb -> models/nguoi/<tên>/tay.json (BanTay dùng để khép ngón tới khi chạm đồ).
python3 diem_tay.py <tên>. Toạ độ hệ bàn tay: X theo ngón, Y mu bàn tay, Z = X x Y; gốc = khớp của đốt đó."""
import json, struct, sys, os, numpy as np
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../models/nguoi", sys.argv[1]); b = open(D + "/dong.glb", "rb").read(); n = struct.unpack("<I", b[12:16])[0]; j = json.loads(b[20:20 + n]); B = b[28 + n:]
def acc(i):
    a = j["accessors"][i]; v = j["bufferViews"][a["bufferView"]]; t = {5126: np.float32, 5125: np.uint32, 5123: np.uint16, 5121: np.uint8}[a["componentType"]]; c = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}[a["type"]]
    return np.frombuffer(B, t, a["count"] * c, v.get("byteOffset", 0) + a.get("byteOffset", 0)).reshape(-1, c)
nd = next(x for x in j["nodes"] if x.get("name") == "Than"); sk = j["skins"][nd["skin"]]; ten = [j["nodes"][k]["name"] for k in sk["joints"]]; p = j["meshes"][nd["mesh"]]["primitives"][0]["attributes"]
P = acc(p["POSITION"]); N = acc(p["NORMAL"]); JN = acc(p["JOINTS_0"]); W = acc(p["WEIGHTS_0"]).astype(float); ib = acc(sk["inverseBindMatrices"]).reshape(-1, 4, 4).transpose(0, 2, 1); J = {t: np.linalg.inv(m)[:3, 3] for t, m in zip(ten, ib)}; ch = JN[np.arange(len(P)), W.argmax(1)]
def chon(Q, k):          # các điểm rải đều
    if len(Q) <= k: return list(range(len(Q)))
    r = [int(np.argmax(np.linalg.norm(Q - Q.mean(0), axis=1)))]; d = np.linalg.norm(Q - Q[r[0]], axis=1)
    while len(r) < k: i = int(d.argmax()); r.append(i); d = np.minimum(d, np.linalg.norm(Q - Q[i], axis=1))
    return r
R = {}
for s in "lr":
    f = J["middle_01_" + s] - J["hand_" + s]; f /= np.linalg.norm(f); g = J["index_01_" + s] - J["pinky_01_" + s]; mu = np.cross(f, g) if s == "r" else np.cross(g, f); mu /= np.linalg.norm(mu); z = np.cross(f, mu); z /= np.linalg.norm(z); mu = np.cross(z, f); H = np.stack([f, mu, z]); K = {}
    for t in ten:
        if not t.endswith("_" + s) or not any(k in t for k in ("index", "middle", "ring", "pinky", "thumb")) and t != "hand_" + s: continue
        m = ch == ten.index(t); q = (P[m] - J[t]) @ H.T; nn = N[m] @ H.T; k = t[:-2]; cai = k.startswith("thumb"); bo = nn[:, 1] < .35 if not cai else np.ones(len(q), bool)
        if "metacarpal" in k or k == "hand": bo = nn[:, 1] < -.55
        q = q[bo]; nn = nn[bo]; i = chon(q, 16 if not cai else 20); K[k] = {"o": (H @ (J[t] - J["hand_" + s])).round(5).tolist(), "p": q[i].round(5).tolist()}
        if k.endswith("_03"):          # giữa đầu múp ngón và đầu mút
            tt = H @ (J[t] - J[k[:-1] + "2_" + s]); tt /= np.linalg.norm(tt); h = np.array([0, -1, 0]) if not cai else np.array([0, 0, -1. if s == "l" else 1.]); h = h - tt * h.dot(tt); h /= np.linalg.norm(h); x = q @ tt; L = x.max(); K[k]["dai"] = float(L.round(5)); c = (x > L * .45) & (x < L * .78); d = q[c] @ h; e = q[c][d > np.quantile(d, .85)].mean(0); K[k]["mup"] = e.round(5).tolist(); K[k]["huong"] = h.round(4).tolist(); K[k]["mut"] = q[x.argmax()].round(5).tolist()
    R[s] = K
json.dump(R, open(D + "/tay.json", "w")); print({k: (len(v["p"]), v["o"], v.get("mup"), v.get("dai")) for k, v in R["r"].items()})
