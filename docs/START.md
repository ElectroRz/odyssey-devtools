# Odyssey DevTools · Quick start / Início rápido

[English](#english) · [Português brasileiro](#português-brasileiro) · [GitHub](https://github.com/ElectroRz/odyssey-devtools) · [Stable v0.5.1](https://github.com/ElectroRz/odyssey-devtools/releases/tag/v0.5.1)

## English

**Choose one archive.** Full contains all three components. Claude and Codex install skills only for the named client. Luau contains modules and examples. Studio contains the plugin. Extract outside an existing project and keep hidden folders. For development archives check the component and version in PACKAGE.json. The numeric version printed by the installer alone does not identify a stable release.

Pick one job. Skills guide Claude Code or Codex. Modules provide independent Luau rules. The Studio plugin inspects a place without editing it. No AI client is needed for the last two options.

**Stable source.** Download the source ZIP from the official release and extract it into a new folder. For the plugin alone download OdysseyDevTools.rbxmx. The five split archives described below are local development builds only. For those, compare the ZIP against a trusted SHA256SUMS before extraction. PACKAGE.json lists included files. A checksum from the same untrusted source cannot prove origin.

**Skills.** Open Windows PowerShell 5.1 or PowerShell 7 in the extracted root. Replace the example path with an existing project. For the source ZIP or full package use the first block below. For a single-client archive use the second instead. Run one line at a time. Review the preview before writing. Stop on a conflict and keep existing edits. Start a new session after verification, then try this prompt.

> Use roblox-combat. Explain what happens when two enemies hit me at the same time. Compare global immunity and per-attacker immunity. Give one test for each without editing any files.

**Modules.** From the extracted source, full or Luau archive run the Lune example below. Expect complete, east, leaf and 0.25. Alternatively copy modules/StateMachine.luau into a ModuleScript named StateMachine under ServerScriptService. Run the sample below in a sibling Script in a blank place. Look for Done in Output.

**Studio.** Open Plugins Folder in Studio, close Studio and copy the downloaded file or dist/OdysseyDevTools.rbxmx there. Restart with an empty place. Put two anchored Parts named Twin under one Model in Workspace. Select the Model and click Plugins → DevTools → Scan selection. Look for one duplicate sibling group. Print sends the report to Output. Findings need review. No FPS or memory measurements are taken.

## Português brasileiro

**Escolha um pacote.** Full reúne os três componentes. Claude e Codex instalam skills apenas no cliente indicado. Luau inclui os módulos e exemplos. Studio contém o plugin. Extraia fora de projetos existentes e preserve pastas ocultas. Nos arquivos de desenvolvimento, confira o componente e a versão em PACKAGE.json. O número exibido pelo instalador sozinho não identifica uma release estável.

Escolha uma tarefa. As skills orientam Claude Code ou Codex. Os módulos oferecem regras Luau independentes. O plugin inspeciona um projeto no Studio sem editá-lo. Os dois últimos funcionam sem cliente de IA.

**Versão estável.** Baixe o ZIP do código-fonte na release oficial e extraia em uma pasta nova. Para usar só o plugin, baixe OdysseyDevTools.rbxmx. Os cinco pacotes separados descritos aqui são compilações locais de desenvolvimento. Compare o ZIP com um SHA256SUMS confiável antes de extrair. PACKAGE.json lista os arquivos. Um hash vindo da mesma fonte desconhecida não comprova a origem.

**Skills.** Abra o Windows PowerShell 5.1 ou PowerShell 7 na raiz extraída. Substitua o caminho pelo de um projeto existente. Para o código-fonte ou pacote completo, use o primeiro bloco. Para o pacote de cliente único, use o segundo. Execute uma linha por vez. Revise a prévia antes de gravar. Em caso de conflito, pare e preserve as edições. Após verificar, inicie uma nova sessão e experimente o prompt.

> Use roblox-combat. Explique o que acontece quando dois inimigos me atingem ao mesmo tempo. Compare imunidade global e por atacante. Proponha um teste para cada caso sem editar arquivos.

**Módulos.** Na raiz do código-fonte ou dos pacotes completo e Luau, execute o exemplo Lune abaixo. Espere complete, east, leaf e 0.25. Ou copie modules/StateMachine.luau para um ModuleScript chamado StateMachine em ServerScriptService. Execute o exemplo abaixo em um Script na mesma pasta de um projeto vazio. Procure Done na janela Saída.

**Studio.** Abra Plugins Folder no Studio, feche o programa e copie o arquivo baixado ou dist/OdysseyDevTools.rbxmx para essa pasta. Reinicie em um projeto vazio. Crie duas Parts ancoradas com o nome Twin em um mesmo Model no Workspace. Selecione o Model e clique em Plugins → DevTools → Scan selection. Confira se aparece um grupo de nomes repetidos. Print envia o relatório para a janela Saída. Os avisos precisam de revisão. O plugin não mede FPS ou memória.

## Commands / Comandos

**1 · Source or full / Código-fonte ou completo** — Codex or/ou Claude. Both clients by default without -Agent / Sem -Agent, ambos os clientes.

```powershell
$project = "C:\Projects\MyGame"
./scripts/install.ps1 -Project $project -Agent Codex -Skill roblox-combat -WhatIf
./scripts/install.ps1 -Project $project -Agent Codex -Skill roblox-combat
./scripts/install.ps1 -Project $project -Agent Codex -Skill roblox-combat -Verify
```

**2 · Only Claude or Codex archive / Apenas pacote Claude ou Codex**

```powershell
$project = "C:\Projects\MyGame"
./install.ps1 -Project $project -Skill roblox-combat -WhatIf
./install.ps1 -Project $project -Skill roblox-combat
./install.ps1 -Project $project -Skill roblox-combat -Verify
```

**3 · Luau**

```sh
lune run examples/foundations.luau
```

```luau
local Machine = require(script.Parent.StateMachine)
local run = Machine.new({Ready={"Done"}, Done={}}, "Ready")
assert(run.transition("Done"))
print(run.state())
```

**Discovery / Descoberta** — Codex → .agents/skills/roblox-combat/SKILL.md · Claude Code → .claude/skills/roblox-combat/SKILL.md

Verify checks files, not client discovery. Keep project instructions separate. / Verify confere arquivos. Confirme a descoberta no próprio cliente e mantenha as instruções do projeto separadas.
