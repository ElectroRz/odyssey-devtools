# Creative Intelligence & Developer Experience · certificação local

**HOLD para publicação.** Rodada de 2027-01-01 sobre e58db0a. A distribuição continua identificada como 0.6.0-dev. A referência estável é v0.5.1. Estes protótipos não entram nos ZIPs. A versão anterior do [estudo](../README.md) descreve experimentos diferentes.

## Ambiente e reprodução

Studio 0.751.0.7511608 em Windows, um servidor e um cliente Play local, Baseplate novo sem IDs publicados. Execute os arquivos como trechos no contexto indicado, sem instalar scripts permanentes. Use um lugar descartável sem projetos ou plugins de jogo. Feche sem salvar. Todos os tempos de IA e de quadro da tabela estão em ms.

1. Em uma sessão isolada, execute [horde.server.luau](horde.server.luau) no servidor e depois [horde.client.luau](horde.client.luau) no cliente. Aguarde o atributo Complete em workspace.LabProbe. Cada atributo Row1 até RowN contém JSON. Não tente avançar após uma parada. O código final limita a série a 50 e verifica a câmera. A primeira coleta, anterior à correção, chegou a 100.
2. Para o restante, aguarde a remoção dos NPCs e o fim da proteção de spawn. Execute [combat.server.luau](combat.server.luau) no servidor e [modal.client.luau](modal.client.luau) no cliente. As entradas do combate são sintéticas. Os objetos Humanoid, RemoteEvent, ScreenGui e os eventos de morte e renascimento são reais.
3. Execute [beacon.luau](../beacon.luau) no cliente. Execute novamente para cancelar. Para interromper, marque Interrupted como true no modelo. Para testar morte, zere Health do único jogador no servidor de teste. Aguarde pelo menos dois segundos e confira os atributos, o modo da câmera e a remoção do modelo. Encerre o Play. Os caminhos de cancelamento e interrupção compartilham o mesmo finalizador.

## LAB-01 · Validada parcialmente

Os testes usam uma única vítima com 100 de vida, duas fontes de 7, mesmo passo lógico e ordem fixa. Um replay do mesmo cast foi bloqueado. As janelas terminam em 3, inclusive para uma nova aplicação no passo 3. Foram observados 86 de vida com proteção global, 79 por fonte e 72 sem janela. Um cancelamento e uma interrupção durante a preparação não mudaram a vida.

- Use uma janela global para limitar dano em grupo quando o jogador precisa de tempo para reagir. Ela também pode bloquear um golpe legítimo mais forte.
- Use uma janela por fonte quando atacantes independentes devem acumular dano. Teste a letalidade do grupo.
- Use ausência de janela para pulsos independentes com frequência limitada por outra regra. Mantenha a deduplicação por golpe.

No cliente, `workspace.LabCombat:FireServer("tap",900)` foi recusado. A chamada seguinte sem o argumento adicional aplicou exatamente 7, de 86,17858 para 79,17858. A regeneração padrão permaneceu ligada. O primeiro respawn levou o contador de geração a 2. Um ataque pendente da geração anterior foi rejeitado. São verificações do contrato deste laboratório com um cliente. Não há teste de latência distribuída, disputa entre jogadores ou combate de produção.

## LAB-02 · Experimental · limite de carga reprovado

[Primeira série](auto.csv) · [Controle com câmera corrigida](fixed.csv). Modelos com Humanoid, raiz, tronco, cabeça, quatro membros e Motor6D. Movimento físico por MoveTo no servidor, sem navegação complexa ou animações de personagem. Mesma grade, deslocamento de 14 studs, velocidade 6, intervalo de seis passos. Uma rodada alinha as chamadas e a outra distribui os atores por resto da divisão. Ordem AB, BA, AB por carga. Um segundo de acomodação, 120 passos de servidor e um segundo para recuperação. As condições de fundo e térmicas não foram controladas.

A primeira série teve 2.985 intervalos RenderStepped do cliente. O MCP restaurou a câmera automática. A visibilidade equivalente dos personagens não está comprovada e os valores não sustentam uma conclusão sobre renderização. Mediana dos percentis de três rodadas por variante, exceto 100 com uma rodada. Reação mede tempo até deslocamento observado maior que 0,15 stud após o início. IA inclui o custo de observar o deslocamento e emitir MoveTo.

