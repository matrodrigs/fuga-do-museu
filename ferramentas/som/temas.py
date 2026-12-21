import numpy as np
from gravacao import (
    FS,
    TAU,
    Sala,
    fonte,
    forte,
    hz,
    janela,
    ru,
    t,
    tocar_instrumento,
)

ACORDES = {
    "Dm": (38, 45, 53, 57, 62, 64),
    "D6": (38, 45, 53, 57, 59, 64),
    "DmC": (36, 45, 53, 57, 60, 62),
    "DmB": (35, 45, 53, 57, 59, 62),
    "DmF": (41, 45, 53, 57, 60, 62),
    "D7": (38, 45, 54, 57, 60, 64),
    "Dmaj": (38, 45, 54, 57, 61, 64),
    "Cis": (37, 45, 53, 57, 61, 64),
    "Bb": (34, 41, 53, 57, 60, 62),
    "B6": (34, 41, 50, 53, 57, 60),
    "B7": (34, 41, 50, 56, 60, 64),
    "Bbm": (34, 41, 53, 56, 61, 65),
    "Gm": (31, 38, 53, 57, 58, 62),
    "G6": (31, 38, 52, 55, 58, 62),
    "G7": (31, 38, 53, 57, 59, 62),
    "Gmaj": (31, 38, 50, 54, 59, 62),
    "F": (29, 36, 52, 55, 57, 60),
    "FA": (33, 41, 53, 57, 60, 64),
    "F6": (29, 36, 50, 55, 57, 60),
    "F7": (29, 36, 51, 55, 57, 60),
    "C": (36, 43, 52, 55, 59, 62),
    "C7": (36, 43, 52, 55, 58, 62),
    "C9": (36, 43, 50, 53, 58, 62),
    "Am": (33, 40, 52, 55, 60, 64),
    "A7": (33, 40, 52, 55, 58, 61),
    "As": (33, 40, 52, 55, 57, 62),
    "A9": (33, 40, 52, 55, 59, 61),
    "E7": (40, 47, 52, 56, 59, 62),
    "Em": (40, 47, 52, 55, 59, 62),
    "Eø": (40, 46, 50, 55, 58, 64),
    "Eb": (39, 46, 51, 55, 58, 62),
    "Ab": (32, 39, 54, 60, 62, 65),
}

SUSTENTADOS = {
    "clarinete": (0.06, 0.14, -0.13),
    "flauta": (0.08, 0.19, 0.21),
    "surdo": (0.054, 0.12, 0.14),
    "celo": (0.24, 0.31, -0.26),
    "trompa": (0.29, 0.34, -0.36),
    "tremolo": (0.26, 0.24, 0.28),
    "viola": (0.32, 0.36, -0.48),
    "arco": (0.36, 0.4, 0.45),
}


class Pauta(Sala):
    def __init__(self, bpm, tempos, acordes, seed):
        self.pulso = 60 / bpm
        self.tempos = tempos
        self.harmonia = [ACORDES[ch] for ch in acordes.split()]
        super().__init__(self.pulso * tempos * len(self.harmonia), True, seed)

    def voz(self, instrumento, tempo, nota, duracao, db, pan=None, envio=0.32):
        inicio = tempo * self.pulso
        dur = duracao * self.pulso
        if instrumento in SUSTENTADOS:
            ataque, solta, lado = SUSTENTADOS[instrumento]
            ataque = min(ataque, dur * 0.46)
            solta = min(solta, dur * 0.57)
            inicio -= ataque * 0.58
            dur += ataque * 0.58 + solta * 0.38
            x = tocar_instrumento(instrumento, nota)[: round(FS * dur)]
            q = t(len(x) / FS)
            onda = np.sin(2.8 * q + self.r.uniform(-1.5, 1.5))
            x = x * janela(q, ataque, solta) * (1 + 0.115 * onda)
            x *= min(2.2, 0.92 / max(0.04, forte(x)))
            self.por(
                inicio + self.r.normal(0, 0.009),
                x,
                db + self.r.normal(0, 0.49),
                lado if pan is None else pan,
                envio,
            )
        else:
            lado = {"harpa": 0.27, "pizz": 0.34, "spic": -0.25, "vibra": 0.17}.get(instrumento, -0.09)
            if instrumento in ("piano", "harpa", "vibra"):
                dur += 0.23
            self.nota(
                instrumento,
                inicio,
                nota,
                dur,
                db,
                lado if pan is None else pan,
                envio if instrumento != "baixo" else 0.09,
                hum=0.009,
            )

    def frase(self, instrumento, compasso, notas, db, oitava=0, envio=0.36):
        inicio = compasso * self.tempos
        for j, (n, d) in enumerate(notas):
            if n:
                peso = min(d, 1.5) + np.sin(np.pi * j / len(notas)) * 2 - 1.8
                self.voz(instrumento, inicio, n + oitava * 12, d * 0.97, db + peso, envio=envio)
            inicio += d

    def cordas(self, tempo, notas, dur, db):
        for i, n in enumerate(notas):
            self.voz(("celo", "viola", "arco")[i], tempo + 0.052 * i, n, dur, db - i, envio=0.48)

    def cristal(self, tempo, nota, db, pan):
        q = t(3.52)
        ang = TAU * hz(nota) * q + 0.08 * fonte(q, 3.81)
        som = np.sin(ang) + np.sin(ang * 1.0028) * 0.59
        som += (0.18 * np.sin(ang * 2.003) + 0.11 * np.sin(ang * 3.989)) * np.exp(-q * 2.86)
        self.por(tempo * self.pulso, som * np.exp(-q * 1.26) * janela(q, 0.014, 0.74), db, pan, 0.63)

    def pulso_grave(self, tempo, n, db):
        q = t(1.28)
        f = hz(n)
        ang = TAU * (f * q + 0.84 * (1 - np.exp(-q * 59)))
        y = np.sin(ang) + 0.59 * np.sin(1.51 * ang) + 0.34 * np.sin(2.04 * ang)
        y += ru(q, [80, 1380]) * np.exp(-q * 31) * 0.65
        self.por(tempo * self.pulso, y * np.exp(-q * 5.2) * janela(q, 0.004, 0.35), db, 0, 0.31)

    def suspensao(self, fim, dur, db):
        q = t(dur * self.pulso)
        z = ru(q, [560, 5490]) + ru(q, [3500, 10500]) * 0.44
        self.por((fim - dur) * self.pulso, z * janela(q, q[-1] * 0.96, 0.11) ** 2, db, 0.37, 0.51)

    def batida(self, tempo, db, escova=False):
        q = t(0.48 if escova else 0.19)
        som = ru(q, [1900, 8300]) + 0.63 * ru(q, [540, 1940])
        if escova:
            som *= janela(q, 0.31, 0.23) ** 1.6
            inicio = tempo * self.pulso - 0.25
        else:
            som *= np.exp(-q * 26) * janela(q, 0.002, 0.065)
            inicio = tempo * self.pulso
        self.por(inicio + self.r.normal(0, 0.009), som, db, 0.26 if escova else -0.34, 0.21)


