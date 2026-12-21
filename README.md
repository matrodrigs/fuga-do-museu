![Fuga do Museu — Duarte com o broche lunar e a inspetora Vieira ao fundo](.github/capa.webp)

<p align="center">Recupere o broche lunar e escape da inspetora Vieira, um turno de cada vez.</p>

<p align="center">
  <a href="https://github.com/matrodrigs/fuga-do-museu/releases/latest"><img src=".github/baixar.png" width="264" alt="Baixar o jogo"></a>
</p>

## Demonstração

https://github.com/user-attachments/assets/35e75f67-6cbf-4b3c-a16d-eb9a68afbda3

Em **Fuga do Museu**, cada movimento de Duarte dá a Vieira uma chance de reagir.
Observe a ronda e use os mecanismos das cinco salas para abrir caminho até a saída.
Complete as sete fases para liberar o desafio extra.

## Controles

| Ação | Controle |
| --- | --- |
| Mover | Clique no destino ou use as setas e `Enter` |
| Esperar um turno | `Espaço` ou `E` |
| Desfazer | `Z` ou botão direito do mouse |
| Ver os grafos | `G` |
| Reiniciar a fase | `R` |
| Pausar | `Esc` |
| Como jogar | `F1` |
| Ver créditos no menu | `C` |
| Ativar ou silenciar o som | `M` |
| Alternar tela cheia | `F11` |

O progresso é salvo no computador. Selecione a fase e use **Continuar** para retomar o último turno.

## Executar no Godot

1. Clone ou baixe este repositório e instale o [Godot 4.5.1 Standard](https://godotengine.org/download/archive/4.5.1-stable/).
2. No gerenciador de projetos do Godot, clique em **Importar** e selecione [jogo/project.godot](jogo/project.godot).
3. Abra o projeto e pressione **F5**.

## Grafos

O jogo foi desenvolvido em GDScript para a disciplina de **Estrutura de Dados II**.
Cada [sala](jogo/logica/mapa.gd) tem um grafo para cada personagem. Nas duas primeiras fases,
só Duarte atravessa o duto e só Vieira tem a chave da passagem de serviço.

- **Busca em largura (BFS)** conta o menor número de passos de Duarte até a vitrine ou a saída.
- **Dijkstra** calcula o caminho mais rápido até o alvo de Vieira. Ela pode seguir um som,
  investigar a última posição conhecida de Duarte ou interceptar a fuga. Abrir e atravessar a porta custa dois turnos.

Pressione `G` para comparar as rotas do turno atual. A [implementação dos algoritmos](jogo/logica/caminhos.gd)
usa uma fila na BFS e um heap mínimo em Dijkstra.

<details>
<summary>Comparar a partida e os dois grafos no mesmo turno</summary>

![Duarte diante do busto e Vieira na rotunda da Galeria da Lua](.github/partida.webp)

![Rotas de Duarte e Vieira na Galeria da Lua](.github/grafos.webp)

</details>

<details>
<summary>Executar os testes no Windows</summary>

Na raiz do projeto, ajuste o caminho do executável de console do Godot e rode no PowerShell.

```powershell
./testes/executar.ps1 -Godot 'C:\Godot\Godot_v4.5.1-stable_win64_console.exe'
```

</details>

## Créditos

- Mateus Rodrigues
- Emanuele Bellarosa Gomes Moraes
- Gillia Lima Silveira

[Licenças e atribuições dos recursos](licencas)
