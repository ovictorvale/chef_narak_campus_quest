# Pause Menu, Options, Credits e Encerramento — Sprint 4

**Issue:** #16 — Implementar Pause Menu, Credits e encerramento.

## Mapa de navegação

| De | Ação | Para |
|---|---|---|
| MainMenu | Credits | Credits |
| MainMenu | Options | painel Options (sobre o menu) |
| Credits | Back to Menu / Esc | MainMenu |
| RecipePreview ou CollectionLevel | Esc | PauseMenu (jogo pausado) |
| PauseMenu | Resume / Esc | retoma o jogo |
| PauseMenu | Restart Level | RecipePreview do mesmo bloco, contadores zerados |
| PauseMenu | Return to Map | CampusMap |
| PauseMenu | Options | painel Options (Esc ou Back voltam ao menu de pausa) |
| ResultScreen (aprovado em bloco comum) | Return to Map | CampusMap |
| ResultScreen (aprovado no último bloco) | Finish | Ending |
| ResultScreen (reprovado) | Retry | RecipePreview do mesmo bloco |
| Ending | View Credits | Credits |
| Ending | Return to Map | CampusMap |
| Ending | Main Menu | MainMenu |

## PauseMenu

- Cena `scenes/pause_menu/PauseMenu.tscn` registrada como **autoload** no `project.godot`, com nome `PauseMenu`.
- A tecla **Esc** (ação `ui_cancel`) pausa e retoma. Só funciona em `RecipePreview` e `CollectionLevel`; nas demais telas o Esc não faz nada.
- A pausa usa `get_tree().paused`. O cronômetro de 10 s da RecipePreview e o movimento do Narak ficam congelados.
- O menu usa `process_mode = Always`, por isso continua respondendo com o jogo pausado.
- **Restart Level** chama `GameState.restart_current_level()` e abre a RecipePreview do mesmo bloco.
- Se a cena mudar com o jogo pausado (por exemplo, o fim da coleta), a pausa é solta automaticamente, para não deixar a próxima tela congelada.

## Options

- Cena `scenes/options/OptionsPanel.tscn`, usada pelo MainMenu e pelo PauseMenu.
- **Master volume** (0 a 100%, 0 muta o barramento) e **Fullscreen**.
- As opções valem durante a execução e não são gravadas em disco.

## Credits

- Cena `scenes/credits/Credits.tscn`, com os quatro integrantes em ordem alfabética:
  - Felipe de Figueiredo Chaves Barbosa
  - Pedro Lucas Dias Freitas
  - Tiago Pascoal Vieira
  - Victor Menezes do Vale
- Os nomes estão escritos direto na cena, e o teste `scripts/tests/ending_test.gd` confere cada um.

## Ending

- Cena `scenes/ending/Ending.tscn`, aberta pelo botão **Finish** da ResultScreen depois de aprovação no `student_center`.
- Oferece acesso aos créditos, ao mapa e ao menu inicial.

## Como testar

1. **Pausa:** jogue até a RecipePreview, aperte Esc e confira que o cronômetro para; aperte Esc de novo e confira que ele continua. Repita na coleta: o Narak deve parar e voltar a andar.
2. **Restart Level:** na pausa, clique em Restart Level. Deve abrir a RecipePreview do mesmo bloco com 10 s.
3. **Return to Map:** na pausa, clique em Return to Map. Deve abrir o CampusMap, com o jogo despausado.
4. **Options:** na pausa e no menu inicial, abra Options, mexa no volume e na tela cheia, e volte com Back ou Esc.
5. **Credits:** no menu inicial, clique em Credits e confira os quatro nomes. Back volta ao menu.
6. **Encerramento:** abra `ResultScreen.tscn`, defina `Preview Level` como `student_center` e `Preview Hits` como `4`, rode com F6 e clique em Finish. Depois restaure a cena com `git restore scenes/result_screen/ResultScreen.tscn`, caso o Godot tenha gravado os valores.
7. **Testes automáticos:** abra `scripts/tests/ending_test.gd` e use Arquivo → Executar (Ctrl+Shift+X). A aba Saída deve terminar com `TODOS OS TESTES PASSARAM`.

## Arquivos alterados em telas de outros integrantes

- `scripts/main_menu/main_menu.gd`: os botões Credits e Options deixaram de mostrar "available soon" e passaram a abrir as telas reais.
- `project.godot`: nova linha no bloco `[autoload]`.
