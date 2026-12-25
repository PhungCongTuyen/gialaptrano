# đồ dựng tay chi tiết - phần 3: thùng rác nhựa 240 lít (đóng nắp / đầy rác), ghế nhựa thấp, bàn nhựa thấp, ô che của quán trà đá
import sys, os; sys.path.insert(0, os.path.dirname(__file__))
from do_2 import *
def vuong(a, b, r, nt=(-1, -.86, -.76, -.72, -.5, -.25, 0, .25, .5, .72, .76, .86, 1), nc=6):
    """viền chữ nhật bo góc nửa cạnh a (dài d), b (ngang n): [(x, y, nx, ny, cạnh, t)]"""
    o = []
    for k, (ux, uy, L, D) in enumerate(((0, 1, b, a), (-1, 0, a, b), (0, -1, b, a), (1, 0, a, b))):      # cạnh trước, trái, sau, phải
        nx, ny = uy, -ux; f = L - r
        for t in nt: o.append((nx * D + ux * f * t, ny * D + uy * f * t, nx, ny, k, t))
        for i in range(1, nc): g = pi / 2 * i / nc; cx, cy = nx * (D - r) + ux * f, ny * (D - r) + uy * f; vx, vy = nx * math.cos(g) + ux * math.sin(g), ny * math.cos(g) + uy * math.sin(g); o.append((cx + vx * r, cy + vy * r, vx, vy, k, 2))
    return o
def vo_lo(m, G, giu, day=.0028):
    """vỏ mỏng khép vòng có khoét lỗ. G[i][j] = (điểm, pháp tuyến); giu(i, j) = còn mặt hay không"""
    a, b = len(G), len(G[0]); P = [p for h in G for p, n in h] + [V(p) - V(n) * day for h in G for p, n in h]; k = a * b; F = []; co_ = lambda i, j: 0 <= i < a - 1 and giu(i, j % b)
    for i in range(a - 1):
        for j in range(b):
            if not co_(i, j): continue
            q = (i * b + j, i * b + (j + 1) % b, (i + 1) * b + (j + 1) % b, (i + 1) * b + j); F += [q, tuple(x + k for x in q[::-1])]
            for e, (x, y) in (((i - 1, j), (0, 1)), ((i, j + 1), (1, 2)), ((i + 1, j), (2, 3)), ((i, j - 1), (3, 0))):
                if not co_(*e): F.append((q[y], q[x], q[x] + k, q[y] + k))
    them(m, P, F)
def tui(m, c, r, cao, hat=0, X=None, that=True):
    """túi rác nhăn, cột miệng"""
    M = dich(*c) @ (X or Matrix()); G = []
    for i in range(27):
        t = i / 26; g = -pi / 2 + pi * t; h = []
        for j in range(44):
            a = 2 * pi * j / 44; e = V((math.cos(a), math.sin(a), 0)); R_ = r * math.cos(g) ** .72 * (1 + .16 * nh((math.cos(a) * 1.5, math.sin(a) * 1.5, t * 2 + hat), 1.3) + .07 * abs(nh((math.cos(a) * 3, math.sin(a) * 3, t * 4 + hat), 2.4))); z = cao * (.5 + .5 * math.sin(g)) * (1 + .06 * nh((math.cos(a), math.sin(a), hat), 2)); chum = max(0, (t - .72) / .28); R_ = R_ * (1 - .55 * chum) + .010 * chum * math.sin(a * 9 + hat); h.append(M @ (e * R_ + V((0, 0, z))))
        G.append(h)
    luoi(m, G, True)
    if that: ong(m, [M @ V(p) for p in ((0, 0, cao * .95), (.004, .002, cao * 1.03), (.012, .010, cao * 1.10))], [.020, .011, .024], 14, 5); [vo(m, [[M @ V((math.cos(q) * u * .055 + .008 * v, math.sin(q) * u * .055, cao * 1.06 + .05 * u + .014 * v * math.sin(u * 5 + q))) for v in (-1, -.3, .3, 1)] for u in (.1, .4, .7, 1)], .0012) for q in (.4, 2.3, 4.5)]
