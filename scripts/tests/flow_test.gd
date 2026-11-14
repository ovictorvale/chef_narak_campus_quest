@tool
extends EditorScript
## Teste do fluxo de resultado (Sprint 3, #12): Retry, Return to Map e progressão.
## Como rodar: abra este arquivo no editor de scripts e use
## Arquivo → Executar (Ctrl+Shift+X). O resultado aparece na aba Saída.

const GameStateScript := preload("res://scripts/autoload/GameState.gd")

var _failures := 0


func _run() -> void:
	_failures = 0
	var gs: Node = GameStateScript.new()

	# Retry: mesma receita, contadores e itens coletados zerados
	gs.load_preview_data(3)
	_check("antes do retry: 3 acertos, 2 erros", gs.correct_count == 3 and gs.wrong_count == 2)
	gs.restart_current_level()
	_check("retry mantém o bloco", gs.current_level == "bloco_m")
	_check("retry mantém a receita", gs.recipe_ids == ["onion", "tomato", "egg", "carrot", "cheese"])
	_check("retry zera acertos, erros e score", gs.correct_count == 0 and gs.wrong_count == 0 and gs.score == 0)
	_check("retry limpa os itens coletados", gs.collected_ids.is_empty())
	_check("retry libera as 5 vagas", not gs.is_collection_full())

	# Contadores não vazam: nova tentativa começa do zero e conta normalmente
	gs.register_collection("onion")
	_check("nova tentativa conta do zero", gs.correct_count == 1 and gs.collected_ids.size() == 1)

	# Retry sem bloco definido não quebra
	gs.current_level = ""
	gs.restart_current_level()
	_check("retry sem bloco não altera nada", gs.correct_count == 1)

	# Progressão: vitória libera o próximo bloco, uma vez só
	gs.unlocked_levels.assign(["bloco_m"])
	gs.load_preview_data(4)
	_check("4/5 aprova", gs.is_approved())
	_check("libera bloco_t", gs.unlock_next_level() == "bloco_t")
	_check("bloco_t ficou liberado", "bloco_t" in gs.unlocked_levels)
	_check("liberar de novo não duplica", gs.unlock_next_level() == "" and gs.unlocked_levels.count("bloco_t") == 1)
	_check("bloco_m continua liberado", "bloco_m" in gs.unlocked_levels)

	# Derrota não libera nada (a ResultScreen só chama unlock quando aprova)
	gs.unlocked_levels.assign(["bloco_m"])
	gs.load_preview_data(3)
	_check("3/5 reprova", not gs.is_approved())
	_check("sem vitória, nada novo liberado", gs.unlocked_levels == ["bloco_m"])

	# Ordem completa e último bloco
	_check("bloco_t -> bloco_h", gs.get_next_level_id("bloco_t") == "bloco_h")
	_check("bloco_h -> student_center", gs.get_next_level_id("bloco_h") == "student_center")
	_check("student_center não tem próximo", gs.get_next_level_id("student_center") == "")
	_check("bloco desconhecido não tem próximo", gs.get_next_level_id("xyz") == "")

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
