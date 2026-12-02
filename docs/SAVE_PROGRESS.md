# Sistema de Salvamento de Progresso — Sprint 4

## Objetivo

Implementar a persistência do progresso do jogador no Chef Narak: Campus Quest, permitindo continuar uma partida após fechar e reabrir o jogo.

**Issue:** #13 — Implementar salvamento de progresso entre blocos.

## Estrutura do salvamento

O progresso é armazenado em formato JSON, utilizando o diretório de dados do usuário do Godot:

`user://progress.json`

Exemplo de arquivo após a conclusão do Block M:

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

### Campos

- **version:** versão do formato do salvamento.
- **unlocked_levels:** identificadores dos blocos disponíveis para jogar.
- **completed_levels:** identificadores dos blocos concluídos com aprovação.

A ordem oficial de progressão é:

`bloco_m → bloco_t → bloco_h → student_center`

Os ingredientes coletados, a pontuação e os resultados temporários da fase não são persistidos.

## Funcionamento

### New Game

Reinicia os dados de progresso, deixa apenas o Block M desbloqueado e cria um novo arquivo de salvamento.

### Load Game

Lê o arquivo de progresso, valida sua estrutura e restaura os blocos desbloqueados e concluídos.

Caso o arquivo esteja ausente ou inválido, o jogo permanece no menu inicial e apresenta uma mensagem ao jogador.

### Salvamento automático

Quando uma fase é concluída com aprovação, a ResultScreen chama `GameState.record_victory()`.

Essa função registra o bloco concluído, desbloqueia o próximo bloco quando disponível e grava o progresso em disco.

### CampusMap

O CampusMap consulta os dados restaurados pelo GameState para apresentar os indicadores de blocos disponíveis, concluídos e bloqueados.

## Validação do arquivo

O GameState verifica a versão, os tipos dos campos, a ordem dos blocos e a consistência entre as listas de blocos desbloqueados e concluídos.

Arquivos inválidos são rejeitados sem aplicar parcialmente seus dados ao estado da partida.

## Testes funcionais

Foram realizados testes de:

- Criação de nova partida.
- Salvamento após aprovação.
- Persistência após fechar e reabrir o jogo.
- Carregamento de partida existente.
- Reinicialização do progresso pelo New Game.
- Tratamento de arquivo inexistente.
- Tratamento de arquivo JSON inválido.
- Exibição dos estados dos blocos no CampusMap.

## Arquivos envolvidos

- `scripts/autoload/GameState.gd`
- `scripts/main_menu/main_menu.gd`
- `scripts/result_screen/result_screen.gd`
- `scripts/campus_map/campus_map.gd`

## Observações

O salvamento é local, utilizando o sistema de arquivos do Godot. Não há integração com banco de dados, nuvem ou contas de usuário.

O sistema foi desenvolvido para preservar a progressão definida no GDD v1.4.
