# Creative Intelligence Lab · proposta para 0.6.0

**Rodada posterior** — Consulte a [certificação em Play e a decisão de publicação](play/README.md). Os dados abaixo descrevem a rodada inicial em Edit.

Pesquisa local de 1º de janeiro de 2027. Base técnica v0.5.1, commit dc94ebe04bcebddbf0c3603e3d9da5211671cd06. A branch partiu de 5e88cd1 para preservar o README bilíngue. A única diferença anterior ao laboratório era esse README. A versão numérica do manifesto identifica o trabalho em desenvolvimento. Nenhum pacote foi publicado.

**Decisão** — Manter as 35 skills e os oito módulos. Levar para revisão as nove melhorias de orientação e o empacotamento. Manter os protótipos fora do runtime distribuído. Uma escolha de design como invulnerabilidade global não deve virar uma regra implícita para todos os jogos.

[Início rápido](../docs/START.md) · [Instalação assistida](../docs/ASSISTED_INSTALL.md) · [Roteiro para o canal](DEMO.md) · [Aprendizado opcional](../.agents/skills/roblox-checkpoint-workflow/references/learning.md)

## Como reproduzir

Em um checkout de laboratório com Python 3.10+ e Lune 0.11.2, execute `python lab/run.py`. O runner copia apenas os arquivos Luau necessários a um diretório temporário. Escolha um caso com `python lab/run.py combat`, `horde`, `bots`, `modal` ou `handoff`. Os nomes após o primeiro exemplo substituem o último argumento. O resultado de horde usa o cabeçalho do CSV de decisões. Mantenha cada runtime em um arquivo separado.

Para o Studio, crie um Baseplate novo, sem vínculo com a nuvem, em Edit. Antes de executar, examine o texto de `python lab/run.py studio horde`. Copie a saída para a barra de comandos. A opção studio incorpora os módulos por valor para os quatro casos Luau, sem instalar plugins ou carregar código da rede. Para o teste da cena, use [scene.luau](scene.luau) separadamente. Para a animação, use [beacon.luau](beacon.luau). Execute o mesmo texto outra vez para desmontar. Feche sem salvar. Não use o laboratório em jogos existentes.

**Validado** indica uma observação direta no contexto informado. **Simulado** identifica regras com dados ou serviços sintéticos. **Experimental** indica uma hipótese ou protótipo que exige revisão. **Não testado** delimita o que ficou de fora. A execução de um modelo em Edit não equivale a uma partida.

## Evidências

Windows, Studio 0.751.0.7511608, um Baseplate descartável, PlaceId e GameId zero. Os casos 01 a 04 rodaram como lógica Luau em Edit e em Lune. A medição em cena e o personagem foram executados diretamente no Studio. As capturas de janela ficam fora do Git. O diretório do jogo não integra a coleta.

### LAB-01 · Simulado · [combate](combat.luau)

Uma vítima começa com 20 de vida. No mesmo passo, duas fontes causam 7 e 4 de dano. A ordem por fonte e identificador do golpe é explícita. A janela dura três passos e termina no limite exato. Cada golpe de pulso único é consumido uma vez, inclusive se bloqueado. A repetição invertida produz o mesmo histórico. As chaves pertencem a uma vítima e uma partida.

| Política | Resultado em ordem de resolução | Vida final |
| --- | --- | --- |
| Global | 7, bloqueado, duplicado, bloqueado, bloqueado, 8, bloqueado | 5 |
| Por fonte | 7, 4, duplicado, bloqueado, bloqueado, 8, 1 | 0 |
| Sem imunidade | 7, 4, duplicado, 3, 5, 1, já morto | 0 |

A mesma vida final esconde perfis de dano diferentes. O exemplo Hit já resolve uma janela. A chave do prazo e a ordem ficam no chamador. Antes de propor um módulo, testar pulsos múltiplos, cancelamento, reaparecimento, expiração de chaves e rejeição de dados inconsistentes em dois sistemas distintos. Nenhuma entrada de rede foi usada.

### LAB-02 · Experimental · [decisões](horde.luau) e [cena](scene.luau)

