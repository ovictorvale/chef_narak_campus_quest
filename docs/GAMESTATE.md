# GameState — contrato de dados

Autoload em `scripts/autoload/GameState.gd`, acessível de qualquer cena pelo nome `GameState`.
Referência: GDD v1.4. Issues #4 (Sprint 1) e #8 (Sprint 2).

## Variáveis

| Variável           | Tipo              | Significado                                                                                                            |
| ------------------- | ----------------- | ---------------------------------------------------------------------------------------------------------------------- |
| `current_level`   | `String`        | id da fase, igual ao `id` em `data/recipes_gdd14.json` (`bloco_m`, `bloco_t`, `bloco_h`, `student_center`) |
| `recipe_ids`      | `Array[String]` | ids dos 5 ingredientes-alvo da fase (ex.: `onion`, `tomato`)                                                       |
| `collected_ids`   | `Array[String]` | tudo que o jogador coletou, na ordem (cada coleta consome uma vaga)                                                    |
| `correct_count`   | `int`           | acertos únicos                                                                                                        |
| `wrong_count`     | `int`           | erros                                                                                                                  |
| `score`           | `int`           | +10 por acerto único, -5 por erro (não define aprovação)                                                           |
| `unlocked_levels` | `Array[String]` | ids das fases liberadas; começa com `["bloco_m"]`                                                                   |

## Funções

| Função                                       | Quem usa        | O que faz                                                                                                                                                                   |
| ---------------------------------------------- | --------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `start_level(level_id, targets)`             | RecipePreview   | define a fase e a receita e zera os contadores                                                                                                                              |
| `register_collection(ingredient_id) -> bool` | CollectionLevel | registra uma coleta; retorna `true` se foi acerto único (pertence à receita e ainda não foi coletado). Depois da 5ª coleta, ignora chamadas extras (e emite um aviso) |
| `is_collection_full() -> bool`               | CollectionLevel | `true` quando as 5 vagas foram usadas; use para encerrar a fase                                                                                                           |
| `get_accuracy_percent() -> int`              | ResultScreen    | Accuracy = acertos únicos / quantidade de alvos × 100, arredondada; 0 se não há receita carregada                                                                       |
| `is_approved() -> bool`                      | ResultScreen    | `true` se Accuracy ≥ 70%; o score nunca entra nessa decisão                                                                                                             |
| `load_preview_data(hits)`                    | ResultScreen    | dados de teste com `hits` acertos (0 a 5) para rodar a cena sozinha                                                                                                       |

## Accuracy e aprovação (Sprint 2)

- **Accuracy** = acertos únicos ÷ quantidade de alvos × 100.
- **Aprovação:** Accuracy ≥ 70% (com 5 alvos, na prática 4/5 = 80%).
- **Validação de pertencimento:** só é acerto o ingrediente que está em `recipe_ids`.
- **Acerto duplicado:** coletar de novo um ingrediente correto já coletado não aumenta a Accuracy; conta como erro e gasta a vaga.
- **Score** (+10 por acerto, -5 por erro) é só informativo e não substitui a Accuracy.

| Acertos | Accuracy | Resultado |
| ------- | -------- | --------- |
| 3/5     | 60%      | reprovado |
| 4/5     | 80%      | aprovado  |

### Como testar

1. **ResultScreen:** abra `scenes/result_screen/ResultScreen.tscn`, selecione o nó raiz, ajuste **Preview Hits** no Inspetor (3 ou 4) e rode com F6.
2. **Teste automático:** abra `scripts/tests/accuracy_test.gd` no editor de scripts e use Arquivo → Executar (Ctrl+Shift+X). A aba Saída deve terminar com `TODOS OS TESTES PASSARAM`.

## Como as cenas leem e alteram o estado

**Ler** (qualquer cena):

```gdscript
print(GameState.score)
label.text = "Correct: %d" % GameState.correct_count
```

**Alterar** — somente pelas funções, nunca atribuindo os contadores direto:

```gdscript
# RecipePreview (Pedro): ao iniciar a fase
GameState.start_level(stage["id"], stage["target_ingredients"])

# CollectionLevel (Felipe): a cada item coletado
var hit: bool = GameState.register_collection(item_id)

# CampusMap (Victor): ler as fases liberadas
if "bloco_t" in GameState.unlocked_levels:
	pass
```

Quem desbloqueia a próxima fase (alterar `unlocked_levels`) é o fluxo de desbloqueio do Victor; o GameState só guarda a lista.

## Pontos a confirmar com a equipe

1. **Coleta repetida:** pegar duas vezes o mesmo ingrediente correto conta como erro (-5) ou como vaga gasta sem pontuar? Hoje conta como erro (regra implementada e coberta pelo teste).
2. **`current_level`** usa o `id` do JSON (`bloco_m`), não o `display_name`. Ok para todos?
3. O estado não é salvo em disco; o salvamento é do Victor (Sprint 4).
