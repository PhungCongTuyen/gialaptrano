# đồ dựng tay chi tiết - phần 2: bếp nồi phở, bàn bida, bàn trà đá, kệ tạp hoá, quầy cơm, kệ linh kiện
import sys, os; sys.path.insert(0, os.path.dirname(__file__))
from do_1 import *
def bat(c, r=.075, h=.062, m="su", vien=True):
    k = r / .075; tron(m, [(0, .008), (r * .42, .006), (r * .46, 0), (r * .50, 0), (r * .50, .008), (r * .74, h * .30), (r * .93, h * .72), (r, h), (r * .975, h), (r * .90, h * .70), (r * .70, h * .34), (r * .40, .014), (0, .013)], c, "c", 36)
    if vien: tron("nhua_nap", [(r * .955, h * .80), (r * .962, h * .80), (r * .982, h * .90), (r * .975, h * .90)], c, "c", 36)
def dia(c, r=.11, m="su"): tron(m, [(0, .006), (r * .55, .004), (r * .58, 0), (r * .62, .002), (r * .80, .010), (r, .020), (r * .985, .0225), (r * .78, .013), (r * .58, .008), (0, .009)], c, "c", 40)
def coc(c, r=.034, h=.095, nuoc=None):
    tron("kinh_xe", [(0, .001), (r * .74, 0), (r * .78, .006), (r, h), (r * .95, h), (r * .74, .010), (0, .009)], c, "c", 24)
    if nuoc: tron(nuoc, [(0, .011), (r * .73, .011), (r * .90, h * .78), (0, h * .78)], c, "c", 24)
def dua(c, n=28, r=.036, h=.13):
    tron("inox", [(0, .003), (r, 0), (r, h), (r * .94, h), (r * .94, .006), (0, .006)], c, "c", 28); q = random.Random(n)
    for i in range(n): a = q.uniform(0, 6.28); b = math.sqrt(q.random()) * r * .72; e = V((math.cos(a), math.sin(a), 0)); ong("go", [V(c) + e * b * .5 + V((0, 0, .01)), V(c) + e * b * 1.25 + V((0, 0, .215 + q.uniform(-.008, .008)))], [.0024, .0033], 6, 1)