def _thung(day_):
    m = "nhua_thung"; H = .955
    S = [(.040, .055, .215, .205, .05), (.050, .055, .232, .222, .06), (.12, .050, .245, .228, .07), (.235, .046, .256, .236, .07), (.262, .044, .258, .238, .07), (.300, .010, .293, .241, .07), (.33, .006, .300, .243, .07), (.60, .003, .320, .258, .07), (.86, .000, .337, .272, .07), (.905, 0, .340, .275, .07)]
    G = []
    for c, dc, a, b, r in cat(S, 5):
        G.append([(V((x + dc, y, c)) + V((nx, ny, 0)) * ((.0035 if (abs(t) < .80 and k != 2 and .36 < c < .83) else 0)), V((nx, ny, 0))) for x, y, nx, ny, k, t in vuong(a, b, r, tuple(-1 + i / 10 for i in range(21)))])
    vo_lo(m, G, lambda i, j: True, .004); n = len(G[0]); them(m, [p for p, _ in G[0]], [tuple(range(n))])
    # vành cổ hai bậc, gân tăng cứng quanh dưới vành
    vien = lambda a, b, r, c, o=0: [V((x + o, y, c)) for x, y, *_ in vuong(a, b, r)]
    luoi(m, [vien(.341, .276, .07, .896), vien(.366, .296, .075, .900), vien(.370, .300, .077, .905), vien(.372, .302, .078, .940), vien(.368, .298, .076, .944), vien(.352, .283, .072, .945), vien(.351, .282, .072, H), vien(.336, .267, .068, H), vien(.333, .264, .066, .90)], True)
    for x, y, nx, ny, k, t in vuong(.341, .276, .07, tuple(-1 + i / 5 for i in range(11)), 3):
        if k == 2 and abs(t) < .9: continue
        g = math.degrees(math.atan2(ny, nx))
        with dat(dich(x, y, .898) @ quay(g)): dun(m, [(-.002, 0), (.022, 0), (-.002, -.050)], -.0016, .0016, .0004, "dc", 1)
    # mép trước để xe nâng móc, gờ đáy, chân trượt
    hop(m, (.352, 0, .872), (.030, .40, .010), .003); [hop(m, (.350, -.17 + i * .0425, .884), (.024, .004, .030), .001, 1) for i in range(9)]; [hop(m, (.20, s * .13, .030), (.12, .05, .036), .010) for s in (1, -1)]
    # tay đẩy sau + bản lề
    zt = .925; ong(m, [(-.425, -.215, zt), (-.425, .215, zt)], .0155, 18, 1); [ong(m, [(-.345, s * .235, zt - .012), (-.40, s * .235, zt - .006), (-.425, s * .215, zt)], [.017, .017, .0155], 16, 6) for s in (1, -1)]; [hop(m, (-.390, y, zt - .008), (.075, .012, .034), .004) for y in (-.09, .09)]; [tron(m, [(0, -.020), (.016, -.020), (.016, .020), (0, .020)], (-.388, s * .150, .955), "n", 20) for s in (1, -1)]; ong("thep_den", [(-.388, -.185, .955), (-.388, .185, .955)], .005, 10, 1)
    # bánh cao su, trục
    ong("thep_den", [(-.235, -.265, .100), (-.235, .265, .100)], .010, 14, 1)
    for s in (1, -1):
        c = (-.235, s * .262, .100); tron("cao_su", [(.066, -.022), (.092, -.022), (.098, -.017), (.100, -.008), (.100, .008), (.098, .017), (.092, .022), (.066, .022), (.066, -.022)], c, "n", 56); tron("nhua_nham", [(0, -.015), (.024, -.015), (.026, -.006), (.066, -.006), (.066, .006), (.026, .006), (.024, .017), (0, .017)], c, "n", 48); [hop("nhua_nham", V(c) + V((.046 * math.cos(q), s * .009, .046 * math.sin(q))), (.044, .010, .007), .002, 2, quay(-math.degrees(q), "n")) for q in [2 * pi * i / 8 for i in range(8)]]; tron("nhom", [(0, 0), (.010, 0), (.010, .004), (0, .005)], V(c) + V((0, s * .017, 0)), (0, s, 0), 18)
    # nắp vồng: vành úp, mặt cong, bậc nổi giữa, tay nắm hai góc, gân
    go = 34 if day_ else 1.2
    with dat(dich(-.388, 0, .957) @ quay(-go, "n") @ dich(.388, 0, 0)):
        L = lambda a, b, r, c, o=.012: [V((x + o, y, c - .030 * ((x) / .38) ** 2 * (1 if c > .03 else .3))) for x, y, *_ in vuong(a, b, r)]
        luoi(m, [L(.360, .290, .072, -.030), L(.366, .296, .076, -.030), L(.367, .297, .077, -.006), L(.362, .292, .078, .012), L(.345, .276, .076, .030), L(.300, .235, .080, .046), L(.262, .198, .07, .053), L(.255, .191, .066, .055), L(.246, .182, .062, .071), L(.236, .172, .056, .076), L(.12, .09, .03, .078), L(.01, .008, .003, .0785)], True, nap=True); luoi(m, [L(.360, .290, .072, -.030), L(.356, .286, .07, -.004), L(.30, .24, .07, .036), L(.01, .008, .003, .066)], True)
        [hop(m, (.352, s * .205, .010), (.050, .085, .016), .006, 3, quay(14, "n")) for s in (1, -1)]; [hop(m, (-.372, s * .150, .006), (.085, .052, .022), .008) for s in (1, -1)]; [ong(m, [(.200 + .012 - .4 * i / 10, y, .0770 - .030 * ((.200 - .4 * i / 10) / .38) ** 2) for i in range(11)], .0030, 8, 1) for y in (-.135, -.105, .105, .135)]; W_ = Matrix(((0, -1, 0, 0), (1, 0, 0, 0), (0, 0, 1, .0772), (0, 0, 0, 1))); chu(m, "240 L", .045, W_, .0022)
    # chữ in trước, tem dán, vết bôi xoá
    M = Matrix(((0, 0, 1, .3445), (1, 0, 0, 0), (0, 1, 0, .60), (0, 0, 0, 1))) @ quay(-3.6, "d"); f = "C:/Windows/Fonts/arialbd.ttf"
    chu("chu_thung", "HÃY BỎ RÁC", .046, M @ Matrix.Translation((0, .075, -.0028)), .0007); chu("chu_thung", "VÀO THÙNG", .046, M @ Matrix.Translation((0, .005, -.0028)), .0007); chu("chu_thung", "Vì phố phường xanh - sạch - đẹp", .0150, M @ Matrix.Translation((0, -.045, -.0028)), .0006)
    them("chu_thung", [M @ V((x, y, -.0022)) for x, y in ((-.16, .122), (.16, .122), (.16, .128), (-.16, .128), (-.16, -.072), (.16, -.072), (.16, -.066), (-.16, -.066))], [(0, 1, 2, 3), (4, 5, 6, 7)])
    with dat(dich(.03, .2645, .55) @ quay(94, "c") @ quay(0)): pass
    hop("giay_trang", (.05, .2600, .66), (.12, .0014, .075), .0003, 1, quay(-3.2, "d") @ quay(6, "n")); chu("den_do", "KHOAN CẮT", .013, Matrix(((-1, 0, 0, .05), (0, 0, 1, .2618), (0, 1, 0, .672), (0, 0, 0, 1))), .0003); chu("den_do", "0912.xxx.xxx", .012, Matrix(((-1, 0, 0, .05), (0, 0, 1, .2608), (0, 1, 0, .648), (0, 0, 0, 1))), .0003)
    if day_:
        q = random.Random(5); hop("muc_den", (0, 0, .80), (.60, .48, .01), 0); tui("tui_den", (.11, -.085, .82), .165, .29, 1); tui("tui_xanh", (-.13, .10, .82), .145, .24, 4, quay(8, "n")); tui("tui_trang", (.165, .105, .84), .135, .22, 7, quay(-6, "d")); tui("tui_den", (-.14, -.11, .78), .140, .22, 9)
        thung((-.02, .02, 1.02), (.22, .16, .12), quay(28) @ quay(-22, "n") @ quay(12, "d"))
        with dat(dich(.245, -.02, .985) @ quay(68, "d") @ quay(20, "n")): chai(31, (0, 0, -.06), .031, .21)
        with dat(dich(.265, .12, .975) @ quay(104, "d")): tron("ly_nhua", [(0, .001), (.026, 0), (.036, .10), (.038, .103), (.035, .10), (.025, .004), (0, .004)], (0, 0, -.05), "c", 24)
        [vo("giay_trang" if i % 2 else "vang_nhat", [[V((.22 + .05 * i % .14, -.18 + i * .09, .975)) + V((u * .05, v * .06, .012 * nh((u * 2 + i, v * 2, i), 1.6))) for v in (-1, -.5, 0, .5, 1)] for u in (-1, -.5, 0, .5, 1)], .0006) for i in range(4)]
