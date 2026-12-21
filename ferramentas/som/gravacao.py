import subprocess
from functools import cache
from pathlib import Path

import numpy as np
import soundfile as sf
from instrumentos import preparar
from scipy import signal as ss

RAIZ = Path(__file__).resolve().parents[2]
DEST = RAIZ / "jogo" / "som"
FS = 44100
TAU = 2 * np.pi
T = np.float32
aleatorio = np.random.default_rng(32)


def t(seg):
    return np.arange(round(seg * FS), dtype=T) / FS


def hz(n):
    return 440 * 2 ** ((n - 69) / 12)


def vol(db):
    return 10 ** (db / 20)


def filtro(x, freq, tipo="lowpass", n=2):
    return ss.sosfilt(ss.butter(n, freq, tipo, fs=FS, output="sos"), x, axis=0).astype(
        T
    )


def janela(q, ataque, solta):
    f = np.clip(np.minimum(q / ataque, (q[-1] - q) / solta), 0, 1)
    return f * f * (3 - 2 * f)


def ru(q, faixa):
    x = filtro(aleatorio.normal(size=len(q)), faixa, "bandpass")
    return x / max(0.0001, np.std(x))


def fonte(q, freq):
    return np.sin(TAU * freq * q)


def forte(x):
    s = x[: (len(x) // 1102) * 1102].reshape(-1, 1102)
    return np.sqrt((s**2).mean(axis=1).max())


def preparar_gravacao():
    global aleatorio
    aleatorio = np.random.default_rng(32)
    tocar_instrumento.cache_clear()


@cache
def catalogo():
    tabela = {}
    afinar = {
        "baixo": [0.20, 0.16, 0.16, 0.01, 0.08, 0.0, 0.08, 0.05, -0.25],
        "harpa": [0.08, 0, 0.09, 0.08, 0.04, 0, 0, 0.06, 0.05, 0.02],
        "tremolo": [0.08, 0.09, 0.24, 0.06],
    }
    for f in preparar():
        nome, nota = f.stem.split("_")
        oitava = 1 if nome in ("piano", "harpa") else 2
        midi = (
            (int(nota[-1]) + oitava) * 12
            + "C D EF G A B".index(nota[0])
            + int("#" in nota)
        )
        corr = afinar[nome][len(tabela.get(nome, {}))] if nome in afinar else 0.0
        tabela.setdefault(nome, {})[midi] = (str(f), corr)
    return tabela


@cache
def amostra(nome, m):
    arq, corr = catalogo()[nome][m]
    x, sr = sf.read(arq, always_2d=True, dtype="float32", frames=5 * FS)
    a = x.mean(axis=1)
    inicio = np.flatnonzero(np.abs(a) > 0.047 * np.max(np.abs(a)))[0]
    inicio = max(
        0,
        inicio
        - int(
            sr
            * (
                0.07
                if nome in ["arco", "viola", "celo", "tremolo", "trompa"]
                else 0.003
            )
        ),
    )
    a = a[inicio:]
    if sr != FS:
        a = np.interp(np.arange(0, len(a) - 1, sr / FS), np.arange(len(a)), a)
    a = filtro(
        a,
        {
            "baixo": 33,
            "spic": 50,
            "celo": 42,
            "trompa": 46,
            "piano": 77,
            "harpa": 115,
        }.get(nome, 90),
        "highpass",
    )
    a = filtro(
        a,
        {"surdo": 3400, "viola": 3400, "piano": 3700, "baixo": 2800, "arco": 3950}.get(
            nome, 6800
        ),
    )
    return a / forte(a), corr


@cache
def tocar_instrumento(nome, n):
    if nome == "vibra":
        q = t(4)
        w = TAU * hz(n) * q + 0.071 * fonte(q, 4.2)
        return (
            (
                np.sin(w)
                + 0.11 * np.sin(w * 4.02) * np.exp(-q * 5)
                + 0.12 * np.sin(w * 2.002) * np.exp(-q * 1.7)
            )
            * (1 + 0.085 * fonte(q, 4.2))
            * np.exp(-q * 1.2)
            + ru(q, [600, 2400]) * np.exp(-q * 180) * 0.38
        ) * 1.44
    m = min(catalogo()[nome], key=lambda k: abs(k - n))
    a, corr = amostra(nome, m)
    y = np.interp(
        np.arange(0, len(a) - 1, 2 ** ((n - m + corr) / 12)), np.arange(len(a)), a
    ).astype(T)
    if nome == "baixo":
        q = t(len(y) / FS)
        y += (
            0.43
            * np.sin(TAU * hz(n) * q + 0.15)
            * np.exp(-q * 3.6)
            * janela(q, 0.027, 0.09)
        )
        y /= forte(y)
    return y


class Sala:
    def __init__(self, seg, loop=False, seed=7):
        self.n = round(seg * FS)
        self.loop = loop
        self.ar = np.zeros((self.n, 2), T)
        self.envio = np.zeros(self.n, T)
        self.r = np.random.default_rng(seed)

    def por(self, s, x, db=0, pan=0, wet=0.23):
        i = round(FS * s)
        if self.loop:
            i %= self.n
        if i < 0:
            x = x[-i:]
            i = 0
        x = np.asarray(x, dtype=T) * vol(db)
        lado = np.sqrt([1 - pan, 1 + pan]).astype(T)
        while len(x) and i < self.n:
            y = x[: self.n - i]
            self.ar[i : i + len(y)] += y[:, None] * lado
            self.envio[i : i + len(y)] += y * wet
            if not self.loop:
                return
            x = x[len(y) :]
            i = 0

    def nota(
        self, nome, s, n, d, db=-18, pan=0, wet=0.25, ata=None, rel=None, hum=0.012
    ):
        x = tocar_instrumento(nome, n)
        arco = nome in ("arco", "viola")
        hold = {
            "piano": 0.12,
            "vibra": 0.16,
            "baixo": 0.05,
            "surdo": 0.07,
            "harpa": 0.2,
        }.get(nome, 0.08)
        k = min(round(FS * (d + hold)), len(x))
        q = t(k / FS)
        y = x[:k] * janela(
            q,
            ata or (0.36 if arco else 0.055 if nome == "surdo" else 0.002),
            rel or min(hold + 0.04, 0.35 * d),
        )
        self.por(s + self.r.normal() * hum, y, db + self.r.normal() * 0.56, pan, wet)

    def acorde(self, s, notas, d, db, nome="piano", pan=-0.16, roll=0.019, wet=0.27):
        for i, n in enumerate(notas):
            self.nota(
                nome,
                s + roll * i,
                n,
                d,
                db + (1.7 if i == len(notas) - 1 else -0.3),
                pan + 0.075 * i,
                wet,
            )

    def baixo(self, s, n, d, db):
        self.nota("baixo", s, n, d, db, -0.08, 0.085)

    def mixar(self, rms=-19, cauda=1.8, lim=0.88):
        q = t(cauda)
        for ch in (0, 1):
            h = (
                aleatorio.normal(size=len(q))
                * np.exp(-7 * q / cauda)
                * janela(q, 0.07, 0.05)
            )
            h = filtro(h, 235, "highpass")
            h = filtro(h, 4250)
            h /= np.linalg.norm(h)
            for j, v in enumerate([0.33, 0.27, 0.21, 0.19, 0.2, 0.14, 0.13, 0.11]):
                h[round(FS * (0.015 + 0.011 * j + aleatorio.uniform(0, 0.009)))] += (
                    v * aleatorio.choice([-1, 1])
                )
            r = ss.oaconvolve(self.envio, h)
            self.ar[:, ch] += r[: self.n]
            if self.loop:
                self.ar[: len(r) - self.n, ch] += r[self.n :]
        if not self.loop:
            self.ar *= janela(t(self.n / FS), 0.002, min(0.35, self.n / FS * 0.13))[
                :, None
            ]
        x = self.ar
        x *= vol(rms) / np.sqrt(np.mean(x * x))
        return lim * np.tanh(x / lim)

    def tocar(self, arq, rms=-19, cauda=1.8, lim=0.88, entrada=None):
        x = self.mixar(rms, cauda, lim)
        if entrada is not None:
            transicao = np.linspace(0, 1, 2 * FS, dtype=T)
            entrada[-2 * FS :] += (
                x[-2 * FS :] * np.sin(transicao * TAU / 4)[:, None] ** 2
            )
            x = np.concatenate((entrada, x))
        rms_db = 10 * np.log10(np.mean(x * x))
        pico_db = 20 * np.log10(np.max(abs(x)))
        print(f"{arq} · RMS {rms_db:.1f} dB · pico {pico_db:.1f} dB", flush=True)
        pasta = "musicas" if arq.endswith(".ogg") or arq == "vitoria.wav" else "efeitos"
        path = DEST / pasta / arq
        path.parent.mkdir(parents=True, exist_ok=True)
        if path.suffix == ".ogg":
            subprocess.run(
                [
                    "ffmpeg",
                    "-hide_banner",
                    "-loglevel",
                    "error",
                    "-y",
                    "-f",
                    "f32le",
                    "-ar",
                    str(FS),
                    "-ac",
                    "2",
                    "-i",
                    "-",
                    "-c:a",
                    "libvorbis",
                    "-q:a",
                    "5",
                    "-fflags",
                    "+bitexact",
                    "-f",
                    "ogg",
                    str(path) + ".tmp",
                ],
                input=x.astype("<f4").tobytes(),
                check=True,
            )
        else:
            sf.write(str(path) + ".tmp", x, FS, format="WAV", subtype="PCM_16")
        Path(str(path) + ".tmp").replace(path)
