import argparse
import sys
from pathlib import Path

import numpy as np
import soundfile as sf
from gravacao import (
    FS,
    TAU,
    Sala,
    filtro,
    fonte,
    forte,
    hz,
    janela,
    preparar_gravacao,
    ru,
    t,
    tocar_instrumento,
)
from scipy import signal as ss
from temas import TEMAS

frases = {
    0: [(0.63, 69, 0.33), (1.62, 74, 0.36), (2, 77, 0.88), (3.29, 76, 1.15)],
    1: [(1, 72, 0.31), (1.62, 69, 1.27)],
    2: [(0.64, 69, 0.31), (1.62, 74, 0.36), (2, 77, 0.82), (3.29, 76, 1.57)],
    3: [(1.65, 73, 0.4), (2.14, 70, 0.36), (2.68, 69, 0.85)],
}


def mar(m, a, d, ganho):
    q = t(d)
    for i, pan in enumerate([-0.71, 0.71]):
        rumo = np.sin(TAU * q * 0.249 + 0.36 * i) + 0.59 * np.sin(
            TAU * q * 0.37 - 0.34 * i
        )
        for banda, nivel, onda in [
            ([69, 266], 0, 0.23),
            ([292, 960], -4, 0.45),
            ([1370, 5630], -14, 0.52),
        ]:
            ares = ru(q, banda) * janela(q, 0.66, 1.85) * (1.0 + onda * rumo)
            m.por(a, ares, ganho + nivel, pan, 0.18)


def cordas(m, inicio, duracao, notas, db, ataque=0.48, fim=0.53):
    for i, (voz, n) in enumerate(zip(("celo", "viola", "arco", "arco"), notas)):
        m.nota(
            voz,
            inicio + i * 0.019,
            n,
            duracao,
            db - i * 1.3,
            (-0.18, -0.57, 0.31, 0.6)[i],
            0.51,
            ataque,
            fim,
        )


def mare(m, tempo, ganho):
    q = t(1.49)
    m.por(
        tempo - 1.41,
        ru(q, [490, 6230]) * janela(q, 1.41, 0.18) ** 2,
        ganho - 17,
        0.36,
        0.55,
    )
    corpo = fonte(q, 73.42) + 0.57 * fonte(q, 110.0) + 0.29 * fonte(q, 147.1)
    corpo += ru(q, [78, 490]) * np.exp(-q * 31) * 0.64
    m.por(tempo, corpo * np.exp(-q * 4.9) * janela(q, 0.007, 0.56), ganho, -0.04, 0.41)


def baia(m):
    mar(m, 0, 10.44, -36.5)
    cordas(m, 0.0, 2.34, [38, 57, 62, 64], -28, 1.25, 0.59)
    cordas(m, 1.72, 1.48, [34, 53, 57, 62], -25)
    cordas(m, 2.86, 1.35, [33, 52, 55, 61], -24, 0.37, 0.29)
    m.nota("tremolo", 1.24, 57, 2.82, -29, -0.45, 0.53, 2.19, 0.23)
    m.acorde(0.093, [38, 45, 57, 62], 3.04, -29, roll=0.093, wet=0.61)
    for s, n, d in [
        (0.42, 69, 1.9),
        (1.09, 74, 1.4),
        (1.48, 77, 1.54),
        (2.25, 76, 1.59),
    ]:
        m.nota("piano", s, n, d, -23, -0.18, 0.62)
        m.nota("harpa", s + 0.087, n + 12, d, -34, 0.42, 0.61, 0.065)
    m.nota("arco", 1.39, 77, 1.63, -30, 0.31, 0.54, 0.34, 0.53)
    for i, n in enumerate([45, 52, 55, 58, 61, 64, 67, 70, 73, 76]):
        m.nota(
            "harpa", 3.18 + i * 0.081, n, 0.68, -29 + i * 0.65, -0.54 + i * 0.11, 0.48
        )
    mare(m, 4.0, -15)
    cordas(m, 3.78, 2.52, [38, 53, 62, 69], -19, 0.34)
    cordas(m, 5.81, 2.09, [36, 53, 60, 65], -21)
    cordas(m, 7.36, 2.41, [34, 53, 57, 62], -25, 0.51, 1.18)
    for s, n, d, db in [
        (3.27, 57, 0.87, -25),
        (3.89, 62, 1.09, -16),
        (4.77, 65, 0.94, -17),
        (5.51, 64, 1.27, -18),
        (6.57, 60, 0.86, -20),
        (7.22, 57, 1.72, -23),
    ]:
        m.nota("trompa", s, n, d, db, -0.29, 0.56, 0.25, 0.26)
        m.nota("arco", s, n + 12, d, db - 4, 0.39, 0.52, 0.27, 0.33)
    for s, n, d in [(4, 38, 1.85), (6, 36, 1.61), (7.51, 34, 1.93)]:
        m.baixo(s, n, d, -18)
        m.acorde(s + 0.06, [n + 12, 53, 57, 62], d, -24, roll=0.063, wet=0.43)
    for i, n in enumerate([81, 77, 74, 69, 65, 62]):
        m.nota(
            "harpa",
            7.54 + i * (0.16 + i * 0.021),
            n,
            1.73,
            -30 + i * 0.5,
            0.46 - i * 0.14,
            0.61,
            0.12,
        )