**Cálculo isolado no Studio** · [24 medições brutas](studio.csv). Distâncias fixas de 1 a 80 unidades, períodos de 1, 4 e 8 passos, visibilidade sintética, empate com desempate por ID. Três pares por tamanho, ordem AB, BA, AB. Cada rodada descarta 32 passos e cronometra 240 com os.clock. O custo inclui as verificações internas. Parada acima de 2 ms no p95 ou 16 ms no pior passo. A tabela mostra a mediana dos três p50 e dos três p95, em ms por passo. O pico é a quantidade de decisões em um passo.

| Agentes lógicos | Pico alinhado → distribuído | p50 alinhado → distribuído | p95 alinhado → distribuído | Decisões / alvos visíveis por rodada |
| --- | --- | --- | --- | --- |
| 25 | 25 → 9 | 0,0083 → 0,0100 | 0,0185 → 0,0117 | 1.890 / 660 |
| 50 | 50 → 15 | 0,0183 → 0,0198 | 0,0412 → 0,0227 | 3.510 / 1.530 |
| 100 | 100 → 31 | 0,0327 → 0,0411 | 0,0761 → 0,0647 | 7.230 / 2.880 |
| 150 | 150 → 45 | 0,0488 → 0,0595 | 0,1087 → 0,0873 | 10.710 / 4.890 |

O pico diminuiu e a mediana de custo subiu nos quatro grupos. As contagens totais coincidiram por par. Um dos três pares de 100 teve p95 pior com a distribuição. Não há evidência de aumento de FPS. O teste não incluiu rotas reais, Humanoids, replicação, jogadores ou renderização de 150 personagens.

**Cena no Studio** · [9 medições brutas](scene.csv). Uma peça ancorada por agente, movimento determinístico, câmera mantida na vista inicial. Sem o protótipo visual na cena. Três rodadas, dez intervalos de aquecimento e trinta amostras de Heartbeat por rodada. Parada imediata acima de 250 ms e antes da próxima rodada se p95 passar de 40 ms ou pior intervalo passar de 100 ms. Limites internos de segurança do ensaio.

| Peças | p95 por rodada em ms | Decisão |
| --- | --- | --- |
| 0 | 19,0058 / 18,1795 / 17,8719 | Prosseguir |
| 25 | 18,9242 / 17,9929 / 18,1381 | Prosseguir |
| 50 | 18,0916 / 18,0597 / 55,5488 | Parar. Pior intervalo de 83,6514 ms |
| 100 e 150 | Não testado na cena | Sem extrapolação |

Intervalos de Heartbeat incluem outros custos do editor. A janela é curta, sem controle de temperatura, processos de fundo ou nível gráfico registrado. Não se pode atribuir a oscilação às peças. Repetir apenas o controle e a faixa problemática com captura de perfil e condições registradas antes de subir a carga. O grupo temporário foi removido.

### LAB-03 · Simulado · [bots](bots.luau)

Três estratégias enfrentaram três deslocamentos do mesmo perigo em 12 turnos. O atacante caiu com o adversário ainda em 2, 4 e 4 de vida. A defesa venceu os três cenários com 9 de vida. A evasão terminou os três com 9 de vida e o adversário com 6. O limitador restringiu a até sete ataques por partida. Uma variante deliberadamente defeituosa do bloqueio alterou o resultado da defesa nas três rodadas. Somente essa política usou o bloqueio. Reservar outros padrões e jogadores reais para avaliar dificuldade.

### LAB-04 · Simulado · [interface](modal.luau)

Duas ordens de chegada cobrem conclusão antes ou depois da primeira evolução, notificações duplicadas e confirmação atrasada. O resultado recebeu prioridade, duas escolhas únicas foram mantidas e o HUD voltou com zero donos de modal. O teste verifica o contador de escolhas e a geração de confirmação. Não valida a identidade de cada recompensa, persistência ou foco físico em um controle.

### LAB-05 · Experimental · [Faroleiro](beacon.luau)