| NPCs | Agenda | Cliente p50 / p95 / p99 | IA p95 | Reação p95 | Pico de decisões | Memória cliente MB / instâncias no início da carga |
| --- | --- | --- | --- | --- | --- | --- |
| 0 | Alinhada | 21,91 / 25,78 / 27,41 | 0,003 | — | 0 | 356,2 / 62766 |
| 0 | Distribuída | 19,20 / 25,83 / 27,87 | 0,002 | — | 0 | 363,9 / 62766 |
| 10 | Alinhada | 21,71 / 25,99 / 28,64 | 0,348 | 40,46 | 10 | 344,4 / 62916 |
| 10 | Distribuída | 19,48 / 26,87 / 30,81 | 0,227 | 136,83 | 2 | 368,1 / 62916 |
| 25 | Alinhada | 21,73 / 27,20 / 31,45 | 0,599 | 45,96 | 25 | 451,4 / 63141 |
| 25 | Distribuída | 22,26 / 27,92 / 29,31 | 0,394 | 163,67 | 5 | 431,5 / 63141 |
| 50 | Alinhada | 21,42 / 27,37 / 31,18 | 1,028 | 51,55 | 50 | 526,9 / 63516 |
| 50 | Distribuída | 22,42 / 28,97 / 31,26 | 0,427 | 187,35 | 9 | 523,1 / 63516 |
| 100 | Alinhada | 22,90 / 30,09 / 32,78 | 2,173 | 44,91 | 100 | 582,3 / 64266 |

A primeira série parou quando o p95 de IA ultrapassou 2 ms. Os 100 NPCs estavam vivos e se moveram. Não foram executados 100 distribuídos ou 150. A segunda série confirmou câmera fixa em cada quadro, mas parou no segundo controle vazio. O p95 do cliente chegou a 41,89 e o p95 do Heartbeat do servidor a 42,71, ambos acima de 40. São relógios diferentes. O pior intervalo de cliente permitido era 100 ms. Outros limites incluem 160 MB de crescimento durante a carga e 64 MB residuais por rodada.

Todos os grupos foram removidos. Na primeira série as contagens voltaram ao valor anterior em cliente e servidor nas 25 rodadas. A memória do cliente passou de 342,86 antes da primeira para 535,17 MB após a última. Recuperação completa de memória não demonstrada. Acompanhar pressão acumulada, tempo ocioso e coleta de lixo antes de repetir. Os CSVs incluem instantâneos brutos de Stats antes, durante, no fim e após a limpeza. PhysicsStepTime, RenderCPUFrameTime e RenderGPUFrameTime mantêm valores nativos. DataReceiveKbps e DataSendKbps incluem o tráfego do teste. Não atribuir a diferença ao custo exclusivo dos NPCs.

## LAB-03 · Simulada

`lune run lab/play/bots.luau` imprime perfil, semente, resultado, nível, recuperações, esquivas de ataques fortes, turnos e detecção da mutação. Sementes 0 a 3 deslocam a fase do perigo. Vitória em 0/4 partidas do iniciante, 4/4 do intermediário, 4/4 do defensivo, 2/4 do agressivo e 4/4 do estratégico. Em 17 de 20 casos houve evolução e em oito houve recuperação. A mutação que anula a esquiva mudou os oito resultados dos perfis intermediário e estratégico. Cada simulação exige repetição determinística. Não usar para ajustar dificuldade sem jogadores.

## LAB-04 · Validada parcialmente

No cliente, o BindableEvent `game.Players.LocalPlayer.PlayerGui.LabChoices.Test` recebe level com identificador, victory ou confirm com token. Sequência exercitada em 1360 × 491 com teclado injetado e clique na janela pelo controle do computador.

- A inicial, repetição de A, seta direita, vitória, B e confirmação antiga. Vitória ficou acima das duas escolhas. Enter reabriu a evolução. Clique em Speed concedeu A uma vez. A repetição do token 4 não consumiu B.
- Morte no servidor com B pendente. Defeat manteve a prioridade e B sobreviveu ao respawn. Duas confirmações via Enter fecharam o resultado e escolheram o escudo. O HUD voltou sem seleção residual.
- Em 984 × 491, com o plugin acoplado, uma terceira escolha C respondeu a seta e Enter. Os cliques MCP diretos não acionaram o botão nas coordenadas tentadas. A confirmação pelo mouse foi verificada na janela real. Não houve teste físico de celular ou controle.

## LAB-05 · Experimental

O Faroleiro ganhou um bastão preso à posição do punho, brilho de preparação, partículas de impacto na ponta e peito sem emissão para priorizar a lente. A silhueta assimétrica e os pés ficaram legíveis no enquadramento testado. O brilho ainda se aproxima do rosto ao avançar. O protótipo usa peças e movimento procedural. Não houve produção em Blender nem aprovação artística.