def thung_rac(): _thung(False)
def thung_day(): _thung(True)
def _vo_ghe(m, a0, a1, h, r0, r1, dai, vom, mo, buoc, day):
    """chân + thành: a0/a1 nửa cạnh dưới/trên; dai = (đáy, đỉnh) đai ngang; vom = đỉnh ô vòm THỦNG phía trên đai (0 = không có); mo = nửa bề rộng cửa"""
    N_ = 22; MU = 2.5; Z = {round(z, 5) for z in [0, .003, .010, .013] + [dai[0] * i / 7 for i in range(1, 8)] + [dai[0] + .003, dai[1] - .003, dai[1]]}
    Z |= {round(dai[1] + (vom - dai[1]) * math.sin(pi / 2 * i / N_), 5) for i in range(1, N_ + 1)} | {round(vom + (h - vom) * i / 6, 5) for i in range(1, 7)} if vom else {round(dai[1] + (h - dai[1]) * i / 14, 5) for i in range(1, 15)}; Z = sorted(Z)
    T0 = sorted({round(x, 4) for x in [mo * i / 12 * q for i in range(13) for q in (1, -1)] + [(mo + (1 - mo) * i / 7) * q for i in range(1, 8) for q in (1, -1)]}); G = []
    def bien(z):
        """nửa bề rộng ô thủng tại cao độ z"""
        if not vom or z <= dai[1]: return mo
        if z <= vom: return mo * max(0, 1 - ((z - dai[1]) / (vom - dai[1])) ** MU) ** (1 / MU)
        return mo * min(1, (z - vom) / (h - vom))
    for z in Z:
        t0 = z / h; a = a0 + (a1 - a0) * t0; r = r0 + (r1 - r0) * t0; b = bien(z); T_ = tuple(t / mo * b if abs(t) <= mo + 1e-9 else math.copysign(b + (abs(t) - mo) / (1 - mo) * (1 - b), t) for t in T0); h_ = []
        for x, y, nx, ny, k, t in vuong(a, a, r, T_):
            o = .0045 if z <= .010 else 0
            if abs(t) <= 1:
                q = abs(t) - b          # gờ nổi viền quanh ô thủng và cửa chân
                if vom and dai[1] <= z <= vom + .004: o += .0022 * max(0, 1 - max(q, 0) / .07)
                elif dai[0] <= z < dai[1] and abs(t) <= mo: o += .0014
                elif z < dai[0] and q >= -1e-6: o += .0022 * max(0, 1 - q / .07)
            h_.append((V((x + nx * o, y + ny * o, z)), V((nx, ny, 0))))
        G.append(h_)
    P = vuong(a0, a0, r0, tuple(T0)); n = len(P)
    def giu(i, j):
        z = (Z[i] + Z[i + 1]) / 2
        if dai[0] < z < dai[1] or z > (vom or dai[0]): return True
        p, q = P[j], P[(j + 1) % n]; return not (p[4] == q[4] and abs(p[5]) <= mo + 1e-6 and abs(q[5]) <= mo + 1e-6)
    vo_lo(m, G, giu, day); return G
