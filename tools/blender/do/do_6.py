# cánh cửa sổ / cửa ban công có bản lề (gốc = mép bản lề, đáy cánh; cánh vươn theo n) và cửa chính tầng trệt (gốc = giữa đáy).
# Mỗi kiểu có bản trái "_t" (vươn +n) và phải "_p" (soi gương). Khổ chuẩn cửa sổ 0,60 x 1,30; cửa đi 0,55 x 2,18. Trước = +d (ra phố).
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from xuong import *
SON, KINH, NHOM = "son_canh", "kinh_canh", "nhom_canh"
XEM.update({SON: ((.03, .16, .11), .45, 0, .3), KINH: ((.45, .60, .58), .05, 0, 0), "kinh_mo": ((.7, .75, .74), .5, 0, 0), NHOM: ((.62, .63, .64), .4, .6, 0), "tay_nam": ((.6, .58, .52), .3, 1, 0), "vien_kim": ((.65, .5, .2), .3, 1, 0)})
def o(m, n0, n1, c0, c1, d0, d1, r=0.): hop(m, ((d0 + d1) / 2, (n0 + n1) / 2, (c0 + c1) / 2), (abs(d1 - d0), abs(n1 - n0), abs(c1 - c0)), r, 1)
def khung_c(m, w, h, b=.062, t=.036, day=None, dinh=None):
    """khung cánh: hai đố đứng + ngang trên + ngang dưới"""
    day = day or b * 1.5; dinh = dinh or b; o(m, 0, b, 0, h, 0, t, .003); o(m, w - b, w, 0, h, 0, t, .003); o(m, b, w - b, 0, day, .001, t - .001, .003); o(m, b, w - b, h - dinh, h, .001, t - .001, .003); return b, w - b, day, h - dinh
def thep(w, h, m="tay_nam"):
    for c in (h * .14, h * .86): tron(m, [(0, -.045), (.007, -.045), (.007, .045), (0, .045)], (.040, .004, c), "c", 8); o(m, 0, .045, c - .035, c + .035, .035, .0385)
    ong(m, [(.036, w - .030, h * .47), (.062, w - .030, h * .47), (.066, w - .030, h * .50), (.062, w - .030, h * .53), (.036, w - .030, h * .53)], .0045, 6, 3)
def nan_chop(m, n0, n1, c0, c1, t=.036, buoc=.050):
    k = max(2, round((c1 - c0) / buoc)); g = (c1 - c0) / k
    for i in range(k): hop(m, (t / 2, (n0 + n1) / 2, c0 + g * (i + .5)), (.0085, n1 - n0, g * 1.12), 0, 1, quay(-32, "n"))
def tam(m, n0, n1, c0, c1, t=.036, noi=True):
    """ô pano: tấm lùi + mặt nổi vát"""
    o(m, n0, n1, c0, c1, .012, t - .012); e = .032
    if noi and n1 - n0 > .12:
        for a, b in ((t - .012, t - .003), (.012, .003)): luoi(m, [[V((a, n0 + e * .5, c0 + e * .5)), V((a, n1 - e * .5, c0 + e * .5)), V((a, n1 - e * .5, c1 - e * .5)), V((a, n0 + e * .5, c1 - e * .5))], [V((b, n0 + e * 1.5, c0 + e * 1.5)), V((b, n1 - e * 1.5, c0 + e * 1.5)), V((b, n1 - e * 1.5, c1 - e * 1.5)), V((b, n0 + e * 1.5, c1 - e * 1.5))], [V((b, (n0 + n1) / 2, (c0 + c1) / 2))] * 4], True)
def k_(n0, n1, c0, c1, m=KINH): o(m, n0, n1, c0, c1, .0155, .0205)
def nep(m, n0, c0, n1, c1, w=.020, t=.010):
    """nẹp chia kính giữa hai điểm"""
    L = math.hypot(n1 - n0, c1 - c0); hop(m, (.018, (n0 + n1) / 2, (c0 + c1) / 2), (.024, L, w), 0, 1, quay(math.degrees(math.atan2(c1 - c0, n1 - n0)), "d"))