def intro():
    m = Sala(34)
    for a, n, d, v in [
        (0, 38, 3, -15),
        (3.05, 36, 2.85, -15),
        (6.08, 34, 2.6, -14),
        (8.92, 31, 2.3, -16),
        (11, 40, 1.14, -14),
        (12.5, 33, 2.37, -14),
    ]:
        m.baixo(a + 0.02, n, d, v)
    for i, (s, d, ns) in enumerate(
        [
            (0, 2.93, [50, 57, 61, 64]),
            (2.99, 2.97, [48, 57, 60, 65]),
            (6, 2.9, [46, 53, 57, 62]),
            (8.96, 1.96, [50, 55, 58, 65]),
            (10.98, 1.5, [52, 58, 62, 67]),
            (12.46, 2.45, [49, 55, 58, 64]),
        ]
    ):
        for k, n in enumerate(ns):
            m.nota(
                "viola" if k < 2 else "arco",
                s,
                n,
                d,
                -31 + 1.65 * i,
                -0.6 + 0.35 * k,
                0.44,
                0.9 if i < 4 else 0.32,
                0.26,
            )
        m.acorde(s + 0.07, ns[1:], d * 0.68, -24 + i * 0.39, roll=0.08)
        for k, n in enumerate(ns[1:]):
            m.nota(
                "harpa",
                s + 0.18 + 0.15 * k,
                n + 12,
                1.8,
                -29 if i < 2 else -24 + 0.36 * i,
                -0.41 + 0.18 * k,
                0.4,
                0.09 if i < 2 else None,
            )
    for i in (0, 1, 2, 3):
        for a, n, d in frases[i]:
            s = 0.42 + i * 2.93 + a * 0.72
            if i < 2:
                m.nota("clarinete", s, n - 12, d * 0.63 + 0.145, -22, 0.13, 0.46, 0.126)
            else:
                m.nota("surdo", s, n, d * 0.63, -20.5, 0.13, 0.46)
            if d > 0.56:
                m.nota(
                    "piano", s, n, d * 0.8, -23, -0.11, 0.32, 0.044 if i < 2 else None
                )
    for i in range(15):
        s = 10.89 + 0.32 * i - 0.003 * i * i
        n = [52, 58, 62, 67][i % 4] if s < 12.46 else [49, 55, 58, 64][i % 4]
        m.nota("spic", s, n, 0.18, -25 + i * 0.67, -0.17)
        m.nota("pizz", s, n + 12, 0.22, -28 + i * 0.7, 0.34)
    q = t(2.33)
    m.por(12.71, ru(q, [350, 7300]) * janela(q, 2.15, 0.12), -23, 0.07, 0.54)
    for i, n in enumerate([55, 58, 61, 64, 67, 70, 73, 76, 79, 82]):
        m.nota(
            "harpa", 14.25 + 0.072 * i, n, 0.56, -23 + 0.42 * i, -0.58 + 0.11 * i, 0.39
        )
    m.baixo(15, 38, 1.86, -10)
    m.acorde(15, [50, 57, 62, 65, 69, 76], 1.86, -17, roll=0.026, wet=0.41)
    m.nota("vibra", 15.08, 86, 1.9, -17, 0.25, 0.5)
    m.nota("surdo", 15.03, 74, 1.19, -19, 0.07, 0.32)
    q = t(2.0)
    m.por(
        15,
        fonte(q, 73.42) * np.exp(-q * 3.7) + ru(q, [55, 280]) * np.exp(-q * 8),
        -12,
        0.04,
        0.44,
    )
    for bus in (m.ar, m.envio):
        bus[7 * FS : 24 * FS] = bus[: 17 * FS].copy()
        bus[: 7 * FS] = 0
    for a, n in [(0.12, 38), (3.15, 34), (5.42, 33)]:
        m.baixo(a, n, 2.55, -22)
    for a, ns in [
        (0.25, [50, 57, 65, 76]),
        (3.19, [46, 53, 62, 69]),
        (5.34, [45, 52, 58, 61]),
    ]:
        m.acorde(a, ns, 2.9, -27, roll=0.117, wet=0.51)
        for j, n in enumerate(ns[:3]):
            m.nota(
                "viola" if j < 2 else "arco",
                a,
                n,
                2.57,
                -32,
                -0.46 + 0.44 * j,
                0.48,
                0.68,
                0.33,
            )
    for a, n in [
        (1.11, 81),
        (1.91, 76),
        (2.43, 77),
        (3.88, 74),
        (4.79, 69),
        (5.38, 73),
        (6.29, 76),
    ]:
        m.nota("harpa", a, n, 2.0, -25, 0.21, 0.51, 0.086)
    q = t(7.5)
    for pan in [-0.45, 0.45]:
        m.por(0, ru(q, [390, 5740]) * janela(q, 0.52, 1.73), -51, pan, 0.09)
    q = t(1.79)
    m.por(5.36, ru(q, [180, 2100]) * janela(q, 1.42, 0.29), -29, -0.16, 0.46)
    for bus in (m.ar, m.envio):
        bus[10 * FS :] = bus[: 24 * FS].copy()
        bus[: 10 * FS] = 0
    baia(m)
    q = t(3.31)
    for pan in [-0.61, 0.61]:
        m.por(9.62, ru(q, [340, 2750]) * janela(q, 0.17, 0.94), -47, pan, 0.23)
    q = t(1.29)
    m.por(
        14.02,
        ru(q, [610, 2650]) * janela(q, 0.25, 0.26) * (0.55 + 0.15 * fonte(q, 13)),
        -46,
        0.13,
        0.11,
    )
    m.tocar("intro.ogg", -19, 2.84)


def impacto(d, frequencias, caida, ruido=0.18, faixa=(240, 3200)):
    q = t(d)
    som = sum(
        fonte(q, f) * np.exp(-q * (caida + 2 * i)) / (1 + 0.31 * i)
        for i, f in enumerate(frequencias)
    )
    som += ru(q, faixa) * ruido * np.exp(-q * max(24, caida * 1.6))
    return som * janela(q, 0.0009, 0.05)


def rebobinar():
    m = Sala(1.03)
    q = t(0.844)
    ritmo = np.sin(np.pi * q / 0.844)
    bobina = np.cumsum(0.17 + ritmo**1.6)
    bobina /= bobina[-1]
    fita = ru(t(0.37), [169, 3643])
    atrito = np.interp(bobina, np.linspace(0, 1, len(fita)), fita)
    m.por(0, atrito * ritmo**1.32, -29, -0.04, 0.18)
    m.por(0.018, filtro(atrito, 382) * ritmo, -23, 0.07, 0.26)

    x = t(0.082)
    pulso = np.exp(-x * 122) * janela(x, 0.0007, 0.012)
    for j in range(21):
        pos = (j + m.r.uniform(0.33, 0.57)) / 21
        s = np.interp(pos, bobina, q)
        i = int(pos * (len(fita) - len(x)))
        dente = fonte(x, m.r.uniform(1210, 1406)) + 0.68 * fita[i : i + len(x)]
        dente += 0.85 * fonte(x, m.r.uniform(448, 495))
        pan = 0.4 - pos * 0.8
        m.por(s - 0.071, (dente * pulso)[::-1], m.r.uniform(-27, -22), pan, 0.2)

    x = t(0.422)
    for i, n in enumerate([74, 69, 62]):
        vidro = tocar_instrumento("vibra", n)[: len(x)]
        corda = tocar_instrumento("harpa", n)[: len(x)]
        nota = (corda + 0.21 * vidro) * janela(x, 0.019, 0.291)
        m.por(0.043 + i * 0.169, nota[::-1], -23.5 + i * 0.83, 0.35 - i * 0.31, 0.36)
    trava = (fonte(x, 154) + 0.5 * fonte(x, 321)) * np.exp(-x * 37)
    m.por(0.802, trava * janela(x, 0.001, 0.08), -18, -0.1, 0.23)
    m.tocar("desfazer.wav", -27, 0.98)


