# phần dùng chung của hai loại xe: bánh, giảm xóc, gương, tay lái, biển số
from xuong import *
def lop(c, rn, be, bd, n=108):
    """lốp có gai: rn bán kính ngoài, be bề rộng, bd chiều cao thành"""
    c = V(c); a = be / 2; H = [(rn - bd, .62), (rn - bd * .94, .80), (rn - bd * .72, .97), (rn - bd * .45, 1.0), (rn - bd * .24, .93), (rn - bd * .17, .86), (rn - bd * .08, .66), (rn - bd * .025, .40), (rn - bd * .003, .13), (rn, .05)]; prof = [(r, -w * a) for r, w in H] + [(r, w * a) for r, w in H[::-1]]; G = []
    for i, (r, w) in enumerate(prof):
        h = []; t = i if i < 10 else 19 - i
        for j in range(n * 2):
            g = pi * j / n; k = (j + (t - 5) * 2 * (1 if i < 10 else 1)) % 12; q = r
            if t == 9: q -= .0035
            elif 5 <= t <= 8 and k < 2: q -= .0042
            h.append(c + V((q * math.cos(g), w, q * math.sin(g))))
        G.append(h)
    luoi("cao_su", G, True); ri = rn - bd + .004; tron("cao_su", [(ri, -a * .6), (ri, a * .6)], c, "n", 64)
