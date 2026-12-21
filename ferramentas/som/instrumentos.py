import subprocess
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from urllib.parse import quote

base = Path(__file__).resolve().parent / "estudio" / "instrumentos"
rev = "440300901dfe9275fd84e0b7763af1f8443ae62e"
url = f"https://raw.githubusercontent.com/sgossner/VSCO-2-CE/{rev}/"

instrumentos = {
    "piano": ("Keys/Upright Nr1/UR1_{}_pp_RR1.wav", "C2 G2 C3 G3 C4 G4 C5 G5 C6"),
    "baixo": (
        "Strings/Solo Contrabass/Pizz/BKCtbss_Pizz_{}_v1_rr1.wav",
        "E0 F#0 G0 A#0 C1 D1 E1 F#1 A1",
    ),
    "pizz": (
        "Strings/Violin Section/Pizz/VlnEns_Pizz_{}_v1_rr1.wav",
        "G2 B2 D3 F#3 A3 C4 E4 G4",
    ),
    "spic": (
        "Strings/Cello Section/spic/spic_{}_v1_RR1.wav",
        "C1 E1 G1 B1 D2 F2 A2 C3 E3 G3",
    ),
    "surdo": (
        "Brass/Trumpet/harmonM-sus/Sum_SHTrumpet_harmonM-sus_{}_v1_rr1.wav",
        "A#2 C3 D#3 G#3 A#3 D4 F4",
    ),
    "arco": (
        "Strings/Violin Section/susVib/VlnEns_susVib_{}_v1.wav",
        "G2 B2 D3 F#3 A3 C4 E4 G4",
    ),
    "viola": (
        "Strings/Viola Section/susvib/ViolaEns_susvib_{}_v1_1.wav",
        "C2 E2 G2 B2 D3",
    ),
    "harpa": ("Strings/Harp/KSHarp_{}_mf.wav", "C3 E3 G3 B3 D4 F4 A4 C5 E5 G5"),
    "clarinete": (
        "Woodwinds/Clarinet/susLong/DCClar_susLong_{}_v1_rr1_sum.wav",
        "F2 A#2 D3 F3 A#3 D4 F4",
    ),
    "flauta": (
        "Woodwinds/Flute/susvib/LDFlute_susvib_{}_v1_1.wav",
        "C3 E3 A3 C4 E4 A4",
    ),
    "celo": (
        "Strings/Cello Section/susvib/susvib_{}_v1_1.wav",
        "C1 E1 G1 B1 D2 F2 A2 C3 E3",
    ),
    "trompa": ("Brass/F Horn/sus/MOHorn_sus_{}_v1_1.wav", "D#1 G1 A#1 D2 F2 A2 C3"),
    "tremolo": (
        "Strings/Cello Section/trem/trem_{}_v1_1.wav",
        "D2 F2 A2 C3",
    ),
}


def baixar(item):
    nome, nota = item
    arquivo = base / f"{nome}_{nota}.wav"
    if not arquivo.exists():
        origem = url + quote(instrumentos[nome][0].format(nota))
        tmp = arquivo.with_suffix(".part")
        subprocess.run(
            ["curl", "-fsSL", "--retry", "3", "--max-time", "40", origem, "-o", tmp],
            check=True,
        )
        tmp.replace(arquivo)
    return arquivo


def preparar():
    base.mkdir(exist_ok=True, parents=True)
    itens = [
        (nome, nota)
        for nome, (_, notas) in instrumentos.items()
        for nota in notas.split()
    ]
    with ThreadPoolExecutor(max_workers=7) as grupo:
        return list(grupo.map(baixar, itens))


if __name__ == "__main__":
    print(len(preparar()))