def efeitos():
    m = Sala(0.29)
    m.por(0.001, impacto(0.22, [1174, 1760], 21, 0.21), -9, 0.14)
    m.por(0.009, impacto(0.22, [587, 879], 26, 0.08), -7, -0.11)
    m.tocar("foco.wav", -33, 0.45)

    m = Sala(0.48)
    m.por(0.002, impacto(0.18, [371, 506, 822], 56, 0.81), -5, -0.15)
    m.por(0.055, impacto(0.27, [809, 1689, 3172], 29, 0.32), -10, 0.14)
    m.tocar("clique.wav", -25, 0.57)

    m = Sala(2.2)
    m.por(0.008, impacto(0.16, [564, 761], 46, 1.0), -7, 0.03, 0.2)
    for i, n in enumerate([74, 81, 86, 89, 93]):
        m.nota(
            "vibra", 0.05 + i * 0.076, n, 1.34, -11 - 0.79 * i, -0.43 + 0.21 * i, 0.48
        )
        m.por(
            0.043 + i * 0.076,
            impacto(0.91, [hz(n), hz(n) * 2.66, hz(n) * 4.16], 5.4, 0.065),
            -16 - i,
            -0.36 + 0.2 * i,
            0.51,
        )
    m.tocar("joia.wav", -20, 2.05)

    m = Sala(1.35)
    for j in range(2):
        q = t(0.39)
        a = 0.02 + j * 0.29
        m.por(a, impacto(0.37, [241, 479, 713, 869], 10, 0.12), -8, 0.05, 0.33)
        m.por(
            a,
            np.sin(TAU * q * 467 + 1.15 * fonte(q, 7)) * janela(q, 0.013, 0.22),
            -8,
            0.16,
            0.35,
        )
    m.por(0.0, impacto(0.96, [78, 154, 247], 4, 0.87), -3, 0, 0.49)
    m.tocar("alarme.wav", -22, 1.4)

    rebobinar()

    m = Sala(1.22)
    for a, db in [(0.02, -7), (0.13, -4), (0.53, -5)]:
        m.por(a, impacto(0.4, [102, 168, 270], 18, 1.8, [80, 2100]), db, -0.11, 0.38)
        m.por(
            a + 0.045,
            impacto(0.31, [778, 1156, 2043, 3497], 18, 0.3),
            db - 8,
            0.13,
            0.43,
        )
    q = t(0.52)
    m.por(
        0.11,
        (ru(q, [170, 1840]) * 0.7 + fonte(q, 178 + 0.26 * fonte(q, 7)))
        * janela(q, 0.14, 0.09),
        -13,
        0.09,
        0.45,
    )
    m.tocar("porta.wav", -23, 1.2)

    m = Sala(0.98)
    q = t(0.63)
    m.por(0.04, ru(q, [95, 1510]) * janela(q, 0.25, 0.36), -8, -0.14, 0.38)
    m.por(0.16, ru(q, [1280, 3780]) * janela(q, 0.15, 0.31), -15, 0.36, 0.23)
    for j in range(3):
        m.por(
            0.03 + j * 0.17,
            impacto(0.28, [281, 429, 732], 24, 1.5),
            -5 - j * 2,
            0.18,
            0.39,
        )
    m.tocar("duto.wav", -24, 1.33)

    m = Sala(0.36)
    m.por(0.003, impacto(0.12, [572, 1003, 1640], 81, 1.35), -9, -0.08, 0.09)
    m.por(0.038, impacto(0.22, [159, 282, 360], 37, 0.86, [99, 870]), -5, 0.06, 0.13)
    m.por(0.042, impacto(0.17, [915, 1498, 2701], 49, 1.09), -11, 0.07, 0.16)
    m.por(0.116, impacto(0.18, [274, 602, 1215], 57, 0.59), -17, -0.11)
    m.tocar("cadeado.wav", -24, 0.34)


def fuga(m):
    mar(m, 0.73, 7.2, -40)
    for a, n, v, d in [
        (0.042, 31, -16, 0.41),
        (0.436, 33, -15, 0.391),
        (0.858, 38, -13, 1.44),
        (2.38, 34, -18, 1.31),
        (3.47, 33, -21, 0.8),
        (4.26, 38, -15, 2.73),
    ]:
        m.baixo(a, n, d, v)
    for a, d, ns, db in [
        (0.042, 0.371, [53, 57, 58, 62], -22),
        (0.441, 0.382, [55, 58, 61, 64], -21),
        (0.858, 1.52, [50, 57, 60, 65, 69], -20),
        (2.38, 1.09, [46, 53, 57, 62, 69], -24),
        (3.48, 0.82, [52, 55, 59, 61], -26),
        (4.27, 3.44, [50, 57, 62, 66, 69, 76], -21),
    ]:
        m.acorde(a, ns, d, db, roll=0.048 if d > 1.6 else 0.019, wet=0.44)
        for i, n in enumerate(ns):
            m.nota(
                "viola" if i < 2 else "arco",
                a - 0.05,
                n,
                d,
                db - 8,
                -0.53 + i * 0.198,
                0.53,
                0.22 if d < 1 else 0.48,
                d * 0.34,
            )
    for i, n in enumerate([55, 62, 65, 69, 73, 76, 79, 82]):
        a = 0.022 + i * 0.106
        m.nota("harpa", a, n, 0.62, -24 + i * 0.37, -0.37 + 0.11 * i, 0.49)
        m.nota("pizz", a + 0.01, n, 0.32, -26 + i * 0.48, -0.11, 0.51)
    q = t(0.805)
    m.por(0.112, ru(q, [220, 4330]) * janela(q, 0.667, 0.17), -33, 0.22, 0.52)
    for a, n, d in [
        (0.846, 69, 0.41),
        (1.236, 74, 0.35),
        (1.62, 77, 0.54),
        (2.216, 76, 0.15),
        (2.37, 74, 1.12),
        (3.498, 73, 0.57),
        (4.272, 74, 2.331),
    ]:
        m.nota("vibra", a, n, d * 1.31, -22, 0.32, 0.51)
        m.nota("harpa", a + 0.022, n, d * 1.25, -20, -0.25, 0.49)
    for i, n in enumerate([57, 62, 66, 69, 74, 76, 81, 86]):
        m.nota(
            "harpa", 4.22 + 0.112 * i, n, 2.07, -26 + i * 0.43, -0.42 + 0.12 * i, 0.51
        )
    m.nota("viola", 4.23, 54, 3.57, -26, -0.32, 0.55, 0.63, 1.37)
    m.nota("arco", 4.28, 74, 3.13, -28, 0.23, 0.55, 0.75, 1.55)
    m.nota("vibra", 5.909, 81, 1.66, -24, 0.26, 0.54)
    m.por(0.331, impacto(0.21, [183, 294, 387], 26, 0.67, [94, 1570]), -24, 0.177, 0.28)
    m.por(0.39, impacto(0.33, [225, 774], 31, 0.81, [164, 1941]), -31, 0.193, 0.22)