def dueto(bpm, tempos, sequencia):
    return Pauta(bpm, tempos, sequencia, 39), Pauta(bpm, tempos, sequencia, 83)


def gravar(nome, sala, alerta, cauda):
    sala.tocar(nome + ".ogg", -21.4, cauda)
    alerta.tocar(nome + "_alerta.ogg", -23.1, cauda * 0.82)


def menu():
    m = Pauta(
        72,
        4,
        "Dm Cis DmC DmB Bb FA Gm A7 Dm G7 C F7 Bb Gm Eø A7 F Am Bb C7 F6 D7 Gm A7 Dm Cis DmC G7 Bb Eø As A7",
        121,
    )
    for i, (r, b, a, c, e, f) in enumerate(m.harmonia):
        s = i * 4
        m.voz("piano", s, r, 3.52, -14 if i % 4 == 0 else -17, -0.28, 0.51)
        m.voz("piano", s + 0.14, b, 3.22, -21, -0.19, 0.47)
        if i in (3, 7, 15, 23, 31):
            for j, n in enumerate([a, c, e, f, c + 12, e + 12, f + 12]):
                m.voz("harpa", s + 1.39 + j * 0.29, n, 1.67, -27 + j * 0.62, -0.5 + j * 0.15, 0.53)
            m.voz("celo", s + 0.01, r, 2.61, -24)
            continue
        for j, n in enumerate([a, c, e, f]):
            off = (0.21, 0.32, 0.48, 0.69) if i < 8 or i >= 26 else (0.51, 1.03, 1.5, 2.02)
            m.voz("piano", s + off[j], n, 2.98 - j * 0.27, -24 + j * 0.61, j * 0.11 - 0.28, 0.42)
        if 3 < i < 28:
            m.cordas(s - 0.07, (r, a, e), 4.06, -29 + (3 if 16 <= i < 26 else 0))
        if 8 <= i < 24:
            m.voz("baixo", s, r, 2.51, -18)
            m.voz("harpa", s + 2.53, f + 12, 1.53, -26, 0.4, 0.53)
            m.voz("harpa", s + 3.03, c + 12, 1.26, -28, 0.25, 0.52)
        if i in (9, 11, 13, 17, 19, 21, 25, 27):
            m.voz("pizz", s + 3.49, c, 0.5, -24)
    tema = [(0, 0.5), (69, 1), (74, 0.5), (77, 1.51), (76, 2.15), (0, 0.34), (73, 0.53), (69, 1.29)]
    m.frase("piano", 0, tema, -14, envio=0.49)
    m.frase("vibra", 0, tema[:4], -25, envio=0.61)
    m.frase("piano", 2, [(0, 0.44), (69, 1.03), (74, 0.5), (81, 1.59), (79, 0.48), (77, 1.06), (74, 1.79)], -15)
    m.frase("clarinete", 4, [(0, 0.52), (65, 0.5), (69, 1), (72, 0.5), (74, 2.64), (72, 0.27), (69, 1.76)], -19)
    m.frase("piano", 6, [(0, 0.47), (67, 0.97), (69, 0.58), (70, 1.9), (69, 0.76), (64, 0.49), (61, 1.69)], -14)
    m.frase("clarinete", 8, tema, -19)
    m.frase(
        "clarinete",
        10,
        [(0, 0.52), (67, 1), (71, 0.5), (76, 1.46), (74, 1), (72, 0.53), (69, 1.44), (67, 0.5)],
        -19,
    )
    m.frase(
        "piano",
        12,
        [(74, 1.44), (77, 0.54), (81, 1.03), (79, 0.47), (77, 0.5), (74, 1.65), (70, 0.5), (69, 1.14)],
        -15,
    )
    m.frase(
        "clarinete", 14, [(0, 0.5), (67, 1.02), (70, 0.5), (74, 2), (73, 1.43), (70, 0.57), (69, 0.91)], -19
    )
    m.suspensao(64, 2.52, -36)
    m.frase(
        "arco",
        16,
        [(69, 3.01), (72, 0.99), (76, 2.63), (74, 1.37), (72, 3), (77, 1), (76, 2.05), (74, 1.45)],
        -22,
    )
    m.frase("piano", 16, [(0, 1.5), (60, 0.5), (65, 0.53), (69, 1), (72, 1.54), (71, 0.5), (69, 1.45)], -15)
    m.frase(
        "piano",
        18,
        [(0, 0.5), (65, 1), (70, 0.5), (74, 1.52), (77, 0.48), (76, 1.54), (74, 0.49), (72, 1.22)],
        -16,
    )
    m.frase(
        "flauta",
        20,
        [
            (72, 1.54),
            (74, 0.5),
            (77, 1.5),
            (76, 1.02),
            (74, 0.52),
            (72, 1.48),
            (69, 0.53),
            (70, 1.5),
            (69, 0.51),
            (67, 1.02),
            (65, 0.51),
            (64, 1.42),
            (61, 1.56),
        ],
        -21,
    )
    m.frase(
        "celo", 20, [(45, 3.26), (48, 0.74), (50, 2.93), (54, 1.07), (55, 3.63), (52, 0.58), (49, 2.16)], -20
    )
    m.suspensao(96, 3.08, -34)
    m.frase("piano", 24, tema, -14)
    m.frase("flauta", 24, tema, -23)
    m.frase(
        "piano",
        26,
        [(0, 0.52), (69, 1), (74, 0.5), (81, 1.48), (79, 0.56), (77, 1.58), (76, 0.49), (74, 1.73)],
        -15,
    )
    m.frase(
        "piano",
        28,
        [(0, 0.51), (77, 1), (76, 0.5), (74, 1.48), (72, 0.49), (70, 1.43), (67, 0.59), (64, 1.64)],
        -16,
    )
    m.frase(
        "vibra", 30, [(0, 0.48), (62, 1.02), (64, 0.55), (69, 2.04), (67, 1.32), (61, 1.38)], -20, envio=0.59
    )
    m.tocar("menu.ogg", -21.1, 3.8)