def vanh_nan(c, rv, be, rh, bh, nan=36, m="crom"):
    """vành nan hoa: rv bán kính vành, rh bán kính mặt bích moay-ơ, bh nửa khoảng hai bích"""
    c = V(c); b = be / 2; tron(m, [(rv + .013, -b), (rv + .0145, -b + .003), (rv + .011, -b + .005), (rv + .002, -b * .62), (rv - .004, -b * .3), (rv - .006, 0), (rv - .004, b * .3), (rv + .002, b * .62), (rv + .011, b - .005), (rv + .0145, b - .003), (rv + .013, b), (rv + .008, b * .7), (rv + .001, b * .3), (rv + .001, -b * .3), (rv + .008, -b * .7), (rv + .013, -b)], c, "n", 120)
    for i in range(nan):
        s = 1 if i % 2 else -1; g = 2 * pi * i / nan; k = g + (.62 if (i // 2) % 2 else -.62); p = c + V((rh * math.cos(k), s * bh, rh * math.sin(k))); q = c + V(((rv - .003) * math.cos(g), s * b * .16, (rv - .003) * math.sin(g))); ong("crom", [p, q], .00165, 6, 1); u = (p - q).normalized(); ong("nhom", [q + u * .014, q - u * .002], .0031, 6, 1)
def moay_o(c, r, w, bich, phanh=True, ben=1):
    c = V(c); P = [(.016, -w), (r * .62, -w), (r * .72, -w + .006), (bich, -w * .74), (bich, -w * .66)]
    for i in range(6): y = -w * .55 + i * w * .19; P += [(r * .80, y), (r * .92, y + w * .05), (r * .92, y + w * .09), (r * .80, y + w * .14)]
    P += [(bich, w * .66), (bich, w * .74), (r * .9, w * .8), (r * .9, w * .9)]; tron("nhom", P, c, "n", 56); d = ben
    tron("nhom", [(r * .9, .0), (r * .88, .006 * d), (r * .7, .012 * d), (r * .66, .008 * d), (r * .4, .010 * d), (r * .34, .018 * d), (0, .018 * d)], c + V((0, d * w * .9, 0)), "n", 56)
    for i in range(3): g = i * 2 * pi / 3 + .4; bulong("nhom", c + V((r * .54 * math.cos(g), d * (w * .9 + .008), r * .54 * math.sin(g))), (0, d, 0), .004, .004)
    for s in (1, -1): tru("thep_den", c + V((0, s * (w + .004) - (.012 if s < 0 else 0), 0)), .011, .012, "n", 20); bulong("crom", c + V((0, s * (w + .016), 0)), (0, s, 0), .010, .012); 
def giam_xoc(a, b, R_=.021, tren=.45, m="crom"):
    a, b = V(a), V(b); t = (b - a).normalized(); L = (b - a).length; ong("crom", [a, b], .0055, 12, 1); ong("nhom", [a, a + t * L * .30], .0125, 20, 1); tron("thep_den", [(0, 0), (R_ * 1.12, 0), (R_ * 1.12, .006), (0, .006)], a + t * L * .16, t, 24); lo_xo(m, a + t * (L * .16 + .006), a + t * (L * (1 - tren * .32)), R_ * .86, .0036, 11 if L > .25 else 8)
    P = L * (1 - tren); tron("crom", [(R_ * 1.02, P), (R_ * 1.12, P + .004), (R_ * 1.12, L * .95), (R_ * .8, L * .985), (0, L * .985)], a, t, 28)
    for p, s in ((a, -1), (b, 1)): tron("nhom", [(.006, -.013), (.0135, -.013), (.0135, .013), (.006, .013)], p, "n", 20); tron("cao_su", [(.0, -.0145), (.009, -.0145), (.009, .0145), (0, .0145)], p, "n", 16)
def guong(n, goc, cao=.17, m="nhua_nham", kieu="tron"):
    """gương bên n (+1 trái); goc = chân gương"""
    g = V(goc); p = g + V((.012, n * .075, cao)); ong("thep_den", [g, g + V((.004, n * .008, .05)), g + V((.014, n * .045, .115)), p], .0043, 10, 8); tron("cao_su", [(0, -.004), (.010, -.004), (.0095, .012), (.0055, .024), (0, .024)], g, "c", 18)
    with dat(dich(*p) @ quay(-9 * n, "c") @ quay(-6, "n")):
        S = [(-.012, 0, .02, .050, .036, .036, .8), (-.010, 0, .02, .056, .042, .040, .8), (0, 0, .02, .058, .043, .041, .8), (.014, 0, .02, .050, .036, .034, .85), (.026, 0, .02, .030, .022, .02, .9), (.030, 0, .02, .008, .006, .006, 1)] if kieu != "tron" else [(-.010, 0, .02, .044, .044, .044, 1), (-.008, 0, .02, .049, .049, .049, 1), (0, 0, .02, .050, .050, .050, 1), (.014, 0, .02, .042, .042, .042, 1), (.024, 0, .02, .022, .022, .022, 1), (.027, 0, .02, .005, .005, .005, 1)]
        loft(m, S, 44, 5); l, a0, b0, ra, r1, r2, e = S[0]; loft("guong", [(l - .0012, a0, b0, ra * .96, r1 * .96, r2 * .96, e), (l - .0006, a0, b0, ra * .97, r1 * .97, r2 * .97, e)], 44, 1)
def tay_nam(a, b):
    """tay nắm cao su có gân từ a (trong) tới b (ngoài)"""
    a, b = V(a), V(b); t = (b - a).normalized(); L = (b - a).length; P = [(0, 0), (.021, 0), (.021, .005), (.0165, .007)]; n = 13
    for i in range(n): x = .010 + (L - .024) * i / n; w = (L - .024) / n; P += [(.0158, x), (.0174, x + w * .18), (.0174, x + w * .72), (.0158, x + w * .9)]
    P += [(.0165, L - .013), (.0195, L - .010), (.0195, L - .002), (.017, L), (0, L)]; tron("cao_su", P, a, t, 26); tron("crom", [(0, L), (.010, L), (.012, L + .008), (.010, L + .014), (0, L + .015)], a, t, 22)
def can_phanh(n, g, ngoai):
    g = V(g); ong("nhom", [g, g + V((.022, n * .02, -.004)), g + V((.040, n * .07, -.008)), g + V((.036, n * .125, -.006)), g + V((.030, n * ngoai, 0))], [.0055, .0062, .0056, .005, .0058], 12, 7, dep=.7); hop("nhom", g + V((.004, n * -.002, 0)), (.030, .026, .018), .005); bulong("nhom", g + V((.010, 0, .008)), "c", .005, .005)
def bien_so(c, goc, dong1, dong2):
    """biển số xe máy hai dòng, mặt quay ra sau (-d)"""
    with dat(dich(*c) @ quay(goc, "n")):
        hop("thep_den", (.004, 0, 0), (.003, .198, .148), .002); hop("bien_so", (0, 0, 0), (.0022, .19, .14), .001); G = [(-.090, -.066), (.090, -.066), (.090, .066), (-.090, .066)]
        T = Matrix(((0, 0, -1, -.0014), (-1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 0, 1))); chu("muc_den", dong1, .045, T @ Matrix.Translation((0, .034, 0)), .0004); chu("muc_den", dong2, .050, T @ Matrix.Translation((0, -.026, 0)), .0004)
        for s in (-1, 1): bulong("crom", (-.0012, s * .07, .058), (-1, 0, 0), .0035, .003, False)
def duoi_xe(P, dong1, dong2, tb=.4):
    """chắn bùn đuôi: P = [(d, cao, nửa rộng)] từ gầm yên xuống, có gân giữa, đèn soi biển và biển số"""
    Q = cat(P, 8); G = [[(d + .010 * (1 - (j / 8) ** 2) * -1 + .016 * abs(j / 8) ** 3, j / 8 * w, c) for j in range(-8, 9)] for d, c, w in Q]; vo("nhua_nham", G, .0035); ong("nhua_nham", [(d - .011, 0, c) for d, c, w in Q[len(Q) // 3:]], .004, 8, 1)
    i = int(len(Q) * tb) + 3; a, b = Q[i - 1], Q[i + 1]; g = math.degrees(math.atan2(a[0] - b[0], a[1] - b[1])); d, c, w = Q[i]; bien_so((d - .024, 0, c), g, dong1, dong2)
    with dat(dich(d, 0, c) @ quay(g, "n")): hop("nhua_nham", (-.022, 0, .083), (.040, .060, .016), .005); hop("den_do", (-.017, 0, -.092), (.012, .048, .026), .004); [tru("thep_den", (-.022, s * .07, .058), .006, .024, "d", 12) for s in (1, -1)]
def vanh_duc(c, rv, be, rh, n=5, m="nhom_den", ben=1):
    """vành đúc nan đôi"""
    c = V(c); b = be / 2; tron(m, [(rv + .013, -b), (rv + .015, -b + .003), (rv + .011, -b + .006), (rv - .004, -b * .75), (rv - .012, -b * .45), (rv - .014, 0), (rv - .012, b * .45), (rv - .004, b * .75), (rv + .011, b - .006), (rv + .015, b - .003), (rv + .013, b), (rv, b * .5), (rv, -b * .5), (rv + .013, -b)], c, "n", 110)
    for i in range(n):
        with dat(dich(*c) @ quay(360 / n * i + 18, "n")):
            for s in (1, -1): loft(m, [(rh * .75, 0, s * .012, .017, .010, .010, .5), (rh + .02, 0, s * .013, .013, .0085, .0085, .5), (rv * .72, 0, s * .021, .011, .007, .007, .5), (rv - .008, 0, s * .034, .013, .008, .008, .5)], 20, 5)
            hop(m, (rh + .012, 0, 0), (.030, .012, .026), .004)
    tron(m, [(.012, -b * .9), (rh * .7, -b * .9), (rh * .85, -b * .75), (rh, -b * .5), (rh, b * .5), (rh * .85, b * .75), (rh * .7, b * .9), (.012, b * .9)], c, "n", 48); ong("cao_su", [c + V((0, 0, rv - .012)), c + V((0, 0, rv - .045))], .0045, 10, 1)
    for s in (1, -1): bulong("crom", c + V((0, s * (b * .9), 0)), (0, s, 0), .010, .014)
def dia_phanh(c, r, y):
    c = V(c); tron("crom", [(r * .62, -.002), (r, -.002), (r, .002), (r * .62, .002), (r * .62, -.002)], c + V((0, y, 0)), "n", 90); tron("thep_den", [(r * .30, -.004), (r * .42, -.004), (r * .42, .004), (r * .30, .004), (r * .30, -.004)], c + V((0, y, 0)), "n", 48)
    for i in range(6): g = i * pi / 3; ong("thep_den", [c + V((r * .38 * math.cos(g), y, r * .38 * math.sin(g))), c + V((r * .68 * math.cos(g + .3), y, r * .68 * math.sin(g + .3)))], .007, 10, 2, dep=.45); bulong("crom", c + V((r * .66 * math.cos(g + .3), y + .002, r * .66 * math.sin(g + .3))), "n", .004, .003, False)
    for i in range(42): g = i * 2 * pi / 42; q = r * (.74 + .085 * (i % 3)); [tru("muc_den", c + V((q * math.cos(g), y + s * .0023 - (.0003 if s < 0 else 0), q * math.sin(g))), .0032, .0003, "n", 10, .00005) for s in (1, -1)]

# ---- căng vỏ theo đường đặc trưng chấm từ ảnh
def ao(m, C, ku=6, kv=6, day=.0028, doi_mat=False):
    """C: các đường 3D cùng số điểm; nội suy trơn hai chiều -> tấm vỏ. Trả về lưới để dán thêm chi tiết"""
    D = [cat(c, kv) for c in C]; G = [list(q) for q in zip(*[cat([d[j] for d in D], ku) for j in range(len(D[0]))])]
    if doi_mat: G = G[::-1]
    if day: vo(m, G, day)
    else: luoi(m, G)
    return G
def lay(G, u, v):
    """điểm trên lưới: u theo hàng (0..1), v dọc hàng (0..1)"""
    a, b = u * (len(G) - 1), v * (len(G[0]) - 1); i, j = min(int(a), len(G) - 2), min(int(b), len(G[0]) - 2); a -= i; b -= j; f = lambda p, q: V(G[p][q]); return (f(i, j) * (1 - b) + f(i, j + 1) * b) * (1 - a) + (f(i + 1, j) * (1 - b) + f(i + 1, j + 1) * b) * a
def tren(G, u, v, o):
    p = lay(G, u, v); e = .012; a = lay(G, min(u + e, 1), v) - lay(G, max(u - e, 0), v); b = lay(G, u, min(v + e, 1)) - lay(G, u, max(v - e, 0)); n = a.cross(b).normalized(); 
    if n.dot(V((0, p.y, 0)) + V((max(p.x - .35, 0) * 3, 0, 0))) < 0: n = -n
    return p + n * o
def dan(m, G, v0, v1, f, o=.0014, nv=26, nu=5, day=.001):
    """miếng dán trên lưới: v chạy v0..v1, f(t) -> (u thấp, u cao)"""
    H = []
    for i in range(nv + 1): t = i / nv; a, b = f(t); H.append([tren(G, a + (b - a) * j / nu, v0 + (v1 - v0) * t, o) for j in range(nu + 1)])
    vo(m, H, day)
def ngang(C, s): return [[(p[0], p[1] * s, p[2]) for p in c] for c in C]
