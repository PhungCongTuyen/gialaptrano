"""Nhịp đi chậm của người thật (CMU Graphics Lab Motion Capture Database, mocap.cs.cmu.edu, dùng tự do) -> models/nguoi/dong_tac/di.json
python3 nhip_di.py <thư mục có 07_04.bvh 07_05.bvh>. Pha 0 = gót trái chạm đất. Trục: X trái, Y lên, Z trước."""
import sys, json, os, numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)))); from bvh import nap
def q_(M):
    w = np.sqrt(np.maximum(0, 1 + np.trace(M, axis1=1, axis2=2))) / 2; return np.stack([(M[:, 2, 1] - M[:, 1, 2]) / (4 * w), (M[:, 0, 2] - M[:, 2, 0]) / (4 * w), (M[:, 1, 0] - M[:, 0, 1]) / (4 * w), w], 1)
N = 32; G = []
for f in ("07_04", "07_05"):
    P, R, dt = nap(os.path.join(sys.argv[1], f + ".bvh")); P = {k: v[2:] for k, v in P.items()}; R = {k: v[2:] for k, v in R.items()}
    h = P["Hips"]; d = h[-1] - h[0]; a = np.arctan2(d[0], d[2]); c, s = np.cos(a), np.sin(a); H = np.array([[c, 0, -s], [0, 1, 0], [s, 0, c]])
    P = {k: v @ H.T for k, v in P.items()}; R = {k: np.einsum("ij,fjk->fik", H, v) for k, v in R.items()}
    leg = np.linalg.norm(P["LeftLeg"][5] - P["LeftUpLeg"][5]) + np.linalg.norm(P["LeftFoot"][5] - P["LeftLeg"][5]); arm = np.linalg.norm(P["LeftForeArm"][5] - P["LeftArm"][5]) + np.linalg.norm(P["LeftHand"][5] - P["LeftForeArm"][5])
    z = P["LeftFoot"][:, 2] - P["Hips"][:, 2]; ch = [i for i in range(15, len(z) - 15) if z[i] == z[i - 15:i + 16].max()]; print(f, "gót chạm", ch, "giây", np.diff(ch) * dt)
    for i0, i1 in zip(ch[:-1], ch[1:]):
        t = i0 + (i1 - i0) * np.arange(N) / N; L = lambda X: np.stack([np.interp(t, np.arange(len(X)), X[:, k]) for k in range(X.shape[1])], 1)
        hp = P["Hips"].copy(); u = np.arange(len(hp)); w = (u >= i0) & (u <= i1); hp = hp - np.stack([np.interp(u, [i0, i1], hp[[i0, i1], k]) for k in range(3)], 1); m = L(hp) / leg; m -= m.mean(0)
        g = dict(hong=m, giay=(i1 - i0) * dt)
        for k, x in (("q_hong", "Hips"), ("q_nguc", "Spine1"), ("q_dau", "Head")):
            M = R[x][i0:i1]; U, _, V = np.linalg.svd(M.mean(0)); q = q_(np.einsum("fij,jk->fik", R[x], (U @ V).T)); g[k] = L(q)
        for b, B in (("l", "Left"), ("r", "Right")): g["co_tay_" + b] = L(P[B + "Hand"] - P[B + "Arm"]) / arm; g["khuyu_" + b] = L(P[B + "ForeArm"] - P[B + "Arm"]) / arm
        for n_, A, B, C in (("dui", "LeftUpLeg", "LeftLeg", 0), ("cang", "LeftLeg", "LeftFoot", 0)): v = L(P[B] - P[A]); g[n_] = np.degrees(np.arctan2(v[:, 2], -v[:, 1]))[:, None]
        G.append(g)
def em(X, k=5):          # vòng lặp kín, giữ các nhịp thấp
    F = np.fft.rfft(X, axis=0); F[k:] = 0; return np.fft.irfft(F, n=N, axis=0)
A = {k: em(np.mean([g[k] for g in G], 0)) for k in G[0] if k != "giay"}
for k in A:
    if k.startswith("q_"): A[k] /= np.linalg.norm(A[k], axis=1, keepdims=True)
r = {k: np.round(v, 4).tolist() for k, v in A.items()}; r["giay"] = float(np.mean([g["giay"] for g in G])); r["nguon"] = "CMU Graphics Lab Motion Capture Database 07_04, 07_05 (mocap.cs.cmu.edu)"
json.dump(r, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../models/nguoi/dong_tac/di.json"), "w"), ensure_ascii=False)
print("chu kỳ", len(G), r["giay"]); f = lambda q: np.degrees(2 * q[:, :3]).round(1)
print("hông cm/72", (A["hong"] * 72).round(1)[::2].tolist()); print("q hông", f(A["q_hong"])[::4].tolist()); print("q ngực", f(A["q_nguc"])[::4].tolist())
for i in range(0, N, 2): print("%.2f đùi %.1f gối %.1f | tay %s" % (i / N, A["dui"][i, 0], A["dui"][i, 0] - A["cang"][i, 0], A["co_tay_l"][i].round(2)))