def noi_pho():
    W, D = 1.86, .58; i = "inox"; X1 = -.60; X2 = .02
    for a in (-1, 1):
        for y in (-W / 2 + .03, -.29, .33, W / 2 - .03): hop(i, (a * (D / 2 - .03), y, .30), (.036, .036, .60), .004); tron("cao_su", [(0, 0), (.022, 0), (.022, .02), (.016, .03), (0, .03)], (a * (D / 2 - .03), y, 0), "c", 18)
    hop(i, (0, 0, .13), (D - .05, W - .04, .024), .004); hop(i, (0, 0, .30), (D - .06, .014, .02), .002); hop(i, (0, X1 + .29, .60), (D, 1.24, .034), .005); hop(i, (0, .64, .775), (D, .60, .036), .006); [hop(i, (a * (D / 2 - .03), y, .69), (.034, .034, .17), .004) for a in (-1, 1) for y in (.37, W / 2 - .03)]; hop(i, (0, .64, .44), (D - .06, .58, .020), .004); hop(i, (-D / 2 + .008, .64, .86), (.012, .60, .14), .004)
    def noi(y, r, h, nap, nuoc):
        c = V((0, y, .617)); tron(i, [(0, .002), (r - .010, 0), (r, .012), (r, h * .16), (r + .004, h * .17), (r + .004, h * .19), (r, h * .20), (r, h * .60), (r + .004, h * .61), (r + .004, h * .63), (r, h * .64), (r, h - .012), (r + .008, h - .006), (r + .008, h), (r - .004, h), (r - .006, h - .012), (r - .006, .02), (0, .02)], c, "c", 88)
        for s in (1, -1): [bulong(i, c + V((dd, s * (r + .001), h * .80)), (0, s, 0), .007, .005, False) for dd in (-.055, .055)]; ong(i, [c + V((-.055, s * (r + .004), h * .80)), c + V((-.050, s * (r + .040), h * .81)), c + V((.050, s * (r + .040), h * .81)), c + V((.055, s * (r + .004), h * .80))], .0075, 14, 6)
        k = c + V((r, 0, .055)); ong(i, [k, k + V((.055, 0, 0))], .012, 18, 1); tron("vang", [(0, 0), (.017, 0), (.017, .030), (.013, .034), (0, .034)], k + V((.05, 0, 0)), "d", 24); ong("vang", [k + V((.070, 0, 0)), k + V((.082, 0, -.010)), k + V((.084, 0, -.035))], .009, 14, 5); hop("den_do", k + V((.064, 0, .026)), (.014, .052, .010), .004); tru("nhom", k + V((.064, 0, .010)), .005, .016, "c", 14)
        b = c + V((r + .002, .115, .10)); hop("vo_xam", b, (.026, .075, .11), .006); tron("nhua_nham", [(.018, 0), (.016, .016), (0, .018)], b + V((.013, 0, .015)), "d", 28); hop("den_do", b + V((.030, 0, .024)), (.002, .003, .010), 0); tru("den_do", b + V((.013, 0, -.032)), .006, .003, "d", 18)
        if nuoc:
            G = [[c + V((q * math.cos(a), q * math.sin(a), h - .070 + .0022 * nh((q * math.cos(a), q * math.sin(a), 0), 26) + .0015 * nh((q * math.cos(a), q * math.sin(a), 3), 60))) for a in [2 * pi * j / 72 for j in range(72)]] for q in [r * .97 * t / 16 for t in range(17)]]; luoi("nuoc_dung", G, True); q = random.Random(3)
            for _ in range(46): a, e = q.uniform(0, 6.28), r * .9 * math.sqrt(q.random()); tron("mo_hanh", [(0, .0018), (q.uniform(.004, .013), .0008)], c + V((e * math.cos(a), e * math.sin(a), h - .070)), "c", 14)
            for _ in range(5): a, e = q.uniform(0, 6.28), r * .55 * math.sqrt(q.random()); p = c + V((e * math.cos(a), e * math.sin(a), h - .073)); u = V((math.cos(a * 2), math.sin(a * 2), .1)); ong("xuong", [p - u * .055, p - u * .04, p, p + u * .04, p + u * .055], [.017, .020, .011, .020, .016], 16, 6)
            with dat(dich(*(c + V((0, 0, h + .002)))) @ dich(-.03, -.02, .0) @ quay(-9, "n")): tron(i, [(.0, .030), (.10, .028), (r * .8, .014), (r, 0), (r + .006, -.006), (r + .004, -.008), (r * .8, .011), (.10, .025), (0, .027)], (-r * .72, 0, .030), "c", 72)
            g = c + V((.05, .10, h - .02)); ong(i, [g + V((-.05, -.08, -.10)), g + V((-.005, .0, .03)), g + V((.05, .09, .22)), g + V((.055, .10, .245)), g + V((.05, .115, .235))], .0045, 12, 6)
        else: tron(i, [(0, .040), (.06, .039), (r * .5, .032), (r * .86, .016), (r, .004), (r + .010, .002), (r + .010, -.004), (r + .006, -.006), (0, -.004)], c + V((0, 0, h)), "c", 88); ong(i, [c + V((0, -.045, h + .038)), c + V((0, -.040, h + .068)), c + V((0, .040, h + .068)), c + V((0, .045, h + .038))], .0065, 14, 6); ong("nhua_nham", [c + V((0, -.030, h + .0705)), c + V((0, .030, h + .0705))], .0095, 14, 1)
    noi(X1, .262, .50, False, True); noi(X2, .262, .50, True, False)
    z = .794; zz = random.Random(9); [bat((-.15 + a * .16, .44 + (j % 2) * .165, z + k * .017)) for a in range(1) for j in range(2) for k in range(9)]; [bat((-.15, .79, z + k * .017)) for k in range(5)]
    hop("go", (.13, .56, z + .018), (.26, .34, .036), .008, 4); [hop("thit", (.13 + zz.uniform(-.01, .01), .47 + j * .0085, z + .046), (.060, .0052, .018 + zz.uniform(0, .006)), .002, 2, quay(24, "d")) for j in range(15)]; hop("thit", (.14, .665, z + .062), (.10, .075, .050), .018, 5)
    dun("inox", bo([(-.10, 0), (.085, 0), (.085, .085), (-.095, .085)], .008), 0, .0022, .0008, "dn") if False else None
    with dat(dich(.215, .56, z + .038) @ quay(80)): dun("inox", bo([(-.02, -.045), (.19, -.045), (.19, .035), (0, .045)], [.004, .006, .010, .01]), 0, .0025, .0008, "dn"); loft("go", [(-.02, -.012, .003, .012, .010, .008, .8), (-.07, -.012, .004, .015, .012, .010, .8), (-.125, -.012, .004, .013, .011, .009, .8), (-.135, -.012, .004, .006, .005, .005, .9)], 24, 5)
    dua((-.20, .885, z)); [chai(21, (.02 + j * .075, .875, z), .030, .205, "chai_nau", "nhua_ghe") for j in range(2)]; c = V((.20, .84, z)); bat(c, .062, .05); [ong("hanh", [c + V((.045 * math.cos(q), .045 * math.sin(q), .030)) + V((zz.uniform(-.02, .02), zz.uniform(-.02, .02), zz.uniform(0, .025))), c + V((zz.uniform(-.045, .045), zz.uniform(-.045, .045), .045 + zz.uniform(0, .02)))], .0022, 6, 1) for q in [6.28 * j / 70 for j in range(70)]]
    G = [[(-.05 + a * .021, .36 + b * .02, .455 + .11 * max(0, 1 - ((a - 9) / 9) ** 2) ** .5 * max(0, 1 - ((b - 10) / 10) ** 2) ** .5 + .004 * nh((a, b, 0), .9)) for b in range(21)] for a in range(-9, 13)] if False else None
    for k in range(3): tron("ro_nhua", [(.0, .0), (.11, .0), (.15, .10), (.158, .10), (.158, .106), (.146, .106), (.106, .005), (0, .005)], (0, .47 + k * .165 if k < 2 else .635, .451 + (.108 if k == 2 else 0)), "c", 44)
    for k in range(3):
        c = V((0, .47 + k * .165 if k < 2 else .635, .451 + (.108 if k == 2 else 0) + .055)); [ong("banh_pho", [c + V((zz.uniform(-.10, .10), zz.uniform(-.06, .06), zz.uniform(0, .05))) for _ in range(4)], .0028, 5, 5, dep=.5) for _ in range(34 if k == 2 else 14)]
    for y in (X1,): tron("thep_den", [(.07, 0), (.17, 0), (.18, .02), (.18, .11), (.07, .11)], (0, y, .145), "c", 48) if False else hop("vo_xam", (0, y, .20), (.32, .36, .10), .010)
    hop("den_do", (.163, X1 + .1, .21), (.004, .03, .018), .001); ong("cao_su", [(-.16, X1, .2), (-.24, X1 - .1, .16), (-.27, X1 - .25, .10), (-.28, X1 - .30, .01)], .006, 8, 6)
    tron("inox", [(0, .004), (.15, 0), (.165, .10), (.175, .10), (.175, .104), (.160, .104), (.145, .006), (0, .008)], (0, -.12, .143), "c", 48)
