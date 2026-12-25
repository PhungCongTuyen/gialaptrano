# vẽ sơ đồ mặt bằng có chú thích từ map/khu_vuc.json + _tam/mat_bang.json: python ve_so_do.py <dự án> <file ra> <font.ttf>
import json, sys
from PIL import Image, ImageDraw, ImageFont
R, O, FT = sys.argv[1:4]; K = json.load(open(R + "/khu_vuc.json"))["khu_vuc"]; P = json.load(open(R + "/mat_bang.json")); S = 24; X0, Z0, X1, Z1 = -46, -37.6, 43.5, 37.6
W, H = int((X1 - X0) * S), int((Z1 - Z0) * S); LG = 860; im = Image.new("RGB", (W + LG, H), (24, 26, 29)); d = ImageDraw.Draw(im)
q = lambda x, z: ((x - X0) * S, (z - Z0) * S)
MAUNEN = {"duong": (70, 72, 76), "via_he": (150, 140, 130), "be_tong": (128, 126, 122), "dat": (150, 132, 108), "bo_via": (185, 182, 176)}
LOAI = {"nhà ở": (94, 170, 120), "quán ăn": (226, 140, 60), "cửa hàng": (76, 140, 205), "chỗ làm": (232, 196, 60), "giải trí": (170, 100, 190), "nhân vật": (205, 80, 76), "ngoài trời": (110, 150, 150), "vỉa hè": (110, 150, 150)}
def ve(l):
    for t, m, a, b, c, e, y0, y1 in l:
        if m not in P["mau"]: continue
        f = MAUNEN.get(m) or tuple(int(255 * v ** .6) for v in P["mau"][m])
        if y1 > 1.7 and (m.startswith("tuong") or m in ("gach_do",)): f = (52, 54, 58)
        if t == "p": d.polygon([q(*z) for z in a], fill=f)
        elif t == "h":
            p0, p1 = q(a, b), q(c, e); d.rectangle([p0, (max(p1[0] - 1, p0[0]), max(p1[1] - 1, p0[1]))], fill=f)
        else: p0 = q(a, b); r = max(1.5, c * S); d.ellipse([p0[0] - r, p0[1] - r, p0[0] + r, p0[1] + r], fill=f)
P["p"].sort(key=lambda b: min(b[7], 1.7)); ve([b for b in P["p"] if b[7] <= .4])
ov = Image.new("RGBA", im.size, (0, 0, 0, 0)); od = ImageDraw.Draw(ov); DS = [k for k in K if k["ma"] != "pho"]
for k in DS:
    for o in k["o"]: od.rectangle([q(o[0], o[2]), q(o[3], o[5])], fill=LOAI[k["loai"]] + (120,))
im.paste(ov, (0, 0), ov); ve([b for b in P["p"] if b[7] > .4])
f1, f2, f3, f4 = (ImageFont.truetype(FT, s) for s in (34, 27, 46, 22))
for i, k in enumerate(DS, 1):
    o = k["o"][0]; p0, p1 = q(o[0], o[2]), q(o[3], o[5]); d.rectangle([p0, p1], outline=LOAI[k["loai"]], width=4); c = ((p0[0] + p1[0]) / 2, (p0[1] + p1[1]) / 2)
    d.ellipse([c[0] - 27, c[1] - 27, c[0] + 27, c[1] + 27], fill=LOAI[k["loai"]], outline=(255, 255, 255), width=3); d.text(c, str(i), font=f1, fill=(255, 255, 255), anchor="mm", stroke_width=2, stroke_fill=(30, 30, 30))
d.rectangle([W, 0, W + LG, H], fill=(24, 26, 29)); x = W + 40; d.text((x, 34), "60 NGÀY - Sơ đồ khu phố", font=f3, fill=(255, 255, 255)); y = 120
for i, k in enumerate(DS, 1):
    o = k["o"][0]; d.ellipse([x, y, x + 50, y + 50], fill=LOAI[k["loai"]]); d.text((x + 25, y + 25), str(i), font=f2, fill=(255, 255, 255), anchor="mm", stroke_width=2, stroke_fill=(30, 30, 30))
    d.text((x + 68, y - 4), k["ten"], font=f2, fill=(245, 245, 245)); t = "%.1f × %.1f m" % (o[3] - o[0], o[5] - o[2]) + (" · trần %.1f m" % k["tran"] if k["tran"] else "") + (" · dùng cho ngày sau" if k["ngay"] == "sau" else " · ngày 1–3")
    d.text((x + 68, y + 28), t, font=f4, fill=(170, 175, 180)); y += 82
y += 14; d.line([q(-6 + 0, 0)[0] * 0 + x, y + 26, x + 10 * S, y + 26], fill=(255, 255, 255), width=5); d.text((x + 10 * S + 18, y + 10), "10 m", font=f2, fill=(255, 255, 255)); y += 60
for l in ("Mũi trên = hướng Bắc", "Ô tối = tường, nhà không vào được", "Đường rộng 5 m, vỉa hè 4 m"): d.text((x, y), l, font=f4, fill=(170, 175, 180)); y += 34
im.save(O)