def motor_da_lancha(m):
    q = t(17.4)
    s = q + 7.08
    rpm = np.interp(
        s,
        [
            7.08,
            7.28,
            7.39,
            7.57,
            7.91,
            8.51,
            13.15,
            13.37,
            13.75,
            14.83,
            16.46,
            17.1,
            18.4,
            18.73,
            24.48,
        ],
        [193, 233, 861, 1273, 1008, 722, 760, 1290, 2110, 2800, 3520, 3460, 3850, 3510, 3310],
    )
    rpm += 22 * ru(q, [1, 8]) + 8 * ru(q, [15, 71])
    ignicoes_por_volta = 3
    fase = np.cumsum(rpm) / (FS * 60 / ignicoes_por_volta)
    ignicao = np.flatnonzero(np.diff(fase.astype(int)))
    pulsos = np.zeros_like(q)
    pulsos[ignicao] = np.resize([1, 0.38, 0.71, 0.81, 0.24, 0.55], len(ignicao)) * m.r.uniform(
        0.74, 1.2, len(ignicao)
    )
    p = t(0.069)
    cilindro = (fonte(p, 86) + 0.54 * fonte(p, 158) + 0.36 * ru(p, [177, 1320])) * np.exp(-p * 73)
    ronco = ss.oaconvolve(pulsos, cilindro)[: len(q)]
    giro = 0.54 + 0.24 * np.sin(TAU * fase) + 0.12 * np.sin(TAU * fase / ignicoes_por_volta)
    sopro = ru(q, [72, 338]) + 0.38 * ru(q, [540, 1800])
    carga = np.interp(
        s,
        [7.08, 7.28, 7.51, 8, 12.88, 13.4, 15.8, 17.93, 18.2, 18.67, 23.8],
        [0.17, 0.62, 1.06, 0.19, 0.18, 0.71, 0.7, 0.52, 1.02, 0.17, 0.02],
    )
    motor = np.tanh(ronco * 2.25 + giro * sopro * 0.72)
    motor += 0.35 * np.sin(TAU * fase / ignicoes_por_volta) + 0.14 * giro * ru(q, [970, 3100])
    m.por(7.08, filtro(motor, 38, "highpass") * carga * janela(q, 0.05, 2), -15, 0, 0.088)


def embarque(m):
    mar(m, 4.37, 9.7, -38)
    mar(m, 17.9, 10.5, -38)
    for s, db in [(4.89, -23), (5.358, -19), (6.07, -26)]:
        m.por(s, impacto(0.52, [93, 174, 290], 21, 1.57, [115, 1080]), db, -0.29, 0.17)
    for s, d in [(5.83, 0.56), (6.51, 0.34), (11.54, 0.56), (12.23, 0.36), (19.64, 0.44)]:
        q = t(d)
        m.por(
            s,
            ru(q, [670, 3610]) * janela(q, d * 0.41, d * 0.76) * (0.82 + 0.17 * ru(q, [6, 31])),
            -32,
            0.23,
            0.14,
        )
    for s, db in [
        (6.862, -29),
        (6.97, -19),
        (7.032, -24),
        (7.26, -26),
        (11.803, -27),
        (13.143, -21),
        (20.54, -30),
    ]:
        m.por(s, impacto(0.18, [544, 1656, 3341], 52, 1.3, [770, 4800]), db, 0.31, 0.17)
        m.por(s + 0.021, impacto(0.27, [123, 328, 619], 28, 0.8), db, 0.15, 0.12)
    motor_da_lancha(m)
    gota = t(0.042)
    for s, d, db, lado in [
        (4.58, 1.6, -32, -0.76),
        (5.46, 1.32, -35, 0.63),
        (13.32, 1.42, -30, 0.78),
        (13.91, 4.67, -32, -0.84),
        (14.73, 3.98, -28, 0.79),
        (17.78, 1.41, -26, -0.59),
        (18.41, 2.49, -35, -0.51),
        (21.02, 4.35, -37, 0.63),
    ]:
        q = t(d)
        espuma = ru(q, [260, 1350]) + 0.47 * ru(q, [1570, 8400])
        for i in m.r.integers(0, len(q) - len(gota), size=int(d * 240)):
            f = m.r.uniform(376, 1980)
            borbulha = fonte(gota, f * (1 + gota * 6)) * np.exp(-gota * (73 + 0.12 * f))
            espuma[i : i + len(gota)] += borbulha * m.r.uniform(0.43, 2.64)
        ondas = 1 + 0.27 * ru(q, [1, 5]) + 0.18 * ru(q, [20, 80])
        m.por(s, espuma * ondas * janela(q, min(0.41, d / 6), d * 0.68), db, lado, 0.13)


