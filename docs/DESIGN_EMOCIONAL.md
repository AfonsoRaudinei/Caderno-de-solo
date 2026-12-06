# Guia Prático: Psicologia e Design Emocional em UI/UX

> **Padrão do aplicativo** SoloForte (Caderno de Solo). Texto adotado a partir do NotebookLM.
> Vale junto com os tokens de `docs/03_DESIGN_SYSTEM.md`, o Modo Black e a voz de `docs/VOZ.md`.
> Este guia define o que a interface deve fazer a pessoa sentir. Cor, raio e espaçamento continuam nos tokens.

## Como este padrão vale no SoloForte

O contexto do produto é decisão agronômica: foco, calma e confiança. A emoção-alvo é domínio da tarefa, não urgência de varejo.

- **60-30-10 com a paleta existente.** 60% fundo e superfície. 30% grafite, texto e contraste. 10% o azul de ação já definido (`AppColors.primary`; no Modo Black, `accent.secondary`). Verde permanece crescimento e status positivo. Vermelho permanece erro, não vira cor de botão.
- **Formas:** cantos arredondados já previstos nos tokens (`radiusSm` a `radiusXl`), visual limpo.
- **Copy:** clara, humana e encorajadora, no limite de `docs/VOZ.md`. Frase de marca não entra na tela.
- **Feedback:** resposta percebida entre 300 ms e 500 ms, progresso visível, sem punir a pessoa por um dia perdido.
- **Ética:** sem *dark patterns*, culpa, vergonha ou falsa urgência.

---

O **Design Emocional** vai além da usabilidade básica e da estética superficial: ele busca criar interfaces que evocam sentimentos positivos, reduzem a carga cognitiva e constroem conexões duradouras com os usuários. Segundo Don Norman, produtos esteticamente agradáveis e emocionalmente ressonantes são percebidos como mais fáceis de usar e eficazes.

Este documento apresenta os fundamentos teóricos e um **passo a passo objetivo** para aplicar a psicologia e o design emocional em projetos de UI/UX.

---

## Parte 1: Fundamentos Essenciais

Antes de aplicar na prática, é fundamental dominar os três pilares que sustentam a psicologia das interfaces:

1. **Os 3 Níveis Emocionais de Don Norman:**
   - **Visceral:** A primeira impressão imediata e subconsciente (cores, formas, tipografia, sensações).
   - **Comportamental:** O prazer e a eficiência durante o uso (fluidez, feedback rápido, facilidade de completar tarefas).
   - **Reflexivo:** O significado, o valor simbólico e a memória construída ao longo do tempo (identidade, propósito, status).

2. **Os 4 Prazeres de Patrick W. Jordan:**
   - **Fisioprazer:** Prazer sensorial (tato, visão, audição, animações fluidas).
   - **Socioprazer:** Conexão com outras pessoas e pertencimento.
   - **Psicoprazer:** Satisfação cognitiva ao concluir uma tarefa com facilidade e sem frustração.
   - **Ideoprazer:** Alinhamento com valores pessoais, estética e propósito (ex.: sustentabilidade, autocuidado).

3. **Leis de Percepção e Usabilidade (Gestalt & Nielsen):**
   - Redução do esforço mental por meio de agrupamento visual (**Proximidade**), fluxos lineares (**Continuidade**), padrões visuais consistentes (**Semelhança**) e comunicação constante do estado do sistema (**Visibilidade de Status**).

---

## Parte 2: Passo a Passo Objetivo para Aplicação em UI/UX

Siga este roteiro estruturado durante a concepção e o protótipo da sua interface:

### Passo 1: Defina o Objetivo Emocional e o Propósito

Antes de escolher cores ou componentes, defina o que o usuário deve **sentir** e **alcançar**.

- **Mapeie o contexto:** O produto exige foco e calma (ex.: saúde, finanças) ou energia e urgência (ex.: varejo, entretenimento)?
- **Alinhe ao nível Reflexivo:** Como o produto melhora a autoimagem do usuário? Use metáforas do mundo real (como o crescimento de um jardim para representar hábitos) para gerar identificação e propósito.

### Passo 2: Projete a Primeira Impressão (Nível Visceral & Psicologia das Cores)

Conquiste o usuário nos primeiros segundos de contato utilizando estímulos sensoriais estratégicos:

