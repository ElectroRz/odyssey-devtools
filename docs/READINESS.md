# v0.6.0 · Creative Intelligence & Developer Experience

**HOLD.** Local review after 74e1234dbd3112ffaf634a2ecfffbc791ca13376. v0.5.1 remains the published fallback. The five artifacts below have the dev channel. No stable v0.6.0 is implied.

**Parecer local** — Manter a publicação suspensa até a decisão do fundador sobre escopo e evidências externas. [Início rápido](START.md) · [Instalação assistida](ASSISTED_INSTALL.md) · [Validação anterior](../lab/play/README.md).

| Escopo | Estado e evidência | Limite |
| --- | --- | --- |
| Skills e instalador | Candidato. 35 skills, 50 arquivos por cliente, manifesto e espelhos verificados. Instalador da v0.5.1 intacto | A descoberta pelo Codex foi observada na rodada anterior. Claude Code indisponível nesta máquina |
| Oito módulos Luau | Estáveis na v0.5.1. Conteúdo e APIs preservados | A importação das oito fontes foi verificada no Studio. Não implica adequação a um jogo específico |
| Plugin | Estável na v0.5.1. Mesmo modelo e fontes | Aviso de asset independente ainda sem origem confirmada |
| Full / Claude / Codex | Candidatos. 70 / 56 / 56 entradas no ZIP, incluindo o índice. Seleção, reinstalação, prévia, conflito e verificação nos dois PowerShell | Claude é verificado no sistema de arquivos. O wrapper fixa o cliente |
| Luau / Studio | Candidatos. 17 / 4 entradas. Fontes, exemplos e modelo originais | Instalação manual. Não incluir a pasta de laboratório |
| LAB-01 a LAB-06 | Experimentais, fora dos cinco pacotes | Combate e UI parciais, bots simulados, personagem sem aprovação, retomada entre processos locais |
| Learning Loop | Orientação opcional na skill de checkpoint. A demonstração sintética fica no laboratório | Revisão humana do conteúdo e autorização explícita do destino são etapas distintas. Sem envio automático |
| Benchmark de agentes | Pendente. [Protocolo e fixtures](../benchmarks/README.md) preservados | Sem comparação de produtividade, tokens ou superioridade |

## Portões de publicação

1. Validar o job Ubuntu autorizado na revisão exata. O [CI](../.github/workflows/ci.yml) usa o Lune com hash fixado, pwsh, instalação isolada, cinco pacotes, testes dos exemplos e sha256sum. Não executado remotamente nesta missão. O transporte local de teste não cobre downloads públicos. Conferir [testes dos pacotes](../tests/test_packages.py) e recriar com `python scripts/package.py NOVO_DIRETORIO`. Comparar os bytes com o índice e SHA256SUMS de origem confiável.
2. Claude Code em perfil temporário independente, sem skills globais, memórias ou jogos existentes. Extrair o pacote fora do projeto. Em projeto vazio, rodar `./install.ps1 -Project $project -WhatIf`, revisar, instalar e repetir com `-Verify`. Reiniciar o cliente na raiz correta. Comparar os 35 nomes disponibilizados pelo próprio cliente com payload/skills.json, verificar a resolução de uma referência e registrar versão, ausentes e duplicatas. Se o ambiente não permitir, o fundador deve decidir se aceita compatibilidade parcial.
3. Revisar os dois quadros do Faroleiro (preparação e impacto, hashes abaixo). Registrar decisão sobre silhueta, leitura do punho e brilho próximo da lente. Tratar a aprovação visual separadamente da autorização de release. O estudo pode permanecer fora da distribuição.
4. Antes de certificar hordas, usar uma máquina estável, registrar hardware, nível gráfico, câmera, tráfego e atividade concorrente. Repetir primeiro o controle vazio com câmera verificada e perfilador. Interromper acima de 40 ms de p95 do cliente ou servidor, 100 ms no pior quadro ou 2 ms no p95 da IA. Controlar memória acumulada além do limite por rodada. Verificar remoção de todos os atores. Só depois comparar 10, 25 e 50 com ordem alternada, mesmo alvo, visibilidade e janelas. Não liberar 100 ou 150 sem nova decisão.

A [série inicial](../lab/play/auto.csv) observou p95 de reação de 51,55 ms alinhado e 187,35 ms escalonado com 50 NPCs. A câmera automática limita comparações. A IA excedeu o limite com 100. O [controle corrigido](../lab/play/fixed.csv) parou vazio. Nenhuma nova carga foi executada. Estes resultados restringem alegações sobre desempenho e não impedem pesquisa independente.

## Auditoria e reversão

Revisão de escopo e procedência do código, licença MIT, modelo, oito módulos e conteúdo dos ZIPs. Conferência por lista de arquivos e padrões de caminhos pessoais, nomes privados e segredos conhecidos. Nenhum achado nas verificações. Não constitui auditoria jurídica. Sem assets novos nos pacotes. As capturas são locais e não integram os arquivos públicos.

- cue.jpg · `339aa72fe655b06138cfd13b55ff81f170c4c8c62e85dcedf18cebf85ae9fa92`
- strike.jpg · `9072bf7a8fec6f3e18fc2b46546eaf8ca3a4bfc920ff3b8f29fb46b021114848`

Em caso de conflito, interromper. Comparar o backup aprovado com a versão anterior, restaurar apenas os arquivos autorizados e verificar com o manifesto daquela versão. Não atualizar usuários a partir dos ZIPs de pesquisa.
