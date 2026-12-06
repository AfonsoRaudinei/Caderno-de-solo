# Plano de melhoria da interface

Emoção-alvo do SoloForte: confiança e domínio da decisão no campo. O texto de referência é `docs/DESIGN_EMOCIONAL.md`. Tokens, Modo Black e voz curta continuam em `docs/03_DESIGN_SYSTEM.md`, `.cursor/rules/soloforte-blackmode.mdc` e `docs/VOZ.md`.

Este plano não troca paleta, não cria cor nova e não muda fórmula agronômica. Cada fatia abaixo é um recorte próprio, com teste da área tocada.

## O que já sustenta o padrão

- Clientes sem cadastro explica o próximo passo: `AppEmptyState` em `clientes_list_screen.dart` ("Nenhum cliente ainda" / "Toque em + para cadastrar a primeira pessoa.").
- Histórico vazio faz o mesmo em `historico_page.dart` ("Nenhuma recomendação salva ainda" / "Gere uma recomendação na aba Lab"), e o filtro sem resultado oferece "Ver todas".
- Salvamento de análise já separa sucesso e falha em snackbar, com frase de reserva "Erro ao salvar — tente novamente" em `analise_form_content.dart`.
- Campo químico ausente continua warning visual. Não vira bloqueio de salvamento.

## Fatia 1 — Microcopy de erro

O login mostra `state.error.toString()` em `login_page.dart`. A pessoa lê o tipo da exceção, não o que fazer.

- Traduzir falha de autenticação para uma frase humana: o que aconteceu e o próximo passo (senha, rede ou sessão).
- No save de cliente (`cliente_form_screen.dart`), manter a mensagem do datasource quando ela já for clara e a reserva "Não foi possível salvar o cliente." quando vier vazia. Não exibir `Exception:` nem stack.
- Mesma regra no save de análise: se `error` vier cru do repositório, trocar por frase curta antes do snackbar.
- Teste: widget do login e do formulário de cliente cobrindo erro de rede e erro vazio.

## Fatia 2 — Estados vazios que ainda não convidam

`AppEmptyState` já existe em `app_visual_components.dart`. Clientes e Histórico usam. Lab e Mapa ainda não passam por esse componente.

- Onde a lista nasce vazia, usar título + uma frase com a próxima ação. Sem tela em branco e sem explicar o produto inteiro.
- Mapa sem pin: uma linha no próprio mapa, não um tutorial. Coordenada ausente continua visível e não fatal.
- Não adicionar wizard de primeiro acesso. O cadastro em etapas já existe. Tooltip só no momento da ação.

## Fatia 3 — Resposta imediata ao toque

O padrão pede reação percebida entre 300 ms e 500 ms, e progresso visível em tarefa longa.

- No toque de salvar (cliente, análise, exportação), o botão entra em carregamento no mesmo frame. O snackbar de sucesso ou erro chega no fim.
- Barra ou indicador só em espera de rede ou PDF. Sem celebração que atrase a tarefa.
- Não punir campo vazio nem dia sem uso. Sem ranking e sem urgência falsa.

## Fatia 4 — Modo Black, tela por tela

O contrato em `.cursor/rules/soloforte-blackmode.mdc` descreve o problema: várias telas escolhem o próprio fundo em vez do tema. A correção não começa no escuro.

1. Auditoria read-only: arquivo, widget e cor hardcoded (`Colors.white`, hex solto) contra `Theme` / `context.appPalette`.
2. Correção de uma tela por vez, começando por Config e pelo shell (`main_page.dart`: Clientes, Lab, Mapa, Config).
3. Acento do Black continua `#1428A0`. Fora do Black, Verde e Azul não mudam.
4. Contraste do texto sobre fundo escuro entra no teste visual da tela corrigida.

## Fora deste plano

- Paleta nova, vermelho de botão ou amarelo de destaque fora dos tokens.
- Troca de `flutter_map` por Google Maps.
- SQLite no lugar de Hive.
- Gamificação, streak ou ranking.
- Reescrever `docs/10_ROADMAP.md` (o mapa de abas de lá está desatualizado; a navegação real é a do `MainPage`).

## Critério de pronto de cada fatia

- [ ] A pessoa entende o que aconteceu e qual é o próximo passo, sem ler exceção.
- [ ] Estado vazio tem uma ação, não um fundo mudo.
- [ ] O toque responde na hora; a espera longa mostra progresso.
- [ ] No Modo Black, fundo, texto e acento saem do tema.
- [ ] `flutter analyze` e o teste da área seguem verdes.