def ghe_thap():
    m = "nhua_ghe"; h = .236; _vo_ghe(m, .150, .121, h, .036, .034, (.078, .102), .205, .74, 0, .0032); E_ = lambda a, r, c: [V((x, y, c)) for x, y, *_ in vuong(a, a, r)]
    luoi(m, [E_(.1210, .034, h), E_(.1205, .034, h + .010), E_(.1175, .034, h + .021), E_(.110, .033, h + .029), E_(.100, .030, h + .0325), E_(.094, .028, h + .0330), E_(.091, .027, h + .0315), E_(.090, .027, h + .0305), E_(.060, .02, h + .0296), E_(.022, .0218, h + .0290)], True); tron(m, [(.022, h + .029), (.0205, h + .0315), (.0175, h + .0315), (.0165, h + .027), (.0165, h + .010)], n=36); tron("muc_den", [(0, h + .012), (.0166, h + .012)], n=24)
    for k in range(1, 5): r = .0225 + k * .0142; ong(m, [V((x, y, h + .0300)) for x, y, *_ in vuong(r, r, r * .42)] + [V((r, -r + r * .42, h + .0300))], .0011, 6, 1, kin=True)
    for i in range(24): q = 2 * pi * i / 24; e = V((math.cos(q), math.sin(q), 0)); L = min(.086 / max(abs(e.x), abs(e.y)), .108); ong(m, [e * .024 + V((0, 0, h + .0296)), e * L * .97 + V((0, 0, h + .0302))], .00095, 5, 1)