def epilogo():
    m = Sala(28.5)
    fuga(m)
    embarque(m)
    for s, d, vozes, db in [
        (6.29, 1.86, [31, 54, 59, 62], -29),
        (7.78, 2.12, [42, 57, 62, 66], -26),
        (9.54, 1.72, [35, 54, 57, 62], -25),
        (10.94, 1.67, [31, 53, 58, 62], -24),
        (12.29, 1.68, [33, 52, 55, 61], -22),
    ]:
        cordas(m, s, d, vozes, db, 0.39, 0.46)
        m.acorde(s + 0.18, vozes, d * 0.93, db - 1, roll=0.056, wet=0.51)
    for s, n, d in [
        (7.94, 69, 0.67),
        (8.61, 74, 0.33),
        (8.94, 78, 0.98),
        (9.92, 76, 1.28),
        (11.31, 74, 0.67),
        (11.98, 70, 0.37),
        (12.36, 69, 1.19),
    ]:
        m.nota("piano", s, n, d + 0.55, -17, -0.11, 0.54)
        m.nota("clarinete", s - 0.05, n - 12, d, -23, 0.21, 0.36, 0.14, 0.16)
    for i, n in enumerate([45, 52, 55, 58, 61, 64, 67, 70, 73, 76, 79]):
        m.nota("harpa", 12.83 + i * 0.095, n, 0.73, -28 + i * 0.64, -0.58 + i * 0.107, 0.45)
    for s, alvo in [(13.88, 38), (15.04, 36), (16.2, 34), (17.36, 33), (21.4, 38), (25.41, 38)]:
        f = hz(alvo)
        m.por(
            s, impacto(1.56, [f, f * 1.5, f * 1.99, f * 2.45], 4.1, 0.64, [79, 927]), -18, 0, 0.26
        )
    for i, notas in enumerate(
        [(38, 45, 53, 57), (36, 45, 53, 60), (34, 41, 53, 57), (33, 40, 55, 61)]
    ):
        inicio = 13.88 + 1.16 * i
        m.baixo(inicio, notas[0], 1.06, -15)
        cordas(m, inicio - 0.12, 1.39, notas, -23, 0.23, 0.27)
        for j, k in enumerate([0, 1, 2, 1, 0, 1, 3, 2]):
            s = inicio + j * 0.145
            m.nota("spic", s, notas[k], 0.19, -16 if j % 4 == 0 else -20.5, -0.34)
            m.nota("pizz", s + 0.024, notas[k] + 12, 0.17, -24 if j % 2 else -19, 0.39)
    for s, n, d in [
        (13.85, 69, 0.56),
        (14.43, 74, 0.3),
        (14.72, 81, 0.94),
        (15.59, 79, 0.39),
        (15.93, 77, 0.86),
        (16.8, 74, 0.57),
        (17.38, 73, 1.06),
    ]:
        m.nota("trompa", s - 0.088, n - 12, d + 0.12, -17, -0.25, 0.42, 0.17, 0.21)
        m.nota("arco", s - 0.09, n, d + 0.11, -17, 0.34, 0.4, 0.16, 0.21)
        m.nota("piano", s + 0.013, n, d * 0.88, -23, -0.13, 0.45)
    mare(m, 13.87, -15)
    cordas(m, 18.31, 1.64, [31, 50, 58, 65], -24)
    cordas(m, 19.61, 1.94, [33, 52, 55, 61], -23)
    for s, n, d in [(18.53, 70, 0.61), (19.17, 69, 0.46), (19.67, 64, 0.71), (20.42, 61, 0.86)]:
        m.nota("clarinete", s, n, d, -20, 0.11, 0.43, 0.116, 0.28)
        m.nota("piano", s + 0.05, n - 12, d + 0.4, -23, -0.18, 0.53)
    m.nota("tremolo", 19.59, 52, 1.88, -23, -0.35, 0.44, 1.64, 0.26)
    for i, n in enumerate([52, 55, 58, 61, 64, 67, 70, 73, 76, 79, 82]):
        m.nota("harpa", 20.58 + i * 0.075, n, 0.57, -28 + i * 0.66, -0.49 + i * 0.104, 0.41)
    mare(m, 21.41, -14)
    for s, n, d in [
        (21.38, 53, 1.16),
        (22.46, 57, 0.93),
        (23.34, 62, 0.99),
        (24.34, 64, 1.02),
        (25.41, 66, 2.28),
    ]:
        m.nota("celo", s - 0.11, n, d + 0.16, -22, -0.43, 0.41, 0.29, d * 0.48)
    for s, d, notas in [
        (21.4, 1.93, [38, 53, 57, 64]),
        (23.33, 0.98, [34, 53, 57, 62]),
        (24.31, 1.09, [33, 52, 55, 61]),
        (25.4, 2.74, [38, 54, 62, 69]),
    ]:
        m.baixo(s, notas[0], d, -15)
        cordas(m, s - 0.14, d + 0.32, notas, -21, 0.31, 1.76 if s > 25 else 0.39)
        m.acorde(s, notas, d + 0.16, -22, roll=0.042, wet=0.47)
    for s, n, d in [
        (21.4, 69, 0.53),
        (21.92, 74, 0.34),
        (22.24, 77, 1.06),
        (23.32, 76, 0.74),
        (24.02, 74, 0.36),
        (24.35, 73, 1.09),
        (25.42, 74, 2.69),
    ]:
        fim = 1.57 if s > 25 else 0.28
        m.nota("trompa", s - 0.11, n - 12, d + 0.09, -15, -0.3, 0.46, 0.21, fim)
        m.nota("arco", s - 0.11, n, d + 0.11, -17, 0.41, 0.47, 0.2, fim)
        m.nota("piano", s, n, d + 0.47, -18, -0.13, 0.44)
    for i, n in enumerate([57, 62, 65, 69, 74, 77, 81, 77, 74, 70, 69, 67, 64, 61]):
        m.nota("harpa", 21.44 + 0.247 * i, n, 1.16, -25, 0.55 - i * 0.079, 0.44)
    for i, n in enumerate([57, 62, 66, 69, 74, 76, 81, 86]):
        m.nota("harpa", 25.44 + 0.13 * i, n, 1.88, -22 - 0.53 * i, -0.48 + i * 0.137, 0.6)
    m.tocar("epilogo.ogg", -20.45, 2.74)