def chop(w, h, di):
    a, b, c, d = khung_c(SON, w, h); g = c + (d - c) * (.40 if di else .48); o(SON, a, b, g - .035, g + .035, .001, .035, .003); nan_chop(SON, a, b, c, g - .035); nan_chop(SON, a, b, g + .035, d); thep(w, h)
def chop_kinh(w, h, di):
    a, b, c, d = khung_c(SON, w, h); g = c + (d - c) * .46; o(SON, a, b, g - .03, g + .03, .001, .035, .003); nan_chop(SON, a, b, c, g - .03); k_(a, b, g + .03, d); nep(SON, a, (g + .03 + d) / 2, b, (g + .03 + d) / 2); nep(SON, (a + b) / 2, g + .03, (a + b) / 2, d); thep(w, h)
def pano(w, h, di):
    a, b, c, d = khung_c(SON, w, h, .068); n = 3 if di else 2; g = (d - c + .06) / n
    for i in range(n): tam(SON, a, b, c + g * i, c + g * (i + 1) - .06); i and o(SON, a, b, c + g * i - .06, c + g * i, .001, .035, .003)
    thep(w, h)
def kinh3(w, h, di):
    a, b, c, d = khung_c(SON, w, h); g = c + ((d - c) * .30 if di else .16); tam(SON, a, b, c, g - .03); o(SON, a, b, g - .03, g + .03, .001, .035, .003); k_(a, b, g + .03, d); q = (d - g - .03) / 3; [nep(SON, a, g + .03 + q * i, b, g + .03 + q * i, .026) for i in (1, 2)]; thep(w, h)
def kinh_o(w, h, di):
    a, b, c, d = khung_c(SON, w, h, .055); g = c + (.55 if di else 0); di and (tam(SON, a, b, c, g - .05), o(SON, a, b, g - .05, g, .001, .035, .003)); k_(a, b, g, d); n = 5 if di else 4; [nep(SON, a, g + (d - g) * i / n, b, g + (d - g) * i / n, .018) for i in range(1, n)]; nep(SON, (a + b) / 2, g, (a + b) / 2, d, .018); thep(w, h)
def kinh_cung(w, h, di):
    a, b, c, d = khung_c(SON, w, h); g = c + (.50 if di else .20); tam(SON, a, b, c, g - .05); o(SON, a, b, g - .05, g, .001, .035, .003); k_(a, b, g, d); R1 = b - a
    for r in (R1 * .45, R1 * .98): P = [(b - r * math.sin(t * pi / 16), d - r * math.cos(t * pi / 16)) for t in range(9)]; [nep(SON, *p, *q, .016) for p, q in zip(P[:-1], P[1:])]
    [nep(SON, b - R1 * .45 * math.sin(t), d - R1 * .45 * math.cos(t), b - R1 * .98 * math.sin(t), d - R1 * .98 * math.cos(t), .014) for t in (pi / 8, pi / 4, pi * 3 / 8)]; nep(SON, a, d - R1, b, d - R1, .018); nep(SON, (a + b) / 2, g, (a + b) / 2, d - R1, .016); thep(w, h)
def kinh_thoi(w, h, di):
    a, b, c, d = khung_c(SON, w, h, .058); g = c + (.50 if di else 0); di and (tam(SON, a, b, c, g - .05), o(SON, a, b, g - .05, g, .001, .035, .003)); k_(a, b, g, d, "kinh_mo"); n = round((d - g) / ((b - a) * 1.0)); q = (d - g) / n; m = (a + b) / 2
    for i in range(n): z = g + q * i; [nep(SON, *p, *r, .012) for p, r in (((a, z + q / 2), (m, z + q)), ((m, z + q), (b, z + q / 2)), ((b, z + q / 2), (m, z)), ((m, z), (a, z + q / 2)))]
    thep(w, h)
