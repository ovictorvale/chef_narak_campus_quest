
# GameState — contrato de dados

Autoload em `scripts/autoload/GameState.gd`, acessível de qualquer cena pelo nome `GameState`.

Referência: GDD v1.4. Issues #4 (Sprint 1), #8 (Sprint 2), #12 (Sprint 3), #13 e #16 (Sprint 4).

## Variáveis

| Variável | Tipo | Significado |
|---|---|---|
| `current_level` | `String` | ID da fase atual: `bloco_m`, `bloco_t`, `bloco_h` ou `student_center` |
| `recipe_ids` | `Array[String]` | IDs dos cinco ingredientes-alvo |
| `collected_ids` | `Array[String]` | Ingredientes coletados na tentativa atual |
| `correct_count` | `int` | Quantidade de acertos únicos |
| `wrong_count` | `int` | Quantidade de erros |
| `score` | `int` | +10 por acerto único e -5 por erro |
| `unlocked_levels` | `Array[String]` | Blocos desbloqueados, começando com `["bloco_m"]` |
| `completed_levels` | `Array[String]` | Blocos concluídos com aprovação |
| `pending_map_transition` | `String` | Próximo bloco cuja animação de desbloqueio ainda precisa ser executada |

## Funções

| Função | Responsabilidade |
|---|---|
| `start_level(level_id, targets)` | Inicia a fase e reinicia os contadores da tentativa |
| `register_collection(ingredient_id)` | Registra uma escolha e identifica acerto ou erro |
| `is_collection_full()` | Verifica se as cinco vagas foram utilizadas |
| `get_accuracy_percent()` | Calcula a porcentagem de acertos únicos |
| `is_approved()` | Verifica se a Accuracy é de pelo menos 70% |
| `restart_current_level()` | Reinicia a tentativa do bloco atual |
| `get_next_level_id(level_id)` | Identifica o próximo bloco da progressão |
| `is_last_level(level_id)` | Informa se o bloco (ou, sem argumento, o bloco atual) é o último da progressão; a ResultScreen usa para abrir o encerramento |
| `unlock_next_level()` | Desbloqueia o próximo bloco, sem duplicá-lo |
| `consume_pending_map_transition()` | Consome a animação pendente do mapa |
| `record_victory()` | Registra a conclusão, desbloqueia o próximo bloco e salva o progresso |
| `reset_progress()` | Restaura o estado inicial da partida na memória |
| `new_game()` | Reinicia o progresso e grava um novo save |
| `save_progress()` | Salva os dados de progressão em arquivo JSON |
| `load_progress()` | Valida e recupera os dados do arquivo de salvamento |
| `load_preview_data(hits)` | Prepara dados simulados para testes da ResultScreen |

## Accuracy e aprovação (Sprint 2)

- **Accuracy:** acertos únicos ÷ quantidade de ingredientes-alvo × 100.
- **Aprovação:** Accuracy maior ou igual a 70%.
- Com cinco ingredientes-alvo, são necessários pelo menos quatro acertos.
- Ingredientes repetidos não geram novos acertos.
- Erros também consomem vagas.
- O score é informativo e não substitui a Accuracy.

| Acertos | Accuracy | Resultado |
|---|---|---|
| 3/5 | 60% | Reprovado |
| 4/5 | 80% | Aprovado |
| 5/5 | 100% | Aprovado |

### Como testar

Abra `scenes/result_screen/ResultScreen.tscn`, configure `Preview Hits` no Inspetor e execute com F6.

O arquivo `scripts/tests/accuracy_test.gd` também permite verificar as regras de pontuação e aprovação.

## Resultado, Retry e progressão (Sprint 3)

| Resultado | Botão | Comportamento |
|---|---|---|
| Derrota | Retry | Reinicia a RecipePreview do mesmo bloco |
| Vitória | Return to Map | Registra a conclusão, salva o progresso e retorna ao CampusMap |

A ResultScreen chama `GameState.record_victory()` quando a fase é concluída com aprovação.

Essa função registra o bloco em `completed_levels`, executa `unlock_next_level()` e chama `save_progress()`.

A animação do CampusMap é controlada por `pending_map_transition` e não deve ser repetida após carregar uma partida salva.

No último bloco, `student_center`, não existe uma próxima fase. Entretanto, sua conclusão é registrada normalmente em `completed_levels`.

