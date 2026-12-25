# nắp cống tròn, song chắn rác sát bó vỉa, nắp hố ga vỉa hè. Mặt trên ~0; phần dưới 0 nằm trong lỗ khoét ở mặt đường (ban_do.py khoét)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from xuong import *
def _vuong(a, b, c): return [V((x, y, c)) for x, y in ((a, b), (-a, b), (-a, -b), (a, -b))]
def _vien(m, a, b, a2, b2, c0, c1, r=.004):
    """khung chữ nhật đặc: ngoài a×b, trong a2×b2, cao c0..c1, mép trên vát r"""
    luoi(m, [_vuong(a, b, c0), _vuong(a, b, c1 - r), _vuong(a - r, b - r, c1), _vuong(a2 + r, b2 + r, c1), _vuong(a2, b2, c1 - r), _vuong(a2, b2, c0)], True)
def _co_be_tong(a, b, a2, b2, seed):
    """vành bê tông chèn quanh khung, mép sứt nhẹ"""
    q = random.Random(seed); N = 48; G = [[], [], [], []]
    for i in range(N):
        g = 2 * pi * i / N; e = (math.cos(g), math.sin(g)); k = 1 / max(abs(e[0]) / a, abs(e[1]) / b); k2 = 1 / max(abs(e[0]) / a2, abs(e[1]) / b2); s = q.uniform(-.014, .012)
        for G_, r, c in zip(G, (k + s, k + s - .012, k2 + .004, k2), (-.02, .0045, .006, -.03)): G_.append(V((e[0] * r, e[1] * r, c + (q.uniform(-.0008, .0008) if c > 0 else 0))))
    luoi("be_tong_cu", G, True)
def _nap_tron(kieu):
    A = .425; _co_be_tong(.54, .54, A, A, kieu); z = .0095; R_ = .325
    # khung vuông liền vành tròn: mặt khung có gân chéo ở bốn góc
    N = 64; H = []
    for i in range(N): g = 2 * pi * i / N; e = (math.cos(g), math.sin(g)); k = A / max(abs(e[0]), abs(e[1])); H.append((e, k))
    luoi("gang_cong", [[V((e[0] * r(k), e[1] * r(k), c)) for e, k in H] for r, c in ((lambda k: k, -.03), (lambda k: k, z - .003), (lambda k: k - .003, z), (lambda k: R_ + .030, z), (lambda k: R_ + .028, z + .002), (lambda k: R_ + .009, z + .002), (lambda k: R_ + .007, z), (lambda k: R_ + .006, -.03))], True)
    for sx in (1, -1):
        for sy in (1, -1):
            for t in (.29, .325, .36, .395): hop("gang_sang", (sx * t, sy * t, z + .002), (.011, (.42 - t) * 2 * .72 + .012, .004), .0015, 1, quay(45 * sx * sy))
    # nắp
    tron("gang_lom", [(0, z - .008), (R_ - .030, z - .008)], n=64); tron("gang_cong", [(R_ - .030, z - .008), (R_ - .027, z), (R_ - .003, z), (R_, z - .003), (R_, -.03)], n=64); tron("den_sau", [(R_ - .002, -.012), (R_ + .010, -.012)], n=64)
    if kieu == 1:       # ô caro nổi đặt chéo
        for i in range(-8, 9):
            for j in range(-8, 9):
                x, y = i * .036, j * .036
                if math.hypot(x, y) < R_ - .045 and not (abs(x) < .062 and abs(y) < .15): hop("gang_cong", (x, y, z - .004), (.025, .025, .0100), .003, 1, quay(45 if (i + j) % 2 else 0))
        hop("gang_cong", (0, 0, z - .001), (.105, .285, .005), .002, 1); chu("gang_sang", "THOÁT NƯỚC", .028, dich(0, 0, z + .0035) @ quay(90), .0022)
    else:               # vòng đồng tâm + nan toả
        for r in (.07, .135, .20, .262): tron("gang_cong", [(r - .010, z - .008), (r - .006, z + .001), (r + .006, z + .001), (r + .010, z - .008)], n=56)
        for k, (r0, r1, n) in enumerate(((.077, .128, 10), (.142, .193, 18), (.207, .255, 26), (.269, .295, 34))):
            for i in range(n): g = 360 * (i + .5 * (k % 2)) / n; e = math.radians(g); rr = (r0 + r1) / 2; hop("gang_cong", (rr * math.cos(e), rr * math.sin(e), z - .004), (r1 - r0 + .012, .014, .0100), .003, 1, quay(g))
        tron("gang_cong", [(0, z + .002), (.045, z + .002), (.052, z - .008)], n=32)
    for s in (1, -1): hop("den_sau", (0, s * .262, z + (.0012 if kieu == 1 else .0024)), (.018, .040, .003), .001, 1); hop("gang_cong", (0, s * .262, z + .003), (.018, .007, .004), .0015, 1)
    for s in (1, -1): hop("gang_cong", (.0, s * (R_ + .018), z + .003), (.070, .030, .006), .002, 2)       # tai bản lề
    q = random.Random(kieu + 5); [hop("dat_cat", ((R_ + .004) * math.cos(g), (R_ + .004) * math.sin(g), z - .003), (.010, .05, .008), .003, 1, quay(math.degrees(g))) for g in [q.uniform(0, 6.28) for _ in range(16)]]
