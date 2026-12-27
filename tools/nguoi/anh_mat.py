# -*- coding: utf-8 -*-
# Ảnh cho khuôn mặt trong game: python3 tools/nguoi/anh_mat.py <Ten> <ten_file>   (nguồn _tam/nguoi/ra/<Ten>)
import sys, json, os, numpy as np
from PIL import Image, ImageFilter
T, F = sys.argv[1:3]; S = "_tam/nguoi/ra/%s/" % T; D = "textures/nguoi/%s/" % F; M = S + "MH_%s/Maps/" % T; os.makedirs(D, exist_ok=True)
sp = next(x for x in json.load(open("tools/nguoi/dang_nguoi.json", encoding="utf-8")) if x["ten"] == T); toc, may = sp["toc"].replace("WI_", ""), sp["may"].replace("WI_", "")
def luu(a, ten, q=94): Image.fromarray(np.clip(a, 0, 255).astype("u1")).save(D + ten, **({"quality": q, "subsampling": 0} if ten.endswith("jpg") else {}))
def doc(f, k=None, che="RGB"):
    im = Image.open(f).convert(che); return np.asarray(im if k is None else im.resize((k, k), Image.LANCZOS)).astype("f4")
m = doc(M + "Head_Basecolor.png", 2048); sat = (m.max(2) - m.min(2)) / np.maximum(m.max(2), 1); y = np.arange(2048)[:, None] / 2048
lot = ((sat < .20) & (y > .88)).astype("f4"); lot = np.asarray(Image.fromarray((lot * 255).astype("u1")).filter(ImageFilter.MaxFilter(15)).filter(ImageFilter.GaussianBlur(5))).astype("f4")[..., None] / 255      # dây áo lót in sẵn ở mép dưới -> màu da
da = np.median(m[1700:1790, 700:1350].reshape(-1, 3), 0); m = m * (1 - lot) + da * lot
b = np.asarray(Image.open(S + "toc/%s_baked.png" % toc).resize((2048, 2048), Image.LANCZOS)).astype("f4"); print("chan toc", [(int(b[..., i].min()), int(b[..., i].max()), int(b[..., i].mean())) for i in range(4)])
luu(m, "da_mau.jpg"); luu(doc(M + "Head_Normal.png"), "da_nor.jpg", 95); s = doc(M + "Head_SRMF.png", 1024); s[..., 2] = np.asarray(Image.fromarray(b[..., 2].astype("u1")).resize((1024, 1024))); luu(s, "da_srm.jpg")
for a, c, k in (("Eyes_Color", "mat_mau", 1024), ("Eyes_Normal", "mat_nor", 1024), ("Teeth_Color", "rang_mau", 1024), ("Teeth_Normal", "rang_nor", 1024)): luu(doc(M + a + ".png", k), c + ".jpg")
luu(np.asarray(Image.open(M + "Eyelashes_Color.png").split()[3].resize((1024, 1024), Image.LANCZOS)).astype("f4"), "mi.png")
# tóc: R độ phủ, G sắc từng sợi, B gốc -> ngọn
c = np.asarray(Image.open(S + "toc/%s_CardsAtlas_Attribute.png" % toc).resize((2048, 2048), Image.LANCZOS)).astype("f4"); luu(np.stack([c[..., 0], c[..., 2], c[..., 1]], 2), "toc.png")
c = np.asarray(Image.open(S + "toc/%s_CardsAtlas_Attribute.png" % may)).astype("f4"); luu(np.stack([c[..., 0], c[..., 2], c[..., 1]], 2), "may.png")

# tóc con mọc từ da đầu: R độ phủ, G sáng tối từng sợi
f = S + "net_toc.json"
if os.path.exists(f):
    import cv2
    K = 2048; Z = 4; ph = np.zeros((K, K), "f4"); sg = np.full((K, K), .2, "f4")
    for lop in range(6):          # vẽ từng lượt để các sợi chồng nhau vẫn thấy sợi
        c = np.zeros((K, K), "u1"); g = np.zeros((K, K), "u1"); w = np.zeros((K, K), "u1")
        for i, (p, r, lui) in enumerate(json.load(open(f))):
            if i % 6 != lop: continue
            q = np.array(p) * [1, -1] + [0, 1]; q = np.round(q * K * 16).astype("i4").reshape(-1, 1, 2); d = int(150 + 90 * r) if lui > -4 else int(70 + 70 * r)
            for j in range(5): cv2.line(c, q[j, 0].tolist(), q[j + 1, 0].tolist(), int(d * (1 - .13 * j)), 1, cv2.LINE_AA, 4)
            cv2.polylines(g, [q], False, int(150 + 105 * (r - .74) / .26) if r > .74 else int(75 * r), 2, cv2.LINE_8, 4); cv2.polylines(w, [q], False, 255, 2, cv2.LINE_8, 4)
        a = c / 255.; ph = 1 - (1 - ph) * (1 - a * .85); sg = np.where(w > 0, g / 255., sg)
    sg = cv2.GaussianBlur(sg, (3, 3), .7); luu(np.stack([ph * 255, sg * 255, 0 * ph], 2), "chan_toc.png"); print("toc con", round(float(ph.mean()), 4))