def ban_bida():
    L, W = 2.80, 1.52; zt = .800; m = "go_do"; Lp, Wp = 2.54, 1.27; hop("da_ban", (0, 0, zt - .030), (Wp + .10, Lp + .10, .040), .003); hop("ni_xanh", (0, 0, zt - .006), (Wp + .06, Lp + .06, .012), .002)
    R_ = .062; PK = [(sx * (Wp / 2 + .018), sy * (Lp / 2 + .018)) for sx in (1, -1) for sy in (1, -1)] + [(s * (Wp / 2 + .040), 0) for s in (1, -1)]
    # băng: tam giác nỉ + ốp gỗ có nút ngà
    def bang(a, b, n):
        a, b, n = V((*a, 0)), V((*b, 0)), V((*n, 0)); t = (b - a).normalized(); P = [(.0, .004), (-.006, .034), (.004, .040), (.044, .044), (.050, .040), (.050, 0)]; e = [.045, .040, .036, .006, .0, 0]; G = [[p + n * x + V((0, 0, zt + z)) for x, z in P] for p in ()] ; A = [a + t * (.050 - q) * 0 + n * x + V((0, 0, zt + z)) - t * (x * .9) for (x, z), q in zip(P, e)]; B = [b + n * x + V((0, 0, zt + z)) + t * (x * .9) for (x, z), q in zip(P, e)]; luoi("ni_xanh", [[p + (q - p) * k / 12 for p, q in zip(A, B)] for k in range(13)], False); them("ni_xanh", A, [tuple(range(6))]); them("ni_xanh", B, [tuple(range(6))[::-1]])
    x, y, g, h = Wp / 2, Lp / 2, .075, .068; [bang((s * x, q * h if q > 0 else -(y - g)), (s * x, (y - g) if q > 0 else -h), (s, 0)) for s in (1, -1) for q in (1, -1)]; [bang((-(x - g), s * y), (x - g, s * y), (0, s)) for s in (1, -1)]
    def op(c, kt): hop(m, c, kt, .014, 5)
    rx, ry = Wp / 2 + .050 + .048, Lp / 2 + .050 + .048; [op((s * rx, q * (y / 2 + .012), zt + .018), (.096, y - .19, .058)) for s in (1, -1) for q in (1, -1)]; [op((0, s * ry, zt + .018), (Wp - .15, .096, .058)) for s in (1, -1)]
    for s in (1, -1):
        for i in (-3, -2, -1, 1, 2, 3): dun("su", [(s * rx + .009, i * Lp / 8), (s * rx, i * Lp / 8 + .015), (s * rx - .009, i * Lp / 8), (s * rx, i * Lp / 8 - .015)], zt + .0466, zt + .0480, .0003, "dn", 1)
        for i in (-1, 0, 1): dun("su", [(i * Wp / 4 + .015, s * ry), (i * Wp / 4, s * ry + .009), (i * Wp / 4 - .015, s * ry), (i * Wp / 4, s * ry - .009)], zt + .0466, zt + .0480, .0003, "dn", 1)
    # túi: miệng, ốp góc kim loại, lưới da
    for k, (a, b) in enumerate(PK):
        c = V((a, b, 0)); goc_ = k < 4; e = V((math.copysign(1, a), math.copysign(1, b) if goc_ else 0, 0)).normalized(); tron("muc_den", [(0, zt - .030), (R_ * .9, zt - .030), (R_, zt + .0008), (0, zt + .0010)], c, "c", 40); C = c + e * .020; g0 = math.degrees(math.atan2(e.y, e.x)); sp = 118 if goc_ else 92
        with dat(dich(*C) @ quay(g0)): tron("crom", [(R_ + .002, zt - .012), (R_ + .002, zt + .044), (R_ + .008, zt + .050), (R_ + .052, zt + .050), (R_ + .060, zt + .042), (R_ + .060, zt - .012), (R_ + .002, zt - .012)], (0, 0, 0), "c", 44, (-sp, sp)); [bulong("crom", ((R_ + .034) * math.cos(q), (R_ + .034) * math.sin(q), zt + .049), "c", .005, .003, False) for q in (-1.1, 0, 1.1)]
        for i in range(18): q = 2 * pi * i / 18; [ong("da_nau", [C + V((r * math.cos(q + d * t * .9), r * math.sin(q + d * t * .9), zt - .02 - t * .19)) for r, t in ((R_ * 1.02, 0), (R_ * 1.12, .35), (R_ * 1.05, .7), (R_ * .55, 1))], .0026, 6, 4) for d in (1, -1)]
        [ong("da_nau", [C + V((r * math.cos(q), r * math.sin(q), z)) for q in [2 * pi * i / 28 for i in range(29)]], w, 8, 1, kin=True) for r, z, w in ((R_ * 1.04, zt - .025, .007), (R_ * .55, zt - .21, .006))]; tru("da_nau", C + V((0, 0, zt - .215)), R_ * .55, .008, "c", 24)
    # thân bàn, chân tiện
    hop(m, (0, 0, zt - .120), (Wp + .10, Lp + .10, .15), .012, 4); [hop(m, (s * (Wp / 2 + .052), 0, zt - .12), (.014, Lp - .36, .085), .006, 3) for s in (1, -1)]; [hop(m, (0, s * (Lp / 2 + .052), zt - .12), (Wp - .40, .014, .085), .006, 3) for s in (1, -1)]; hop("vang", (Wp / 2 + .060, .0, zt - .12), (.003, .22, .042), .001); chu("go_do", "BÁ TÙNG", .024, CHU @ Matrix.Translation((0, zt - .12, Wp / 2 + .0615)), .0006)
    for sx in (1, -1):
        for sy in (1, -1): c = (sx * (Wp / 2 - .10), sy * (Lp / 2 - .16), 0); tron(m, [(0, .012), (.060, .012), (.070, .025), (.070, .045), (.052, .060), (.048, .075), (.060, .10), (.076, .16), (.084, .24), (.080, .32), (.062, .38), (.052, .41), (.066, .425), (.066, .445), (.054, .46), (.080, .48), (.092, .50), (.092, .61), (0, .61)], c, "c", 52); tron("thep_den", [(0, 0), (.035, 0), (.035, .012), (0, .012)], c, "c", 26)
    # bi, cơ, lơ, giá tam giác
    MB = ["bi_vang", "bi_xanh", "bi_do", "bi_tim", "bi_cam", "bi_luc", "bi_nau", "bi_den"]; rb = .0285; z = zt + rb; q = random.Random(6)
    def bi(p, k):
        X = quay(q.uniform(0, 360)) @ quay(q.uniform(-70, 70), "d"); M = dich(*p) @ X; mk = MB[(k - 1) % 8] if k else "bi_trang"; vach = k > 8
        with dat(M):
            cau = [(rb * math.sin(pi * i / 20), -rb * math.cos(pi * i / 20)) for i in range(21)]
            if vach: tron("bi_trang", cau[:8], n=30); tron(mk, cau[7:14], n=30); tron("bi_trang", cau[13:], n=30)
            else: tron(mk, cau, n=30)
            if k:
                for s in (1, -1):
                    with dat(quay(90 * s, "n")): tron("bi_trang", [(0, rb + .0003), (.0070, rb - .0006), (.0100, rb - .0022)], n=20); chu("muc_den", str(k), .0085, Matrix.Translation((0, 0, rb + .0004)), .0002)
    p0 = V((0, .55, z)); tt = [1, 9, 2, 10, 8, 3, 11, 4, 12, 5, 13, 6, 14, 7, 15]; n = 0
    for h_ in range(5):
        for j in range(h_ + 1): bi(p0 + V(((j - h_ / 2) * rb * 2.02, h_ * rb * 1.75, 0)), tt[n]); n += 1
    bi((.12, -.70, z), 0); tg = bo([(0, .55 - .070), (.182, .55 + .232), (-.182, .55 + .232)], .030, 6); ong("go", [(a, b, zt + .020) for a, b in tg + [tg[0]]], .011, 10, 1, kin=True, dep=1.5)
    def co_(a, b): a, b = V(a), V(b); f = lambda t: a + (b - a) * t; ong("go", [f(.30), f(.985)], [.0115, .0062], 16, 6); ong("bi_den", [f(0), f(.30)], [.0145, .0116], 16, 6); [ong("vang", [f(t), f(t + .004)], r, 16, 1) for t, r in ((.30, .0119), (.022, .0148))]; ong("su", [f(.985), f(.997)], .0064, 14, 1); ong("nhua_nap", [f(.997), f(1)], .0062, 14, 1); tru("cao_su", a, .0143, .008, (a - b), 16)
    co_((-.34, -1.05, zt + .060), (-.05, .28, zt + .010)); co_((.70, -.92, zt + .062), (.68, .50, zt + .055)); [hop("nhua_nap", (.665 - .0, .72 + j * .05, zt + .058), (.021, .021, .021), .003, 2, quay(20 * j)) for j in range(2)]