def flagrante(entrada):
    pulso = 0.625
    m = Sala(64 * pulso, loop=True)
    harmonia = [
        (38, 53, 57, 59, 64),
        (37, 52, 55, 58, 64),
        (36, 50, 53, 57, 62),
        (35, 50, 53, 57, 62),
        (34, 50, 53, 57, 60),
        (33, 48, 53, 55, 60),
        (40, 50, 55, 58, 62),
        (33, 49, 55, 58, 64),
        (38, 53, 57, 59, 64),
        (41, 53, 57, 60, 64),
        (43, 53, 58, 62, 65),
        (40, 52, 55, 60, 64),
        (41, 53, 57, 60, 64),
        (34, 53, 57, 60, 62),
        (40, 50, 55, 58, 62),
        (33, 52, 55, 58, 61),
    ]
    for i, (baixo, a, b, c, d) in enumerate(harmonia):
        s = (4 * i - 3) * pulso
        m.baixo(s, baixo, 1.57, -19.2)
        m.acorde(s + 0.043, [a, b, c], 1.9, -30, roll=0.038, wet=0.42)
        m.nota("celo", s, baixo + 12, 2.8, -32, -0.39, 0.49, 0.62, 0.77)
        m.nota("viola", s + 0.05, b, 2.79, -34, 0.4, 0.51, 0.69, 0.83)
        if i % 4 in (0, 2):
            m.nota("pizz", s + 1.03 * pulso, d, 0.39, -30, 0.51, 0.51)
            m.nota("piano", s + 3.03 * pulso, b, 0.92, -28, -0.22, 0.47)
        else:
            m.nota("harpa", s + 1.52 * pulso, d, 1.06, -27, 0.16, 0.51)
            m.nota("pizz", s + 2.98 * pulso, a, 0.47, -32, 0.19, 0.47)
    for voz, inicio, frase in [
        (
            "clarinete",
            1,
            [(0, 57, 0.85), (1, 62, 0.71), (1.8, 65, 0.93), (3, 64, 2.45)],
        ),
        ("clarinete", 8, [(0, 62, 1.53), (1.62, 60, 0.41), (2.07, 59, 1.61)]),
        ("piano", 14, [(0, 69, 1.72), (2, 67, 0.76), (3.04, 65, 2.47)]),
        ("piano", 22, [(0, 64, 1.28), (1.48, 62, 1.55), (3.76, 61, 2.09)]),
        (
            "surdo",
            31,
            [(0, 65, 1.04), (1.21, 64, 0.56), (1.84, 62, 0.66), (2.68, 60, 1.64)],
        ),
        ("clarinete", 38, [(0, 58, 1.72), (2, 62, 1.87), (4.17, 60, 2.1)]),
        (
            "piano",
            45,
            [(0, 69, 1.82), (1.93, 72, 1.52), (3.07, 69, 1.64), (4.55, 65, 1.22)],
        ),
        (
            "clarinete",
            54,
            [
                (0, 64, 0.88),
                (1, 65, 0.82),
                (2.07, 62, 1.54),
                (3.28, 61, 2.08),
                (7, 62, 1.89),
            ],
        ),
    ]:
        for a, n, d in frase:
            db = {"piano": -23.5, "clarinete": -25.4, "surdo": -32.2}[voz]
            m.nota(voz, (inicio + a) * pulso, n, d * pulso, db, 0.19, 0.49)
    m.tocar("captura.ogg", -25.4, 2.36, entrada=entrada)


def desfechos():
    m = Sala(8.08)
    fuga(m)
    m.tocar("vitoria.wav", -20.5, 2.61)

    m = Sala(5.912)
    for a, n in [
        (0.01, 38),
        (0.501, 40),
        (0.811, 45),
        (1.794, 38),
        (3.03, 33),
        (4.155, 38),
    ]:
        m.nota("spic", a, n, 0.57, -14, -0.33, 0.38)
        m.nota("pizz", a, n + 24, 0.43, -19, 0.42, 0.49)
        m.baixo(a, n - 12 if n > 40 else n, 0.69, -17)
    for a, ns, d, v in [
        (0.013, [45, 53, 57, 61, 64], 0.796, -21),
        (0.812, [49, 55, 58, 64], 0.977, -21),
        (1.79, [45, 50, 53, 61, 64], 0.57, -19),
        (3.03, [45, 52, 55, 61], 0.66, -25),
        (4.157, [38, 45, 53, 57, 59, 64], 1.53, -21),
    ]:
        m.acorde(a, ns, d, v, roll=0.028, wet=0.37)
    for i, n in enumerate([55, 61, 64, 70]):
        m.nota(
            "viola" if i < 2 else "arco",
            0.04 + 0.216 * i,
            n,
            1.85 - 0.216 * i,
            -26,
            -0.45 + 0.27 * i,
            0.45,
            0.83,
            0.18,
        )
    q = t(1.135)
    m.por(0.73, ru(q, [149, 3790]) * janela(q, 0.918, 0.112), -33.7, -0.21, 0.37)
    m.por(
        1.794,
        impacto(0.86, [73.42, 110.02, 293.6], 6, 0.82, [80, 585]),
        -14,
        0.05,
        0.51,
    )
    for a, n, d in [
        (1.867, 65, 0.426),
        (2.537, 64, 0.17),
        (2.72, 62, 0.19),
        (3.019, 61, 0.52),
        (4.163, 62, 0.83),
    ]:
        m.nota("surdo", a, n, d, -24, 0.18, 0.42, 0.068, 0.154)
        m.nota("pizz", a, n + 12, 0.46, -22, 0.31, 0.54)
    flagrante(np.pad(m.mixar(-21.8, 2.26), ((0, 6 * FS - m.n), (0, 0))))


def gramofone():
    pulso = 25 / 48
    d = 48 * pulso
    m = Sala(d, True, seed=23)
    valsa = (
        (38, [57, 62, 65], [74, 77, 81, 84]),
        (37, [57, 61, 64], [82, 81, 79]),
        (36, [57, 60, 65], [77, 76, 77, 81]),
        (35, [53, 59, 62], [74, 71]),
        (34, [53, 57, 62], [74, 77, 79, 81]),
        (40, [55, 58, 62], [82, 79, 76]),
        (33, [55, 58, 61], [76, 77, 76, 73]),
        (45, [55, 57, 61], [69, 73, 76]),
    )
    final = (
        (40, [55, 58, 62], [79, 82, 86, 89]),
        (33, [55, 58, 61], [88, 85, 81]),
        (38, [53, 57, 62], [86, 81, 77, 74]),
        (45, [52, 55, 61], [73, 69]),
    )
    for i, (raiz, acorde, notas) in enumerate(valsa + valsa[:4] + final):
        s = i * 3 * pulso
        m.baixo(s, raiz, 1.13 * pulso, -16)
        m.nota("piano", s, raiz + 12, 1.35 * pulso, -16.7)
        m.nota("viola", s - 0.072, acorde[0], pulso * 2.96, -26, 0.1, 0.138, 0.32, 0.33)
        for j in (1, 2):
            m.acorde(
                s + j * pulso,
                acorde,
                0.29 * pulso,
                -23 - j,
                "piano",
                -0.11,
                0.008,
                0.13,
            )
            m.nota("pizz", s + j * pulso - 0.013, acorde[-1] + 12, 0.37 * pulso, -26)
        tempos = {2: [0, 2], 3: [0, 1.16, 2], 4: [0, 0.58, 1, 2.03]}[len(notas)]
        for j, nota in enumerate(notas):
            inicio = s + tempos[j] * pulso
            tempo = ((tempos + [3.0])[j + 1] - tempos[j]) * pulso
            m.nota("piano", inicio, nota, tempo, -20 if i < 8 else -18, -0.09, 0.09)
            if i < 8:
                m.nota(
                    "surdo", inicio - 0.028, nota - 12, tempo * 0.91, -17, 0.02, 0.12
                )
            else:
                m.nota(
                    "arco",
                    inicio - 0.085,
                    nota - 12,
                    tempo + 0.06,
                    -18,
                    0.03,
                    0.1,
                    0.112,
                    0.148,
                )
    q = t(d)
    pos = np.arange(m.n)
    desvio = 16.2 * fonte(q, 1.28) + 2.5 * fonte(q, 5.72)
    original = m.ar.mean(axis=1)
    mono = np.interp(pos + desvio, pos, original, period=m.n)
    mono = filtro(np.tanh(np.r_[mono[-FS:], mono] * 2.8), [188, 2890], "bandpass", 3)[
        FS:
    ]
    mono += 0.006 * ru(q, [490, 4900]) * (0.88 + 0.12 * fonte(q, 1.28))
    m.ar[:] = (mono[:, None] * [1, 0.917]) * 0.37
    for _ in range(67):
        m.por(
            m.r.uniform(0, d),
            impacto(0.008, [634, 2181], 706, 0.74),
            m.r.uniform(-30, -21),
        )
    m.tocar("gramofone.ogg", -23, 1.21)