No Play, o foco podia mudar durante a tomada. A primeira versão perdeu o modelo e deixou a câmera em Scriptable. Na segunda tentativa o MCP reverteu a mudança ao concluir a chamada. O código passou a verificar posse pela última transformação no cliente e a finalizar as interrupções fora dessa janela. Após cancelamento e interrupção foram observados Custom, FOV 70, ausência do modelo e BeaconRestored verdadeiro. A morte também restaurou Custom e 70. A igualdade de posição e foco é verificada no instante de restauração, pois a câmera padrão pode voltar a seguir o jogador. A espera de 0,9 s para desmontagem é uma adaptação experimental ao ambiente. Não usar como contrato de cancelamento de gameplay.

## LAB-06 e aprendizado

**Validada parcialmente** — `python lab/run.py handoff` inicia processos independentes. A retomada foi rejeitada com checkpoint truncado, alteração de entrada, mudança de evidência e tarefa inválida. A retomada final executou a tarefa permitida e verificou preservação dos fontes. O registro usa comparação canônica estrita e gravação exclusiva. Não há autenticação contra reescrita conjunta de toda a árvore.

**Simulada** — `python lab/learning.py` reproduz o erro de token reutilizado, testa a correção e entrega uma anotação a outro interpretador isolado. Somente o contrato sintético exato pode gerar o texto público predefinido. Nove casos foram retidos, incluindo segredo fictício, caminho, trecho de código fictício, ordem de publicar, versão antiga, solução contraditória, tipo incorreto, JSON inválido e divergência de hash. O teste termina pedindo aprovação, sem enviar. Não há coleta, acesso à rede ou escrita no Git neste fluxo. Não demonstra sanitização genérica de linguagem natural nem cooperação real entre agentes.

## Distribuição

A release pública continuou v0.5.1. A instalação assistida conferiu tag e SHA, baixou o ZIP oficial pelo commit, comparou manifesto, instalador e skill escolhida com o Git local, executou a prévia em projeto vazio, instalou roblox-combat e verificou. O Codex CLI 0.180.0 via skills/list descobriu 1 skill nesse projeto e 35 em um projeto separado com o pacote Codex de desenvolvimento.

Para a candidata, `python tests/test_packages.py` gera duas cópias e usa apenas transporte HTTP em loopback com um ZIP por vez, sem servir diretórios. Confere SHA-256, índice, arquivos esperados, conteúdo de origem, pastas ocultas e isolamento. Builds locais não têm assinatura ou descarga pública. O plugin no Studio foi uma cópia byte a byte do modelo verificado contra o ZIP. Oito ModuleScripts foram carregados em Edit a partir dos mesmos fontes verificados. O exemplo terminou em Done.

| Pacote | Classificação local | Evidência e escopo |
| --- | --- | --- |
| Full | Validada | Componentes e instalação seletiva para Codex |
| Claude | Validada parcialmente | Arquivos e destino .claude corretos, descoberta no cliente pendente |
| Codex | Validada | Instalação seletiva e descoberta das 35 skills na instalação completa |
| Luau | Validada | Oito fontes, dois exemplos em Lune, importação no Studio |
| Studio | Validada | Modelo da v0.5.1, painel e análise de 23 instâncias sem ocorrências no Baseplate |

Os três pacotes com instalador passaram em PowerShell 5.1 e 7 com prévia, seleção, reinstalação, verificação sem mudança de conteúdo ou timestamps e preservação de edição local. A regressão também cobriu 35 skills, 50 arquivos por cliente, seis testes de contrato, 41 verificações básicas, 57 avançadas, 11 casos de recuperação e 18 casos Lua de auditoria e adaptador simulado. O editor voltou a registrar o aviso de tipo de asset 203785492 já observado na v0.5.1. A origem segue desconhecida.

**Não testada** — Transferência real Claude Code ↔ Codex e comparação pareada de produtividade. Claude Code e Blender não estavam disponíveis. WSL sem distribuição. O ambiente desta sessão já contém as skills e não fornece perfis de inferência independentes equivalentes. Descoberta local não equivale a uma rodada do benchmark. Sem pontuação, tempo, tokens ou intervenções atribuídos a agentes. A [calibração](../../benchmarks/README.md) permanece separada.

**Decisão** — Manter a distribuição como desenvolvimento. Antes da publicação, decidir o escopo das plataformas sem validação, revisar o material visual e repetir o controle vazio em ambiente estável antes de estudar carga com câmera fixa. Não prometer suporte a 100 ou 150 inimigos, recuperação total de memória ou vantagem entre agentes.