def ban_tra_da():
    W, D, z = 1.05, .60, .46; m = "go"; [hop(m, (-D / 2 + .049 + i * .100, 0, z - .011), (.096, W, .022), .005, 3) for i in range(6)]; [hop(m, (a * (D / 2 - .05), b * (W / 2 - .06), z / 2 - .012), (.040, .040, z - .022), .005) for a in (1, -1) for b in (1, -1)]; [hop(m, (a * (D / 2 - .05), 0, z - .055), (.022, W - .16, .055), .004) for a in (1, -1)]; [hop(m, (0, b * (W / 2 - .06), z - .055), (D - .14, .022, .055), .004) for b in (1, -1)]; hop(m, (0, 0, .13), (D - .12, W - .16, .016), .004)
    q = random.Random(8)
    # ấm giỏ: giỏ mây đan ủ ấm tích
    c = V((-.10, -.36, z)); r = .098; [ong("may", [c + V(((r + .010 * math.sin(pi * t) + .003 * math.sin(a * 14 + k * pi)) * math.cos(a), (r + .010 * math.sin(pi * t) + .003 * math.sin(a * 14 + k * pi)) * math.sin(a), .006 + t * .165)) for a in [2 * pi * i / 84 for i in range(85)]], .0046, 6, 1, kin=True) for k, t in enumerate([i / 19 for i in range(20)])]; [ong("may", [c + V(((r + .002 + .010 * math.sin(pi * t)) * math.cos(a), (r + .002 + .010 * math.sin(pi * t)) * math.sin(a), t * .175)) for t in (0, .33, .66, 1)], .0036, 6, 3) for a in [2 * pi * i / 28 for i in range(28)]]
    tron("vai_do", [(r - .004, .165), (r + .004, .178), (r - .012, .186), (r * .62, .182), (r * .55, .17)], c, "c", 44); tron("su", [(r * .56, .16), (r * .50, .195), (r * .40, .205), (r * .40, .212), (r * .30, .222), (.012, .228), (.010, .234), (.014, .242), (.010, .250), (0, .251)], c, "c", 40); ong("su", [c + V((r * .5, 0, .150)), c + V((r + .022, 0, .165)), c + V((r + .050, 0, .195)), c + V((r + .066, 0, .200))], [.015, .012, .009, .008], 16, 6); ong("may", [c + V((0, -r, .17)), c + V((0, -r * .85, .27)), c + V((0, 0, .325)), c + V((0, r * .85, .27)), c + V((0, r, .17))], .0055, 10, 8)
    # lọ kẹo thuỷ tinh nắp nhựa đỏ
    for k, (dd, y, mk) in enumerate(((-.19, -.13, "keo_lac"), (-.19, .02, "keo_xanh"), (-.19, .17, "huong_duong"), (-.19, .32, "keo_hong"))):
        c = V((dd, y, z)); r = .062; h = .170; tron("kinh_xe", [(0, .003), (r * .9, 0), (r, .010), (r, h * .78), (r * .80, h * .90), (r * .78, h), (r * .74, h), (r * .75, h * .90), (r * .95, h * .77), (r * .95, .012), (0, .008)], c, "c", 36); tron("nhua_ghe", [(r * .84, h - .012), (r * .86, h - .010), (r * .86, h + .014), (r * .80, h + .020), (.016, h + .021), (.014, h + .034), (0, h + .035)], c, "c", 36); lv = h * q.uniform(.5, .72)
        for _ in range(130 if k != 2 else 210):
            a = q.uniform(0, 6.28); b = r * .86 * math.sqrt(q.random()); p = c + V((b * math.cos(a), b * math.sin(a), q.uniform(.012, lv))); X = quay(q.uniform(0, 360)) @ quay(q.uniform(0, 180), "d")
            if (b > r * .55 or p.z - z > lv * .8): hop(mk, p, (.026, .013, .009) if k != 2 else (.013, .006, .004), .003, 1, X) if k in (0, 2) else (tron(mk, [(0, -.007), (.007, -.004), (.008, 0), (.007, .004), (0, .007)], p, X.to_3x3() @ V((0, 0, 1)), 8), ong("nhua_trong", [p - X.to_3x3() @ V((.012, 0, 0)), p + X.to_3x3() @ V((.012, 0, 0))], .0022, 4, 1))
    # khay cốc úp, cốc trà đá
    hop("inox", (.10, -.20, z + .004), (.24, .36, .004), .001); P = bo([(-.02, -.38), (.22, -.38), (.22, -.02), (-.02, -.02)], .02); ong("inox", [(a, b, z + .013) for a, b in P + [P[0]]], .004, 8, 1, kin=True)
    for i in range(3):
        for j in range(4):
            if i * 4 + j in (5, 10): continue
            with dat(dich(.022 + i * .078, -.335 + j * .088, z + .101) @ quay(180, "d")): coc((0, 0, 0))
    for a, b in ((.20, .12), (.12, .30), (.23, .40)):
        coc((a, b, z), nuoc="tra"); [hop("da_lanh", (a + q.uniform(-.013, .013), b + q.uniform(-.013, .013), z + .066 + q.uniform(-.012, .010)), (.017, .017, .017), .003, 2, quay(q.uniform(0, 90)) @ quay(q.uniform(0, 60), "d")) for _ in range(4)]
    # thuốc lá, bật lửa, lạc, bánh, chai nước dưới tầng
    [hop_nhan(39, (-.04 + (k // 6) * .0, .10 + (k % 6) * .024, z + .045), (.056, .022, .088), quay(90) @ quay(0)) for k in range(0)]; hop("kinh_den", (-.02, .16, z + .006), (.10, .24, .010), .002); [hop_nhan(39, (-.02 + (k // 4) * .001, .068 + (k % 4) * .060, z + .012 + .011 + (k // 4) * .0225), (.088, .056, .022), quay(-90, "n") if False else None) for k in range(12)]; [hop("nhua_ghe" if k % 2 else "nhua_nap", (.055, .10 + k * .03, z + .006), (.075, .022, .011), .004) for k in range(2)]
    dia((.03, .43, z), .085); [goi(36, (.03 + q.uniform(-.02, .02), .43 + q.uniform(-.02, .02), z + .014 + k * .011), .055, .085, .012, quay(q.uniform(0, 360)) @ quay(90, "n") @ dich(0, 0, -.042), 5) for k in range(5)]
    c = V((-.02, .27, .139)); tron("ro_nhua", [(0, .004), (.13, 0), (.15, .01), (.165, .19), (.175, .20), (.175, .206), (.160, .206), (.145, .015), (0, .012)], c, "c", 48); [chai([31, 27, 30][k % 3], c + V((.075 * math.cos(k * 1.05), .075 * math.sin(k * 1.05), .014)), .031, .225) for k in range(6)]; [lon([29, 28, 30][k % 3], (-.12 + (k // 5) * .075, -.36 + (k % 5) * .075, .139)) for k in range(15)]
    c = V((.10, -.12, .139)); hop("nhua_nap", c + V((0, 0, .07)), (.0, .0, .0) if False else (.001, .001, .001), 0) if False else None
def day_hang(z, W, D, cao, loai, r, x0=None):
    """một tầng hàng: chia ô theo mặt hàng, xếp 2 hàng sâu"""
    y = -W / 2 + .02; f = D / 2 - .03
    while y < W / 2 - .06:
        k = r.choice(loai); con = W / 2 - .015 - y
        if k == "mi": i = r.choice([0, 1, 2, 3]); w = .118; n = min(r.choice([1, 2]), int(con / w)); [goi(i, (f - .02 - s * .075, y + w / 2 + j * w, z + .003 + t * .0), w - .006, min(.135, cao - .02), .034, quay(r.uniform(-5, 5)), 6) for j in range(n) for s in range(3) for t in range(1)]
        elif k == "snack": i = r.choice([8, 9, 10, 11]); w = .165; n = int(con / w > 1); [goi(i, (f - .045 - s * .10, y + w / 2, z + .003), w - .01, min(.235, cao - .02), .072, quay(r.uniform(-7, 7)), 8) for j in range(n) for s in range(2)]
        elif k == "banh": i = r.choice([4, 5, 6, 7, 38]); w, h = r.choice([(.125, .165), (.16, .105), (.10, .20)]); n = int(con / w > 1) * (2 if con / w > 2 else 1); hh = int((cao - .02) / h); [hop_nhan(i, (f - .035 - s * .075, y + w / 2 + j * w, z + .002 + h / 2 + t * h), (.066, w - .006, h - .003), quay(r.uniform(-2, 2))) for j in range(n) for s in range(2) for t in range(min(hh, 2))]
        elif k == "sua": i = r.choice([12, 13, 14, 15]); w, h = .062, .175; n = min(3, int(con / w)); [hop_nhan(i, (f - .035 - s * .068, y + w / 2 + j * w, z + .002 + h / 2), (.060, .057, h), quay(r.uniform(-3, 3))) for j in range(n) for s in range(3)]
        elif k == "bot": i = r.choice([16, 17, 19, 34]); w = .19; n = int(con / w > 1); [goi(i, (f - .055 - s * .12, y + w / 2, z + .003), w - .01, min(.27, cao - .02), .095, quay(r.uniform(-5, 5)), 8) for j in range(n) for s in range(2)]
        elif k == "chai": i, th, nap = r.choice([(20, "chai_nau", "nhua_ghe"), (21, "chai_nau", "nhua_nap"), (23, "chai_vang", "nhua_ghe"), (18, "chai_xanh", "bien_so"), (33, "chai_nau", "nhua_nham")]); w = .080; h = min(.265, cao - .02); n = min(3, int(con / w)); [chai(i, (f - .04 - s * .085, y + w / 2 + j * w, z + .002), .036, h, th, nap) for j in range(n) for s in range(2)]
        elif k == "nuoc": i = r.choice([27, 28, 30, 31]); w = .068; n = min(4, int(con / w)); [chai(i, (f - .035 - s * .072, y + w / 2 + j * w, z + .002), .031, min(.225, cao - .02), "nhua_trong" if i != 28 else "chai_vang", r.choice(["nhua_nap", "nhua_ghe", "bien_so"])) for j in range(n) for s in range(3)]
        elif k == "lon": i = r.choice([29, 30, 22, 28]); w = .070; h = .115 if i != 22 else .080; n = min(4, int(con / w)); t_ = max(1, min(2, int((cao - .02) / h))); [lon(i, (f - .035 - s * .072, y + w / 2 + j * w, z + .002 + t * h), .033, h - .001) for j in range(n) for s in range(2) for t in range(t_)]
        elif k == "cafe": i = r.choice([24, 25, 26]); w = .105; n = min(2, int(con / w)); [hop_nhan(i, (f - .035 - s * .07, y + w / 2 + j * w, z + .002 + .085), (.062, w - .006, .168), quay(r.uniform(-3, 3))) for j in range(n) for s in range(2)]
        elif k == "nho": i = r.choice([32, 37, 36]); w = .175; n = min(1, int(con / w)); [hop_nhan(i, (f - .025 - s * .05, y + w / 2 + j * w, z + .002 + .021 + t * .0425), (.040, w - .008, .040), quay(r.uniform(-2, 2)), vung=(0, .28, 1, .80)) for j in range(n) for s in range(3) for t in range(max(1, min(4, int((cao - .02) / .0425))))]
        elif k == "giay": i = 34; w = .24; n = int(con / w > 1); [goi(i, (f - .07, y + w / 2, z + .003), w - .01, min(.26, cao - .02), .125, None, 8) for j in range(n)]
        else: i = 0; w = .05; n = 1
        if n == 0: y += .035; continue
        y += w * n + r.uniform(.006, .016)
def the_gia(z, W, f, r, n=7):
    hop("vo_may", (f + .004, 0, z), (.006, W, .034), .002); them("nhan_hang", [], [], [])
    for i in range(n):
        y = -W / 2 + W * (i + .5) / n + r.uniform(-.02, .02); a, b = r.randrange(4), r.randrange(8); u = lambda s, t: o_anh(55, (a + s) / 4, 1 - (b + 1 - t) / 8); them("nhan_hang", [(f + .0078, y - .030, z - .014), (f + .0078, y + .030, z - .014), (f + .0078, y + .030, z + .014), (f + .0078, y - .030, z + .014)], [(0, 1, 2, 3)], [[u(0, 0), u(1, 0), u(1, 1), u(0, 1)]])
def ke_tap_hoa():
    W, D, H = 1.20, .44, 1.70; m = "son_ke"; r = random.Random(21); [(hop(m, (-D / 2 + .02, s * (W / 2 - .014), H / 2), (.040, .026, H), .003), hop(m, (.0, s * (W / 2 - .014), .045), (D - .02, .024, .090), .004), tru("cao_su", (D / 2 - .03, s * (W / 2 - .014), 0), .012, .010, "c", 14)) for s in (1, -1)]; hop(m, (-D / 2 + .012, 0, H / 2 + .04), (.004, W - .04, H - .10), .001); hop(m, (-D / 2 + .02, 0, H - .012), (.040, W, .024), .003); hop(m, (D / 2 - .018, 0, .055), (.006, W - .04, .080), .001)
    [hop("muc_den", (-D / 2 + .0142, 0, .16 + i * .052), (.0004, W - .06, .0025), 0) for i in range(29)]
    Z = [(.110, .40, ["bot", "giay", "chai"]), (.520, .30, ["mi", "banh", "chai", "cafe"]), (.830, .275, ["sua", "nuoc", "lon", "banh"]), (1.115, .27, ["snack", "banh", "cafe"]), (1.400, .27, ["nho", "lon", "mi", "sua"])]
    for k, (z, c, l) in enumerate(Z):
        d = D - .02 if k == 0 else D - .06; hop(m, (-D / 2 + .02 + d / 2, 0, z - .012), (d, W - .032, .024), .004); f = -D / 2 + .02 + d; the_gia(z - .012, W - .034, f, r); [dun(m, [(-D / 2 + .03, z - .026), (-D / 2 + d * .85, z - .026), (-D / 2 + .03, z - .10)], s * (W / 2 - .030) - .0015, s * (W / 2 - .030) + .0015, .0004, "dc", 1) for s in (1, -1) if k]; ong("crom", [(f - .004, -W / 2 + .02, z + .030), (f - .004, W / 2 - .02, z + .030)], .0022, 6, 1); [ong("crom", [(f - .004, -W / 2 + .03 + i * (W - .06) / 8, z), (f - .004, -W / 2 + .03 + i * (W - .06) / 8, z + .030)], .0018, 6, 1) for i in range(9)]
        with dat(dich(-D / 2 + .02 + d - (D / 2 - .0) + .0, 0, 0)): day_hang(z, W - .05, D, c, l, r)
def quay_com():
    W, D = 2.16, .66; i = "inox"; hop(i, (0, 0, .43), (D - .04, W - .04, .78), .006); [hop(i, (D / 2 - .016, -W / 2 + .30 + k * .52, .44), (.010, .48, .66), .006, 4) for k in range(4)]; [hop("thep_den", (D / 2 - .006, -W / 2 + .30 + k * .52 + .17, .68), (.010, .10, .014), .004) for k in range(4)]; [tru("cao_su", (a, b, 0), .024, .042, "c", 20) for a in (-.26, .26) for b in (-W / 2 + .08, 0, W / 2 - .08)]; hop(i, (-.0, 0, .835), (D, W, .030), .006)
    z = .850; hop(i, (-D / 2 + .01, 0, z + .01), (.02, W, .05), .004)
    hop("bang_vang", (D / 2 - .002, 0, .43), (.006, .92, .27), .002); chu("den_do", "CƠM BÌNH DÂN", .088, CHU @ Matrix.Translation((0, .475, D / 2 + .0025)), .001); chu("nhua_nap", "cơm - canh - mặn - xào", .040, CHU @ Matrix.Translation((0, .350, D / 2 + .0025)), .001)
    # tủ kính: khung nhôm, kính trước nghiêng, mặt trên
    h = .43; x0, x1 = -.12, D / 2 - .02
    for y in (-W / 2 + .012, 0, W / 2 - .012): ong("nhom", [(x1, y, z), (x1 - .025, y, z + h)], .009, 10, 1); ong("nhom", [(x0, y, z), (x0, y, z + h)], .009, 10, 1); ong("nhom", [(x1 - .025, y, z + h), (x0, y, z + h)], .009, 10, 1)
    [ong("nhom", [(a, -W / 2 + .012, c), (a, W / 2 - .012, c)], .009, 10, 1) for a, c in ((x1, z + .008), (x1 - .025, z + h), (x0, z + h))]; hop("kinh_xe", ((x1 * 2 - .025) / 2 + .002, 0, z + h / 2), (.004, W - .03, h - .02), .0005, 1, quay(-3.3, "n")); [hop("kinh_xe", ((x0 + x1) / 2, s * (W / 2 - .012), z + h / 2), (x1 - x0 - .03, .004, h - .02), .0005, 1) for s in (1, -1)]; hop("kinh_xe", ((x0 + x1) / 2 - .01, 0, z + h + .005), (x1 - x0 - .02, W - .03, .004), .0005, 1); hop("kinh_xe", ((x0 + x1) / 2 - .005, 0, z + .235), (x1 - x0 - .06, W - .05, .005), .0005, 1); [hop("nhom", ((x0 + x1) / 2, y, z + .228), (x1 - x0 - .03, .012, .008), .001) for y in (-W / 2 + .03, 0, W / 2 - .03)]
    q = random.Random(13)
    def khay(c, a, b, cao): P = [(a / 2, b / 2)]; lo = lambda k, zz: [(c[0] + x * k, c[1] + y * k, c[2] + zz) for x, y in bo([(-a / 2, -b / 2), (a / 2, -b / 2), (a / 2, b / 2), (-a / 2, b / 2)], .022, 5)]; luoi(i, [lo(1.06, cao - .002), lo(1.06, cao + .001), lo(1.0, cao), lo(.90, .006), lo(.86, .002)], True); luoi(i, [lo(1.06, cao - .003), lo(.99, cao - .004), lo(.89, .003), lo(.85, 0)], True); them(i, lo(.86, .002), [tuple(range(len(lo(1, 0))))])
    def nen_(m, c, a, b, zz, f=9, am=.010): luoi(m, [[(c[0] + (x / 14 - .5) * a * .86, c[1] + (y / 18 - .5) * b * .84, c[2] + .006 + zz * (1 - .35 * max(abs(x / 7 - 1), abs(y / 9 - 1)) ** 4) + am * nh((c[1] + x / 14 * a, y / 18 * b, 0), f * 5) + am * .5 * nh((x, y, c[1]), .9)) for y in range(19)] for x in range(15)])
    def rai(n, a, b, f): [f((q.uniform(-a / 2, a / 2) * .82, q.uniform(-b / 2, b / 2) * .84), k) for k in range(n)]
    def mon(t, c, a, b):
        C = V(c); xo = lambda: quay(q.uniform(0, 360)) @ quay(q.uniform(-22, 22), "d") @ quay(q.uniform(-22, 22), "n")
        if t == "thit_kho":
            nen_("nuoc_kho", c, a, b, .030, am=.002); rai(34, a, b, lambda p, k: (lambda Z, X: (hop("thit_ba_chi", C + V((*p, Z)), (.030, .030, .012), .005, 3, X), hop("mo", C + V((*p, Z)) + X.to_3x3() @ V((0, 0, .011)), (.029, .029, .010), .004, 3, X), hop("bi_heo", C + V((*p, Z)) + X.to_3x3() @ V((0, 0, .018)), (.030, .030, .005), .002, 2, X)))(.034 + q.uniform(0, .020), xo())); rai(6, a, b, lambda p, k: loft("trung", [(-.026, 0, 0, .004, .004, .004, 1), (-.020, 0, 0, .015, .015, .015, 1), (0, 0, 0, .0205, .0205, .0205, 1), (.018, 0, 0, .014, .014, .014, 1), (.026, 0, 0, .004, .004, .004, 1)], 22, 5) if False else tron("trung", [(.021 * math.sin(pi * j / 14) , -.027 * math.cos(pi * j / 14)) for j in range(15)], C + V((*p, .052)), (math.cos(k), math.sin(k), .1), 22))
        elif t == "rau":
            nen_("rau_xanh", c, a, b, .035, am=.016)
            def rau(p, k): d = q.uniform(0, 6.28); P0 = C + V((*p, .040 + q.uniform(0, .026))); e = V((math.cos(d), math.sin(d), 0)); g = e.cross(V((0, 0, 1))); P = [P0 - e * .05 + g * q.uniform(-.02, .02), P0 + V((0, 0, .010)), P0 + e * .05 + g * q.uniform(-.02, .02)]; ong("cong_rau", P, .0026, 6, 5); L_ = P[2]; vo("rau_xanh", [[L_ + e * (.052 * u) + g * (.017 * math.sin(pi * (u * .92 + .06)) * v) + V((0, 0, .006 * nh((u * 2 + k, v, 0), 2) - .010 * u * u)) for v in (-1, -.5, 0, .5, 1)] for u in [j / 6 for j in range(7)]], .0007)
            rai(80, a, b, rau); rai(24, a, b, lambda p, k: hop("toi", C + V((*p, .066)), (.007, .005, .003), .001, 1, xo()))
        elif t == "dau":
            nen_("sot_ca", c, a, b, .026, am=.004); rai(30, a, b, lambda p, k: hop("dau_ran", C + V((*p, .036 + q.uniform(0, .016))), (.036, .030, .017), .004, 3, xo())); rai(36, a, b, lambda p, k: hop("hanh", C + V((*p, .056 + q.uniform(0, .008))), (.009, .003, .002), .0008, 1, xo())); rai(18, a, b, lambda p, k: hop("ca_chua", C + V((*p, .047)), (.020, .012, .006), .003, 2, xo()))
        elif t == "ca":
            def ca(p, k):
                y = -b * .38 + k * b * .19
                with dat(dich(C.x + q.uniform(-.008, .008), C.y + y, C.z + .034 + (k % 2) * .008) @ quay(q.uniform(-6, 6)) @ quay(80, "d")): loft("ca_ran", [(-.105, 0, 0, .004, .006, .006, .9), (-.085, 0, 0, .012, .018, .016, .85), (-.04, 0, 0, .017, .027, .024, .85), (.02, 0, 0, .016, .025, .022, .85), (.065, 0, 0, .008, .011, .010, .9), (.080, 0, 0, .005, .012, .012, .9), (.110, 0, 0, .002, .026, .026, .9)], 26, 6); [tru("bi_den", (-.088, s * .0112, .003), .0032, .001, (0, s, 0), 10) for s in (1, -1)]; [hop("ca_sem", (-.045 + j * .022, s * .0155, .004), (.003, .003, .034), .001, 1, quay(18, "n")) for j in range(4) for s in (1, -1)]
            [ca(None, k) for k in range(5)]
        elif t == "ga": nen_("nuoc_kho", c, a, b, .012, am=.002); rai(22, a, b, lambda p, k: (lambda P0, d: (ong("ga_ran", [P0 - d * .040, P0 - d * .024, P0, P0 + d * .026, P0 + d * .036], [.009, .021, .023, .013, .007], 18, 6), ong("xuong", [P0 + d * .034, P0 + d * .058, P0 + d * .064], [.0045, .0045, .0072], 10, 4)))(C + V((*p, .030 + q.uniform(0, .022))), V((math.cos(k * 2.4), math.sin(k * 2.4), q.uniform(-.2, .2))).normalized()))
        elif t == "gia": nen_("gia_do", c, a, b, .032, am=.012); rai(150, a, b, lambda p, k: ong("gia_do", [C + V((p[0] + q.uniform(-.018, .018), p[1] + q.uniform(-.018, .018), .036 + q.uniform(0, .026))) for _ in range(3)], .0019, 5, 4)); rai(34, a, b, lambda p, k: hop("hanh", C + V((*p, .058)), (.030, .003, .002), .0008, 1, xo())); rai(26, a, b, lambda p, k: hop("den_cam", C + V((*p, .056)), (.026, .003, .003), .0008, 1, xo()))
        elif t == "cha": rai(46, a, b, lambda p, k: tron("cha_la", [(0, 0), (.020, .001), (.023, .004), (.023, .008), (.020, .011), (0, .012)], C + V((*p, .014 + q.uniform(0, .034))), (q.uniform(-.35, .35), q.uniform(-.35, .35), 1), 22)); nen_("cha_la", c, a, b, .012, am=.002)
        elif t == "trung_ran": [(lambda z_: vo("trung_ran", [[C + V(((x / 12 - .5) * a * .80 + q.uniform(-.001, .001), (y / 16 - .5) * b * .84, z_ + .005 * nh((x + k * 9, y, k), .5) - .006 * max(abs(x / 6 - 1), abs(y / 8 - 1)) ** 5)) for y in range(17)] for x in range(13)], .008))(.018 + k * .013) for k in range(4)]; rai(40, a, b, lambda p, k: hop("hanh", C + V((*p, .061)), (.007, .003, .001), .0005, 1, quay(q.uniform(0, 360))))
    TM_ = ["thit_kho", "rau", "ca", "dau", "ga", "gia", "cha", "trung_ran"]
    for k in range(8): y = -W / 2 + .16 + k * .2625; c = (.115, y, z + .006); khay(c, .33, .235, .060); mon(TM_[k], c, .33, .235)
    for k in range(5): y = -W / 2 + .26 + k * .41; [bat((.13 + (j % 2) * .001, y + (j // 9) * .17, z + .241 + (j % 9) * .0135), .066, .054) for j in range(18 if k in (1, 3) else 9)] if k != 2 else None
    dua((.10, .0, z + .241), 30, .034, .10) ; [bat((-.21, -.80, z + .001 + j * .017)) for j in range(8)]; [dia((-.22, -.52, z + .001 + j * .0085), .105) for j in range(10)]; [dia((-.22, -.28, z + .001 + j * .0085), .105) for j in range(6)]; hop("go", (-.22, .10, z + .014), (.17, .27, .026), .006); hop("inox", (-.22, .10, z + .029), (.05, .20, .0025), .001, 2, quay(8))
    c = V((-.20, .72, z)); tron("ro_nhua", [(0, .004), (.10, 0), (.12, .12), (.128, .125), (.116, .125), (.096, .008), (0, .008)], c, "c", 40); [ong("rau_xanh", [c + V((q.uniform(-.07, .07), q.uniform(-.07, .07), .05)), c + V((q.uniform(-.10, .10), q.uniform(-.10, .10), .13)), c + V((q.uniform(-.13, .13), q.uniform(-.13, .13), .155))], [.003, .007, .002], 6, 4, dep=.25) for _ in range(90)]
    for k in range(3): p = V((-.05, -.63 + k * .53, z + .075)); ong(i, [p + V((.10, 0, -.012)), p, p + V((-.10, .02, .06))], .0038, 9, 5); tron(i, [(0, -.010), (.018, -.007), (.030, .004), (.031, .005), (.017, -.004), (0, -.007)], p + V((.12, 0, -.012)), "c", 26)
def ke_linh_kien():
    W, D, H = 1.98, .33, 1.76; m = "vo_xam"; r = random.Random(31); [hop(m, (0, s * (W / 2 - .012), H / 2), (D, .024, H), .003) for s in (1, 0, -1)]; hop("son_ke", (-D / 2 + .006, 0, H / 2), (.006, W - .03, H - .02), .001); hop(m, (0, 0, H - .012), (D, W, .024), .003); hop(m, (0, 0, .045), (D - .01, W - .02, .09), .003); Z = [.10, .43, .76, 1.09, 1.42]
    for k, z in enumerate(Z):
        for s in (-1, 1):
            c = s * (W / 4 - .003); w = W / 2 - .03
            if k: hop("son_ke", (0, c, z - .010), (D - .012, w, .018), .002)
            with dat(dich(0, c, 0)): the_gia(z - .012, w, D / 2 - .006, r, 5)
            o = (k * 2 + (s > 0)) % 10; y = c - w / 2 + .012; ma = Z[1] - Z[0] - .035
            if o in (3, 6):         # ô treo: chuột, tai nghe, cáp cuộn
                hop("nhua_nham", (-D / 2 + .012, c, z + .15), (.004, w - .02, .28), .001)
                for j in range(6):
                    yy = c - w / 2 + .09 + j * .148; [ong("crom", [(-D / 2 + .012, yy, z + .27), (.05, yy, z + .27), (.055, yy, z + .278)], .003, 8, 1)]
                    for t in range(4):
                        x = -.10 + t * .042
                        if j % 2: P = [(x + .006 * math.sin(a * 5), yy + .042 * math.cos(a), z + .205 + .058 * math.sin(a)) for a in [2 * pi * u / 40 * 3 for u in range(121)]]; ong("nhua_nap" if j == 3 else "cao_su", [(p[0] + .004 * u / 40, *p[1:]) for u, p in enumerate(P)], .0030, 6, 1); hop("nhua_nham", (x, yy + .012, z + .105), (.012, .014, .040), .003); hop("crom", (x, yy + .012, z + .080), (.005, .012, .014), .001)
                        else: hop_nhan([42, 43, 48][(j // 2 + k) % 3], (x, yy, z + .135), (.022, .115, .180))
                continue
            while y < c + w / 2 - .10:
                i = r.choice([40, 41, 46, 47, 49, 50, 51, 44, 45, 42, 48]); a, b, e = {40: (.09, .30, .19), 41: (.09, .30, .19), 44: (.045, .38, .15), 45: (.040, .40, .15), 46: (.018, .15, .085), 47: (.13, .20, .16), 49: (.07, .27, .27), 50: (.022, .10, .13), 51: (.14, .15, .17), 42: (.07, .13, .19), 48: (.10, .19, .22)}[i]; con = c + w / 2 - .008 - y
                if b > con:
                    if con < .12: break
                    i, a, b, e = 46, .018, .15, .085
                    if b > con: i, a, b, e = 50, .022, .10, .13
                cot = max(1, int(ma / e)); sau = max(1, int((D - .06) / (a + .006))); sau = min(sau, 5)
                [hop_nhan(i, (D / 2 - .035 - a / 2 - u * (a + .005), y + b / 2, z + .002 + e / 2 + t * e), (a, b - .006, e - .003), quay(r.uniform(-1.5, 1.5)), bv=.0012) for t in range(cot) for u in range(sau if t < cot - 1 or r.random() < .7 else max(1, sau - 1))]; y += b + r.uniform(.006, .02)
BANG = {f.__name__: f for f in (noi_pho, ban_bida, ban_tra_da, ke_tap_hoa, quay_com, ke_linh_kien)}
if __name__ == "__main__":
    for t in sys.argv[sys.argv.index("--") + 2:]:
        BANG[t](); g = {"noi_pho": 0, "ban_bida": 0}.get(t, 0); xuat(t, g); chup(t, ((-62, 24), (-90, 8), (60, 32)), 1000, 720)
