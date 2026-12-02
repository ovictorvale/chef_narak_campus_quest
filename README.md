# Chef Narak: Campus Quest

## Sobre o projeto

Chef Narak: Campus Quest é um jogo educativo 2D desenvolvido na Godot Engine como projeto final da disciplina de Computação Gráfica do curso de Ciências da Computação da Universidade de Fortaleza (UNIFOR).

O jogo tem como objetivo estimular o aprendizado de vocabulário em inglês e exercitar a memória por meio de desafios envolvendo a identificação e a coleta de ingredientes culinários.

A proposta também contempla recursos de acessibilidade voltados ao apoio à concentração e à memorização, considerando, entre outros públicos, pessoas com Transtorno do Déficit de Atenção e Hiperatividade (TDAH).

## História

Narak é um personagem que deseja aprender inglês e desenvolver suas habilidades culinárias. Durante sua jornada pelo campus da UNIFOR, ele precisa memorizar receitas, identificar ingredientes e superar desafios para avançar entre os blocos e concluir sua aventura.

## Tecnologias utilizadas

- Godot Engine 4.7
- GDScript
- JSON
- Git
- GitHub

## Mecânicas do jogo

O jogador percorre quatro fases inspiradas em locais do campus da UNIFOR:

1. Block M
2. Block T
3. Block H
4. Student Center

Cada fase é dividida em três momentos:

- Memorização: apresentação de cinco ingredientes em inglês durante 10 segundos no modo padrão.
- Coleta: exploração do cenário e seleção dos ingredientes memorizados, entre dez ingredientes disponíveis.
- Resultado: apresentação da pontuação, quantidade de acertos e percentual de precisão.

O jogador possui cinco vagas de coleta e deve alcançar uma precisão mínima de 70% para desbloquear a próxima fase.

### Sistema de pontuação

- Ingrediente correto: +10 pontos.
- Ingrediente incorreto: -5 pontos.
- Aprovação: mínimo de quatro ingredientes corretos.

| Acertos | Accuracy | Pontuação | Resultado |
|---|---|---|---|
| 5/5 | 100% | 50 | Aprovado |
| 4/5 | 80% | 35 | Aprovado |
| 3/5 | 60% | 20 | Reprovado |
| 2/5 | 40% | 5 | Reprovado |
| 1/5 | 20% | -10 | Reprovado |
| 0/5 | 0% | -25 | Reprovado |

## Controles

| Tecla | Ação |
|---|---|
| A ou seta esquerda | Movimentar para a esquerda |
| D ou seta direita | Movimentar para a direita |
| W, Espaço ou seta superior | Pular |
| Shift | Correr |
| Esc | Pausar a fase |
| Mouse | Interagir com a interface |

## Funcionalidades

- Menu principal interativo.
- Mapa do campus com progressão entre os blocos.
- Receitas e ingredientes em inglês.
- Cenários e plataformas específicos para cada fase.
- Distribuição aleatória de ingredientes e distratores.
- Sistema de pontuação e avaliação de desempenho.
- Feedback visual e sonoro de acertos e erros.
- Menu de pausa e reinício de fases.
- Salvamento automático do progresso.
- Carregamento de partidas anteriores.
- Controle de volume e modo tela cheia.
- Trilhas sonoras e efeitos sonoros.
- Telas de vitória, derrota, encerramento e créditos.

## Acessibilidade

O jogo disponibiliza opções de apoio ao foco e à memorização, acessíveis por meio do menu Options:

- Extended Memorization: amplia o tempo de memorização de 10 para 15 segundos.
- Large Text Size: aumenta o tamanho dos textos.
- High Contrast Panels & Text: melhora o contraste dos elementos da interface.
- Reduce Decorative Animations: reduz animações decorativas sem comprometer a jogabilidade.
- Reset Accessibility Defaults: restaura as configurações padrão.

As configurações de acessibilidade são armazenadas localmente e preservadas entre sessões.

## Como executar o projeto

### Pré-requisitos

- Godot Engine 4.7.
- Git, caso seja utilizada a clonagem do repositório.
- Acesso ao repositório do projeto.

### Execução pelo Godot

1. Clone o repositório ou faça o download dos arquivos pelo GitHub.
2. Abra o Godot Engine.
3. Selecione a opção Import.
4. Localize o arquivo `project.godot`.
5. Importe e abra o projeto.
6. Pressione F5 para iniciar o jogo.

Repositório:

https://github.com/ovictorvale/chef_narak_campus_quest

### Execução no Windows

Para executar uma versão exportada do jogo, extraia todos os arquivos do pacote de distribuição em uma mesma pasta e execute o arquivo `.exe`.

Não é necessário instalar o Godot Engine para jogar a versão exportada.

## Organização do projeto

| Diretório | Descrição |
|---|---|
| assets/ | Recursos gráficos, animações, interfaces e áudios |
| data/ | Catálogo de ingredientes e receitas |
| docs/ | Documentação técnica e planejamento |
| scenes/ | Cenas e interfaces do jogo |
| scripts/ | Scripts responsáveis pelas funcionalidades |
| scripts/autoload/ | Gerenciamento global do estado do jogo |
| scripts/audio/ | Gerenciamento de músicas e efeitos sonoros |
| scripts/tests/ | Testes automatizados |
| project.godot | Arquivo de configuração do projeto |

## Estrutura das cenas

- MainMenu: menu principal.
- CampusMap: mapa e progressão entre os blocos.
- RecipePreview: etapa de memorização.
- CollectionLevel: etapa de exploração e coleta.
- ResultScreen: avaliação do desempenho.
- PauseMenu: menu de pausa.
- OptionsPanel: configurações do jogo.
- Ending: encerramento da aventura.
- Credits: créditos dos integrantes.

## Persistência dos dados

O jogo utiliza arquivos JSON para armazenar informações localmente.

- `user://progress.json`: progresso, fases desbloqueadas e concluídas.
- `user://settings.json`: configurações de acessibilidade.

A opção Load Game permite recuperar o progresso salvo, enquanto New Game inicia uma nova partida.

## Testes e validação

O projeto possui scripts de testes destinados à verificação das regras de aprovação, fluxo de navegação, física, coleta e encerramento.

Também foram realizadas verificações funcionais no Godot durante o desenvolvimento, contemplando as mecânicas principais, a progressão pelos quatro blocos e a integração das funcionalidades.

## Metodologia de desenvolvimento

O desenvolvimento foi organizado em cinco Sprints, com divisão de responsabilidades entre os integrantes e acompanhamento das atividades por meio de Issues e Pull Requests no GitHub.

O fluxo de versionamento utiliza:

- main: branch destinada à versão estável do projeto.
- develop: branch de integração das funcionalidades.
- Branches de desenvolvimento: destinadas à implementação individual das atividades.

As alterações são encaminhadas à develop por meio de Pull Requests, permitindo revisão de código e validação funcional antes da integração.

## Equipe de desenvolvimento

- Felipe de Figueiredo Chaves Barbosa
- Pedro Lucas Dias Freitas
- Tiago Pascoal Vieira
- Victor Menezes do Vale

## Informações acadêmicas

**Instituição:** Universidade de Fortaleza — UNIFOR

**Curso:** Ciências da Computação

**Disciplina:** Computação Gráfica

**Projeto:** Chef Narak: Campus Quest

**Ano:** 2026
