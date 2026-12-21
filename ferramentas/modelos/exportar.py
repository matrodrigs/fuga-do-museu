import base64
import json
import subprocess
import sys
import tempfile
from pathlib import Path

import bpy
import numpy as np
from mathutils import Matrix

EIXOS = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))
AMOSTRAS = 96
ACOES = {"espera", "alerta", "andar", "correr"}


def movimentos(rig):
    ossos = rig.pose.bones

    def ponto(nome):
        return EIXOS.transposed() @ ossos[nome].head

    def giro(nome):
        osso = ossos[nome]
        repouso = osso.bone.matrix_local.to_3x3()
        pose = osso.matrix.to_3x3().normalized()
        return EIXOS.transposed() @ pose @ repouso.transposed() @ EIXOS

    coluna = giro("Coluna")
    quadro = [
        ponto("Quadril"),
        giro("Quadril").to_euler("ZXY"),
        coluna.to_euler("ZXY"),
        giro("Cabeca").to_euler("ZXY"),
    ]
    for lado in (".L", ".R"):
        ombro = ponto("Braco" + lado) - ponto("Coluna")
        braco = giro("Braco" + lado)
        cotovelo = giro("Antebraco" + lado)
        mao = giro("Mao" + lado)
        pe = giro("Pe" + lado)
        angulo = pe.to_euler("ZXY")
        ponta = pe.transposed() @ giro("Ponta" + lado)
        quadro.extend(
            [
                coluna.transposed() @ ombro,
                (coluna.transposed() @ braco).to_euler("ZXY"),
                (braco.transposed() @ cotovelo).to_euler("ZYX"),
                (cotovelo.transposed() @ mao).to_euler("ZXY"),
                ponto("Pe" + lado),
                (-angulo.x, angulo.y, ponta.to_euler("ZXY").x),
            ]
        )
    return quadro


def animacao(acao):
    rig = bpy.data.objects[acao["atriz"].capitalize()]
    rig.animation_data.action = None
    for osso in rig.pose.bones:
        osso.matrix_basis = Matrix.Identity(4)
    rig.animation_data.action = acao
    rig.animation_data.action_slot = acao.slots[0]
    inicio, fim = acao.frame_range
    passos = []
    for i in range(AMOSTRAS):
        t = inicio + (fim - inicio) * i / AMOSTRAS
        bpy.context.scene.frame_set(int(t), subframe=t - int(t))
        passos.append(movimentos(rig))
    if not np.isfinite(passos).all():
        raise ValueError(f"Ação inválida em {acao.name}")
    return {"ciclo": binario(passos), "passada": acao["passada"]}


def binario(valores, formato="f"):
    return base64.b64encode(np.ascontiguousarray(valores, dtype=formato)).decode("ascii")


def dados(itens, campo, largura, formato="f"):
    lista = np.empty(len(itens) * largura, dtype=formato)
    itens.foreach_get(campo, lista)
    return lista.reshape((-1, largura))


def eixo(v):
    return v[:, [0, 2, 1]] * (1, 1, -1)


def malha(obj):
    m = obj.data
    m.calc_loop_triangles()
    pontos = dados(m.vertices, "co", 3)
    indices = dados(m.loop_triangles, "vertices", 3, "i")
    normais = dados(m.vertices, "normal", 3)
    if m.has_custom_normals:
        cantos = dados(m.loops, "vertex_index", 1, "i").ravel()
        normais[cantos] = dados(m.corner_normals, "vector", 3)
    resultado = {
        "pontos": binario(eixo(pontos)),
        "normais": binario(eixo(normais)),
        "cores": binario(dados(m.color_attributes["Guache"].data, "color_srgb", 4)),
        "tecido": binario(dados(m.attributes["Tecido"].data, "vector", 2)),
        "indices": binario(indices[:, ::-1], "i"),
    }
    if "Fios" in m.uv_layers:
        m.calc_tangents(uvmap="Fios")
        tangentes = np.ones((len(pontos), 4), dtype="f")
        cantos = dados(m.loops, "vertex_index", 1, "i").ravel()
        tangentes[cantos, :3] = eixo(dados(m.loops, "tangent", 3))
        resultado["fios"] = binario(tangentes)
    if len(obj.vertex_groups) > 1 and obj["peca"] not in ("Casaco", "Lenco"):
        ossos = np.zeros((len(pontos), 4), "i")
        pesos = np.zeros((len(pontos), 4), "f")
        for v in m.vertices:
            grupos = sorted(v.groups, key=lambda g: -g.weight)[:4]
            for i, g in enumerate(grupos):
                ossos[v.index, i] = g.group
                pesos[v.index, i] = g.weight
        soma = pesos.sum(axis=1, keepdims=True)
        if soma.min() < 1e-5:
            raise ValueError(f"Vértice sem peso em {obj.name}")
        resultado["ossos"] = binario(ossos, "i")
        resultado["pesos"] = binario(pesos / soma)
    for nome in ("juntas", "pega"):
        if nome in obj:
            resultado[nome] = binario(obj[nome])
    return resultado


def exportar(godot):
    pasta = Path(__file__).resolve().parent
    jogo = pasta.parents[1] / "jogo"
    modelos = {"duarte": {}, "vieira": {}}
    for o in bpy.context.scene.objects:
        if "peca" in o:
            nome = o["peca"].replace(".E", "0").replace(".D", "1")
            modelos[o["atriz"]][nome] = malha(o)
    for acao in bpy.data.actions:
        if acao.get("tipo") in ACOES:
            destino = modelos[acao["atriz"]]
            if acao["tipo"] in destino:
                raise ValueError(f"Ação repetida em {acao.name}")
            destino[acao["tipo"]] = animacao(acao)
    for nome, modelo in modelos.items():
        if not ACOES.issubset(modelo):
            raise ValueError(f"Faltam ações para {nome}")
    with tempfile.TemporaryDirectory() as diretorio:
        ponte = Path(diretorio) / "modelos.json"
        ponte.write_text(json.dumps(modelos), encoding="utf-8")
        subprocess.run(
            [godot, "--headless", "--path", jogo, "--script", pasta / "importar.gd", "--", ponte],
            check=True,
        )


if __name__ == "__main__":
    exportar(sys.argv[sys.argv.index("--") + 1])
