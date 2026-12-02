# -*- coding: utf-8 -*-
"""Tạo âm thanh thời tiết bằng nhiễu có lọc (không dùng file ngoài):
sfx/mua.wav (tiếng mưa lặp 12 s liền mạch), sfx/sam_0..2.wav (sấm: tiếng nổ rồi rền xa).
Chạy: python3 tools/tao_am_thanh_mua.py"""
import os
import numpy as np
from scipy.signal import butter, sosfilt
from scipy.io import wavfile

GOC = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(GOC, "sfx")
SR = 44100
rng = np.random.default_rng(77)


def loc(x, lo=None, hi=None, bac=4):
    if lo and hi:
        sos = butter(bac, [lo, hi], "bandpass", fs=SR, output="sos")
    elif lo:
        sos = butter(bac, lo, "highpass", fs=SR, output="sos")
    else:
        sos = butter(bac, hi, "lowpass", fs=SR, output="sos")
    return sosfilt(sos, x)


def luu(x, ten, dinh=0.8):
    x = x / (np.max(np.abs(x)) + 1e-9) * dinh
    wavfile.write(os.path.join(OUT, ten), SR, (x * 32767).astype(np.int16))


def mua():
    """mưa rơi đều, dịu tai: bỏ dải rít cao, tiếng rì rào trầm ấm, giọt lộp độp thưa và nhỏ;
    vòng lặp 24 s (đủ dài để không nghe ra chỗ lặp), độ to thay đổi rất chậm"""
    T, XF = 24.0, 2.0
    n = int((T + XF) * SR)
    t = np.arange(n) / SR
    rao = loc(rng.normal(0, 1, n), 250, 3200, bac=2) * 0.45        # rì rào mềm (cắt hết tiếng xè xè trên 3 kHz)
    rao = loc(rao, None, 4200, bac=2)
    tram = loc(rng.normal(0, 1, n), None, 220, bac=2) * 0.3         # nền trầm ấm của mưa xa
    nen = (rao + tram) * (0.9 + 0.1 * np.sin(t * 2 * np.pi / 13.0) * np.sin(t * 2 * np.pi / 7.3 + 1.0))
    # giọt rơi gần (mái tôn, lá cây): thưa, nhỏ, tròn tiếng
    giot = np.zeros(n)
    for k in rng.integers(0, n - 3000, 900):
        L = int(rng.integers(600, 2200))
        tt = np.arange(L) / SR
        f = rng.uniform(900, 2600)
        giot[k:k + L] += np.sin(2 * np.pi * f * tt * (1 - tt * 3)) * np.exp(-tt * rng.uniform(40, 90)) * rng.uniform(0.05, 0.35)
    giot = loc(giot, 400, 3500, bac=2) * 0.5
    x = nen + giot
    a = int(T * SR)
    m = int(XF * SR)
    w = np.sin(np.linspace(0, np.pi / 2, m)) ** 2
    x[:m] = x[:m] * w + x[a:a + m] * (1 - w)
    luu(x[:a], "mua.wav", 0.5)


def sam(i):
    T = rng.uniform(6.0, 9.0)
    n = int(T * SR)
    t = np.arange(n) / SR
    # tiếng nổ đầu (gần thì giòn, xa thì đục)
    gan = i == 0
    no = rng.normal(0, 1, n) * np.exp(-t / (0.25 if gan else 0.5))
    no = loc(no, None, 3000 if gan else 900) * (1.0 if gan else 0.6)
    # rền: nhiễu trầm với vài đợt cuộn
    ren = loc(rng.normal(0, 1, n), None, 180, bac=2)
    bao = np.zeros(n)
    for _ in range(rng.integers(3, 6)):
        c = rng.uniform(0.2, T * 0.6)
        bao += np.exp(-((t - c) / rng.uniform(0.3, 1.0)) ** 2) * rng.uniform(0.4, 1.0)
    bao += np.exp(-t / (T * 0.4)) * 0.6
    ren *= bao
    x = no * 0.7 + ren * 2.2
    x *= np.minimum(1.0, t / 0.01) * np.minimum(1.0, (T - t) / 1.0)
    luu(x, "sam_%d.wav" % i, 0.9)


mua()
for i in range(3):
    sam(i)
print("xong", sorted(f for f in os.listdir(OUT) if f.endswith(".wav")))
