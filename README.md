# Fuga do Museu

<p><samp>Godot 4.5.1 · GDScript · Estrutura de Dados II</samp></p>

O museu exibe o broche lunar sem dar crédito a Helena Duarte, a ourives que o criou.
Na última ronda da noite, a filha de Helena entra na galeria para levar a joia de volta para casa.

[Demonstração](#demonstração) · [Como executar](#como-executar) · [Controles](#controles) · [Grafos](#grafos) · [Créditos](#créditos)

![Fuga do Museu — Duarte com o broche lunar e a inspetora Vieira ao fundo](.github/capa.webp)

Em **Fuga do Museu**, cada movimento dá à inspetora Vieira a chance de reagir.
Escolha quando avançar, quando esperar e por onde fugir depois de abrir a vitrine.
São sete fases em cinco salas e um desafio extra. Cada vitória libera a fase seguinte.

## Demonstração

https://github.com/user-attachments/assets/efec3e78-fd29-42c6-9f5a-606fc134a640

## Como executar

1. Clone ou baixe este repositório e instale o [Godot 4.5.1 Standard](https://godotengine.org/download/archive/4.5.1-stable/).
2. No gerenciador de projetos do Godot, clique em **Importar** e selecione [jogo/project.godot](jogo/project.godot).
3. Abra o projeto e pressione **F5**.

O progresso é salvo no computador. Selecione a fase e use **Continuar** para retomar o último turno.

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

## Grafos

O jogo foi desenvolvido para a disciplina de **Estrutura de Dados II**.
Cada [sala](jogo/logica/mapa.gd) tem um grafo para cada personagem. Na Galeria da Lua,
só Duarte atravessa o duto e só Vieira tem a chave da passagem de serviço.

- **Busca em largura (BFS)** conta o menor número de passos de Duarte até a vitrine ou a saída.
- **Dijkstra** calcula a rota de menor custo para Vieira. A porta central leva dois turnos para ser atravessada.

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