def nap_cong_1(): _nap_tron(1)
def nap_cong_2(): _nap_tron(2)
def song_chan_rac():
    """gốc = giữa mép bó vỉa, trước (+d) = lòng đường. Lỗ khoét 1,0 × 0,58 m"""
    with dat(dich(.29)):
        a, b = .245, .470; z = .010; _vien("be_tong_cu", .292, .505, a + .002, b + .002, -.08, .0055, .003); _vien("gang_cong", a, b, a - .028, b - .028, -.06, z)
        # thành hố, đáy bùn, nước đọng
        a2, b2 = a - .02, b - .02; luoi("be_tong_am", [_vuong(a2, b2, -.05), _vuong(a2, b2, -.62)], True); them("nuoc_cong", _vuong(a2, b2, -.56), [(0, 1, 2, 3)])
        # tấm song: 2 hàng khe, nan bo cạnh, sống giữa
        ai, bi = a - .033, b - .033; _vien("gang_cong", ai, bi, ai - .024, bi - .024, -.028, z); hop("gang_cong", (0, 0, z - .019), (.026, 2 * bi - .04, .038), .004, 2)
        n = 15; g = (2 * bi - .048) / n
        for i in range(1, n): hop("gang_cong", (0, -bi + .024 + g * i, z - .019), (2 * ai - .04, .024, .038), .005, 2)
        for i in range(1, n): [hop("gang_cong", (s * .115, -bi + .024 + g * i, z + .001), (.012, .016, .004), .0015, 1) for s in (1, -1)]
        for s in (1, -1): hop("gang_cong", (s * .0, s * (b - .012), z + .001), (.09, .018, .008), .003, 2)
        # rác mắc trên song: lá khô, que, đầu lọc, vỏ gói
        q = random.Random(4)
        for i in range(11):
            x, y = (-.20 + abs(q.gauss(0, .10)), q.uniform(-.42, .42)); w = q.uniform(.018, .030)
            with dat(dich(x, y, z + .003) @ quay(q.uniform(0, 360)) @ quay(q.uniform(-14, 14), "d")): luoi("la_kho", [[V((t * w * 1.5, s * w * .55 * math.sin(pi * (t + 1) / 2) ** .7, .006 * t * t + .004 * abs(s))) for s in (-1, 0, 1)] for t in (-.98, -.5, 0, .5, .98)])
        for i in range(4): x, y, t = q.uniform(-.2, .1), q.uniform(-.4, .4), q.uniform(0, 6); ong("giay_trang", [(x, y, z + .005), (x + .024 * math.cos(t), y + .024 * math.sin(t), z + .005)], .0038, 8, 1)
        ong("dat_cat", [(-.16, -.2, z + .004), (-.10, -.08, z + .006), (-.12, .03, z + .004)], .003, 6, 4)
        [hop("dat_cat", (-a + .012 + q.uniform(0, .02), q.uniform(-.44, .44), z + .0005), (.03, q.uniform(.03, .10), .004), .0018, 1) for _ in range(12)]
