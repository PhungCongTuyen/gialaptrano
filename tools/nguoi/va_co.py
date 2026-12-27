# -*- coding: utf-8 -*-
# python3 tools/nguoi/va_co.py models/nguoi/<tên>/dong.glb : vá các lỗ nhỏ trên da cổ (do cắt da dưới cổ áo) bằng tam giác nối các đỉnh sẵn có. Chạy sau xuat_mat.
import json, struct, sys, numpy as np
f = sys.argv[1]; b = open(f, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20 + n]); B = bytearray(b[28 + n:])
def acc(i):
    a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; t = {5126: np.float32, 5125: np.uint32, 5123: np.uint16}[a['componentType']]; c = {'SCALAR': 1, 'VEC3': 3}[a['type']]
    return np.frombuffer(bytes(B), t, a['count'] * c, v.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(-1, c)
nd = next(x for x in j['nodes'] if x.get('name') == 'Da'); pr = j['meshes'][nd['mesh']]['primitives'][0]; P = acc(pr['attributes']['POSITION']); T = acc(pr['indices']).reshape(-1, 3)
u, inv = np.unique(np.round(P * 2e4).astype(int), axis=0, return_inverse=True); inv = inv.reshape(-1); canh = {}
for t in T:
    for a, c in ((0, 1), (1, 2), (2, 0)): canh[(inv[t[a]], inv[t[c]])] = (int(t[a]), int(t[c]))
bien = {c: (a, *canh[(a, c)]) for (a, c) in canh if (c, a) not in canh}          # đi ngược chiều cạnh biên
them = []; seen = set()
for k in list(bien):
    if k in seen: continue
    vong = []; x = k
    while x in bien and x not in seen: seen.add(x); vong.append(bien[x][2]); x = bien[x][0]
    q = P[vong]
    if x != k or len(vong) > 40 or q[:, 1].min() < 1.255 or q[:, 1].max() > 1.29: continue
    v = list(vong)
    while len(v) > 2:          # cắt tai: luôn nối cặp gần nhau nhất
        d = [np.linalg.norm(P[v[i - 1]] - P[v[(i + 1) % len(v)]]) for i in range(len(v))]; i = int(np.argmin(d)); them.append((v[i - 1], v[i], v[(i + 1) % len(v)])); v.pop(i)
    print("va", len(vong), q.mean(0).round(3))
I = np.concatenate([T.reshape(-1), np.array(them, T.dtype).reshape(-1)]).astype(np.uint32)
while len(B) % 4: B.append(0)
j['bufferViews'].append({"buffer": 0, "byteOffset": len(B), "byteLength": I.nbytes, "target": 34963}); B += I.tobytes(); j['accessors'].append({"bufferView": len(j['bufferViews']) - 1, "componentType": 5125, "count": len(I), "type": "SCALAR"}); pr['indices'] = len(j['accessors']) - 1
j['buffers'][0]['byteLength'] = len(B); J = json.dumps(j, separators=(',', ':'), ensure_ascii=False).encode(); J += b' ' * (-len(J) % 4)
open(f, 'wb').write(struct.pack('<III', 0x46546C67, 2, 28 + len(J) + len(B)) + struct.pack('<II', len(J), 0x4E4F534A) + J + struct.pack('<II', len(B), 0x004E4942) + bytes(B)); print("them", len(them), "tam giac")
