# Plano de desenvolvimento — Chef Narak: Campus Quest

Este arquivo organiza as **20 issues** em cinco sprints semanais. Referência: **GDD v1.4**. Prazos semanais são definidos pela equipe no kickoff; não há datas fixadas aqui.

## Equipe e responsabilidades

- **Victor Menezes do Vale (`@ovictorvale`):** MainMenu, CampusMap, desbloqueio, salvamento e documentação.
- **Pedro Lucas Dias Freitas (`@pedro-lucas-dias-freitas`):** RecipePreview, dados de receitas, temporizador, textos em inglês e acessibilidade. Aguardando acesso ao repositório.
- **Felipe Figueiredo Chaves Barbosa (`@Felip0za`):** CollectionLevel, Narak, geração de itens, colisões e testes de coleta. Issues atribuídas.
- **Tiago Pascoal Vieira (`@Tiagonizer`):** GameState, ResultScreen, Accuracy, pause, credits e QA/export. Aguardando acesso ao repositório.

## Distribuição semanal

| Sprint | Victor | Pedro | Felipe | Tiago | Meta verificável |
|---|---|---|---|---|---|
| 1 | #1 (3 pts) | #2 (3 pts) | #3 (5 pts) | #4 (5 pts) | Menu, RecipePreview, movimento e ResultScreen provisórios. |
| 2 | #5 (5 pts) | #6 (5 pts) | #7 (5 pts) | #8 (5 pts) | Seleção de bloco + receita inglesa de 5 itens + spawn + Accuracy. |
| 3 | #9 (5 pts) | #10 (5 pts) | #11 (5 pts) | #12 (3 pts) | Uma partida completa: mapa → 10 s → 5 coletas → resultado → mapa/retry. |
| 4 | #13 (5 pts) | #14 (5 pts) | #15 (3 pts) | #16 (5 pts) | Quatro blocos, conteúdo revisado, save, pausa e créditos. |
| 5 | #17 (3 pts) | #18 (3 pts) | #19 (3 pts) | #20 (3 pts) | Testes, documentação, acessibilidade e build Windows. |

**Balanceamento:** 5 issues e **21 story points para cada integrante** (84 no total). A estimativa pode ser recalibrada após cada revisão de sprint.

## Regras essenciais do jogo

1. O jogador escolhe o bloco disponível no CampusMap.
2. RecipePreview exibe **5 ingredientes em inglês**, durante **10 segundos** no modo padrão.
3. Após a contagem, a receita fica **oculta** durante a CollectionLevel.
4. Cada coleta consome **uma das 5 vagas**, independentemente de acerto ou erro.
5. Acerto único gera **+10 pontos**; erro gera **-5 pontos**; o score não define aprovação.
6. **Accuracy = acertos únicos / 5 × 100.** Uma fase só é concluída com Accuracy ≥70% (na prática, 4/5=80%).
7. Sucesso: liberar o próximo bloco e retornar ao mapa. Falha: repetir a fase desde RecipePreview.
8. Escopo exclui compras, moedas, vidas, combate, inimigos, montaria e minigame culinário.
9. Objetivo educacional principal: vocabulário em inglês; adicional: experiências curtas, previsíveis e acessíveis que exercitam atenção e memória, sem finalidade clínica.

## Fluxo e colaboração

- `main`: versão estável; `develop`: integração semanal; `feat/<descricao-curta>`: funcionalidade individual.
- Iniciar novas branches sempre a partir de `develop` atualizado.
- Commit em português no padrão Conventional Commits, por exemplo: `feat: cria tela inicial do jogo`.
- Cada issue deve resultar em uma PR para `develop` com resumo, teste realizado e referência `Closes #N` quando aplicável.
- Pelo menos **um integrante diferente** revisa cada PR antes do merge.
- Não modificar `project.godot`, GameState ou cenas de outro responsável sem combinar previamente.
- Ao final de cada sprint, executar o jogo pelo Godot, revisar as quatro entregas, corrigir bloqueios e registrar uma pequena demonstração.
- Status recomendados no GitHub Project: Backlog, In Progress, In Review, Done.

## Dependências críticas

- O contrato inicial de `GameState` (#4) deve ser discutido com os outros três integrantes já na Sprint 1.
- Pedro define os IDs das receitas (#6) utilizados pela validação (#8) e pela geração de ingredientes (#7).
- A Sprint 3 integra o fluxo completo (#9, #10, #11, #12), que deve permanecer executável em `develop`.
- A Sprint 4 amplia o conteúdo sobre esse fluxo sem criar mecânicas extras.

## Apresentação semanal

1. Mostrar a meta da sprint e as issues concluídas.
2. Executar a versão jogável da `develop`.
3. Mostrar um cenário de teste, incluindo um caso de erro quando já houver resultado.
4. Informar bugs, bloqueios e a meta da semana seguinte.

## Links

- [Issues por sprint](https://github.com/ovictorvale/chef_narak_campus_quest/issues)
- [Branch develop](https://github.com/ovictorvale/chef_narak_campus_quest/tree/develop)

## Acesso da equipe (verificado em 28/10/2026)

- Victor e Felipe têm acesso ao repositório e suas issues estão atribuídas.
- Pedro e Tiago precisam ser adicionados como colaboradores em **Settings → Collaborators and teams → Add people**, aceitar os convites e então receber as issues formalmente.
