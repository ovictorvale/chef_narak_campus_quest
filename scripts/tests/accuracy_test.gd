@tool
extends EditorScript
## Teste da Accuracy e da regra de aprovação (Sprint 2, #8).
## Como rodar: abra este arquivo no editor de scripts e use
## Arquivo → Executar (Ctrl+Shift+X). O resultado aparece na aba Saída.

const GameStateScript := preload("res://scripts/autoload/GameState.gd")

var _failures := 0


func _run() -> void:
	_failures = 0
	var gs: Node = GameStateScript.new()

	# 3/5 = 60% e reprovação
	gs.load_preview_data(3)
	_check("3/5 acertos únicos", gs.correct_count == 3)
	_check("3/5 = 60%", gs.get_accuracy_percent() == 60)
	_check("3/5 reprova", not gs.is_approved())

	# 4/5 = 80% e aprovação
	gs.load_preview_data(4)
	_check("4/5 = 80%", gs.get_accuracy_percent() == 80)
	_check("4/5 aprova", gs.is_approved())

	# Extremos
	gs.load_preview_data(5)
	_check("5/5 = 100% e aprova", gs.get_accuracy_percent() == 100 and gs.is_approved())
	gs.load_preview_data(0)
	_check("0/5 = 0% e reprova", gs.get_accuracy_percent() == 0 and not gs.is_approved())

	# Validação de pertencimento: ingrediente fora da receita é erro
	gs.load_preview_data(0)
	gs.start_level("bloco_m", ["onion", "tomato", "egg", "carrot", "cheese"])
	_check("fora da receita não é acerto", not gs.register_collection("bread"))
	_check("fora da receita conta como erro", gs.wrong_count == 1 and gs.correct_count == 0)

	# Proteção contra acerto duplicado
	gs.start_level("bloco_m", ["onion", "tomato", "egg", "carrot", "cheese"])
	_check("1ª coleta de onion é acerto", gs.register_collection("onion"))
	_check("2ª coleta de onion NÃO é acerto", not gs.register_collection("onion"))
	_check("duplicado não aumenta a Accuracy", gs.correct_count == 1 and gs.get_accuracy_percent() == 20)

	# Limite de vagas
	gs.start_level("bloco_m", ["onion", "tomato", "egg", "carrot", "cheese"])
	for id in ["onion", "tomato", "egg", "carrot", "cheese", "bread"]:
		gs.register_collection(id)
	_check("6ª coleta é ignorada", gs.collected_ids.size() == 5 and gs.correct_count == 5)

	# Score não decide aprovação: 3 acertos + 2 erros dá 20 pontos, mas reprova
	gs.load_preview_data(3)
	_check("score positivo não aprova", gs.score > 0 and not gs.is_approved())

	gs.free()
	if _failures == 0:
		print("TODOS OS TESTES PASSARAM")
	else:
		print("FALHARAM %d TESTE(S)" % _failures)


func _check(test_name: String, condition: bool) -> void:
	if condition:
		print("PASSOU: ", test_name)
	else:
		print("FALHOU: ", test_name)
		_failures += 1