- **Escolha a paleta intencionalmente:**
  - *Azul:* Confiança, segurança, profissionalismo e calma.
  - *Verde:* Equilíbrio, crescimento, saúde e tranquilidade.
  - *Vermelho/Laranja:* Energia, excitação, apetite e chamadas para ação (CTAs).
  - *Amarelo:* Otimismo, criatividade e destaque visual.
- **Aplique a Regra 60-30-10:**
  - **60%** Cor dominante (define o tom emocional do ambiente).
  - **30%** Cor secundária (cria contraste e equilíbrio visual).
  - **10%** Cor de acento (guia o olhar para botões de ação e elementos críticos).
- **Cuide das formas e da limpeza visual:** Prefira cantos arredondados para transmitir conforto e acolhimento. Mantenha o design minimalista (Heurística H8 de Nielsen) para evitar poluição visual e fadiga mental.

### Passo 3: Humanize a Recepção (Onboarding Acolhedor)

O primeiro acesso é o "momento da verdade". Evite abandonar o usuário em telas vazias e impessoais.

- **Dê boas-vindas calorosas:** Use uma linguagem amigável e humana logo após o cadastro.
- **Elimine o "efeito tela em branco":** Preencha estados vazios (*empty states*) com instruções claras, modelos de exemplo ou atalhos que convidem à primeira ação.
- **Apresente o valor em etapas:** Não explique tudo de uma vez. Use *wizards* (guias passo a passo), *checklists* iniciais e *tooltips* contextuais apenas quando forem necessários.

### Passo 4: Estruture a Fluidez e a Organização Cognitiva (Nível Comportamental & Gestalt)

Uma interface emocionalmente positiva nunca faz o usuário se sentir incapaz ou perdido.

- **Agrupe por Proximidade:** Mantenha botões de ação e indicadores de progresso visualmente próximos às informações a que pertencem.
- **Crie Continuidade:** Em formulários e cadastros, organize os campos em fluxo vertical único e sequencial.
- **Mantenha Semelhança:** Use os mesmos ícones, cores e formatos para ações equivalentes em todo o sistema.
- **Dê controle e liberdade (Heurística H4):** Permita personalizações e torne recursos de cobrança (como *streaks*/sequências diárias) opcionais, evitando punir o usuário caso ele falhe em um dia.

### Passo 5: Crie Microinterações com Feedback Emocional

Transforme ações simples em momentos gratificantes utilizando a estrutura de Saffer (*Gatilho → Regras → Feedback → Loops*):

- **Garanta imediaticidade:** O sistema deve responder instantaneamente ao toque ou clique (animações entre **300 ms e 500 ms** são ideais para serem percebidas sem causar lentidão).
- **Torne o progresso visível (Heurística H1):** Utilize barras de progresso, animações de crescimento ou celebrações sutis a cada pequena conquista. O reforço positivo imediato libera satisfação (Psicoprazer) e incentiva a repetição do hábito.
- **Escreva Microcopy empática:** Seja claro, objetivo e encorajador em mensagens de erro, confirmações e instruções. Evite textos robóticos ou culpabilizantes.

### Passo 6: Valide sob a Ótica Ética

O design emocional deve promover a autonomia e o bem-estar do usuário, nunca a manipulação.

- **Audite contra *Dark Patterns*:** Verifique se os gatilhos emocionais não estão explorando medo, culpa, vergonha ou falsa urgência para forçar compras ou retenção.
- **Priorize a gamificação gentil:** Valorize a autocomparação e o progresso individual em vez de rankings competitivos agressivos, especialmente em produtos de educação, saúde e bem-estar.
- **Garanta acessibilidade e inclusão:** Verifique o contraste das cores para pessoas com daltonismo ou baixa visão e considere a diversidade cultural na interpretação de símbolos e cores.

---

## Resumo Rápido (Checklist de Revisão)

- [ ] **Visceral:** A paleta de cores (60-30-10) e as formas evocam a emoção certa no primeiro olhar?
- [ ] **Onboarding:** O primeiro acesso guia o usuário sem telas vazias ou excesso de informação?
- [ ] **Comportamental:** Os fluxos seguem a Gestalt e oferecem feedback visual imediato (300–500 ms)?
- [ ] **Microcopy:** Os textos são claros, humanos e encorajadores nos momentos críticos?
- [ ] **Reflexivo:** O produto reforça valores positivos e o senso de conquista do usuário?
- [ ] **Ética:** A interface respeita o usuário, sem *dark patterns* ou punições desmotivadoras?