def mecanismos():
    m = Sala(0.65)
    m.por(0, impacto(0.19, [143, 318, 736], 42, 0.76), -18, -0.21)
    m.por(0.074, impacto(0.16, [945, 2191, 3320], 51, 0.33), -24)
    q = t(0.34)
    sulco = ru(q, [564, 3230]) * (0.75 + 0.27 * fonte(q, 17.5)) * janela(q, 0.037, 0.26)
    m.por(0.099, sulco, -24, -0.24, 0.12)
    m.por(0.148, impacto(0.11, [530, 1851], 68, 0.97), -19, -0.24)
    m.tocar("agulha.wav", -28, 0.91)
    m = Sala(0.478)
    q = t(0.353)
    couro = ru(q, [212, 1440]) * (0.94 + 0.12 * ru(q, [16, 45]))
    m.por(0, couro * janela(q, 0.071, 0.251), -23, -0.13, 0.092)
    m.por(0.023, impacto(0.103, [791, 1753, 4023], 81, 0.51), -15, -0.1, 0.14)
    m.por(0.088, impacto(0.101, [461, 1048, 2322], 74, 0.67), -19, -0.08, 0.14)
    m.por(0.134, impacto(0.08, [1734, 4109], 135, 0.53), -25, -0.132, 0.107)
    m.tocar("fecho.wav", -32.5, 0.81)
    for arquivo, notas in [("flor", (69, 76, 81)), ("flor_volta", (81, 76, 69))]:
        m = Sala(1.47)
        m.por(0, impacto(0.21, [146, 375, 1745], 34, 0.39), -16)
        q = t(0.495)
        metal = ru(q, [123, 530]) + 0.25 * ru(q, [859, 2750])
        m.por(0.046, metal * janela(q, 0.131, 0.21), -27)
        for j, n in enumerate(notas):
            s = 0.062 + 0.149 * j
            m.nota("harpa", s, n, 0.73, -15, (j - 1) * 0.26, 0.37)
            m.nota("vibra", s, n + 12, 0.73, -26, (1 - j) * 0.25, 0.34, rel=0.48)
        m.por(0.457, impacto(0.29, [86, 144, 276, 983], 14.8, 0.29), -19, -0.33)
        m.por(0.494, impacto(0.22, [179, 473, 1018], 30, 0.35), -21, 0.33)
        m.tocar(arquivo + ".wav", -26, 1.32)

    segundos = 0.524
    m = Sala(segundos + 0.536)
    q = t(segundos)
    rodas = ru(q, [70, 360]) + ru(q, [427, 1870]) * 0.21
    rodas += 0.42 * fonte(q, 93) + 0.17 * fonte(q, 247)
    rodas += 0.312 * fonte(q, 229 + 75 * np.sin(np.pi * 0.79 * q / segundos))
    m.por(0, rodas * janela(q, segundos * 0.43, segundos * 0.51), -22.5, 0, 0.13)
    for j in range(10):
        s = segundos * np.arccos(1 - j * 0.2) / np.pi
        dente = impacto(0.113, [386 + 5 * j, 1195, 2136], 89, 0.59)
        m.por(s, dente, -26 - (j % 3), -0.3 + j * 0.066, 0.16)
    m.por(segundos - 0.027, impacto(0.317, [76, 129, 258, 431], 19.7, 0.44), -16)
    m.por(segundos, impacto(0.26, [519, 1696, 2238], 24.0, 0.52), -24)
    m.por(segundos + 0.037, impacto(0.142, [618, 1064, 2590], 33, 0.17), -25.5)
    m.tocar("giro.wav", -29.3, 1.3)


def gestos():
    m = Sala(0.43)
    for inicio, dur, volume, pan in [
        (0, 0.173, -14, -0.13),
        (0.087, 0.234, -11, 0.21),
        (0.192, 0.086, -17, 0.19),
    ]:
        q = t(dur)
        relevo = 0.78 + 0.22 * ru(q, [16, 64])
        pano = (
            ru(q, [135, 830]) + 0.28 * ru(q, [740, 2120]) + 0.065 * ru(q, [1570, 3960])
        )
        m.por(inicio, pano * relevo * janela(q, 0.027, dur * 0.64), volume, pan, 0.146)
    m.tocar("tecido.wav", -34.5, 0.82)
    m = Sala(0.565)
    q = t(0.31)
    x = ru(q, [120, 1190]) * 0.57 + ru(q, [1360, 3390]) * 0.14
    m.por(
        0.014,
        x * janela(q, 0.017, 0.247) * (0.8 + 0.23 * ru(q, [29, 73])),
        -19,
        0.16,
        0.22,
    )
    for i, s in enumerate([0.0, 0.022, 0.039]):
        y = impacto(0.204, [174, 311, 571, 1629], 37 + 6 * i, 0.35, [136, 1330])
        m.por(s, y, -10 - 2.1 * i, 0.23, 0.217)
    m.tocar("batente.wav", -31.75, 1.11)
    m = Sala(1.56)
    q = t(1.29)
    dobra = janela(q, 0.113, 0.303)
    friccao = (
        0.41
        + 0.26 * np.sin(13 * q + 0.23)
        + 0.165 * np.sin(25 * q)
        + 0.083 * ru(q, [21, 134])
    )
    papel = (
        ru(q, [316, 1034]) + 0.69 * ru(q, [1373, 2990]) + 0.225 * ru(q, [2431, 5230])
    )
    for pan, env in [(-0.32, 1 - q / 1.29), (0.28, q / 1.29)]:
        m.por(0.035, papel * dobra * friccao * env, -14, pan, 0.106)
    for s, d, db, pan in [
        (0, 0.146, -12, -0.28),
        (0.498, 0.099, -20, 0.044),
        (1.09, 0.23, -18, 0.18),
    ]:
        u = t(d)
        m.por(s, ru(u, [181, 1887]) * janela(u, 0.014, d * 0.76), db, pan, 0.097)
    m.tocar("papel.wav", -35.35, 0.89)


