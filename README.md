# Odyssey DevTools

[![Odyssey checks](https://github.com/ElectroRz/odyssey-devtools/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/ElectroRz/odyssey-devtools/actions/workflows/ci.yml)
[![GitHub Release](https://img.shields.io/github/v/release/ElectroRz/odyssey-devtools)](https://github.com/ElectroRz/odyssey-devtools/releases/latest)
[![GitHub License](https://img.shields.io/github/license/ElectroRz/odyssey-devtools)](LICENSE)

**[English](#english) · [Português brasileiro](#português-brasileiro)**

## English

[Release scope and experimental boundaries (pt-BR)](docs/READINESS.md) · [Bilingual installation guide](docs/START.md)

**Local research branch · 0.6.0-dev** · [Quick start](docs/START.md#english) · [Assisted installation prompt](docs/ASSISTED_INSTALL.md) · [Lab evidence (pt-BR)](lab/README.md). The published release remains v0.5.1.

Odyssey DevTools helps Roblox developers plan features with an AI coding assistant, reuse small pieces of game logic and inspect a place in Studio. Each component works independently. Start with the task you have today.

| I want to… | Start here | What I get |
| --- | --- | --- |
| Plan or review a change | [35 skills](#skill-catalog) | Task-specific instructions for Claude Code and Codex, with checks for the result |
| Implement a rule | [8 Luau modules](#luau-modules) | Independent files with explicit inputs and testable outputs |
| Inspect a scene | [Studio plugin](#install-in-roblox-studio) | A read-only report on a selection or ten project services |

**Contents** · [Download and requirements](#download-and-requirements) · [Install skills](#install-skills) · [Prompts](#prompts) · [Catalog](#skill-catalog) · [Modules](#luau-modules) · [Plugin](#install-in-roblox-studio) · [Validation](#validation) · [Troubleshooting](#troubleshooting) · [Contribute](#contribute) · [Roadmap](#roadmap)

### Download and requirements

[Stable v0.5.1](https://github.com/ElectroRz/odyssey-devtools/releases/tag/v0.5.1) · [Source ZIP](https://github.com/ElectroRz/odyssey-devtools/archive/refs/tags/v0.5.1.zip) · [Studio plugin only](https://github.com/ElectroRz/odyssey-devtools/releases/download/v0.5.1/OdysseyDevTools.rbxmx)

- **Skills** — Extract the ZIP, including hidden folders. Open Windows PowerShell 5.1 or PowerShell 7 at the root containing `skills.json`. Use a client with skill discovery enabled. Studio, Blender, Rojo and MCP access are separate prerequisites only for tasks that use them.
- **Modules** — Use Roblox Studio or Lune for standalone examples. CI uses Lune 0.11.2.
- **Plugin** — Use desktop Roblox Studio and the downloaded `OdysseyDevTools.rbxmx`. No AI client or PowerShell installation is required for this option.

### Install skills

**First project.** Replace the example path with an existing local project. Preview the selection, review the destination, then install and verify. The script copies only skills and their bundled references.

```powershell
$project = "C:\Projects\MyGame"
./scripts/install.ps1 -Project $project -Skill roblox-ui-ux -WhatIf
./scripts/install.ps1 -Project $project -Skill roblox-ui-ux
./scripts/install.ps1 -Project $project -Skill roblox-ui-ux -Verify
```

**Other scopes.** Choose one of these alternatives. Omit `-Skill` for all 35 skills. Omit `-Agent` for both clients. `-Global` targets your home directory across projects. Use it separately from `-Project`. Without either option, the current directory is the target.

**Per project.** With `$project` set as above, run one line at a time. The first installs all skills for Claude Code. The second installs two creative skills for Codex.

```powershell
./scripts/install.ps1 -Project $project -Agent Claude
./scripts/install.ps1 -Project $project -Agent Codex -Skill roblox-blender,roblox-art-direction
```

**Global.** To use all 35 skills in both clients across projects, review the preview before continuing.

```powershell
./scripts/install.ps1 -Global -WhatIf
./scripts/install.ps1 -Global
./scripts/install.ps1 -Global -Verify
```

Start a new client session and ask for the skill by its exact name. Check `.claude/skills/` for Claude Code or `.agents/skills/` for Codex under the chosen project or home directory. `-WhatIf` checks paths and conflicts without writing. `-Verify` compares the selected files without writing. Neither confirms that your client loaded them. See [installation, upgrades and removal](docs/INSTALL.md).

### Prompts

**First UI review** — Install `roblox-ui-ux` as above.

> Use roblox-ui-ux to review my shop dialog at a narrow phone width. Identify clipped text and inaccessible buttons. Suggest one change and a way to test it before editing.

**Engineering review** — With the full catalog installed, give the agent a synthetic trace or ask it to plan a measurement.

> Use roblox-enemy-ai to trace a delayed NPC reaction from detection to attack. Then use roblox-performance to design a repeatable comparison with the same route and NPC count. Separate observations from hypotheses and list missing data.

### Skill catalog

Choose the skill responsible for the outcome. Add another when the task crosses a boundary. [Routing examples](docs/SKILLS.md) show how to combine them.

#### Creative production

| Skill | Focus |
| --- | --- |
| [roblox-art-direction](.agents/skills/roblox-art-direction/SKILL.md) | Visual briefs and approval |
| [roblox-blender](.agents/skills/roblox-blender/SKILL.md) | Mesh construction and export |
| [roblox-character-design](.agents/skills/roblox-character-design/SKILL.md) | Silhouettes, outfits and rigs |
| [roblox-animation](.agents/skills/roblox-animation/SKILL.md) | Tracks and transitions |
| [roblox-vfx](.agents/skills/roblox-vfx/SKILL.md) | Effects and pooling |
| [roblox-audio](.agents/skills/roblox-audio/SKILL.md) | Spatial mix and ambience |
| [roblox-world-builder](.agents/skills/roblox-world-builder/SKILL.md) | Authored environments |
| [roblox-ui-ux](.agents/skills/roblox-ui-ux/SKILL.md) | Layouts and feedback |
| [roblox-cross-platform](.agents/skills/roblox-cross-platform/SKILL.md) | Input and device coverage |

#### RPG and simulator progression

| Skill | Focus |
| --- | --- |
| [roblox-live-expansion](.agents/skills/roblox-live-expansion/SKILL.md) | Permanent content gates and rollback |
| [roblox-dungeon-runs](.agents/skills/roblox-dungeon-runs/SKILL.md) | Party admission, run isolation and payout recovery |
| [roblox-enemy-ai](.agents/skills/roblox-enemy-ai/SKILL.md) | Pursuit, leashing and navigation recovery |
| [roblox-daily-progression](.agents/skills/roblox-daily-progression/SKILL.md) | Reset windows, streaks and durable claims |
| [roblox-training-loop](.agents/skills/roblox-training-loop/SKILL.md) | Cadence, capacity and conversion |

#### Gameplay and operations

| Skill | Focus |
| --- | --- |
| [roblox-game-design](.agents/skills/roblox-game-design/SKILL.md) | Core loops and onboarding |
| [roblox-combat](.agents/skills/roblox-combat/SKILL.md) | Hit resolution and abilities |
| [roblox-inventory](.agents/skills/roblox-inventory/SKILL.md) | Item lifecycle and crafting |
| [roblox-procedural-generation](.agents/skills/roblox-procedural-generation/SKILL.md) | Seeded regions and routes |
| [roblox-economy](.agents/skills/roblox-economy/SKILL.md) | Currency and pacing |
| [roblox-monetization](.agents/skills/roblox-monetization/SKILL.md) | Passes and receipt fulfillment |
| [roblox-analytics](.agents/skills/roblox-analytics/SKILL.md) | Funnels and experiments |
| [roblox-liveops](.agents/skills/roblox-liveops/SKILL.md) | Timed content |

#### Engineering and delivery

| Skill | Focus |
| --- | --- |
| [roblox-checkpoint-workflow](.agents/skills/roblox-checkpoint-workflow/SKILL.md) | Incremental work, interruption recovery and evidence templates |
| [roblox-streaming](.agents/skills/roblox-streaming/SKILL.md) | Client residency, travel and open-world boundaries |
| [roblox-multi-place](.agents/skills/roblox-multi-place/SKILL.md) | Place boundaries, reserved servers and handoff recovery |
| [roblox-architect](.agents/skills/roblox-architect/SKILL.md) | Ownership and dependencies |
| [roblox-luau](.agents/skills/roblox-luau/SKILL.md) | Types and module contracts |
| [roblox-security](.agents/skills/roblox-security/SKILL.md) | Trust boundaries |
| [roblox-data](.agents/skills/roblox-data/SKILL.md) | Persistence and migrations |
| [roblox-multiplayer](.agents/skills/roblox-multiplayer/SKILL.md) | Replication and reconciliation |
| [roblox-performance](.agents/skills/roblox-performance/SKILL.md) | Profiling and budgets |
| [roblox-studio-mcp](.agents/skills/roblox-studio-mcp/SKILL.md) | Connected Studio operations |
| [roblox-rojo](.agents/skills/roblox-rojo/SKILL.md) | Project mapping and sync |
| [roblox-testing](.agents/skills/roblox-testing/SKILL.md) | Regression coverage |
| [roblox-release](.agents/skills/roblox-release/SKILL.md) | Launch evidence |

### Luau modules

| Module | Use |
| --- | --- |
| [StateMachine](modules/StateMachine.luau) | Allow only declared transitions between states, such as room phases. |
| [TargetSelector](modules/TargetSelector.luau) | Pick the highest eligible score and break ties by stable ID. |
| [LootRoller](modules/LootRoller.luau) | Draw from integer weights using a supplied random draw and expose probabilities. |
| [PerformanceBudget](modules/PerformanceBudget.luau) | Summarize supplied frame times in milliseconds with percentiles and over-budget counts. |
| [DistanceBudget](modules/DistanceBudget.luau) | Schedule work by distance band, simulation tick and assigned slot. |
| [PerceptionController](modules/PerceptionController.luau) | Check range and viewing cone before calling your visibility probe. |
| [RateLimiter](modules/RateLimiter.luau) | Limit bursts with an in-memory token bucket driven by caller-supplied time. |
| [ResourceCleaner](modules/ResourceCleaner.luau) | Run cleanup callbacks once in reverse order and report failed indexes. |

**First Studio example.** In an empty test place, create a ModuleScript named `StateMachine` in `ServerScriptService`. Replace its contents with [StateMachine.luau](modules/StateMachine.luau). Add a sibling **Script** with the following code. Run the place and look for `Complete` in Output.

```luau
local StateMachine = require(script.Parent.StateMachine)
local run = StateMachine.new({
    Ready = {"Running"},
    Running = {"Complete"},
    Complete = {},
}, "Ready")

assert(not run.can("Complete"))
assert(run.transition("Running"))
assert(run.transition("Complete"))
print(run.state())
```

**Server-side burst limit.** Repeat the import with [RateLimiter.luau](modules/RateLimiter.luau) and a separate sibling Script. The first request consumes both tokens. The next is refused until one token refills a second later.

```luau
local RateLimiter = require(script.Parent.RateLimiter)
local bucket = RateLimiter.new(2, 1)
assert(bucket.allow(0, 2))
assert(not bucket.allow(0, 1))
assert(bucket.allow(1, 1))
```

The timestamps are synthetic. In production use a monotonic server clock, one bucket per player and action, and remove it when the player leaves. Validate inputs and permissions on the server. The modules supply no networking, storage or cross-server coordination.

**Standalone examples.** From the extracted root, run both examples with Lune. They use relative imports. See the [foundation APIs](modules/README.md) and [advanced contracts](modules/ADVANCED.md) for units and error behavior.

```sh
lune run examples/foundations.luau
lune run examples/advanced.luau
```

### Install in Roblox Studio

1. [Download the plugin](https://github.com/ElectroRz/odyssey-devtools/releases/download/v0.5.1/OdysseyDevTools.rbxmx). Open a blank place and locate **Plugins Folder** in Studio’s **Plugins** menu.
2. Close Studio, copy `OdysseyDevTools.rbxmx` into that folder and restart. Open **Plugins → DevTools**.
3. Try **Scan selection** on a model containing two Parts with the same name. Expect one duplicate sibling group. Anchor one Part and leave the other unanchored in Workspace to see a second finding.
4. Use **Scan project** for the [ten authoring services](src/Main.server.lua). Resize the panel and scroll to **INSTANCE CLASSES**. **Print** sends the report to Output. Review object paths before sharing.
5. To uninstall, close Studio and remove just the plugin file from that folder.

The plugin also flags disabled scripts and enabled particle emitters above 100 particles per second. Review each finding in context. The audit reads properties without editing the place or reading script source. It counts distinct nonempty asset strings without verifying the assets. Scans stop at 75,000 instances and display up to 150 individual findings. A partial scan cannot establish full coverage.

### Validation

**Live Studio** — On Windows, Studio 0.751.0.7511608, an unsaved Baseplate scan counted 23 instances. A five-instance selection produced four expected findings. The footer remained reachable after resizing. Reopening retained the report and printed class counts matched. The checked fixture properties and project hierarchy stayed unchanged. [Sanitized observations and SHA-256](docs/evidence/studio-0.5.1.md) · [Reproduction steps](docs/STUDIO_TEST.md).

**Coverage limits** — The focused retest did not cover maximum-size reports, other Studio builds, other operating systems or the unchanged modules in Studio. The audit does not measure FPS or memory. [Benchmark guidance](benchmarks/) explains how to plan separate measurements.

#### Automated tests

[CI for v0.5.1](https://github.com/ElectroRz/odyssey-devtools/actions/runs/53043104621) passed the skill, contract, Luau, installer, Lua audit and package checks, including Windows PowerShell 5.1 and 7. The adapter tests use mocks. For local reproduction, see the [workflow](.github/workflows/ci.yml) and [contributor guide](CONTRIBUTING.md).

### Troubleshooting

| Symptom | What to check |
| --- | --- |
| Skill missing | Check the selected client, directory and exact name. Run `-Verify` with the same options and restart the client. |
| `Get-FileHash` missing in Windows PowerShell 5.1 | Start Windows PowerShell directly in a fresh session and check `Get-Command Get-FileHash`. A nested shell may inherit incompatible module paths. |
| File conflict | Back up edits and compare a clean install in a temporary folder. The installer stops on incomplete or changed skills. |
| Unsafe path | Use a local folder without symbolic links or junctions. OneDrive was tested locally with sync off in v0.3.1. Online sync and cloud-only files remain unverified. |
| Module import fails | Check that the ModuleScript name matches the import without `.luau` and both scripts share a parent. |
| Plugin missing or shows v0.1.0 | Check the local Plugins folder and restart Studio. The widget displays the audit core version. Compare the file hash with the linked evidence. |
| Asset warning `203785492` | The type mismatch also occurred without Odyssey. The requester remains unknown. Reproduce in a blank place before assigning a cause. |

### Contribute

[Open an issue](https://github.com/ElectroRz/odyssey-devtools/issues) with expected and actual behavior and a minimal synthetic reproduction. For a pull request, use a branch, keep the change focused and list automated and live checks separately. Follow [CONTRIBUTING.md](CONTRIBUTING.md) and use the [security policy](SECURITY.md) for private reports.

Odyssey Studios Official distributes this independent project under the [MIT License](LICENSE). It is unaffiliated with Roblox Corporation.

### Roadmap

The [engineering priorities](docs/ENGINEERING.md) call for concrete use cases before adding cooldown or threat helpers, and measured allocation pressure before introducing a general object pool. The [cinematics proposal](docs/CINEMATICS.md) is exploratory. These ideas have no committed delivery dates.

[Back to English](#english) · [Português brasileiro](#português-brasileiro)

## Português brasileiro

[Matriz de prontidão e limites experimentais](docs/READINESS.md) · [Guia de instalação bilíngue](docs/START.md)

**Pesquisa local · 0.6.0-dev** · [Início rápido](docs/START.md#português-brasileiro) · [Prompt de instalação assistida](docs/ASSISTED_INSTALL.md) · [Laboratório e evidências](lab/README.md). A versão publicada continua sendo a v0.5.1.

O Odyssey DevTools ajuda quem desenvolve no Roblox a planejar funcionalidades com um assistente de programação, reutilizar lógica de jogo e inspecionar cenários no Studio. Os três componentes são independentes. Escolha por onde começar de acordo com a sua tarefa.

| Quero… | Por onde começar | O que vou usar |
| --- | --- | --- |
| Planejar ou revisar uma mudança | [35 skills](#catálogo-de-skills) | Instruções especializadas para Claude Code e Codex, com critérios para conferir o resultado |
| Implementar uma regra | [8 módulos Luau](#módulos-luau) | Arquivos independentes com entradas explícitas e resultados testáveis |
| Inspecionar uma cena | [Plugin do Studio](#instalação-no-roblox-studio) | Relatório somente de leitura sobre uma seleção ou dez serviços do projeto |

**Índice** · [Download e requisitos](#download-e-requisitos) · [Instalar skills](#instalar-skills) · [Prompts](#exemplos-de-prompts) · [Catálogo](#catálogo-de-skills) · [Módulos](#módulos-luau) · [Plugin](#instalação-no-roblox-studio) · [Validação](#validação) · [Problemas frequentes](#problemas-frequentes) · [Contribuição](#como-contribuir) · [Roadmap](#próximos-passos)

### Download e requisitos

[Versão estável v0.5.1](https://github.com/ElectroRz/odyssey-devtools/releases/tag/v0.5.1) · [Código-fonte em ZIP](https://github.com/ElectroRz/odyssey-devtools/archive/refs/tags/v0.5.1.zip) · [Apenas o plugin do Studio](https://github.com/ElectroRz/odyssey-devtools/releases/download/v0.5.1/OdysseyDevTools.rbxmx)

- **Skills** — Extraia o ZIP, incluindo as pastas ocultas. Abra o Windows PowerShell 5.1 ou o PowerShell 7 na raiz que contém `skills.json`. Use um cliente com suporte à descoberta de skills ativado. Studio, Blender, Rojo e acesso via MCP são requisitos separados apenas para as tarefas que dependem deles.
- **Módulos** — Use o Roblox Studio ou o Lune para executar exemplos independentes. O CI usa o Lune 0.11.2.
- **Plugin** — Use o Roblox Studio para computador e baixe `OdysseyDevTools.rbxmx`. Essa opção dispensa o cliente de IA e a instalação via PowerShell.

### Instalar skills

**Primeiro projeto.** Substitua o caminho de exemplo pelo de um projeto local existente. Confira a prévia e o destino antes de instalar e verificar. O script copia apenas as skills e os arquivos de referência que as acompanham.

```powershell
$project = "C:\Projects\MyGame"
./scripts/install.ps1 -Project $project -Skill roblox-ui-ux -WhatIf
./scripts/install.ps1 -Project $project -Skill roblox-ui-ux
./scripts/install.ps1 -Project $project -Skill roblox-ui-ux -Verify
```

**Outras opções.** Escolha uma das alternativas abaixo. Omita `-Skill` para instalar as 35 skills e `-Agent` para atender aos dois clientes. A opção `-Global` usa a pasta pessoal do usuário e vale para todos os projetos. Use-a separadamente de `-Project`. Sem essas duas opções, o destino é a pasta atual.

**Por projeto.** Com `$project` definido acima, execute uma linha por vez. A primeira instala todas as skills para Claude Code. A segunda instala duas skills de criação para Codex.

```powershell
./scripts/install.ps1 -Project $project -Agent Claude
./scripts/install.ps1 -Project $project -Agent Codex -Skill roblox-blender,roblox-art-direction
```

**Global.** Para usar as 35 skills nos dois clientes em todos os projetos, confira a prévia antes de prosseguir.

```powershell
./scripts/install.ps1 -Global -WhatIf
./scripts/install.ps1 -Global
./scripts/install.ps1 -Global -Verify
```

Inicie uma nova sessão e peça a skill pelo nome exato. Confira `.claude/skills/` para Claude Code ou `.agents/skills/` para Codex na raiz do projeto ou na pasta pessoal, conforme a escolha. `-WhatIf` verifica caminhos e conflitos sem gravar arquivos. `-Verify` compara os arquivos selecionados sem gravar. A confirmação de que o cliente carregou as skills depende de uma consulta no próprio cliente. Veja o [guia de instalação, atualização e remoção](docs/INSTALL.md).

### Exemplos de prompts

**Primeira revisão de interface** — Instale `roblox-ui-ux` como no exemplo acima.

> Use roblox-ui-ux para revisar a janela da minha loja em uma tela estreita de celular. Identifique textos cortados e botões inacessíveis. Sugira uma alteração e uma forma de testá-la antes de editar.

**Revisão de engenharia** — Com o catálogo completo instalado, forneça dados sintéticos ou peça um plano de medição.

> Use roblox-enemy-ai para investigar a demora de um NPC entre detectar o jogador e atacar. Depois, use roblox-performance para planejar uma comparação reproduzível com o mesmo percurso e a mesma quantidade de NPCs. Separe observações de hipóteses e liste os dados que faltam.

### Catálogo de skills

Comece pela skill responsável pelo resultado. Combine outras quando a tarefa envolver mais de uma especialidade. Veja [exemplos de combinações](docs/SKILLS.md).

#### Produção criativa

| Skill | Aplicação |
| --- | --- |
| [roblox-art-direction](.agents/skills/roblox-art-direction/SKILL.md) | Direção visual e aprovação |
| [roblox-blender](.agents/skills/roblox-blender/SKILL.md) | Construção e exportação de malhas |
| [roblox-character-design](.agents/skills/roblox-character-design/SKILL.md) | Silhuetas, roupas e estruturas de animação |
| [roblox-animation](.agents/skills/roblox-animation/SKILL.md) | Faixas de animação e transições |
| [roblox-vfx](.agents/skills/roblox-vfx/SKILL.md) | Efeitos e reutilização de objetos |
| [roblox-audio](.agents/skills/roblox-audio/SKILL.md) | Mixagem espacial e ambientação |
| [roblox-world-builder](.agents/skills/roblox-world-builder/SKILL.md) | Cenários criados manualmente |
| [roblox-ui-ux](.agents/skills/roblox-ui-ux/SKILL.md) | Interfaces e retorno visual |
| [roblox-cross-platform](.agents/skills/roblox-cross-platform/SKILL.md) | Controles e cobertura de dispositivos |

#### Progressão em RPGs e simuladores

| Skill | Aplicação |
| --- | --- |
| [roblox-live-expansion](.agents/skills/roblox-live-expansion/SKILL.md) | Acesso a conteúdo permanente e reversão |
| [roblox-dungeon-runs](.agents/skills/roblox-dungeon-runs/SKILL.md) | Entrada de grupos, isolamento de partidas e recuperação de recompensas |
| [roblox-enemy-ai](.agents/skills/roblox-enemy-ai/SKILL.md) | Perseguição, retorno à área de origem e recuperação de rotas |
| [roblox-daily-progression](.agents/skills/roblox-daily-progression/SKILL.md) | Reinícios, sequências diárias e resgate persistente |
| [roblox-training-loop](.agents/skills/roblox-training-loop/SKILL.md) | Ritmo, capacidade e conversão |

#### Jogabilidade e operações

| Skill | Aplicação |
| --- | --- |
| [roblox-game-design](.agents/skills/roblox-game-design/SKILL.md) | Ciclo principal e primeiros passos |
| [roblox-combat](.agents/skills/roblox-combat/SKILL.md) | Resolução de golpes e habilidades |
| [roblox-inventory](.agents/skills/roblox-inventory/SKILL.md) | Ciclo de vida dos itens e fabricação |
| [roblox-procedural-generation](.agents/skills/roblox-procedural-generation/SKILL.md) | Regiões e rotas geradas por semente |
| [roblox-economy](.agents/skills/roblox-economy/SKILL.md) | Moedas e ritmo de progressão |
| [roblox-monetization](.agents/skills/roblox-monetization/SKILL.md) | Passes e processamento de recibos |
| [roblox-analytics](.agents/skills/roblox-analytics/SKILL.md) | Funis e experimentos |
| [roblox-liveops](.agents/skills/roblox-liveops/SKILL.md) | Conteúdo por tempo limitado |

#### Engenharia e entrega

| Skill | Aplicação |
| --- | --- |
| [roblox-checkpoint-workflow](.agents/skills/roblox-checkpoint-workflow/SKILL.md) | Trabalho incremental, retomada e modelos de evidência |
| [roblox-streaming](.agents/skills/roblox-streaming/SKILL.md) | Carregamento no cliente, deslocamento e limites do mundo aberto |
| [roblox-multi-place](.agents/skills/roblox-multi-place/SKILL.md) | Divisão entre lugares, servidores reservados e recuperação de transferências |
| [roblox-architect](.agents/skills/roblox-architect/SKILL.md) | Responsabilidades e dependências |
| [roblox-luau](.agents/skills/roblox-luau/SKILL.md) | Tipos e contratos de módulos |
| [roblox-security](.agents/skills/roblox-security/SKILL.md) | Limites de confiança |
| [roblox-data](.agents/skills/roblox-data/SKILL.md) | Persistência e migrações |
| [roblox-multiplayer](.agents/skills/roblox-multiplayer/SKILL.md) | Replicação e reconciliação |
| [roblox-performance](.agents/skills/roblox-performance/SKILL.md) | Medição e limites de desempenho |
| [roblox-studio-mcp](.agents/skills/roblox-studio-mcp/SKILL.md) | Operações no Studio conectado |
| [roblox-rojo](.agents/skills/roblox-rojo/SKILL.md) | Mapeamento e sincronização de projetos |
| [roblox-testing](.agents/skills/roblox-testing/SKILL.md) | Cobertura de regressão |
| [roblox-release](.agents/skills/roblox-release/SKILL.md) | Evidências para publicação |

### Módulos Luau

| Módulo | Uso |
| --- | --- |
| [StateMachine](modules/StateMachine.luau) | Permite apenas transições declaradas entre estados, como as fases de uma sala. |
| [TargetSelector](modules/TargetSelector.luau) | Escolhe a maior pontuação elegível e desempata por ID estável. |
| [LootRoller](modules/LootRoller.luau) | Sorteia por pesos inteiros com uma função aleatória fornecida pelo projeto e expõe as probabilidades. |
| [PerformanceBudget](modules/PerformanceBudget.luau) | Resume tempos de quadro em milissegundos com percentis e contagem de quadros acima da meta. |
| [DistanceBudget](modules/DistanceBudget.luau) | Distribui tarefas por faixa de distância, passo da simulação e posição atribuída. |
| [PerceptionController](modules/PerceptionController.luau) | Verifica alcance e cone de visão antes de chamar sua função de visibilidade. |
| [RateLimiter](modules/RateLimiter.luau) | Limita rajadas de solicitações com créditos em memória e tempo fornecido pelo projeto. |
| [ResourceCleaner](modules/ResourceCleaner.luau) | Executa a limpeza uma vez em ordem inversa e informa os índices das funções que falharam. |

**Primeiro exemplo no Studio.** Em um projeto de teste vazio, crie um ModuleScript chamado `StateMachine` em `ServerScriptService`. Substitua o conteúdo pelo código de [StateMachine.luau](modules/StateMachine.luau). Adicione um **Script** na mesma pasta com o código abaixo. Execute o projeto e procure `Complete` na janela Saída.

```luau
local StateMachine = require(script.Parent.StateMachine)
local run = StateMachine.new({
    Ready = {"Running"},
    Running = {"Complete"},
    Complete = {},
}, "Ready")

assert(not run.can("Complete"))
assert(run.transition("Running"))
assert(run.transition("Complete"))
print(run.state())
```

**Limite de requisições no servidor.** Repita a importação com [RateLimiter.luau](modules/RateLimiter.luau) e outro Script na mesma pasta. A primeira solicitação consome os dois créditos. A seguinte é recusada até que um crédito seja reposto um segundo depois.

```luau
local RateLimiter = require(script.Parent.RateLimiter)
local bucket = RateLimiter.new(2, 1)
assert(bucket.allow(0, 2))
assert(not bucket.allow(0, 1))
assert(bucket.allow(1, 1))
```

Os tempos são sintéticos. Em produção, use um relógio monotônico do servidor e um limitador por jogador e ação. Remova o limitador quando o jogador sair. Valide entradas e permissões no servidor. Os módulos deixam a comunicação de rede, a persistência e a coordenação entre servidores a cargo do projeto.

**Exemplos independentes.** Na raiz extraída, execute os dois exemplos com o Lune. Eles usam importações relativas. Consulte as [APIs básicas](modules/README.md) e os [contratos avançados](modules/ADVANCED.md) para conferir unidades e tratamento de erros.

```sh
lune run examples/foundations.luau
lune run examples/advanced.luau
```

### Instalação no Roblox Studio

1. [Baixe o plugin](https://github.com/ElectroRz/odyssey-devtools/releases/download/v0.5.1/OdysseyDevTools.rbxmx). Abra um projeto vazio e localize **Plugins Folder** no menu **Plugins** do Studio.
2. Feche o Studio, copie `OdysseyDevTools.rbxmx` para essa pasta e reinicie o programa. Abra **Plugins → DevTools**.
3. Experimente **Scan selection** em um modelo com duas Parts de mesmo nome. O relatório deve indicar um grupo de nomes repetidos. No Workspace, ancore uma das peças e deixe a outra solta para observar um segundo aviso.
4. Use **Scan project** para examinar os [dez serviços do projeto](src/Main.server.lua). Redimensione o painel e role até **INSTANCE CLASSES**. **Print** envia o relatório para a janela Saída. Revise os caminhos dos objetos antes de compartilhar.
5. Para desinstalar, feche o Studio e remova apenas o arquivo do plugin dessa pasta.

O plugin também sinaliza scripts desativados e emissores ativos acima de 100 partículas por segundo. Avalie cada aviso no contexto do jogo. A auditoria lê propriedades sem editar o projeto nem ler o código dos scripts. Conta referências de assets distintas e não vazias sem validar os assets. A análise para em 75.000 instâncias e exibe até 150 ocorrências individuais. Um relatório parcial deixa parte do projeto sem verificação.

### Validação

**Teste real no Studio** — No Windows, com o Studio 0.751.0.7511608, a análise de um Baseplate não salvo contou 23 instâncias. Uma seleção de cinco instâncias gerou os quatro avisos esperados. O rodapé permaneceu acessível após redimensionar o painel. O relatório continuou disponível ao reabrir a aba e as contagens por classe coincidiram com a saída impressa. A hierarquia e as propriedades verificadas permaneceram intactas. [Evidências públicas e SHA-256](docs/evidence/studio-0.5.1.md) · [Roteiro de reprodução](docs/STUDIO_TEST.md).

**Limites da validação** — O novo teste se concentrou no painel. Ficaram fora dessa rodada os relatórios de tamanho máximo, outras versões do Studio, outros sistemas operacionais e os módulos inalterados no Studio. A auditoria não mede FPS nem memória. O [guia de benchmarks](benchmarks/) orienta medições separadas.

#### Testes automatizados

O [CI da v0.5.1](https://github.com/ElectroRz/odyssey-devtools/actions/runs/53043104621) aprovou as verificações de skills, contratos, Luau, instalador, auditoria Lua e empacotamento, incluindo Windows PowerShell 5.1 e 7. Os testes do adaptador usam simulações. Para reproduzi-los localmente, consulte o [fluxo de CI](.github/workflows/ci.yml) e o [guia de contribuição](CONTRIBUTING.md).

### Problemas frequentes

| Sintoma | O que conferir |
| --- | --- |
| Skill ausente | Confira o cliente, a pasta e o nome exato. Execute `-Verify` com as mesmas opções e reinicie o cliente. |
| `Get-FileHash` ausente no Windows PowerShell 5.1 | Abra o Windows PowerShell diretamente em uma nova sessão e confira `Get-Command Get-FileHash`. Um terminal iniciado a partir de outro pode herdar caminhos de módulos incompatíveis. |
| Conflito de arquivos | Preserve suas edições e compare com uma instalação limpa em pasta temporária. O instalador interrompe a operação se a skill estiver incompleta ou alterada. |
| Caminho inseguro | Use uma pasta local sem links simbólicos ou junções. O teste local do OneDrive na v0.3.1 ocorreu com a sincronização desativada. Sincronização online e arquivos disponíveis só na nuvem continuam sem validação. |
| Falha ao importar módulo | Confira se o nome do ModuleScript corresponde à importação sem `.luau` e se os dois scripts têm o mesmo objeto pai. |
| Plugin ausente ou exibe v0.1.0 | Confira a pasta local de plugins e reinicie o Studio. O painel mostra a versão do núcleo da auditoria. Compare o hash do arquivo com o das evidências. |
| Aviso do asset `203785492` | A incompatibilidade de tipo também ocorreu sem o Odyssey. A origem segue desconhecida. Reproduza o aviso em um projeto vazio antes de atribuir a causa. |

### Como contribuir

[Abra uma issue](https://github.com/ElectroRz/odyssey-devtools/issues) com o resultado esperado, o observado e um exemplo sintético mínimo. Para enviar um pull request, use uma branch, mantenha o foco da alteração e separe os testes automatizados dos testes reais. Siga o [guia de contribuição](CONTRIBUTING.md) e consulte a [política de segurança](SECURITY.md) para relatos privados.

A Odyssey Studios Official distribui este projeto independente sob a [licença MIT](LICENSE). O projeto não tem vínculo com a Roblox Corporation.

### Próximos passos

As [prioridades de engenharia](docs/ENGINEERING.md) pedem casos concretos antes de adicionar recursos de controle de recarga ou ameaça, além de medições do custo de alocação antes de criar um sistema geral de reutilização de objetos. A [proposta de cinemáticas](docs/CINEMATICS.md) ainda é um estudo. Essas ideias não têm datas de entrega definidas.

[Voltar ao português](#português-brasileiro) · [English](#english)