### Como testar

- **Derrota:** concluir uma fase com menos de quatro acertos e verificar o botão Retry.
- **Vitória:** concluir uma fase com quatro ou cinco acertos e verificar o desbloqueio seguinte.
- **Teste isolado:** executar a ResultScreen com F6 para visualizar resultados simulados.

Os dados simulados da execução isolada com F6 não devem alterar o progresso salvo.

O arquivo `scripts/tests/flow_test.gd` contém testes das regras de progressão da Sprint 3.

## Persistência de progresso (Sprint 4 — Issue #13)

O progresso é armazenado em:

`user://progress.json`

O arquivo contém a versão do formato e as listas de blocos desbloqueados e concluídos.

Exemplo após concluir o Block M:

```json
{
  "version": 1,
  "unlocked_levels": [
	"bloco_m",
    "bloco_t"
  ],
  "completed_levels": [
    "bloco_m"
  ]
}
```

### New Game

O menu chama `GameState.new_game()`.

Essa função reinicia os dados da partida e cria um novo salvamento contendo apenas o Block M desbloqueado.

### Load Game

O menu chama `GameState.load_progress()`.

A função verifica:

- Existência do arquivo.
- Formato JSON válido.
- Versão suportada.
- Tipos dos campos.
- Ordem e consistência dos blocos desbloqueados e concluídos.

Se o arquivo não for válido, o carregamento é rejeitado e o jogador permanece no menu inicial.

### Salvamento automático

Após uma vitória real, a ResultScreen chama:

```gdscript
GameState.record_victory()
```

O progresso é gravado em disco para que permaneça disponível mesmo após encerrar o jogo.

Os dados temporários da coleta, como pontuação e ingredientes coletados, não são persistidos.

### CampusMap

O CampusMap utiliza:

- `unlocked_levels` para determinar quais blocos podem ser selecionados.
- `completed_levels` para apresentar os indicadores de conclusão.
- `pending_map_transition` para executar animações de desbloqueio quando necessário.

A conclusão do Student Center é apresentada corretamente, mesmo sem existir uma fase seguinte.

Para detalhes adicionais, consultar `docs/SAVE_PROGRESS.md`.

## Como as cenas acessam o GameState

### RecipePreview

```gdscript
GameState.start_level(stage_id, target_ingredients)
```

### CollectionLevel

```gdscript
var hit: bool = GameState.register_collection(item_id)
```

### ResultScreen

```gdscript
if GameState.is_approved():
	GameState.record_victory()
```

### CampusMap

```gdscript
if "bloco_t" in GameState.unlocked_levels:
	pass

if "bloco_m" in GameState.completed_levels:
	pass
```

### MainMenu

```gdscript
GameState.new_game()
GameState.load_progress()
```

## Testes de persistência realizados

- New Game inicia uma partida com somente o Block M desbloqueado.
- Load Game recupera o progresso armazenado.
- O progresso persiste após fechar e reabrir o jogo.
- Uma vitória desbloqueia o próximo bloco.
- Blocos ainda não desbloqueados permanecem bloqueados.
- New Game reinicia o progresso salvo.
- Arquivos inexistentes são tratados sem interromper o jogo.
- Arquivos JSON inválidos são rejeitados.
- O CampusMap apresenta os quatro blocos concluídos com um save de teste.

## Observações

O salvamento é local e utiliza o diretório de dados do usuário do Godot.

Não há integração com armazenamento em nuvem ou contas de usuário.

O formato do salvamento corresponde à versão 1, conforme documentado em `docs/SAVE_PROGRESS.md`.

O sistema mantém as regras definidas no GDD v1.4.

## Encerramento do jogo (Sprint 4, #16)

Quando o jogador é aprovado no último bloco (`student_center`), a ResultScreen mostra o botão **Finish** no lugar de **Return to Map**, e ele abre a cena `Ending`.

A decisão usa `GameState.is_approved()` e `GameState.is_last_level()`. O menu de pausa, a tela de créditos e o encerramento estão descritos em `docs/PAUSE_CREDITS.md`.

Para testar sem jogar os quatro blocos, abra `ResultScreen.tscn`, defina `Preview Level` como `student_center` e `Preview Hits` como `4` e execute com F6.
