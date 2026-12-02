extends RefCounted
## Escolhe os 5 distratores de uma fase (Sprint 4, #15).
##
## Regra do GDD 1.4: o jogador deve distinguir os ingredientes pela MEMÓRIA, não pela cor.
## Se os distratores fossem sorteados livremente, uma fase poderia ter só alvos quentes e
## distratores verdes/azuis, e bastaria olhar a cor. Por isso cada alvo recebe, sempre que
## o catálogo permitir, um distrator da MESMA família de cor (tomato ↔ apple, egg ↔ rice...).
## Quando a família não tem sobra (ex.: cenoura e cebola são alvos), usa a família vizinha.

## Família de cor percebida de cada ícone de res://assets/ingredients/icons/.
const COLOR_FAMILY: Dictionary = {
	"apple": "red", "tomato": "red", "strawberry": "red", "beans": "red",
	"carrot": "orange", "onion": "orange",
	"cheese": "yellow", "corn": "yellow", "butter": "yellow",
	"bread": "brown", "potato": "brown", "chocolate": "brown", "chicken": "brown",
	"lettuce": "green", "cucumber": "green",
	"egg": "white", "flour": "white", "milk": "white", "rice": "white", "sugar": "white",
}

## Famílias vizinhas, da mais próxima para a mais distante.
const FALLBACK_FAMILIES: Dictionary = {
	"red": ["orange", "brown", "yellow"],
	"orange": ["brown", "yellow", "red"],
	"yellow": ["orange", "brown", "green"],
	"brown": ["orange", "yellow", "red"],
	"green": ["yellow", "white", "brown"],
	"white": ["yellow", "brown", "green"],
}


## Devolve `amount` ids distintos, todos fora de `targets`, escolhidos a partir de `catalog_ids`.
## Cada alvo (em ordem embaralhada) tenta primeiro um distrator da própria família de cor.
static func pick(targets: Array[String], catalog_ids: Array[String], amount: int) -> Array[String]:
	var pool: Array[String] = []
	for ingredient_id in catalog_ids:
		if ingredient_id not in targets and ingredient_id not in pool:
			pool.append(ingredient_id)
	pool.shuffle()

	var picked: Array[String] = []
	var shuffled_targets: Array[String] = targets.duplicate()
	shuffled_targets.shuffle()

	# 1ª passada: um distrator por alvo, da mesma família de cor ou de uma vizinha.
	for target_id in shuffled_targets:
		if picked.size() >= amount:
			break
		var match_id: String = _take_from_families(pool, _families_for(target_id))
		if match_id.is_empty():
			continue
		pool.erase(match_id)
		picked.append(match_id)

	# 2ª passada: completa com o que sobrou, caso o catálogo seja pequeno ou incompleto.
	while picked.size() < amount and not pool.is_empty():
		picked.append(pool.pop_back())

	return picked


static func family_of(ingredient_id: String) -> String:
	return str(COLOR_FAMILY.get(ingredient_id, ""))


static func _families_for(target_id: String) -> Array[String]:
	var ordered: Array[String] = []
	var own: String = family_of(target_id)
	if own.is_empty():
		return ordered
	ordered.append(own)
	for neighbor in FALLBACK_FAMILIES.get(own, []):
		ordered.append(str(neighbor))
	return ordered


static func _take_from_families(pool: Array[String], families: Array[String]) -> String:
	for family in families:
		for candidate in pool:
			if family_of(candidate) == family:
				return candidate
	return ""