Estudo original construído com peças, sem música ou assets externos. Ciclo de três segundos, preparação, avanço do punho, pulso a partir de 1,53 s e recuperação. O primeiro estudo com câmera reduzida mostrou uma lente pequena e punhos semelhantes. A revisão acrescentou moldura em losango, aba mais larga, aleta e punho âmbar. O punho ativo e o pulso ficaram visíveis, mas o brilho do peito compete com a lente e algumas partículas se sobrepõem ao tronco. A comparação é qualitativa. As duas primeiras capturas não usaram enquadramento idêntico.

**Validado no Studio** — Na primeira tentativa, alterar apenas a transformação deixou o personagem fora do centro. A restauração também falhou ao depender do modo Scriptable em Edit. Corrigimos o foco e salvamos os campos originais antes da tomada. Ao repetir o comando, o modelo desapareceu. Após uma espera, transformação, foco, modo e campo de visão coincidiram com a leitura inicial. O controle final confirmou a ausência dos dois grupos temporários. Não há rig exportado, validação de Blender, aprovação artística, teste de rede ou de dispositivo físico.

### LAB-06 · Validado entre processos locais · [contrato](run.py)

Um processo registrou a saída do combate, os hashes das entradas e a próxima tarefa permitida. Um novo processo reconstruiu o contrato e executou a simulação de modais. Rejeitou três alterações independentes na fonte, evidência e tarefa proposta. O teste não executa instruções fornecidas pelo registro. Os hashes detectam divergências acidentais e não autenticam um autor. Não houve passagem real entre dois agentes de IA.

**Aprendizado local opcional** — Consulte o [protocolo](../.agents/skills/roblox-checkpoint-workflow/references/learning.md) por sintoma, ambiente e causa. Registre somente em local privado autorizado. Conte missões distintas e mantenha uma hipótese sem confirmação separada de uma causa reproduzida. A contribuição nasce de um documento novo e precisa de aprovação do texto e do destino antes de qualquer envio.

Exemplo de minuta sanitizada para revisão humana — Em um Baseplate vazio, iniciar e encerrar uma tomada deixou o FOV em 40 em vez de 70. O editor retornou Fixed durante a tomada. Salvar a câmera antes da mudança e restaurar antes de destruir o modelo resolveu a reprodução local. Acrescentar uma regressão que compare os quatro campos depois de um passo e outra que preserve uma câmera substituta. A segunda ainda não foi executada. Nenhum log privado acompanha a minuta.

## Auditoria e decisões de implementação

O [catálogo](../docs/SKILLS.md) foi confrontado com o manifesto, as descrições de ativação e os critérios de aceitação. As 35 descrições são distintas. Uma triagem lexical da base v0.5.1 comparou os 595 pares de corpos após a instrução de projeto, sem a referência final, usando conjuntos de palavras inglesas de quatro ou mais letras. Os maiores índices de Jaccard foram dungeon-runs / multi-place (0,174), data / inventory (0,173) e cross-platform / ui-ux (0,146). A similaridade orienta a inspeção, sem decidir equivalência funcional. A tabela omite o prefixo roblox-.

| Grupo | Responsabilidades e decisão |
| --- | --- |
| Produção visual (5) | art-direction aprova o alvo, blender cuida da geometria, character-design da silhueta, animation do tempo e vfx da leitura do efeito. Ampliar as três últimas com os critérios do Faroleiro. |
| Mundo e acesso (4) | world-builder valida rotas, audio valida mixagem, cross-platform cobre dispositivos e ui-ux governa foco. Acrescentar a disputa de modais apenas em ui-ux. |
| Progressão (5) | dungeon-runs isola partidas, enemy-ai decide perseguição, daily-progression trata janelas, training-loop trata conversão e live-expansion mantém conteúdo permanente. Acrescentar carga escalonada em enemy-ai. |
| Sistemas de jogo (4) | game-design avalia o ciclo, combat resolve golpes, inventory controla itens e procedural-generation gera regiões. Concentrar imunidade em combat. |
| Operação (4) | economy acompanha saldos, monetization processa recibos, analytics mede eventos e liveops controla duração. Nenhum novo responsável por recompensas. |
| Arquitetura (7) | architect define dependências, luau contratos, security confiança, data persistência, multiplayer replicação, streaming residência e multi-place transferências. Separar transferência de servidor da retomada de trabalho humano. |
| Entrega (6) | studio-mcp executa operações autorizadas, rojo sincroniza fontes e release decide publicação. performance recebe limites de escala, testing recebe estratégias de bots e checkpoint-workflow recebe aprendizado privado opcional. |

