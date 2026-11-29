@tool
extends EditorScript
## Teste do encerramento e dos créditos (Sprint 4, #16).
## Como rodar: abra este arquivo no editor de scripts e use
## Arquivo → Executar (Ctrl+Shift+X). O resultado aparece na aba Saída.

const GameStateScript := preload("res://scripts/autoload/GameState.gd")
const CREDITS_SCENE: PackedScene = preload("res://scenes/credits/Credits.tscn")

const EXPECTED_NAMES: Array[String] = [
	"Felipe de Figueiredo Chaves Barbosa",
	"Pedro Lucas Dias Freitas",
	"Tiago Pascoal Vieira",
	"Victor Menezes do Vale",
]

var _failures := 0


func _run() -> void:
	_failures = 0
	var gs: Node = GameStateScript.new()

	# Último bloco
	_check("student_center é o último bloco", gs.is_last_level("student_center"))
	_check("bloco_m não é o último", not gs.is_last_level("bloco_m"))
	_check("bloco_t não é o último", not gs.is_last_level("bloco_t"))
	_check("bloco_h não é o último", not gs.is_last_level("bloco_h"))
	_check("id desconhecido não é o último", not gs.is_last_level("xyz"))

	# Sem argumento, usa o bloco atual
	gs.current_level = ""
	_check("sem bloco atual não é o último", not gs.is_last_level())
	gs.current_level = "bloco_h"
	_check("bloco atual bloco_h não é o último", not gs.is_last_level())
	gs.current_level = "student_center"
	_check("bloco atual student_center é o último", gs.is_last_level())
	_check("último bloco não tem próximo", gs.get_next_level_id("student_center") == "")
	gs.free()

	# Créditos: os quatro nomes precisam estar na cena
	var credits: Node = CREDITS_SCENE.instantiate()
	var texts: Array[String] = []
	_collect_label_texts(credits, texts)
	for member_name in EXPECTED_NAMES:
		_check("créditos contêm: " + member_name, member_name in texts)
	credits.free()

	if _failures == 0:
		print("TODOS OS TESTES PASSARAM")
	else:
		print("FALHARAM %d TESTE(S)" % _failures)


func _collect_label_texts(node: Node, out: Array[String]) -> void:
	if node is Label:
		out.append((node as Label).text)
	for child in node.get_children():
		_collect_label_texts(child, out)


func _check(test_name: String, condition: bool) -> void:
	if condition:
		print("PASSOU: ", test_name)
	else:
		print("FALHOU: ", test_name)
		_failures += 1