def van(w, h, di):
    n = 5; g = w / n; [o(SON, g * i + .0015, g * (i + 1) - .0015, 0, h, .012, .034, .002) for i in range(n)]
    for z in (h * .14, h * .5, h * .86): o(SON, .02, w - .02, z - .042, z + .042, -.008, .013, .003)
    L = math.hypot(w - .08, h * .36 - .08)
    for z in (h * .32, h * .68): hop(SON, (.002, w / 2, z), (.018, L, .07), .003, 1, quay(math.degrees(math.atan2(h * .36 - .08, w - .08)), "d"))
    thep(w, h)
def nhom(w, h, di):
    a, b, c, d = khung_c(NHOM, w, h, .046, .044, .06); k_(a, b, c, d); [o("cao_su", *q, .012, .030) for q in ((a, a + .006, c, d), (b - .006, b, c, d), (a, b, c, c + .006), (a, b, d - .006, d))]
    if di: z = c + (d - c) * .36; o(NHOM, a, b, z - .03, z + .03, .002, .042, .002)
    hop("tay_nam", (.052, w - .022, h * .45), (.016, .020, .052), .004, 2); hop("tay_nam", (.064, w - .022, h * .45 + .055), (.012, .016, .13), .004, 2); [o(NHOM, 0, .03, z - .05, z + .05, .044, .056, .003) for z in (h * .12, h * .88)]
def sat(w, h, di):
    a, b, c, d = khung_c(SON, w, h, .036, .030, .036); g = c + (d - c) * (.42 if di else .30); o(SON, a, b, c, g, .010, .014); [nep(SON, a, z0, b, z1, .014) for z0, z1 in ((c, g), (g, c))]; o(SON, a, b, g - .012, g + .012, .002, .028); k_(a, b, g, d, "kinh_mo"); z, r = (g + d) / 2, (b - a) * .30; m = (a + b) / 2
    P = [(m + r * math.cos(t * pi / 9), z + r * math.sin(t * pi / 9)) for t in range(19)]; [nep(SON, *p, *q, .010) for p, q in zip(P[:-1], P[1:])]; [nep(SON, m + r * sx * .7071, z + r * sz * .7071, a if sx < 0 else b, g if sz < 0 else d, .010) for sx in (1, -1) for sz in (1, -1)]; [nep(SON, x0, z, x1, z, .010) for x0, x1 in ((a, m - r), (m + r, b))]; thep(w, h)
KIEU = {f.__name__: f for f in (chop, chop_kinh, pano, kinh3, kinh_o, kinh_cung, kinh_thoi, van, nhom, sat)}
def truot():
    """cánh nhôm kính lùa, gốc giữa đáy, khổ 0,64 x 1,30"""
    w, h = .64, 1.30
    with dat(dich(0, -w / 2, 0)): a, b, c, d = khung_c(NHOM, w, h, .042, .024, .05); k_(a, b, c, d); [o("tay_nam", x, x + .012, h * .42, h * .58, .024, .030, .002) for x in (.016, w - .028)]
def hat():
    """cánh hất nhôm kính: bản lề ở mép trên, gốc giữa đỉnh, khổ 1,0 x 1,30"""
    w, h = 1.0, 1.30
    with dat(dich(0, -w / 2, -h)): a, b, c, d = khung_c(NHOM, w, h, .046, .040, .05); k_(a, b, c, d); nep(NHOM, a, (c + d) / 2, b, (c + d) / 2, .030); hop("tay_nam", (-.012, w / 2, .03), (.02, .10, .018), .004, 2)

# ---- cửa chính hai cánh, khổ 1,10 x 2,25
W, H = 1.10, 2.25
def hai(f):
    for s in (1, -1):
        with dat(dich(0, s * W / 2, 0) @ co(1, -s, 1)): f(W / 2 - .002, H)