**Reuso dos oito módulos** — StateMachine e ResourceCleaner fizeram a arbitragem e a liberação de foco. DistanceBudget, TargetSelector, PerceptionController e PerformanceBudget sustentaram o teste de decisões. RateLimiter limitou os bots. LootRoller permanece na demonstração de sorteio determinístico para não introduzir aleatoriedade no combate. Nenhuma API mudou. Os oito arquivos e os testes de contrato existentes foram preservados.

## Distribuição e critérios de passagem

Com Python 3.10+, rode `python scripts/package.py DESTINO_NOVO` e `python tests/test_packages.py`. A raiz do destino deve ser nova. Confirme o hash do ZIP com `Get-FileHash -Algorithm SHA256 -LiteralPath CAMINHO` contra SHA256SUMS. Inspecione o índice PACKAGE.json após extrair. O ZIP usa ordem fixa, data fixa e armazenamento sem compressão. A garantia de repetibilidade vale para os mesmos bytes de entrada. O arquivo de checksums não tem assinatura.

| Arquivo 0.6.0-dev | Uso e limite |
| --- | --- |
| full | Três componentes, instalador original, módulos, exemplos e plugin. Não inclui os experimentos. |
| claude / codex | Cada pacote fixa um único destino e delega a instalação ao script original. Evita exigir os dois clientes. |
| luau | Oito módulos, exemplos independentes e verificações. A importação para o Studio continua explícita. |
| studio | Modelo idêntico ao da v0.5.1, instruções e licença. O arquivo direto da release continua sendo o caminho mais curto. |

**Validado localmente** — Duas gerações produziram os mesmos bytes nos cinco ZIPs. Foram verificados os hashes de arquivos e pacotes, recusa de destino existente, separação por cliente, prévia, ausência antes de instalar, instalação seletiva, verificação e preservação de edição em Windows PowerShell 5.1 e PowerShell 7. Os exemplos do pacote Luau rodaram em Lune, incluindo o exemplo do guia com importação relativa. A regressão cobriu 35 skills e 50 arquivos por cliente, 41 verificações básicas, 57 avançadas, 11 simulações de recuperação, seis testes de contrato, 18 casos Lua do núcleo e adaptador simulado, empacotamento do plugin e testes do instalador nas duas versões. Sem CI remoto nesta missão.

**Não testado** — Adoção em uma máquina externa, descoberta em sessões novas de ambos os clientes, tempo de primeira instalação e ensaio pareado com IA. O [protocolo](../benchmarks/README.md) ganhou preparação de pares e calibração. Os testes originais detectaram 0/2 mutações e uma extensão sintética detectou 2/2 nas duas condições. A extensão foi escrita antecipadamente. Não há amostras de agentes, ganho de tempo, tokens ou superioridade demonstrada.

**Ordem proposta para v0.6.0**

1. Revisar os nove fluxos, o prompt e os cinco pacotes. Testar com desenvolvedores iniciantes em perfis limpos. Cronometrar da seleção do componente ao primeiro resultado verificado, contar intervenções e separar tempo de download. Poucos minutos é uma meta interna.
2. Reproduzir o pico em 50 peças com o controle vazio alternado e profiler, depois avaliar uma cena com NPCs reais e clientes. Verificar o modal por teclado, toque e controle. Comparar o personagem sob câmera idêntica e validar troca de câmera no meio da tomada.
3. Executar os pares cegos antes de divulgar diferenças de eficiência. Só elevar uma política a módulo público após dois usos independentes, contrato de ciclo de vida, testes de erro e revisão de manutenção. Manter o aprendizado manual até validar privacidade, retenção, correção e exclusão.
