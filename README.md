![Fuga do Museu — a ladra segura o broche lunar enquanto a inspetora a persegue](.github/capa.webp)

<p align="center">
  <a href="https://github.com/matrodrigs/fuga-do-museu/releases/latest"><img src=".github/baixar.png" width="264" alt="Baixar o jogo"></a>
</p>

## Demonstração

https://github.com/user-attachments/assets/35e75f67-6cbf-4b3c-a16d-eb9a68afbda3

Guie a ladra até o broche lunar e escape do museu. A cada passo que você dá, a inspetora tem um turno para reagir. Observe a ronda e use os mecanismos das cinco salas para abrir caminho até a saída. Complete as sete fases para liberar o desafio extra.

<details>
<summary>Como jogar no Windows, Linux ou macOS</summary>

Na [página de download](https://github.com/matrodrigs/fuga-do-museu/releases/latest), escolha o arquivo do seu sistema em **Assets**. O jogo já vem pronto para abrir, sem precisar instalar o Godot.

| Sistema | Como abrir |
| --- | --- |
| Windows x64 | Extraia o ZIP e abra `Fuga do Museu.exe`. |
| Linux x86-64 | Extraia o arquivo `.tar.gz` e execute `Fuga-do-Museu.x86_64`. |
| macOS Intel ou Apple Silicon | Extraia o ZIP e abra `Fuga do Museu.app`. |

A versão para macOS tem assinatura local e não foi notarizada pela Apple. O sistema pode pedir uma confirmação adicional.

</details>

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

O jogo salva o progresso automaticamente no computador. Para retomar o último turno, selecione a fase e escolha **Continuar**.

## Executar no Godot

1. Clone ou baixe este repositório e instale o [Godot 4.5.1 Standard](https://godotengine.org/download/archive/4.5.1-stable/).
2. No gerenciador de projetos do Godot, clique em **Importar** e selecione [`jogo/project.godot`](jogo/project.godot).
3. Abra o projeto e pressione `F5`.

<details>
<summary>Executar os testes no Windows</summary>

Na raiz do repositório, rode o comando abaixo no PowerShell. Ajuste o caminho para o executável de console do Godot.

```powershell
./testes/executar.ps1 -Godot 'C:\Godot\Godot_v4.5.1-stable_win64_console.exe'
```

</details>

## Grafos

Pressione `G` durante a partida para comparar as rotas da ladra e da inspetora. Nas duas primeiras fases, só a ladra consegue atravessar o duto e só a inspetora tem a chave da passagem de serviço. Por isso, o [mapa de cada sala](jogo/logica/mapa.gd) tem um grafo para cada personagem.

- A **ladra** usa a busca em largura (BFS) para encontrar o caminho com menos passos até a vitrine ou a saída.
- A **inspetora** usa o algoritmo de Dijkstra para chegar ao alvo no menor número de turnos. Abrir e atravessar uma porta custa dois turnos, então um desvio pode ser mais rápido. Ela pode seguir um som, investigar a última posição conhecida da ladra ou interceptar a fuga.

<details>
<summary>Comparar a partida e os dois grafos no mesmo turno</summary>

![A ladra diante do busto e a inspetora na rotunda da Galeria da Lua](.github/partida.webp)

![Rotas da ladra e da inspetora na Galeria da Lua](.github/grafos.webp)

</details>

O jogo foi desenvolvido em GDScript para a disciplina de **Estrutura de Dados II**. Em [`caminhos.gd`](jogo/logica/caminhos.gd), a busca em largura usa uma fila e Dijkstra usa um heap mínimo.

## Créditos

- Mateus Rodrigues
- Emanuele Bellarosa Gomes Moraes
- Gillia Lima Silveira

[Licenças e atribuições dos recursos](licencas)
