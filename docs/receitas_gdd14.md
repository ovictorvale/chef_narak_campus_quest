# Receitas e Ingredientes Oficiais — GDD 1.4

Documentação definitiva dos quatro blocos, listas de ingredientes em inglês, caminhos de sprites e regras de validação pedagógica do **Chef Narak: Campus Quest**.

## Premissas Obrigatórias (GDD 1.4)
* **Tempo de memorização:** 10 segundos no modo padrão (`memorization_seconds: 10`).
* **Vagas de coleta:** 5 slots (`GameState.SLOTS = 5`).
* **Itens gerados por fase:** 10 itens no cenário (5 ingredientes-alvo da receita + 5 distratores).
* **Visibilidade durante a coleta:** A lista da receita permanece oculta após a tela de memorização.
* **Critério de aprovação:** Accuracy $\ge 70\%$ (mínimo de 4 acertos em 5).
* **Escopo:** Sem loja, moedas, vidas, combate, inimigos ou montaria.

---

## Listas Definitivas por Bloco

### 1. Block M (`bloco_m`)
| ID | Palavra em Inglês | Sprite (`res://`) |
| :--- | :--- | :--- |
| `onion` | Onion | `res://assets/ingredients/icons_without_background/bloco_m/onion-removebg-preview.png` |
| `tomato` | Tomato | `res://assets/ingredients/icons_without_background/bloco_m/tomato-removebg-preview.png` |
| `egg` | Egg | `res://assets/ingredients/icons_without_background/bloco_m/egg-removebg-preview.png` |
| `carrot` | Carrot | `res://assets/ingredients/icons_without_background/bloco_m/carrot-removebg-preview.png` |
| `cheese` | Cheese | `res://assets/ingredients/icons_without_background/bloco_m/cheese-removebg-preview.png` |

### 2. Block T (`bloco_t`)
| ID | Palavra em Inglês | Sprite (`res://`) |
| :--- | :--- | :--- |
| `bread` | Bread | `res://assets/ingredients/icons_without_background/bloco_t/bread-removebg-preview.png` |
| `milk` | Milk | `res://assets/ingredients/icons_without_background/bloco_t/milk-removebg-preview.png` |
| `chicken` | Chicken | `res://assets/ingredients/icons_without_background/bloco_t/chicken-removebg-preview.png` |
| `potato` | Potato | `res://assets/ingredients/icons_without_background/bloco_t/potato-removebg-preview.png` |
| `rice` | Rice | `res://assets/ingredients/icons_without_background/bloco_t/rice-removebg-preview.png` |

### 3. Block H (`bloco_h`)
| ID | Palavra em Inglês | Sprite (`res://`) |
| :--- | :--- | :--- |
| `lettuce` | Lettuce | `res://assets/ingredients/icons_without_background/bloco_h/lettuce-removebg-preview.png` |
| `cucumber` | Cucumber | `res://assets/ingredients/icons_without_background/bloco_h/cucumber-removebg-preview.png` |
| `corn` | Corn | `res://assets/ingredients/icons_without_background/bloco_h/corn-removebg-preview.png` |
| `beans` | Beans | `res://assets/ingredients/icons_without_background/bloco_h/beans-removebg-preview.png` |
| `apple` | Apple | `res://assets/ingredients/icons_without_background/bloco_h/apple-removebg-preview.png` |

### 4. Student Center (`student_center`)
| ID | Palavra em Inglês | Sprite (`res://`) |
| :--- | :--- | :--- |
| `flour` | Flour | `res://assets/ingredients/icons_without_background/student_center/flour-removebg-preview.png` |
| `butter` | Butter | `res://assets/ingredients/icons_without_background/student_center/butter-removebg-preview.png` |
| `sugar` | Sugar | `res://assets/ingredients/icons_without_background/student_center/sugar-removebg-preview.png` |
| `strawberry` | Strawberry | `res://assets/ingredients/icons_without_background/student_center/strawberry-removebg-preview.png` |
| `chocolate` | Chocolate | `res://assets/ingredients/icons_without_background/student_center/chocolate-removebg-preview.png` |

---

## Regras de Sorteio de Distratores
* Os 5 distratores de cada fase são sorteados a partir de `ingredient_catalog` (`res://data/recipes_gdd14.json`), excluindo os 5 `target_ingredients` da fase ativa.
* Todos os 20 IDs são únicos no catálogo global; nenhum item distrator pertence à receita da fase atual.
* Os itens corretos e os distratores utilizam o mesmo padrão de renderização, sem bordas, brilhos ou cores que revelem a resposta antes da coleta.
