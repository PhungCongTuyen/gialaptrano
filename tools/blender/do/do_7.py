# đồ quán trà đá, từng món RỜI để bà bán nước cầm, bưng, rót, rửa, thu dọn (quan_tra.gd). Gốc = đáy, giữa món (ô: chân cán).
import sys, os; sys.path.insert(0, os.path.dirname(__file__))
from do_3 import *
from do_3 import _vo_ghe
from do_2 import coc, dia
q = random.Random(8)
def qt_ban():
    W, D, z = 1.05, .60, .46; m = "go"; [hop(m, (-D / 2 + .049 + i * .100, 0, z - .011), (.096, W, .022), .005, 3) for i in range(6)]; [hop(m, (a * (D / 2 - .05), b * (W / 2 - .06), z / 2 - .012), (.040, .040, z - .022), .005) for a in (1, -1) for b in (1, -1)]; [hop(m, (a * (D / 2 - .05), 0, z - .045), (.022, W - .16, .040), .004) for a in (1, -1)]; [hop(m, (0, b * (W / 2 - .06), z - .045), (D - .14, .022, .040), .004) for b in (1, -1)]
def qt_hang():
    """khay nhôm: lọ kẹo, lạc, hướng dương + thuốc lá, bật lửa, đĩa bánh"""
    P = bo([(-.13, -.31), (.13, -.31), (.13, .31), (-.13, .31)], .03); dun("nhom", P, 0, .003, .001, "dn"); ong("nhom", [(a, b, .012) for a, b in P + [P[0]]], .005, 8, 1, kin=True); z = .003
    for k, mk in enumerate(("keo_lac", "keo_xanh", "huong_duong", "keo_hong")):
        c = V((-.062, -.226 + k * .150, z)); r = .062; h = .170; tron("kinh_xe", [(0, .003), (r * .9, 0), (r, .010), (r, h * .78), (r * .80, h * .90), (r * .78, h), (r * .74, h), (r * .75, h * .90), (r * .95, h * .77), (r * .95, .012), (0, .008)], c, "c", 32); tron("nhua_ghe", [(r * .84, h - .012), (r * .86, h - .010), (r * .86, h + .014), (r * .80, h + .020), (.016, h + .021), (.014, h + .034), (0, h + .035)], c, "c", 32); lv = h * q.uniform(.5, .72)
        for _ in range(110 if k != 2 else 190):
            a = q.uniform(0, 6.28); b = r * .86 * math.sqrt(q.random()); p = c + V((b * math.cos(a), b * math.sin(a), q.uniform(.012, lv))); X = quay(q.uniform(0, 360)) @ quay(q.uniform(0, 180), "d")
            if b > r * .55 or p.z - z > lv * .8: hop(mk, p, (.026, .013, .009) if k != 2 else (.013, .006, .004), .003, 1, X) if k in (0, 2) else (tron(mk, [(0, -.007), (.007, -.004), (.008, 0), (.007, .004), (0, .007)], p, X.to_3x3() @ V((0, 0, 1)), 8), ong("nhua_trong", [p - X.to_3x3() @ V((.012, 0, 0)), p + X.to_3x3() @ V((.012, 0, 0))], .0022, 4, 1))
    [hop_nhan(39, (.072, -.262 + (k % 4) * .058, z + .012 + (k // 4) * .0225), (.088, .056, .022)) for k in range(8)]; [hop("nhua_ghe" if k % 2 else "nhua_nap", (.072, -.022 + k * .028, z + .006), (.075, .022, .011), .004) for k in range(2)]
    dia((.055, .180, z), .070); [goi(36, (.055 + q.uniform(-.015, .015), .180 + q.uniform(-.015, .015), z + .014 + k * .011), .05, .072, .012, quay(q.uniform(0, 360)) @ quay(90, "n") @ dich(0, 0, -.036), 5) for k in range(4)]
def qt_gio():
    """giỏ mây ủ ấm, hai quai bên, cổ lót vải đỏ; lòng rỗng"""
    r = .110; H_ = .165; R_ = lambda t: r + .012 * math.sin(pi * t)
    [ong("may", [V(((R_(t) + .003 * math.sin(a * 14 + k * pi)) * math.cos(a), (R_(t) + .003 * math.sin(a * 14 + k * pi)) * math.sin(a), .006 + t * H_)) for a in [2 * pi * i / 84 for i in range(85)]], .0046, 6, 1, kin=True) for k, t in enumerate([i / 19 for i in range(20)])]; [ong("may", [V(((R_(t) + .002) * math.cos(a), (R_(t) + .002) * math.sin(a), t * (H_ + .008))) for t in (0, .33, .66, 1)], .0036, 6, 3) for a in [2 * pi * i / 28 for i in range(28)]]
    tru("may", (0, 0, 0), r - .002, .010); tron("vai_do", [(r + .008, .155), (r + .011, .172), (r + .002, .184), (r - .014, .180), (r - .020, .150), (r - .020, .030), (0, .020)], n=44)
    for s in (1, -1): ong("may", [(-.035, s * (r + .006), .125), (-.030, s * (r + .030), .160), (0, s * (r + .038), .172), (.030, s * (r + .030), .160), (.035, s * (r + .006), .125)], .0060, 9, 8)
def qt_am():
    """ấm tích sứ trắng: vòi quay về trước (d), quai dây đồng vòng trên nắp"""
    B = [(0, .003), (.052, 0), (.055, .004), (.066, .020), (.080, .060), (.083, .095), (.076, .130), (.058, .152), (.044, .160), (.044, .166), (.050, .168), (.049, .173), (.030, .184), (.012, .188), (.009, .194), (.013, .203), (.009, .211), (0, .212)]; tron("su", B, n=52); [tron("vien_am", [(a, b), (a + .0008, b + .001), (a, b + .002)], n=52) for a, b in ((.0592, .1505), (.0505, .1690))]
    ong("su", [(.066, 0, .085), (.094, 0, .098), (.112, 0, .128), (.122, 0, .158), (.134, 0, .170)], [.019, .015, .011, .0085, .0075], 18, 7); ong("vien_am", [(.1335, 0, .1692), (.1352, 0, .1712)], .0079, 16, 1)
    for s in (1, -1): ong("su", [(s * .060, 0, .148), (s * .070, 0, .160), (s * .066, 0, .170), (s * .056, 0, .163)], .0045, 8, 5)
    ong("dong_tho", [(.066, 0, .158), (.072, 0, .195), (.066, 0, .250), (.046, 0, .284), (0, 0, .290), (-.046, 0, .284), (-.066, 0, .250), (-.072, 0, .195), (-.066, 0, .158)], .0032, 10, 8); ong("may", [(.046, 0, .284), (0, 0, .290), (-.046, 0, .284)], .0085, 12, 8)
def qt_khay():
    hop("inox", (0, 0, .002), (.24, .36, .004), .001); P = bo([(-.12, -.18), (.12, -.18), (.12, .18), (-.12, .18)], .02); ong("inox", [(a, b, .012) for a, b in P + [P[0]]], .004, 8, 1, kin=True)
def qt_coc(): coc((0, 0, 0))
def qt_da():
    for i, (a, b, c) in enumerate(((.009, .008, .010), (-.010, .007, .012), (.002, -.011, .009), (.004, .004, .027), (-.007, -.004, .030))): hop("da_lanh", (a, b, c), (.017, .016, .017), .003, 2, quay(i * 37) @ quay(i * 53, "d"))
def _chai(i): 
    h = .225; r = .031; tron("nhua_trong", [(0, .002), (r * .8, 0), (r, .008), (r, h * .16), (r * .96, h * .18), (r * .96, h * .54), (r, h * .56), (r * .92, h * .64), (r * .55, h * .88), (r * .40, h * .92), (r * .40, h * .985), (r * .33, h * .985)], n=26); nhan_tru(i, (0, 0, h * .18), r * .975, h * .36, 26); tron("nhua_trong", [(r * .40, h * .905), (r * .52, h * .910), (r * .40, h * .915)], n=20)
def qt_chai_1(): _chai(31)
def qt_chai_2(): _chai(27)
def qt_chai_3(): _chai(30)
def qt_nap():
    r = .031; tron("nhua_nap", [(r * .30, .001), (r * .44, 0), (r * .46, .002), (r * .46, .015), (r * .40, .018), (0, .018)], n=24); [hop("nhua_nap", (r * .465 * math.cos(g), r * .465 * math.sin(g), .008), (.0012, .0012, .012), 0, 1, quay(math.degrees(g))) for g in [2 * pi * i / 24 for i in range(24)]]
def qt_ket():
    """két nhựa 3 x 4 ngăn"""
    W, D, H_ = .345, .265, .110; m = "nhua_ban"
    for s in (1, -1): dun(m, bo([(-W / 2, 0), (W / 2, 0), (W / 2, H_), (-W / 2, H_)], .012), s * (D / 2) - .003, s * (D / 2) + .003, .0015, "nc"); dun(m, bo([(-D / 2, 0), (D / 2, 0), (D / 2, H_), (-D / 2, H_)], .012), s * (W / 2) - .003, s * (W / 2) + .003, .0015, "dc")
    hop(m, (0, 0, .004), (D, W, .006), .002); [hop(m, (0, -W / 2 + W * i / 4, .040), (D - .004, .003, .066), 0) for i in (1, 2, 3)]; [hop(m, (-D / 2 + D * i / 3, 0, .040), (.003, W - .004, .066), 0) for i in (1, 2)]; P = [(-D / 2, -W / 2), (D / 2, -W / 2), (D / 2, W / 2), (-D / 2, W / 2)]; ong(m, [(a, b, H_) for a, b in bo(P, .014) + [bo(P, .014)[0]]], .0062, 8, 1, kin=True)
def qt_xo():
    tron("ro_nhua", [(0, .004), (.095, 0), (.108, .008), (.124, .150), (.134, .158), (.134, .164), (.121, .164), (.103, .012), (0, .009)], n=48)
def qt_thau():
    tron("nhom", [(0, .003), (.130, 0), (.140, .006), (.186, .105), (.200, .110), (.204, .114), (.200, .118), (.182, .113), (.134, .012), (0, .008)], n=64); [tron("nhom", [(.1505, .034 + k * .03), (.1525 + k * .013, .036 + k * .03), (.1520 + k * .013, .038 + k * .03)], n=64) for k in range(2)]
def qt_xo_da():
    """thùng đá nhựa, miệng loe, đá viên đầy"""
    tron("nhua_ghe", [(0, .004), (.105, 0), (.114, .008), (.135, .210), (.146, .216), (.146, .224), (.130, .224), (.108, .014), (0, .010)], n=52); [ong("nhua_ghe", [(-.03, s * .139, .195), (-.028, s * .160, .190), (.028, s * .160, .190), (.03, s * .139, .195)], .006, 8, 6) for s in (1, -1)]
    for i in range(170):
        a = q.uniform(0, 6.28); b = .118 * math.sqrt(q.random()); z = .165 + .030 * (1 - (b / .118) ** 2) + q.uniform(-.012, .006); hop("da_lanh", (b * math.cos(a), b * math.sin(a), z), (.021, .020, .021), .003, 2, quay(q.uniform(0, 360)) @ quay(q.uniform(0, 90), "d"))
def qt_muoi():
    """muôi xúc đá: gốc = giữa cán, lòng muôi về trước"""
    ong("inox", [(-.075, 0, 0), (0, 0, .002), (.055, 0, 0), (.080, 0, -.010)], [.0065, .0060, .0052, .0050], 10, 6); G = []
    for i in range(9):
        t = i / 8; w = .031 * math.sin(pi * (.16 + .62 * t)) ** .6; G.append([V((.078 + .072 * t, w * math.cos(g), -.012 - .020 * math.sin(pi * min(1, .15 + t * .75)) * math.sin(g) + .004 * t)) for g in [pi * j / 14 for j in range(15)]])
    vo("inox", G, .0012)
def _khan(k):
    """0 trải trên bàn, 1 gấp lót dưới bàn tay để lau, 2 vo trong nắm tay (trục nắm = ngang n, đuôi khăn rủ về -n)"""
    G = []
    for i in range(25):
        u = -1 + i / 12; h = []
        for j in range(33):
            v = -1 + j / 16
            if k == 0: h.append(V((u * .085 + .004 * nh((u, v, 1), 2), v * .068 + .004 * nh((u, v, 5), 2), .0035 + .0035 * (1 + nh((u * 1.4, v * 1.4, 0), 1.7)) * .7)))
            elif k == 1: e = max(abs(u) ** 3, abs(v) ** 3); h.append(V((u * .074 + .004 * nh((u, v, 1), 2.4), v * .060 + .005 * nh((v, u, 5), 2.4), .0025 + .0095 * (1 - e) + .0022 * nh((u * 2, v * 2, 3), 2) * (.3 + e))))
            else:
                x = v * (.150 if v < 0 else .058); g = pi * u * 1.12; e = max(0, abs(x) - .040) / (.110 if v < 0 else .018); loe = min(1, e) ** .8; r = .0150 + (.017 if v < 0 else .010) * loe + (.0006 * u); r *= 1 + (.05 + .30 * loe) * math.cos(4 * g + 1.3 + x * 14) + .10 * loe * nh((g, x * 20, 2), 1.5); h.append(V((r * math.sin(g) * 1.05, x + .006 * loe * nh((g * .8, 1, x * 9), 1.3), r * math.cos(g) - .005 + (-.006 * loe if v < 0 else 0))))
        G.append(h)
    vo("vai_do", G, .0022)
def qt_khan(): _khan(0)
def _khay_nho(k):
    tron("ro_nhua" if k else "nhom", [(0, .002), (.086, 0), (.098, .010), (.101, .010), (.088, -.0005 + .003), (0, .004)], n=48); z = .004
    if k: [goi(36, (.030 + q.uniform(-.012, .012), .02 + q.uniform(-.012, .012), z + .010 + j * .010), .044, .064, .010, quay(q.uniform(0, 360)) @ quay(90, "n") @ dich(0, 0, -.032), 5) for j in range(3)]
    else: [hop("huong_duong", (.034 + q.gauss(0, .017), .018 + q.gauss(0, .017), z + .004 + q.uniform(0, .010)), (.0115, .0050, .0024), .0010, 1, quay(q.uniform(0, 360)) @ quay(q.uniform(-35, 35), "n")) for _ in range(150)]
    x, y = -.048, -.028; tron("nhom", [(0, .003), (.030, .001), (.034, .004), (.038, .022), (.041, .022), (.037, .020), (.032, .006), (0, .006)], (x, y, z), "c", 32); tron("tro_tan", [(0, .008), (.018, .0075), (.030, .006)], (x, y, z), "c", 20)
    for g in ((.4, 3.4) if k else (1.2, 2.6, 5.0)): a, b = math.cos(g), math.sin(g); ong("giay_trang", [(x + .010 * a, y + .010 * b, z + .010), (x + .025 * a, y + .025 * b, z + .015)], .0038, 9, 1); ong("dau_loc", [(x + .025 * a, y + .025 * b, z + .015), (x + .037 * a, y + .037 * b, z + .019)], .0039, 9, 1)
def qt_khay_1(): _khay_nho(0)
def qt_khay_2(): _khay_nho(1)
def qt_ban_nhua():
    m = "nhua_ban"; h = .398; _vo_ghe(m, .262, .236, h, .040, .040, (.310, .335), 0, .80, 0, .0034); E_ = lambda a, r, c: [V((x, y, c)) for x, y, *_ in vuong(a, a, r)]; z = h + .021
    luoi(m, [E_(.236, .040, h - .004), E_(.250, .046, h), E_(.255, .048, h + .008), E_(.254, .048, h + .018), E_(.249, .046, h + .0245), E_(.243, .044, h + .0250), E_(.238, .042, h + .0225), E_(.236, .042, z), E_(.10, .02, z), E_(.004, .002, z)], True)
    for i in range(-8, 9): [ong(m, [(i * .0265, -.225, z), (i * .0265, .225, z)] if k else [(-.225, i * .0265, z), (.225, i * .0265, z)], .0010, 5, 1) for k in (0, 1)]
    for k in range(4):
        with dat(quay(90 * k)): [hop(m, (.2475, -.17 + i * .0425, .366), (.004, .005, .052), .0015, 1) for i in range(9)]; [dun(m, [(s * .182, .311), (s * .112, .311), (s * .186, .235)], .2505, .2540, .0006, "nc", 1) for s in (1, -1)]
def qt_o_de():
    tron("be_tong_do", [(0, 0), (.20, 0), (.215, .015), (.215, .075), (.20, .090), (.040, .095)], n=48); tron("son_ke", [(.0225, .09), (.0225, .36), (.0195, .37), (.0195, .10)], n=22); bulong("crom", (.0225, 0, .28), "d", .008, .020)
# ---- ô: cán + tán, 5 nấc từ mở (0) tới cụp (1); gốc = chân cán, cắm vào đế ở độ cao .10
def _o(t):
    n = 8; R_, zt, zm = 1.28, 2.36, 1.92; tron("son_ke", [(.0170, 0), (.0170, 1.25)], n=22); tron("son_ke", [(.0140, 1.20), (.0140, zt + .02)], n=20); tron("nhua_nham", [(.0175, 1.23), (.0245, 1.235), (.0245, 1.29), (.0145, 1.30)], n=24); bulong("crom", (.0245, 0, 1.26), "d", .009, .022); tron("nhua_nham", [(0, zt + .02), (.030, zt + .02), (.024, zt + .045), (.008, zt + .075), (0, zt + .08)], n=24)
    L_ = math.hypot(R_, zt - zm); a0 = math.atan2(zt - zm, R_); al = a0 + (math.radians(87.6) - a0) * t; ca, sa = math.cos(al), math.sin(al)          # gọng gập quanh chóp
    m0 = L_ * .52; tay = .585          # thanh chống: từ con chạy tới giữa gọng
    x1, z1 = m0 * ca, zt - m0 * sa; zc = z1 - math.sqrt(max(.0004, tay * tay - (x1 - .030) ** 2)); tron("nhua_nham", [(.0155, zc - .035), (.032, zc - .030), (.032, zc + .015), (.0155, zc + .018)], n=24)
    def g_(s, g, ra=0.): cong = .035 * math.sin(pi * s) * (1 - t); r = s * L_ * ca + .012 + ra; return V((r * math.cos(g), r * math.sin(g), zt - s * L_ * sa + cong))
    def mat(s, g):          # vải: mở thì võng giữa hai gọng, cụp thì gấp vào trong giữa hai gọng
        k = (g / (2 * pi / n)) % 1; v = 1 - abs(2 * k - 1); g0 = math.floor(g / (2 * pi / n) + 1e-9) * 2 * pi / n; A, B = g_(s, g0), g_(s, g0 + 2 * pi / n); p = A.lerp(B, k); r = math.hypot(p.x, p.y); e = V((math.cos(g), math.sin(g), 0)); nep = math.sin(k * pi) ; p = e * max(.018, r * (1 - .45 * t * nep) + .050 * t * s * nep * math.sin(k * 6 * pi + s * 3) ** 2) + V((0, 0, p.z)); p.z -= .050 * (1 - t) * v ** 1.3 * math.sin(pi * min(1, s * .80)); return p + V((0, 0, -.006 * nh((p.x, p.y, 0), 5) * (1 - t)))
    for k in range(n):
        mk = "bat_do" if k % 2 else "bat_kem"; G = [[mat(s, 2 * pi * (k + u) / n) for u in [j / 12 for j in range(13)]] for s in [.015 + .985 * i / 16 for i in range(17)]]; luoi(mk, G); luoi(mk, [h[::-1] for h in G]); E = V((0, 0, -1))
        D_ = [[p + E * (.055 * i + (.022 * abs(math.sin(j * pi / 4)) if i == 3 else 0)) + V((p.x, p.y, 0)) * .010 * i * (1 - t) for j, p in enumerate(G[-1])] for i in range(4)]; luoi(mk, D_); luoi(mk, [h[::-1] for h in D_]); g = 2 * pi * k / n; Q = [g_(s, g, -.006) - V((0, 0, .008 * (1 - t))) for s in (.03, .35, .7, .99)]; e = V((math.cos(g), math.sin(g), 0)); f = V((-math.sin(g), math.cos(g), 0)); up = V((0, 0, 1))
        def que(a, b, r): d_ = (b - a).normalized(); s1 = f; s2 = d_.cross(f).normalized(); luoi("son_ke", [[p + s1 * r * math.cos(j * pi / 3) + s2 * r * math.sin(j * pi / 3) for j in range(6)] for p in (a, b)], True)
        [que(a, b, .0045) for a, b in zip(Q[:-1], Q[1:])]; que(V((0, 0, zc)) + e * .030, g_(.52, g, -.012), .0042)
def _canh(ben):          # một cánh cửa nhà bà (kiểu cc_kinh, dài 0,55), gốc = bản lề; tay kéo đứng ở CẢ HAI mặt
    import do_6; giu = []; cu = do_6.hai; tg = do_6.tay_gat; do_6.hai = lambda f: giu.append(f)
    def tay(w):
        x = w - .060
        for a, b in ((.038, .080), (.002, -.040)): ong("tay_nam", [(a, x, .940), (b, x, .945), (b, x, .965), (b, x, 1.135), (b, x, 1.155), (a, x, 1.160)], .0080, 12, 4); [tron("tay_nam", [(0, 0), (.013, 0), (.012, .003 if b > a else -.003), (0, .003 if b > a else -.003)], (a + (.002 if b > a else -.002), x, z), "d", 14) for z in (.940, 1.160)]
        hop("tay_nam", (.041, x, .86), (.004, .034, .060), .001, 2); hop("tay_nam", (-.001, x, .86), (.004, .034, .060), .001, 2)
    do_6.tay_gat = tay; do_6.cc_kinh(); do_6.hai = cu; do_6.tay_gat = tg; KHO.clear(); UV.clear()
    do_6.tay_gat = tay
    with dat(co(1, ben, 1)): giu[0](.548, 2.25)
    do_6.tay_gat = tg
def qt_canh_l(): _canh(1)
def qt_canh_r(): _canh(-1)
BANG = {f.__name__: f for f in (qt_canh_l, qt_canh_r, qt_ban, qt_hang, qt_gio, qt_am, qt_khay, qt_coc, qt_da, qt_chai_1, qt_chai_2, qt_chai_3, qt_nap, qt_ket, qt_xo, qt_thau, qt_xo_da, qt_muoi, qt_khan, qt_khay_1, qt_khay_2, qt_ban_nhua, qt_o_de)}
def xuat_bien(ten_, ds, nac):
    """lưới ds[0] + các hình biến dạng cùng số đỉnh"""
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    Ks = []
    for f in ds: KHO.clear(); UV.clear(); f(); Ks.append({m: ([tuple(p) for p in P], list(F)) for m, (P, F) in KHO.items()})
    KHO.clear(); UV.clear(); M = Matrix(((0, 1, 0), (-1, 0, 0), (0, 0, 1))); V0 = [[] for _ in ds]; F0 = []; mi = []; ten = list(Ks[0])
    for a, m in enumerate(ten):
        k = len(V0[0]); [V0[i].extend(tuple(M @ V(p)) for p in Ks[i][m][0]) for i in range(len(ds))]; F0 += [tuple(x + k for x in f) for f in Ks[0][m][1]]; mi += [a] * len(Ks[0][m][1])
    assert len({len(v) for v in V0}) == 1
    me = bpy.data.meshes.new(ten_); me.from_pydata(V0[0], [], F0); [me.materials.append(vl(m)) for m in ten]; me.polygons.foreach_set("material_index", mi); me.polygons.foreach_set("use_smooth", [True] * len(F0)); uv = me.uv_layers.new(name="UVMap")
    for l in me.loops: c = me.vertices[l.vertex_index].co; uv.data[l.index].uv = (c.x, c.y)
    o = bpy.data.objects.new(ten_, me); bpy.context.scene.collection.objects.link(o); o.shape_key_add(name="Goc")
    for i in range(1, len(ds)): s = o.shape_key_add(name=nac[i - 1], from_mix=False); s.data.foreach_set("co", [x for p in V0[i] for x in p])
    o.select_set(True); bpy.context.view_layer.objects.active = o; bpy.ops.export_scene.gltf(filepath=R + "models/do/%s.glb" % ten_, export_format="GLB", use_selection=True, export_animations=False, export_image_format="NONE", export_morph=True, export_morph_normal=True); print("DO", ten_, len(V0[0]), ten)
def xuat_o(): xuat_bien("qt_o", [lambda i=i: _o(i / 4) for i in range(5)], ["nac_%d" % i for i in range(1, 5)])
def xuat_khan(): xuat_bien("qt_khan", [lambda i=i: _khan(i) for i in range(3)], ["lot", "nam"])
if __name__ == "__main__":
    for t in sys.argv[sys.argv.index("--") + 2:] or list(BANG) + ["qt_o"]:
        if t == "qt_o": xuat_o()
        elif t == "qt_khan": xuat_khan()
        else: BANG[t](); xuat(t)
