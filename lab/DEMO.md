# Roteiro de gravação · Do golpe duplicado ao diagnóstico

**Abertura** — “Dois inimigos acertam o jogador no mesmo instante. Ele deve receber um golpe ou dois? Vou mudar uma regra, repetir a cena e mostrar onde o resultado muda.”

**História pessoal, se refletir a sua experiência** — “Houve um momento em que eu não sabia como continuar o projeto. O que me ajudou foi transformar cada problema em um teste que eu conseguia repetir. Foi daí que nasceu a ideia de compartilhar essas ferramentas.”

**English hook** — “Two enemies hit on the same tick. Should the player take damage once or twice? Let's replay the same hits under three different rules.”

Use uma área de trabalho limpa, notificações desativadas e somente arquivos fictícios. O material da branch é uma prévia local. Não anuncie a v0.6.0 como disponível. Para o público, aponte para a [release v0.5.1](https://github.com/ElectroRz/odyssey-devtools/releases/tag/v0.5.1) e o [README bilíngue](https://github.com/ElectroRz/odyssey-devtools). A v0.5.1 não inclui o laboratório.

| Cena | Ação reproduzível | O que dizer e mostrar |
| --- | --- | --- |
| 1 · Regra | Na branch local, rode `python lab/run.py combat`. | Destaque o primeiro golpe bloqueado no modo global. Mostre por que duas mortes com 0 de vida podem ter históricos diferentes. A política pertence ao jogo. |
| 2 · Instalação | No ZIP estável, siga o bloco 1 do [início rápido](../docs/START.md) em pasta vazia. Faça a prévia, instale e verifique uma skill. | Mostre o caminho relativo do cliente. Em nova sessão, use o prompt sobre dois inimigos. Só anuncie a descoberta se o cliente realmente indicar a skill. |
| 3 · Módulos | Rode `lune run examples/foundations.luau` no código estável. Troque a ordem das entradas em uma cópia descartável e explique o desempate por ID. | O resultado de referência é complete, east, leaf, 0.25. O sorteio usa um bilhete fixo de teste. |
| 4 · IA | Rode `python lab/run.py studio horde` na branch local. Revise e cole o código impresso na barra de comandos de um Baseplate novo em Edit. | Mostre o empate entre east e west e os filtros de alcance, cone e visibilidade. Compare o número de decisões no pico com o p50 e o p95. Use os valores da gravação. |
| 5 · Diagnóstico | Mostre [scene.csv](scene.csv) com o controle vazio e as três rodadas de 50 peças. | O último p95 superou 40 ms. Interrompemos o aumento de carga. Não sabemos a causa. Evite chamar essas peças de NPCs completos. |
| 6 · Arte | Execute [beacon.luau](beacon.luau) em um Baseplate descartável. Grave três segundos sem mover a câmera. Repita o comando para remover. Mude apenas reduced para true e compare. | Destaque a lente, o punho e o pulso de contato. Mostre a restauração da câmera. É um estudo de peças animadas. |
| 7 · Plugin | Em um Studio separado e vazio, siga o [guia](../docs/START.md). Selecione o modelo com duas peças ancoradas Twin, use Scan selection e Print. | Um grupo de nomes repetidos. A auditoria sugere o que investigar. Ela não mede FPS e não corrige o mapa. |
| 8 · QA e retomada | Rode `python lab/run.py bots` e `python lab/run.py handoff`. | O bot que só ataca não exercita a defesa. A retomada compara arquivos e evidências antes de avançar. Foram processos locais, sem uma comparação entre modelos. |

**Encerramento** — “Escolha uma tarefa pequena, teste em um projeto vazio e me conte qual problema você gostaria de transformar em uma verificação reproduzível.”

Para ensaiar, recorte a gravação ao painel de interesse antes de compartilhar. Oculte identificadores, nomes de usuário, chats, caminhos, notificações e jogos recentes. Não mostre telas de instalação pessoal ou referências internas. Peça autorização específica para qualquer exemplo enviado por terceiros.