def nap_he_1():
    """nắp gang vuông 60 cm chìm trong vỉa hè, núm caro"""
    z = .008; _co_be_tong(.37, .37, .315, .315, 9); _vien("gang_cong", .315, .315, .290, .290, -.02, z); them("den_sau", _vuong(.292, .292, .001), [(0, 1, 2, 3)]); hop("gang_lom", (0, 0, z - .012), (.568, .568, .013), .002, 2); _vien("gang_cong", .284, .284, .262, .262, -.01, z + .0005, .002)
    for i in range(-6, 7):
        for j in range(-6, 7):
            if not (abs(i) < 2 and abs(j) < 4): hop("gang_cong", (i * .0395, j * .0395, z - .003), (.026, .026, .0100), .003, 1, quay(45))
    _vien("gang_cong", .058, .140, .050, .132, z - .008, z + .003, .001); [hop("gang_sang", (0, y * .042, z - .001), (.055, .012, .008), .001, 1) for y in (-2, -1, 0, 1, 2)]
    for s in (1, -1): hop("den_sau", (s * .225, 0, z + .0022), (.014, .044, .0045), .001, 1)
def nap_he_2():
    """hai tấm đan bê tông cũ viền thép góc, quai thép"""
    q = random.Random(3); _vien("sat_gi_cu", .305, .505, .295, .495, -.02, .010, .002)
    for k, s in enumerate((1, -1)):
        c = s * .248; hop("be_tong_cu", (0, c, .000 + .003 * k), (.584, .488, .022), .006, 3, quay(q.uniform(-.4, .4)) @ quay(.25 * s, "n")); them("den_sau", [V((.3, -.5, -.001)), V((.3, .5, -.001)), V((-.3, .5, -.001)), V((-.3, -.5, -.001))], [(0, 1, 2, 3)])
        for t in (.17, -.17): hop("den_sau", (t, c, .0098 + .003 * k), (.030, .090, .005), .002, 1); ong("sat_gi_cu", [(t, c - .036, .008), (t, c - .034, .0165 + .003 * k), (t, c + .034, .0165 + .003 * k), (t, c + .036, .008)], .0055, 8, 3)
XEM.update({"gang_lom": ((.012, .010, .009), .8, .2, 0), "gang_sang": ((.11, .10, .09), .45, .7, 0), "gang_cong": ((.045, .035, .030), .6, .4, 0), "be_tong_cu": ((.14, .13, .11), .95, 0, 0), "be_tong_am": ((.015, .014, .012), .9, 0, 0), "nuoc_cong": ((.003, .003, .002), .1, 0, 0), "den_sau": ((.002, .002, .002), 1, 0, 0), "dat_cat": ((.06, .04, .025), 1, 0, 0), "la_kho": ((.16, .07, .015), .8, 0, 0), "sat_gi_cu": ((.08, .025, .01), .85, .2, 0)})
def _sut():
    q = random.Random(8); [hop("dat_cat", (s * q.uniform(.27, .285), q.uniform(-.47, .47), .0102), (q.uniform(.01, .03), q.uniform(.03, .11), .005), .002, 1) for s in (1, -1) for _ in range(7)]; [hop("dat_cat", (q.uniform(-.27, .27), q.uniform(-.006, .006), .0085), (q.uniform(.03, .09), .012, .008), .002, 1) for _ in range(8)]
_he2 = nap_he_2
def nap_he_2(): _he2(); _sut()
BANG = {f.__name__: f for f in (nap_cong_1, nap_cong_2, song_chan_rac, nap_he_1, nap_he_2)}
if __name__ == "__main__":
    for t in sys.argv[sys.argv.index("--") + 2:]: BANG[t](); xuat(t); chup(t, ((-40, 52), (60, 30)), 900, 760)
