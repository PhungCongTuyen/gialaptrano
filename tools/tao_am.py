# tiếng giao diện và tiếng nền phố đêm, tổng hợp bằng numpy: python3 tools/tao_am.py <dự án>
import sys, wave, os, numpy as np
R = (sys.argv[1] if len(sys.argv) > 1 else ".") + "/sfx/"; os.makedirs(R, exist_ok=True); SR = 44100; rg = np.random.default_rng(3)
def ghi(ten, x, sr=SR):
    x = np.clip(x, -1, 1); f = wave.open(R + ten, "wb"); f.setnchannels(1 if x.ndim == 1 else 2); f.setsampwidth(2); f.setframerate(sr); f.writeframes((x * 32767).astype("<i2").tobytes()); f.close()
def t(s): return np.arange(int(s * SR)) / SR
def go(f0, s, tat, nhieu=.0, a=.5):
    """tiếng gõ gỗ mềm: vài hoạ âm tắt nhanh + chút nhiễu đầu"""
    x = t(s); y = sum(k * np.sin(2 * np.pi * f0 * m * x) * np.exp(-x * tat * (1 + .7 * i)) for i, (m, k) in enumerate(((1, 1), (2.76, .35), (5.4, .12)))); n = rg.normal(size=len(x)); n = np.convolve(n, np.ones(9) / 9, "same") * np.exp(-x * 420); y = y + nhieu * n; y *= np.minimum(1, x / .0012); y[-200:] *= np.linspace(1, 0, 200); return a * y / np.abs(y).max()
ghi("ui_di.wav", go(620, .07, 95, .25, .10)); ghi("ui_nac.wav", go(880, .06, 110, .35, .16)); ghi("ui_chon.wav", np.concatenate([go(420, .05, 60, .5, .26), go(630, .14, 38, .1, .24)])); ghi("ui_lui.wav", np.concatenate([go(520, .05, 60, .4, .22), go(350, .14, 40, .1, .22)]))
# nền phố đêm 32 giây, lặp liền mạch (mọi thành phần dựng trong miền tần số nên tuần hoàn)
sr = 32000; N = sr * 32; f = np.fft.rfftfreq(N, 1 / sr)
def on(dang, seed):
    q = np.random.default_rng(seed); s = dang(np.maximum(f, 1)) * np.exp(2j * np.pi * q.random(len(f))); y = np.fft.irfft(s, N); return y / y.std()
k = np.arange(N) / N
out = []
for kenh in (0, 1):
    am = on(lambda x: x ** -1.1 * np.exp(-(x / 260) ** 2) * (x > 28), 10 + kenh); gio = on(lambda x: x ** -.7 * np.exp(-((np.log(x) - np.log(520)) / .7) ** 2), 20 + kenh) * (.55 + .3 * np.sin(2 * np.pi * (2 * k + .2)) + .15 * np.sin(2 * np.pi * (5 * k + .6)))
    y = .050 * am + .012 * gio
    for i, (tan, nhip, lech, to) in enumerate(((4150, 58, .1, .010), (4720, 43, .55, .007), (3680, 71, .3, .005))):      # dế
        p = (k * 32 * nhip / 32 * 1.0 + lech); nh = np.clip(np.sin(2 * np.pi * np.round(nhip) * k * 1.0 + lech * 6), 0, 1) ** 3; run = .5 + .5 * np.sin(2 * np.pi * round(32 * 26) * k); y += to * np.sin(2 * np.pi * round(tan * 32) * k) * nh * run * (.7 + .3 * np.sin(2 * np.pi * (3 * k + i * .3))) * (1.2 if (i + kenh) % 2 else .7)
    for tam, dai, f0, to in ((.22, .055, 92, .030), (.64, .07, 74, .026), (.86, .045, 118, .020)):      # xe máy chạy xa
        d = (k - tam + .5) % 1 - .5; bao = np.exp(-(d / dai) ** 2); ph = np.cumsum(f0 * (1 - .10 * np.tanh(d / dai * 1.5)) / sr) * 2 * np.pi; ph -= np.linspace(0, ph[-1] - round(ph[-1] / 2 / np.pi) * 2 * np.pi, N); pan = np.clip(.5 + (d / dai) * .25 * (1 if kenh else -1), .1, .9); y += to * bao * pan * sum(np.sin(m * ph + m) / m for m in range(1, 8)) * (.8 + .2 * on(lambda x: np.exp(-(x / 30) ** 2), 40 + kenh))
    out.append(y)
y = np.stack(out, 1); ghi("nen_pho_dem.wav", y / np.abs(y).max() * .55, sr); print("xong âm")
