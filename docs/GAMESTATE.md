# GameState — contrato de dados

Autoload em `scripts/autoload/GameState.gd`, acessível de qualquer cena pelo nome `GameState`.
Referência: GDD v1.4. Issue #4 (Sprint 1).

## Variáveis

| Variável | Tipo | Significado |
|---|---|---|
| `current_level` | `String` | id da fase, igual ao `id` em `data/recipes_gdd14.json` (`bloco_m`, `bloco_t`, `bloco_h`, `student_center`) |
| `recipe_ids` | `Array[String]` | ids dos 5 ingredientes-alvo da fase (ex.: `onion`, `tomato`) |
| `collected_ids` | `Array[String]` | tudo que o jogador coletou, na ordem (cada coleta consome uma vaga) |
| `correct_count` | `int` | acertos únicos |
| `wrong_count` | `int` | erros |
| `score` | `int` | +10 por acerto único, -5 por erro (não define aprovação) |
| `unlocked_levels` | `Array[String]` | ids das fases liberadas; começa com `["bloco_m"]` |

## Funções

| Função | Quem usa | O que faz |
|---|---|---|
| `start_level(level_id, targets)` | RecipePreview | define a fase e a receita e zera os contadores |
| `register_collection(ingredient_id) -> bool` | CollisionLevel | registra uma coleta; retorna `true` se foi acerto único. Depois da 5ª coleta, ignora chamadas extras (e emite um aviso) |
| `is_collection_full() -> bool` | CollectionLevel | `true` quando as 5 vagas foram usadas; use para encerrar a fase |
| `get_accuracy_percent() -> int` | ResultScreen | acertos únicos / 5 × 100 (provisório, refinado na #8) |
| `is_approved() -> bool` | ResultScreen | `true` se Accuracy ≥ 70% (provisório, refinado na #8) |
| `load_preview_data(success)` | ResultScreen | dados de teste para rodar a cena sozinha |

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

1. **Coleta repetida:** pegar duas vezes o mesmo ingrediente correto conta como erro (-5) ou como vaga gasta sem pontuar? Hoje conta como erro.
2. **`current_level`** usa o `id` do JSON (`bloco_m`), não o `display_name`. Ok para todos?
3. O estado não é salvo em disco; o salvamento é do Victor (Sprint 4).
