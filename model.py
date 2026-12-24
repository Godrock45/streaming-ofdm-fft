import numpy as np


def twiddle(m):
    w = np.exp(-2j * np.pi * m / 64)
    return int(np.floor(w.real * 16384 + 0.5)), int(np.floor(w.imag * 16384 + 0.5))


def clamp(v):
    return max(-32768, min(32767, v))


def rotate(re, im, m):
    if m == 0:
        return re, im
    if m == 16:
        return im, clamp(-re)
    wr, wi = twiddle(m)
    return (clamp((re * wr - im * wi + 8192) >> 14),
            clamp((re * wi + im * wr + 8192) >> 14))


def bitrev(k):
    return int(f"{k:06b}"[::-1], 2)


def fft64(frame):
    x = list(frame)
    half = 32
    while half:
        for start in range(0, 64, 2 * half):
            for n in range(half):
                a, b = x[start + n], x[start + n + half]
                x[start + n] = ((a[0] + b[0]) >> 1, (a[1] + b[1]) >> 1)
                x[start + n + half] = rotate((a[0] - b[0]) >> 1, (a[1] - b[1]) >> 1, n * (32 // half))
        half //= 2
    return x


def quantize(z):
    z = np.round(z * 32768)
    return [(clamp(int(v.real)), clamp(int(v.imag))) for v in z]


def ofdm(rng, order):
    side = int(np.sqrt(order))
    levels = 2 * np.arange(side) - side + 1
    grid = np.zeros(64, complex)
    used = [k for k in range(-26, 27) if k]
    grid[used] = rng.choice(levels, 52) + 1j * rng.choice(levels, 52)
    t = np.fft.ifft(grid)
    return quantize(0.9 * t / max(abs(t.real).max(), abs(t.imag).max()))


def frames(seed=1):
    rng = np.random.default_rng(seed)
    n = np.arange(64)
    out = [("QPSK 16QAM 64QAM".split()[i % 3], ofdm(rng, (4, 16, 64)[i % 3])) for i in range(18)]
    out += [("tone", quantize(0.9 * np.exp(2j * np.pi * k * n / 64))) for k in (1, 7, 32, 63)]
    out += [("impulse", [(32767, 0)] + [(0, 0)] * 63), ("dc", [(32767, -32768)] * 64)]
    out += [("noise", [tuple(int(v) for v in rng.integers(-32768, 32768, 2)) for _ in range(64)]) for _ in range(4)]
    out += [("corner", [tuple(int(v) for v in rng.choice([-32768, 32767], 2)) for _ in range(64)]) for _ in range(3)]
    out += [("clamp", [(0, 0), (-32768, 0), (0, 0), (32767, 0)] * 16)]
    out += [("zero", [(0, 0)] * 64)]
    return out


def sqnr(frame, result):
    x = np.array([complex(*v) for v in frame])
    ref = np.fft.fft(x) / 64
    got = np.zeros(64, complex)
    for i, v in enumerate(result):
        got[bitrev(i)] = complex(*v)
    return 10 * np.log10(np.sum(abs(ref) ** 2) / np.sum(abs(ref - got) ** 2))