def tay_dai(m="tay_nam", z=1.05, L=.5): [ong(m, [(.036, W / 2 - .06, z - L * .36), (.075, W / 2 - .06, z - L * .36)], .006, 8, 1) or ong(m, [(.036, W / 2 - .06, z + L * .36), (.075, W / 2 - .06, z + L * .36)], .006, 8, 1)]; ong(m, [(.075, W / 2 - .06, z - L / 2), (.075, W / 2 - .06, z + L / 2)], .011, 12, 1)
def tay_gat(w): hop("tay_nam", (.040, w - .045, 1.02), (.008, .042, .19), .006, 2); ong("tay_nam", [(.040, w - .045, 1.05), (.074, w - .045, 1.05), (.078, w - .062, 1.05), (.076, w - .15, 1.045)], .0085, 10, 3); tron("tay_nam", [(0, .004), (.011, .004), (.012, 0)], (.044, w - .045, .97), "d", 12)
def cc_pano():
    def f(w, h):
        a, b, c, d = khung_c(SON, w, h, .085, .040, .17, .09); Z = [c, c + .52, c + .66, d]; [tam(SON, a, b, z0, z1 - .07 if z1 < d else z1, .040) for z0, z1 in zip(Z[:-1], Z[1:])]; [o(SON, a, b, z - .07, z, .001, .039, .003) for z in Z[1:3]]; tay_gat(w)
    hai(f); o(SON, -.018, .018, .02, H - .02, .036, .048, .004)
def cc_kinh():
    def f(w, h):
        a, b, c, d = khung_c(SON, w, h, .080, .040, .16, .08); g = c + .62; tam(SON, a, b, c, g - .08, .040); o(SON, a, b, g - .08, g, .001, .039, .003); k_(a, b, g, d, "kinh_mo"); z = d - (b - a); nep(SON, a, z, b, z, .024); [nep(SON, a + (b - a) * i / 3, g, a + (b - a) * i / 3, z, .016) for i in (1, 2)]; nep(SON, a, (g + z) / 2, b, (g + z) / 2, .016)
        for r in ((b - a) * .5, (b - a) * .97): P = [(b - r * math.cos(t * pi / 16), z + r * math.sin(t * pi / 16)) for t in range(9)]; [nep(SON, *p, *q, .016) for p, q in zip(P[:-1], P[1:])]
        tay_gat(w)
    hai(f); o(SON, -.018, .018, .02, H - .02, .036, .048, .004)
def cc_phang():
    """cửa gỗ phẳng hiện đại: rãnh ngang, chỉ kim loại, tay nắm dài"""
    def f(w, h):
        o(SON, 0, w, 0, h, 0, .030); Z = [0, .30, .62, .94, 1.26, 1.58, 1.90, h]; [o(SON, .002, w - .002, z0 + .004, z1 - .004, .026, .040, .002) for z0, z1 in zip(Z[:-1], Z[1:])]; [o("vien_kim", .05, w - .05, z - .003, z + .003, .030, .0385) for z in Z[1:-1:2]]; tay_dai() if False else None
        for z in (.86, 1.34): ong("tay_nam", [(.036, w - .075, z), (.080, w - .075, z)], .006, 8, 1)
        ong("tay_nam", [(.080, w - .075, .74), (.080, w - .075, 1.46)], .012, 12, 1)
    hai(f)
def cc_nhom():
    def f(w, h):
        a, b, c, d = khung_c(NHOM, w, h, .060, .046, .10, .06); k_(a, b, c, d); [o(NHOM, a, b, z - .022, z + .022, .002, .044, .002) for z in (.78, 1.12)]; o(NHOM, a, b, c, .78, .012, .020); [o(NHOM, a + (b - a) * i / 6 - .004, a + (b - a) * i / 6 + .004, c, .78, .018, .026) for i in range(1, 6)]; tay_gat(w)
    hai(f)
