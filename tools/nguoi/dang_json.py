# -*- coding: utf-8 -*-
# python3 tools/nguoi/dang_json.py <Ten> <ten_file>: dáng ngồi đã mô phỏng -> models/nguoi/<ten_file>/dang.json (hệ X trái, Y lên, Z trước)
import sys, json, re, numpy as np
T, F = sys.argv[1:3]; z = np.load("_tam/nguoi/ngoi/%s.npz" % T); t = [str(x) for x in z["ten"]]; C = np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]], float)
s = open("tools/nguoi/ghep_dong.py", encoding="utf-8").read(); g = {}; exec(s[s.index("_NG = "):s.index("class ")], g)
def q(R):
    w = np.sqrt(max(0, 1 + R[0, 0] + R[1, 1] + R[2, 2])) / 2; v = np.array([R[2, 1] - R[1, 2], R[0, 2] - R[2, 0], R[1, 0] - R[0, 1]]) / (4 * w); return [round(float(x), 5) for x in (*v, w)]
k = z["khop"] @ C.T; ym = -(k[t.index("thigh_l")][2] + k[t.index("thigh_r")][2]) / 2 + .015
r = {"q": {b: q(C @ z["M"][t.index(b)][:3, :3] @ C.T) for b in g["GIU2"]}, "p": k[t.index("pelvis")].round(4).tolist(), "ghe_z": round(float(-ym), 4), "k": {b: k[t.index(b)].round(4).tolist() for b in g["GIU2"]}}
tay = {}
for d in ("dung", "ngoi", "cui", "buoc_l", "buoc_r"):
    y = np.load("_tam/nguoi/ngoi/%s%s.npz" % (T, "" if d == "ngoi" else "_" + d)); kk = y["khop"] @ C.T; Rn = C @ y["M"][t.index("spine_05")][:3, :3] @ C.T; tay[d] = {}
    for b in "lr": v = Rn.T @ (kk[t.index("lowerarm_" + b)] - kk[t.index("upperarm_" + b)]); tay[d][b] = (v / np.linalg.norm(v)).round(4).tolist()
json.dump({"tay": tay, "ngoi": r}, open("models/nguoi/%s/dang.json" % F, "w")); print(r["p"], r["ghe_z"], r["q"]["pelvis"], r["q"]["head"])