def pisos():
    q = t(0.18)
    m = Sala(0.224)
    prancha = ru(q, [92, 249]) + 0.38 * ru(q, [383, 735])
    m.por(0, prancha * np.exp(-34 * q), -8, wet=0.14)
    m.por(0.005, impacto(0.16, [113, 178, 356, 574], 32, 0.36), -10)
    m.por(0.026, impacto(0.12, [207, 614], 63, 0.98), -19)
    m.tocar("madeira.wav", -31.2, 0.63)

    m = Sala(0.236)
    m.por(0, impacto(0.17, [187, 396, 824], 39, 0.94), -11)
    m.por(0.008, impacto(0.19, [591, 1259, 2372, 3418], 21, 0.29), -18)
    m.por(0.032, impacto(0.13, [369, 934, 1758], 37, 1.24), -18)
    m.tocar("metal.wav", -32.8, 0.8)

    m = Sala(0.207)
    m.por(0, impacto(0.105, [394, 722, 1451], 75, 0.85), -14)
    m.por(0.009, impacto(0.149, [1336, 2031, 3559], 47, 0.84), -19, wet=0.51)
    m.por(0.026, impacto(0.116, [483, 776], 54, 0.5), -21)
    m.tocar("lajota.wav", -35.2, 1.12)

    m = Sala(0.21)
    fibras = ru(q, [220, 1047]) + 0.29 * ru(q, [1721, 4046])
    m.por(0, fibras * janela(q, 0.024, 0.148), -13, wet=0.07)
    m.por(0.004, impacto(0.152, [90, 166], 37, 0.73, (74, 280)), -8, wet=0.06)
    m.tocar("veludo.wav", -33.6, 0.41)

    m = Sala(0.396)
    m.por(0.0, impacto(0.12, [234, 692, 1390], 49, 0.78), -14, -0.18)
    arco = ru(q, [243, 1589]) + 0.27 * ru(q, [2735, 4139])
    m.por(0.025, arco * janela(q, 0.121, 0.052), -21, 0.07, 0.16)
    m.por(0.149, impacto(0.182, [221, 475, 985, 1512], 41, 0.68), -12, 0.14)
    m.por(0.182, impacto(0.19, [128, 304, 501], 27, 1.12), -17)
    m.tocar("trava.wav", -34.0, 0.84)

    m = Sala(0.488)
    m.por(0, impacto(0.115, [406, 876, 2670], 94, 0.89), -12, -0.12)
    m.por(0.022, impacto(0.219, [214, 591, 1721], 37, 0.51), -14, 0.08)
    m.por(0.048, impacto(0.136, [1188, 3107], 62, 0.46), -21, 0.04)
    m.tocar("relogio.wav", -32.7, 1.26)


def foley():
    originais = Path(__file__).parent / "originais"
    y, sr = sf.read(originais / "0166.wav", always_2d=True)
    bota = y.mean(axis=1)
    saltos = [0.399, 0.993, 1.566, 2.824, 4.071]
    for i, centro in enumerate(saltos):
        x = bota[round((centro - 0.042) * sr) : round((centro + 0.339) * sr)]
        x = filtro(ss.resample_poly(x, FS, sr), [64, 6800], "bandpass")
        x *= janela(t(len(x) / FS), 0.006, 0.15)
        x /= max(abs(x))
        m = Sala(0.74)
        pan = (-1) ** i * 0.085
        m.por(0.0, x, -2, pan, 0.325)
        m.por(0.019, filtro(x, 289), 1.0, -0.4 * pan, 0.13)
        m.tocar(f"bota{i}.wav", -26, 1.36, 0.79)
    m = Sala(0.83)
    m.por(0.01, impacto(0.29, [390, 1017, 2600], 65, 0.71), -13, 0.14, 0.33)
    m.por(0.064, impacto(0.35, [223, 1128, 3120], 41, 0.5), -13, 0.14, 0.31)
    m.tocar("lanterna.wav", -26, 1.45)
    m = Sala(2.48)
    for j, n in enumerate([88, 93, 100, 105]):
        m.nota("vibra", j * 0.079, n, 1.72, -18 - 2 * j, -0.46 + 0.3 * j, 0.53)
    m.tocar("brilho.wav", -26, 2.5)

    def trecho(faixa, amostras, inicio, duracao, graves, agudos):
        i = round((inicio - 0.006) * amostras)
        x = ss.resample_poly(faixa[i : i + round(duracao * amostras)], FS, amostras)
        x = filtro(x, [graves, agudos], "bandpass")
        x *= janela(t(len(x) / FS), 0.003, duracao * 0.72)
        return x / forte(x)

    pedra, taxa = sf.read(originais / "0606.wav")
    couro = [16.652, 17.272, 3.432, 4.288, 19.468]
    for nome, impactos in [
        ("passo", [3.06, 9.076, 7.54, 8.28, 5.948]),
        ("corrida", [1.512, 15.828, 2.288, 17.948, 18.948]),
    ]:
        correr = nome == "corrida"
        for i, tempo in enumerate(impactos):
            m = Sala(0.198 if correr else 0.342)
            pan = (-1) ** i * 0.063
            base = trecho(pedra, taxa, tempo, 0.124, 148, 5010)
            sola = trecho(pedra, taxa, couro[i], 0.108, 533, 4160)
            m.por(0, base, -13, pan, 0.303)
            m.por(0.016, filtro(base, 344), -20, 0, 0.068)
            atraso = (0.014 if correr else 0.047) + 0.003 * i
            m.por(atraso, sola, -27 if correr else -23, -pan, 0.141)
            toque = trecho(bota, sr, saltos[i], 0.086, 564, 8430)
            m.por(0.007, toque, -23 if correr else -20, pan, 0.28)
            m.tocar(f"{nome}{i}.wav", -26.5 if correr else -30, 0.96, 0.54)


if __name__ == "__main__":
    etapas = {
        **TEMAS,
        "intro": intro,
        "efeitos": efeitos,
        "desfechos": desfechos,
        "epilogo": epilogo,
        "foley": foley,
        "pisos": pisos,
        "gestos": gestos,
        "mecanismos": mecanismos,
        "gramofone": gramofone,
    }
    parser = argparse.ArgumentParser(
        description="Gera as músicas e os efeitos de Fuga do Museu."
    )
    parser.add_argument("etapas", nargs="+", choices=etapas)
    for etapa in parser.parse_args(sys.argv[1:] or list(etapas)).etapas:
        preparar_gravacao()
        etapas[etapa]()