def _ban(kieu):
    m = "nhua_ban"; h = .398; _vo_ghe(m, .262, .236, h, .040, .040, (.310, .335), 0, .80, 0, .0034); E_ = lambda a, r, c: [V((x, y, c)) for x, y, *_ in vuong(a, a, r)]; z = h + .021
    luoi(m, [E_(.236, .040, h - .004), E_(.250, .046, h), E_(.255, .048, h + .008), E_(.254, .048, h + .018), E_(.249, .046, h + .0245), E_(.243, .044, h + .0250), E_(.238, .042, h + .0225), E_(.236, .042, z), E_(.10, .02, z), E_(.004, .002, z)], True)
    for i in range(-8, 9): [ong(m, [(i * .0265, -.225, z), (i * .0265, .225, z)] if q else [(-.225, i * .0265, z), (.225, i * .0265, z)], .0010, 5, 1) for q in (0, 1)]
    for k in range(4):
        with dat(quay(90 * k)):
            [hop(m, (.2475 - .0, -.17 + i * .0425, .366), (.004, .005, .052), .0015, 1) for i in range(9)]; [dun(m, [(s * .182, .311), (s * .112, .311), (s * .186, .235)], .2505, .2540, .0006, "nc", 1) for s in (1, -1)]
    q = random.Random(kieu * 7); z += .0008; HD = lambda p, X: loft("huong_duong", [(p[0] - .0055, p[1], p[2], .0006, .0006, .0006, 1), (p[0], p[1], p[2], .0028, .0014, .0012, 1), (p[0] + .0055, p[1], p[2], .0008, .0006, .0006, 1)], 8, 2)
    def ly(x, y, muc=.78):
        coc((x, y, z), .033, .100, "tra"); [hop("da_lanh", (x + q.uniform(-.012, .012), y + q.uniform(-.012, .012), z + .068 + q.uniform(-.014, .008)), (.017, .016, .017), .003, 2, quay(q.uniform(0, 90)) @ quay(q.uniform(0, 60), "d")) for _ in range(5)]; tron("nuoc_dong", [(0, .0002), (.036 + q.uniform(0, .008), .0002), (.040, 0)], (x + .004, y - .003, z), "c", 28); [hop("da_lanh", (x + .0345 * math.cos(g), y + .0345 * math.sin(g), z + t), (.0016, .0016, .0024), .0006, 1) for g, t in [(q.uniform(0, 6.28), q.uniform(.02, .075)) for _ in range(16)]]
    def gat_tan(x, y): tron("nhom", [(0, .003), (.040, .001), (.046, .004), (.052, .024), (.055, .024), (.050, .022), (.043, .006), (0, .006)], (x, y, z), "c", 36); tron("tro_tan", [(0, .009), (.020, .0085), (.036, .007), (.040, .006)], (x, y, z), "c", 24); [(ong("giay_trang", [(x + .012 * math.cos(g), y + .012 * math.sin(g), z + .011), (x + .034 * math.cos(g + .3), y + .034 * math.sin(g + .3), z + .017)], .0038, 10, 1), ong("dau_loc", [(x + .034 * math.cos(g + .3), y + .034 * math.sin(g + .3), z + .017), (x + .047 * math.cos(g + .35), y + .047 * math.sin(g + .35), z + .0205)], .0039, 10, 1)) for g in (.4, 2.1, 3.4, 5.0)]
    if kieu == 1:
        ly(.11, -.12); ly(-.10, .13, .5); ly(-.14, -.08); dia((.02, .03, z), .072); [HD((.02 + q.gauss(0, .024), .03 + q.gauss(0, .024), z + .014 + q.uniform(0, .010)), 0) if False else hop("huong_duong", (.02 + q.gauss(0, .022), .03 + q.gauss(0, .022), z + .013 + q.uniform(0, .010)), (.0115, .0050, .0024), .0010, 1, quay(q.uniform(0, 360)) @ quay(q.uniform(-35, 35), "n")) for _ in range(190)]; gat_tan(.15, .13)
    else:
        ly(.10, .10); ly(-.12, -.12); gat_tan(-.13, .12); dia((.03, -.04, z), .080, "ro_nhua"); [goi(36, (.03 + q.uniform(-.02, .02), -.04 + q.uniform(-.02, .02), z + .013 + k * .011), .05, .075, .011, quay(q.uniform(0, 360)) @ quay(90, "n") @ dich(0, 0, -.037), 5) for k in range(4)]; hop_nhan(39, (.17, -.13, z + .011), (.088, .056, .022), quay(24)); hop("nhua_ghe", (.165, -.05, z + .006), (.075, .021, .011), .004, 3, quay(-30)); hop("crom", (.128, -.029, z + .006), (.013, .019, .010), .002, 2, quay(-30))
    [hop("huong_duong" if i % 4 else "keo_lac", (x, y, .0016), (.0115, .0050, .0014), .0005, 1, quay(q.uniform(0, 360)) @ quay(q.uniform(-10, 10), "n")) for i, (x, y) in enumerate([((.30 + abs(q.gauss(0, .13))) * math.cos(g), (.30 + abs(q.gauss(0, .13))) * math.sin(g)) for g in [q.uniform(0, 6.28) for _ in range(90)]])]
    [hop("giay_trang", (.36 * math.cos(g), .36 * math.sin(g), .006), (.030, .026, .010), .004, 2, quay(g * 50) @ quay(20, "d")) for g in (.9, 3.8)]; [ong("giay_trang", [(.33 * math.cos(g), .33 * math.sin(g), .005), (.33 * math.cos(g) + .022, .33 * math.sin(g) + .012, .005)], .0038, 8, 1) for g in (2.2, 5.1)]