def cc_cnc():
    """cửa sắt cắt hoa văn trên nền kính mờ"""
    def f(w, h):
        a, b, c, d = khung_c(SON, w, h, .055, .040, .10, .06); k_(a, b, c, d, "kinh_mo"); o(SON, a, b, c, .52, .010, .030); tam(SON, a, b, c, .52, .040); o(SON, a, b, .52, .56, .001, .039); q = random.Random(3); P = [(a, .56)]
        for z0, z1 in ((.62, 1.25), (1.05, 1.80), (1.50, 2.15)): [nep(SON, *p, *r, .020) for p, r in (((a, z0), (b, z1)), ((a, z1 - .05), (b, z0 + .12)))]
        for z, r in ((.98, .11), (1.55, .14), (1.95, .08)): m = (a + b) / 2 + (.03 if z > 1.2 else -.04); T = [(m + r * math.cos(t * pi / 9), z + r * math.sin(t * pi / 9)) for t in range(19)]; [nep(SON, *p, *u, .018) for p, u in zip(T[:-1], T[1:])]
        for z in (.86, 1.34): ong("tay_nam", [(.036, w - .040, z), (.080, w - .040, z)], .006, 8, 1)
        ong("tay_nam", [(.080, w - .040, .80), (.080, w - .040, 1.40)], .011, 12, 1)
    hai(f)
def cc_sat():
    """cửa sắt pano tôn, trên kính mờ có chấn song: kiểu nhà thập niên 90, sơn mới"""
    def f(w, h):
        a, b, c, d = khung_c(SON, w, h, .045, .034, .06, .045); o(SON, a, b, c, 1.12, .010, .016); Z = [c + .03, .56, 1.08]; [luoi(SON, [[V((.016, a + .04, z0 + .03)), V((.016, b - .04, z0 + .03)), V((.016, b - .04, z1 - .03)), V((.016, a + .04, z1 - .03))], [V((.030, a + .08, z0 + .07)), V((.030, b - .08, z0 + .07)), V((.030, b - .08, z1 - .07)), V((.030, a + .08, z1 - .07))], [V((.022, (a + b) / 2, (z0 + z1) / 2))] * 4], True) for z0, z1 in zip(Z[:-1], Z[1:])]; o(SON, a, b, 1.12, 1.16, .001, .033); k_(a, b, 1.16, d, "kinh_mo"); n = 5; [ong(SON, [(.030, a + (b - a) * i / n, 1.16), (.030, a + (b - a) * i / n, d)], .006, 6, 1) for i in range(1, n)]; [nep(SON, a, z, b, z, .012) for z in (1.45, 1.90)]; tay_gat(w)
    hai(f)
CC = {f.__name__: f for f in (cc_pano, cc_kinh, cc_phang, cc_nhom, cc_cnc, cc_sat)}
def canh(k, di, s):
    w, h = (.55, 2.18) if di else (.60, 1.30)
    with dat(co(1, s, 1) @ dich(-.041)): KIEU[k](w, h, di)      # trục bản lề nằm ở mặt ngoài cánh -> mở hết cỡ vẫn không lún tường
if __name__ == "__main__":
    A = sys.argv[sys.argv.index("--") + 2:]; anh = "anh" in A
    if "tat_ca" in A:
        for k in KIEU:
            for di in (False, True):
                for s, t in ((1, "t"), (-1, "p")): canh(k, di, s); xuat("%s_%s_%s" % ("cd" if di else "cs", k, t))
        for f in (truot, hat): f(); xuat("cs_" + f.__name__)
    for t in CC:
        if t in A or "tat_ca" in A: CC[t](); xuat(t); anh and chup(t, ((-24, 6),), 500, 800, xa=.8)
    if "xem" in A:        # một tấm ảnh: đủ các kiểu cánh xếp hàng
        for i, k in enumerate(KIEU):
            with dat(dich(0, i * .75, 1.6)): canh(k, False, 1)
        with dat(dich(0, 7.6, 1.6)): truot()
        with dat(dich(0, 8.6, 2.9)): hat()
        for i, k in enumerate(CC):
            with dat(dich(0, .4 + i * 1.5, .05)): CC[k]()
        xuat("_xem_cua"); chup("_xem_cua", ((-8, 3),), 1800, 760, xa=.66)