def galeria():
    m, v = dueto(
        90, 4, "D6 DmC Bb A7 Gm C7 F A7 D6 G7 Gm C7 F Eø As A7 Bb B7 FA D7 Gm C9 F6 E7 Am Ab G6 B7 DmF Eø A7 A7"
    )
    for i, (r, b, a, c, e, f) in enumerate(m.harmonia):
        s = i * 4
        proxima = m.harmonia[(i + 1) % 32][0]
        m.voz("baixo", s, r, 1.41, -13.8)
        if i % 4 != 3:
            m.pulso_grave(s, r, -26)
            m.pulso_grave(s + 2.02, r, -31)
        if i % 4 != 3:
            m.voz("baixo", s + 2.03, b, 0.93, -16)
        if i % 4 in (1, 3) or 12 <= i < 23:
            m.voz("baixo", s + 3.61, proxima + (1 if r >= proxima else -1), 0.36, -19)
        if i % 4 in (0, 2):
            m.voz("pizz", s + 1.6, e, 0.42, -24)
            m.voz("pizz", s + 3.02, c, 0.36, -26)
        if i not in (7, 15, 23, 31):
            for j in (1.01, 3.03):
                m.batida(s + j, -45 if j < 2 else -47, True)
            for j in [0, 1, 1.62, 2, 3, 3.62] if i % 4 else [1, 2.61, 3]:
                m.batida(s + j, -38 if j % 2 == 1 else -42)
        m.acorde(
            (s + (0.61, 0.06, 0.11, 0.58)[i % 4]) * m.pulso,
            (a, c, e, f),
            0.56 if i % 2 else 1.14,
            -25,
            roll=0.017,
        )
        if i % 4 != 0:
            m.acorde((s + (2.6 if i % 2 else 2)) * m.pulso, (c, e, f), 0.39, -26)
        if 15 < i < 24:
            m.cordas(s, (b, c, f), 3.71, -32)
        for j, n in enumerate([r + 12, c, a, b + 12, r + 12, e, a, c]):
            if j not in (2, 5) or i % 4 >= 2:
                off = (j // 2) + 0.61 * (j % 2)
                v.voz("spic", s + off - 0.045, n, 0.41, -19 if j % 2 == 0 else -22)
                if j in ((1, 3, 4, 7) if i % 2 else (1, 2, 5)):
                    v.voz("pizz", s + off, n + 12, 0.28, -24, 0.46)
        v.pulso_grave(s, r, -19)
        v.pulso_grave(s + 2.03, r, -22)
        if i % 4 == 3:
            v.suspensao(s + 4, 1.94, -39)
            v.voz("tremolo", s + 1.56, e, 2.44, -26)
        else:
            v.voz("viola", s + 1.32, e, 2.51, -27)
    tema = [
        (0, 0.6),
        (57, 0.39),
        (62, 0.61),
        (65, 0.4),
        (0, 0.54),
        (64, 0.45),
        (62, 1.58),
        (60, 0.43),
        (0, 0.63),
        (57, 0.79),
    ]
    m.frase("piano", 0, tema, -15, 1)
    m.frase("vibra", 0, tema, -22, 1)
    m.frase(
        "pizz",
        2,
        [
            (0, 0.6),
            (69, 0.4),
            (70, 0.61),
            (74, 0.39),
            (0, 0.64),
            (77, 0.36),
            (76, 0.64),
            (0, 0.36),
            (73, 1),
            (70, 0.65),
            (69, 0.36),
        ],
        -19,
    )
    m.frase(
        "surdo",
        4,
        [
            (0, 0.58),
            (62, 0.39),
            (65, 0.62),
            (67, 0.41),
            (69, 1.54),
            (70, 1.39),
            (0, 0.67),
            (67, 0.41),
            (64, 1.08),
        ],
        -22,
    )
    m.frase(
        "vibra",
        6,
        [
            (0, 0.57),
            (69, 0.42),
            (72, 1.54),
            (76, 0.48),
            (74, 0.61),
            (72, 0.38),
            (0, 0.6),
            (70, 0.4),
            (69, 1.56),
        ],
        -18,
    )
    m.frase("clarinete", 8, tema, -20)
    m.frase(
        "clarinete",
        10,
        [
            (0, 0.6),
            (58, 0.4),
            (62, 0.6),
            (65, 1.4),
            (64, 0.56),
            (62, 0.44),
            (60, 1.03),
            (0, 0.55),
            (58, 0.42),
            (55, 1),
        ],
        -20,
    )
    m.frase(
        "piano",
        12,
        [
            (69, 0.62),
            (72, 0.38),
            (0, 0.59),
            (76, 0.4),
            (77, 1.63),
            (76, 0.38),
            (74, 0.58),
            (70, 0.4),
            (0, 0.62),
            (67, 0.42),
            (64, 1.46),
        ],
        -14,
    )
    m.frase(
        "surdo",
        14,
        [
            (0, 1.58),
            (64, 0.42),
            (67, 0.6),
            (69, 1.44),
            (0, 0.56),
            (70, 0.4),
            (69, 0.58),
            (67, 0.44),
            (61, 1.07),
        ],
        -22,
    )
    m.frase("vibra", 16, [(77, 1.5), (74, 0.5), (0, 0.57), (72, 0.43), (69, 1.52), (68, 0.52), (65, 1.67)], -18)
    m.frase(
        "piano",
        18,
        [
            (0, 0.62),
            (69, 0.38),
            (72, 0.61),
            (76, 1.4),
            (74, 0.6),
            (72, 0.4),
            (0, 0.59),
            (69, 0.44),
            (66, 0.57),
            (62, 1.39),
        ],
        -15,
    )
    m.frase(
        "clarinete",
        20,
        [(62, 1), (65, 0.61), (67, 1.49), (69, 0.52), (70, 1.36), (67, 1.56), (65, 0.48), (62, 1.13)],
        -19,
    )
    m.frase(
        "surdo",
        22,
        [(0, 0.57), (60, 0.42), (62, 0.62), (65, 1.4), (67, 0.62), (69, 0.42), (68, 1), (0, 0.6), (64, 1.21)],
        -22,
    )
    m.frase(
        "piano",
        24,
        [
            (0, 0.6),
            (64, 0.39),
            (69, 0.61),
            (72, 0.4),
            (0, 0.54),
            (71, 0.45),
            (69, 1.58),
            (66, 0.43),
            (0, 0.63),
            (65, 0.79),
        ],
        -14,
    )
    m.frase(
        "vibra",
        26,
        [
            (0, 0.61),
            (62, 0.41),
            (67, 0.59),
            (70, 0.39),
            (69, 1.42),
            (67, 0.58),
            (68, 1.62),
            (65, 0.41),
            (62, 1.14),
        ],
        -19,
    )
    m.frase("clarinete", 28, tema, -19)
    m.frase(
        "piano",
        30,
        [
            (0, 0.59),
            (64, 0.41),
            (67, 0.6),
            (70, 0.4),
            (73, 0.95),
            (76, 0.6),
            (77, 0.4),
            (76, 0.63),
            (73, 0.41),
            (70, 0.57),
            (69, 0.42),
        ],
        -15,
    )
    gravar("galeria", m, v, 2.21)


def jardim():
    m, v = dueto(
        148,
        6,
        "F6 C Dm FA Bb FA Gm C7 "
        "F Am Bb G7 Gm DmC Bb A7 "
        "Dm G7 C F Bb Gm As A9 "
        "Dmaj Gmaj Em A9 Dm DmC Bb C9 "
        "F6 C Bb C7",
    )
    for i, (r, b, a, c, e, f) in enumerate(m.harmonia):
        s = i * 6
        m.voz("celo", s, r, 5.97, -22, envio=0.52)
        notas = (b, a, c, e, f, c + 12, f, e) if i % 2 == 0 else (b, c, e, f, e, c, a, b)
        for j, off in enumerate((0, 0.96, 1.93, 3, 3.49, 4.02, 4.51, 5.02)):
            if j in (4, 6) and i % 4 != 3 or 16 <= i < 24 and j in (2, 4, 5, 6):
                continue
            m.voz("harpa", s + off, notas[j], 2.65, -19.6 - j * 0.58, -0.48 + j * 0.1, 0.48)
        if i % 4 in (1, 3):
            m.voz("vibra", s + 3.06, e + 12, 1.78, -30, 0.43, 0.64)
        if i % 4 == 2 or 15 < i < 32:
            m.voz("viola", s, a, 6, -27)
            m.voz("arco", s, f, 5.9, -29, envio=0.54)
        if 7 < i < 16 or 23 < i < 32:
            m.voz("pizz", s, r + 24, 1.25, -25, -0.33)
            m.voz("pizz", s + 3, b + 24, 0.81, -27, 0.31)
        if i in (7, 15, 23, 27, 35):
            m.suspensao(s + 6, 3.51, -42)
        v.voz("baixo", s, r, 2.43, -16)
        v.voz("baixo", s + 3, b, 1.97, -19)
        for j, n in enumerate((r + 12, a, c, b + 12, e, c)):
            v.voz("spic", s + j - 0.069, n, 0.68, -19 if j % 3 == 0 else -24)
            if j in (1, 4) or i % 4 == 3:
                v.voz("pizz", s + j + 0.48, n + 12, 0.69, -26)
        v.voz("arco", s + 1.47, e + 12 if i % 4 == 2 else c + 12, 4.33, -28, envio=0.52)
        if i % 4 == 3:
            v.suspensao(s + 6, 4.3, -38)
    m.frase("flauta", 0, [(0, 1), (69, 2), (74, 1), (77, 2.55), (76, 2.42), (72, 1.94)], -20, envio=0.55)
    flor = [(0, 0.91), (69, 1.56), (72, 0.53), (74, 2.97), (72, 2.52), (69, 0.54), (65, 2.1)]
    m.frase("piano", 2, flor, -16)
    m.frase("flauta", 4, [(0, 1), (65, 1.93), (69, 1.08), (70, 0.99), (72, 1.04), (76, 2.91), (72, 1.88)], -21)
    m.frase("clarinete", 6, [(62, 3.02), (65, 1.92), (67, 1.07), (70, 2.97), (67, 1.51), (64, 0.49)], -21)
    m.frase("flauta", 8, [(0, 1), (69, 2), (72, 1), (77, 2.83), (76, 2.14), (72, 2.06)], -20)
    m.frase("piano", 10, [(0, 0.94), (77, 2.01), (81, 1.51), (82, 0.5), (81, 1.08), (79, 2), (74, 3.27)], -16)
    m.frase("clarinete", 12, flor, -20, -1)
    m.frase("flauta", 14, [(74, 2.1), (72, 0.9), (69, 1.6), (70, 0.51), (72, 0.93), (73, 2.98), (69, 1.6)], -20)
    m.frase("celo", 16, [(57, 2.13), (62, 0.98), (65, 3.37), (64, 2.63), (62, 2.09)], -19, envio=0.51)
    m.frase("piano", 18, [(0, 1), (67, 1), (71, 1), (74, 2.01), (79, 1.03), (76, 2.92), (72, 2.6)], -15)
    m.frase(
        "flauta",
        20,
        [
            (0, 2),
            (74, 1),
            (77, 2),
            (81, 1),
            (82, 2.1),
            (81, 0.9),
            (79, 1.94),
            (77, 0.92),
            (76, 3.13),
            (74, 2.91),
            (73, 4.17),
        ],
        -22,
        envio=0.6,
    )
    m.frase("clarinete", 24, [(57, 2), (62, 1), (66, 3.5), (67, 2.5), (62, 2)], -19)
    m.frase("piano", 26, [(0, 1), (67, 2), (71, 1.1), (74, 1.9), (76, 1.95), (73, 1.11), (69, 2.08)], -15)
    m.frase("flauta", 28, flor, -19)
    m.frase("clarinete", 30, [(0, 1), (58, 2), (62, 1), (65, 2.11), (67, 2.96), (65, 1.4), (62, 0.61)], -20)
    m.frase("piano", 32, [(0, 1), (69, 2), (74, 1), (77, 2.57), (76, 2.44), (72, 1.97)], -14, envio=0.49)
    m.frase(
        "vibra", 34, [(0, 2), (69, 1), (70, 1.98), (74, 1), (72, 2.49), (67, 0.53), (64, 2)], -21, envio=0.54
    )
    gravar("jardim", m, v, 3.68)


def salao():
    m, v = dueto(
        111,
        3,
        "Dm A7 Dm D7 Gm DmF Eø A7 "
        "Dm Cis DmC DmB Bb B7 As A7 "
        "F Am D7 D7 Gm C7 F C7 "
        "F FA B6 Bbm F6 E7 As A7 "
        "Dm A7 Dm D7 Gm DmF Eø A7 "
        "Bb G6 DmF Ab Gm Eø As A7",
    )
    for i, (r, b, a, c, e, f) in enumerate(m.harmonia):
        s = i * 3
        m.voz("baixo", s, r if i % 4 != 3 else b, 1.59, -14.5)
        m.voz("piano", s, r + 12, 1.76, -22, -0.24)
        if i % 8 != 7:
            for j in (1.042, 1.995):
                m.acorde(
                    (s + j) * m.pulso,
                    (a, c, e),
                    0.216 if j > 1.5 else 0.31,
                    -24 - j,
                    "pizz" if 16 <= i < 24 or i % 8 == 4 else "piano",
                    roll=0.012,
                )
            if i % 4 == 1:
                m.voz("pizz", s + 2.48, f + 12, 0.37, -25)
        else:
            m.acorde((s + 0.16) * m.pulso, (a, c, e, f), 0.77, -24, roll=0.062)
        if 8 <= i < 16 or 24 <= i < 40:
            m.voz("viola", s - 0.06, c, 3.06, -30)
            m.voz("celo", s, r, 3.06, -25)
        if i in (15, 31, 39, 47):
            m.suspensao(s + 3, 3.7, -40)
        v.voz("spic", s - 0.063, r + 12, 0.78, -16)
        v.voz("spic", s + 1.47, b + 12, 0.63, -21)
        v.voz("tremolo", s, c, 2.93, -27)
        if i % 4 in (2, 3):
            v.voz("arco", s, f + 12, 2.84, -28)
        for j, n in enumerate((e, c, a, b)):
            if j != 1 or i % 2:
                v.voz("pizz", s + 1 + j * 0.495, n + 12, 0.46, -22 if j % 2 == 0 else -26)
        if i % 2 == 0:
            v.pulso_grave(s, r, -17)
        if i % 8 == 7:
            v.suspensao(s + 3, 1.95, -39)
    tema = [
        (0, 0.5),
        (69, 0.51),
        (74, 1.47),
        (77, 0.53),
        (76, 1.47),
        (73, 0.51),
        (69, 0.94),
        (65, 0.5),
        (69, 0.51),
        (74, 1.5),
        (72, 0.49),
        (69, 1.44),
        (66, 0.56),
        (62, 0.94),
    ]
    resposta = [
        (67, 1.58),
        (69, 0.42),
        (70, 0.5),
        (74, 0.53),
        (72, 1.48),
        (69, 0.52),
        (65, 0.94),
        (64, 0.51),
        (67, 0.49),
        (70, 0.49),
        (74, 0.52),
        (76, 1.04),
        (73, 1.66),
    ]
    m.frase("piano", 0, tema, -14.5)
    m.frase("clarinete", 4, resposta, -19, -1)
    m.frase(
        "clarinete",
        8,
        [
            (57, 0.48),
            (62, 0.52),
            (65, 2.5),
            (64, 0.5),
            (61, 2.46),
            (60, 0.5),
            (57, 1.49),
            (53, 0.56),
            (55, 1.44),
            (59, 0.54),
            (62, 1.39),
        ],
        -18,
    )
    m.frase(
        "piano",
        12,
        [
            (65, 0.47),
            (70, 0.54),
            (74, 1.41),
            (77, 0.57),
            (80, 1.44),
            (77, 0.54),
            (74, 0.98),
            (69, 1.52),
            (67, 0.52),
            (64, 1.01),
            (61, 1.44),
        ],
        -14,
    )
    m.frase("arco", 16, [(69, 2.01), (72, 1.04), (76, 2), (72, 0.97), (69, 2.98), (66, 2.41)], -22)
    m.frase(
        "flauta",
        20,
        [(70, 1.47), (74, 0.53), (79, 0.98), (77, 1.42), (76, 0.56), (74, 1.03), (72, 2.94), (67, 1.93)],
        -20,
    )
    m.frase(
        "piano",
        24,
        [
            (0, 0.53),
            (72, 0.5),
            (77, 1.48),
            (76, 0.47),
            (72, 1.52),
            (69, 0.53),
            (65, 0.97),
            (70, 1.51),
            (74, 0.51),
            (77, 0.98),
            (80, 1.47),
            (77, 0.53),
            (73, 0.86),
        ],
        -15,
    )
    m.frase(
        "clarinete",
        28,
        [
            (72, 1),
            (69, 0.51),
            (67, 0.5),
            (65, 1.04),
            (64, 1.45),
            (68, 0.51),
            (71, 1.03),
            (69, 1.47),
            (67, 0.5),
            (64, 0.98),
            (61, 1.52),
        ],
        -20,
    )
    m.frase("piano", 32, tema, -15.5)
    m.frase("flauta", 32, tema, -23)
    m.frase("piano", 36, resposta, -15.5)
    m.frase(
        "clarinete",
        40,
        [
            (62, 1.5),
            (60, 0.51),
            (58, 1),
            (55, 1.94),
            (52, 1.07),
            (53, 0.5),
            (57, 0.51),
            (62, 1.5),
            (65, 0.51),
            (66, 1.4),
            (65, 0.53),
            (60, 0.98),
        ],
        -19,
    )
    m.frase(
        "piano",
        44,
        [
            (70, 1.53),
            (69, 0.47),
            (67, 0.49),
            (65, 0.51),
            (64, 0.5),
            (67, 0.51),
            (70, 1.02),
            (74, 0.94),
            (76, 1.49),
            (74, 0.51),
            (69, 0.95),
            (73, 1.78),
        ],
        -14.5,
    )
    gravar("salao", m, v, 2.68)


def observatorio():
    m, v = dueto(
        108,
        5,
        "Dm DmC Bb Gm Dm DmB Bb As "
        "F C Gm Bb Am G7 Gm A7 "
        "Dmaj Dmaj Gmaj Em Dmaj Gmaj Bb As "
        "Dm DmC DmB Bb G6 FA Eø A9",
    )
    for i, (r, b, a, c, e, f) in enumerate(m.harmonia):
        s = 5 * i
        m.voz("celo", s, r, 5.11, -24, envio=0.61)
        m.voz("piano", s, r, 3.53, -21, envio=0.54)
        if i % 4 != 3:
            m.voz("viola", s, c, 5.08, -29, envio=0.56)
        if 8 <= i < 24:
            m.voz("arco", s, f, 4.96, -30, envio=0.49)
        for j, n in enumerate((b, a, c, e, f, c, b, a, c, e)):
            if j in (1, 4, 7, 9) and (i % 4 != 2 or i >= 28):
                continue
            pan = 0.39 * np.sin(TAU * (j * 0.05 + i * 0.5))
            m.voz("piano" if i % 8 < 4 else "harpa", s + j * 0.5, n, 1.89, -22 - j % 3 * 2.3, pan, 0.53)
        if i % 2 == 0:
            for j, n in enumerate((c, e, f)):
                m.cristal(s + j * 0.99, n + 12, -28 - j * 2, -0.52 + j * 0.51)
                m.cristal(s + j * 0.99 + 1.49, n + 12, -41 - j, 0.45 - j * 0.4)
        else:
            m.cristal(s + 3.49, f + 12, -32, 0.37)
        if i % 8 == 7:
            m.suspensao(s + 5, 3.29, -38)
        v.pulso_grave(s, r, -15)
        v.pulso_grave(s + 3, r, -16)
        v.voz("tremolo", s, a, 4.94, -25)
        for j, n in enumerate((r + 12, a, c, b + 12, c, a, r + 12, b + 12, e, c)):
            if j not in (1, 5, 9) or i % 4 == 3:
                v.voz("spic", s + 0.5 * j - 0.05, n, 0.52, -17 if j in (0, 6) else -23)
            if j in (2, 5, 7, 9):
                v.voz("pizz", s + 0.5 * j, n + 12, 0.45, -23, 0.45)
        if i % 4 in (2, 3):
            v.voz("trompa", s + 1, b + 12, 3.83, -23, envio=0.58)
        if i % 4 == 3:
            v.suspensao(s + 5, 2.84, -38)
    luneta = [(0, 0.97), (69, 1.51), (74, 0.53), (77, 2.48), (76, 1.53), (72, 1.02), (69, 1.4)]
    m.frase("vibra", 0, luneta, -18, envio=0.63)
    m.frase("trompa", 2, [(53, 2.91), (57, 2.03), (58, 3.06), (55, 1.48)], -22, envio=0.54)
    m.frase(
        "piano",
        4,
        [(0, 1), (69, 1.5), (74, 0.5), (81, 2.52), (79, 1.49), (77, 0.52), (74, 1.89)],
        -15,
        envio=0.55,
    )
    m.frase("flauta", 6, [(69, 2.02), (72, 0.98), (74, 3.06), (76, 2.04), (69, 1.24)], -22, envio=0.67)
    m.frase(
        "celo",
        8,
        [
            (53, 3.01),
            (57, 1.93),
            (55, 3.03),
            (52, 1.54),
            (50, 2.04),
            (53, 1.48),
            (55, 1.96),
            (57, 2.48),
            (53, 1.66),
        ],
        -20,
    )
    m.frase("vibra", 12, [(0, 1), (64, 0.96), (69, 1.02), (72, 2.49), (71, 2.51), (67, 2.04)], -19, envio=0.6)
    m.frase("piano", 14, [(0, 1), (62, 1.52), (67, 0.53), (70, 2.5), (69, 1.46), (67, 0.49), (61, 1.72)], -15)
    m.frase(
        "arco",
        16,
        [(69, 3), (74, 2), (78, 3.52), (76, 1.5), (74, 3.96), (71, 1.05), (67, 3.84)],
        -23,
        envio=0.6,
    )
    m.frase("vibra", 18, [(0, 1.51), (71, 1.47), (74, 1.49), (78, 1.54), (76, 2.05), (71, 1.44)], -19)
    m.frase(
        "trompa",
        20,
        [
            (54, 2.47),
            (57, 0.57),
            (62, 1.94),
            (59, 3.02),
            (55, 1.52),
            (53, 2.01),
            (57, 1.05),
            (58, 2.37),
            (57, 1.57),
            (52, 2.39),
        ],
        -21,
        envio=0.61,
    )
    m.frase("piano", 24, luneta, -15, envio=0.53)
    m.frase("arco", 24, luneta, -25, envio=0.6)
    m.frase("flauta", 26, [(74, 2.48), (77, 0.53), (81, 2.47), (77, 1.54), (74, 2.02)], -21, envio=0.62)
    m.frase("piano", 28, [(0, 1.01), (67, 1.5), (70, 0.53), (74, 2.43), (72, 1.55), (69, 2.54)], -16)
    m.frase("vibra", 30, [(0, 0.99), (64, 1.49), (67, 0.5), (70, 2.1), (69, 2.89), (64, 1.28)], -19, envio=0.55)
    gravar("observatorio", m, v, 4.74)


def cupula():
    m, v = dueto(
        112,
        4,
        "Dm DmC Bb A7 Dm Cis DmC DmB "
        "Bb Gm FA A7 Dm C Bb As "
        "Gm DmF Eb A7 Gm DmF Eø A7 "
        "Dmaj Dmaj Gmaj A9 Dm DmC Bb C7 "
        "F C Dm D7 Gm DmF Eø A7 "
        "Dm Cis DmC DmB Bb Gm As A7",
    )
    for i, (r, b, a, c, e, f) in enumerate(m.harmonia):
        s = i * 4
        piano = 24 <= i < 32
        m.voz("celo", s, r, 4.14, -22, envio=0.44)
        if i < 16 or i >= 32:
            m.voz("piano", s, r, 3.62, -17, -0.16, 0.41)
            m.voz("piano", s + 0.06, b, 2.89, -24, -0.22, 0.36)
            m.pulso_grave(s, r, -21 if i % 4 == 0 else -25)
        if piano or i < 8:
            for j, n in enumerate((b, a, c, e, f, c)):
                m.voz("harpa", s + j * 0.5, n, 2.04, -24 + j % 3, -0.54 + j * 0.18, 0.42)
            m.cristal(s + 3, e + 12, -33, 0.4)
        else:
            for j, n in enumerate((a, c, e)):
                m.voz("pizz", s + (0.01, 1.5, 3)[j], n, 0.61, -24, -0.08 + j * 0.24)
        if 8 <= i < 24 or 30 <= i < 44:
            m.voz("viola", s, a, 4.08, -25)
            m.voz("arco", s, f, 4.08, -28)
        if i in (7, 15, 23, 31, 39, 43, 47):
            m.suspensao(s + 4, 2.87, -36)
        for j, n in enumerate((r + 12, a, c, b + 12, c, e, r + 12, a)):
            if i % 4 == 3 or j not in (2, 5):
                v.voz("spic", s + 0.5 * j - 0.07, n, 0.63, -16.5 if j in (0, 3, 6) else -21)
            if j in (1, 4, 7) or i % 4 == 2:
                v.voz("pizz", s + 0.5 * j, n + 12, 0.48, -24, 0.46)
        v.voz("tremolo", s + 0.15, c, 3.81, -23)
        v.voz("arco", s + 1.4, e + 12, 2.49, -26 if i % 4 > 1 else -31)
        for j, off in enumerate((0, 1.5, 3)):
            v.pulso_grave(s + off, r, -14 - j * 2)
        if i % 4 == 3:
            v.suspensao(s + 4, 1.93, -36)
        if i % 8 in (2, 3, 6, 7):
            v.voz("trompa", s, b, 1.48, -22)
            v.voz("trompa", s + 1.52, a, 2.42, -22)
    tema = [(0, 0.49), (57, 1.02), (62, 0.5), (65, 2.49), (64, 1.47), (60, 0.55), (57, 1.12)]
    queda = [(53, 1.53), (57, 0.5), (62, 2.44), (61, 1.49), (58, 0.51), (57, 1.1)]
    m.frase("trompa", 0, tema, -19, envio=0.53)
    m.frase("piano", 0, tema, -17, 1)
    m.frase("celo", 2, queda, -18.5)
    m.frase(
        "arco",
        4,
        [(69, 3.03), (74, 0.98), (77, 2.47), (76, 1.47), (74, 3.09), (72, 0.95), (71, 2.99)],
        -21,
        envio=0.52,
    )
    m.frase(
        "piano",
        6,
        [(0, 0.5), (65, 1), (69, 0.51), (74, 1.45), (72, 0.54), (71, 1.5), (69, 0.5), (65, 1.45)],
        -14,
    )
    m.frase(
        "flauta",
        8,
        [
            (0, 0.5),
            (69, 1.04),
            (70, 0.49),
            (74, 2.37),
            (77, 1.1),
            (79, 0.47),
            (82, 1.59),
            (81, 2.45),
            (77, 0.54),
            (72, 1.02),
            (73, 1.51),
            (70, 0.52),
            (69, 1.18),
        ],
        -21,
    )
    m.frase("celo", 12, tema, -19)
    m.frase(
        "piano",
        14,
        [(0, 0.51), (65, 0.96), (70, 0.54), (74, 1.46), (72, 0.51), (69, 1.52), (67, 0.54), (64, 1.48)],
        -14,
    )
    m.frase(
        "trompa",
        16,
        [
            (50, 1.5),
            (55, 0.5),
            (58, 2.55),
            (57, 1.46),
            (53, 1.76),
            (51, 1.53),
            (55, 0.48),
            (58, 2.01),
            (61, 2.94),
        ],
        -19,
    )
    m.frase(
        "piano",
        16,
        [
            (0, 2.5),
            (74, 0.5),
            (77, 0.5),
            (79, 0.49),
            (81, 2.98),
            (0, 1.51),
            (70, 1.01),
            (74, 0.52),
            (79, 1.47),
            (76, 0.51),
            (73, 1.55),
        ],
        -15,
    )
    m.frase(
        "arco",
        20,
        [(67, 1.49), (70, 0.55), (74, 2.44), (72, 1.52), (69, 1.95), (67, 2.92), (70, 0.98), (69, 2.77)],
        -22,
    )
    m.frase(
        "vibra", 22, [(0, 0.56), (64, 0.94), (67, 0.51), (70, 2.04), (69, 1.46), (67, 0.56), (61, 1.29)], -18
    )
    m.frase(
        "piano",
        24,
        [
            (0, 0.49),
            (69, 1),
            (74, 0.5),
            (78, 2.49),
            (76, 1.47),
            (74, 1.53),
            (71, 1.52),
            (74, 0.51),
            (79, 1.47),
            (78, 0.53),
            (76, 1.53),
            (73, 0.51),
            (69, 1.42),
        ],
        -14,
        envio=0.58,
    )
    m.frase("flauta", 28, tema, -19, 1)
    m.frase(
        "piano", 30, [(65, 1.48), (69, 0.48), (74, 1.5), (77, 0.54), (76, 1.5), (74, 0.55), (72, 1.28)], -15
    )
    m.frase(
        "arco",
        32,
        [(69, 2.93), (72, 1.1), (76, 2.5), (74, 1.5), (77, 2.99), (81, 1.03), (78, 2.74)],
        -21,
        envio=0.55,
    )
    m.frase(
        "trompa", 32, [(41, 2.94), (45, 1.02), (48, 2.91), (52, 1.21), (50, 2.9), (53, 1.04), (54, 2.77)], -21
    )
    m.frase(
        "piano",
        36,
        [
            (0, 0.47),
            (70, 1.01),
            (74, 0.5),
            (79, 1.58),
            (77, 0.46),
            (76, 1.47),
            (72, 0.58),
            (69, 1.48),
            (70, 1.43),
            (74, 0.51),
            (76, 2.44),
            (73, 1.45),
            (69, 1.65),
        ],
        -14,
    )
    m.frase("trompa", 40, tema, -20)
    m.frase("piano", 40, tema, -15, 1)
    m.frase("arco", 42, [(77, 2.54), (76, 0.46), (74, 2.45), (72, 0.52), (71, 1.48)], -21)
    m.frase("clarinete", 44, [(65, 1.5), (64, 0.52), (62, 2.21), (58, 1.3), (57, 0.5), (55, 1.46)], -19)
    m.frase("piano", 46, [(0, 0.5), (64, 1), (67, 0.5), (69, 2.47), (70, 1.01), (67, 0.51), (61, 1.37)], -15)
    gravar("cupula", m, v, 3.71)


TEMAS = {
    "menu": menu,
    "galeria": galeria,
    "jardim": jardim,
    "salao": salao,
    "observatorio": observatorio,
    "cupula": cupula,
}