def ban_nhua_1(): _ban(1)
def ban_nhua_2(): _ban(2)
def o_che():
    n = 8; R_, zt, zm = 1.28, 2.46, 2.02; tron("be_tong_do", [(0, 0), (.20, 0), (.215, .015), (.215, .075), (.20, .090), (.040, .095), (.034, .13), (0, .13)], n=48); tron("son_ke", [(.0185, .10), (.0185, 1.35)], n=22); tron("son_ke", [(.0225, .10), (.0225, .62), (.0185, .63)], n=22); tron("son_ke", [(.0150, 1.30), (.0150, zt + .02)], n=20); tron("nhua_nham", [(.019, 1.33), (.026, 1.335), (.026, 1.39), (.016, 1.40)], n=24); bulong("crom", (.026, 0, 1.36), "d", .009, .022); bulong("crom", (.0225, 0, .55), "d", .008, .020); tron("nhua_nham", [(0, zt + .02), (.030, zt + .02), (.024, zt + .045), (.008, zt + .075), (0, zt + .08)], n=24); tron("nhua_nham", [(.016, 2.00), (.032, 2.00), (.032, 2.05), (.016, 2.05)], n=24)
    def mat(t, g):          # t: 0 tâm .. 1 mép; g góc; vải võng giữa hai gọng
        k = (g / (2 * pi / n)) % 1; v = 1 - abs(2 * k - 1); r = R_ * t; rr = r * (math.cos(pi / n) / math.cos((k - .5) * 2 * pi / n)); return V((rr * math.cos(g), rr * math.sin(g), zt - (zt - zm) * (t ** 1.18) - .050 * v ** 1.3 * math.sin(pi * min(1, t * .80)) - .006 * nh((rr * math.cos(g), rr * math.sin(g), 0), 5)))
    for k in range(n):
        mk = "bat_do" if k % 2 else "bat_kem"; G = [[mat(t, 2 * pi * (k + u) / n) for u in [j / 12 for j in range(13)]] for t in [.015 + .985 * i / 16 for i in range(17)]]; vo(mk, G, .0012); vo(mk, [[p + V((p.x * .010 * i, p.y * .010 * i, -.055 * i - (.022 * abs(math.sin(j * pi / 4)) if i == 3 else 0))) for j, p in enumerate(G[-1])] for i in range(4)], .0012); g = 2 * pi * k / n; ong("son_ke", [mat(t, g) - V((0, 0, .008)) for t in (.03, .35, .7, .99)], .0045, 8, 4); ong("son_ke", [V((.030 * math.cos(g), .030 * math.sin(g), 2.03)), mat(.52, g) - V((0, 0, .012))], .0042, 8, 1); tron("nhua_nham", [(0, 0), (.008, 0), (.006, .016), (0, .018)], mat(1, g), V((math.cos(g), math.sin(g), -.3)), 10)
BANG = {f.__name__: f for f in (thung_rac, thung_day, ghe_thap, ban_nhua_1, ban_nhua_2, o_che)}
if __name__ == "__main__":
    for t in sys.argv[sys.argv.index("--") + 2:]: BANG[t](); xuat(t); chup(t, ((-58, 24), (125, 18)), 900, 760)
