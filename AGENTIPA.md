# AGENTIPA — Caderno de Solo

## Objetivo

Este agente orienta o release iOS do app `Analise/` até a publicação real na App Store:
disciplina de build, leitura do App Store Connect e o que falta para enviar a versão à revisão.

Gerar IPA não publica o app. Publicar é anexar um build já processado a uma versão **1.0.1**
no App Store Connect e enviar essa versão para a revisão da Apple.

## Fontes

| Decisão | Fonte que vence |
| --- | --- |
| Maior build já processado | App Store Connect, no momento da ação |
| Texto, URLs, privacidade e capturas | `Analise/docs/release/app_store_connect_pack.md` e `Analise/lib/core/config/app_config.dart` |
| IPA gerada nesta máquina | Histórico no fim deste arquivo |
| Senha da conta demo | `app_review_credentials.local.md` (não versionar) |

Se este arquivo e o App Store Connect divergirem, vale o Connect. Atualize a seção
**Estado real** depois de cada leitura.

## Identidade do binário

| Campo | Valor |
| --- | --- |
| Nome | `Caderno de Solo` |
| Bundle ID | `com.soloforte.soloforte` |
| Team ID | `BA2BU25B78` |
| Assinatura | Automática (`CODE_SIGN_STYLE = Automatic`) |
| Versão de loja | `1.0.1` (`CFBundleShortVersionString` / `pubspec` antes do `+`) |
| Dispositivos | iPhone (`TARGETED_DEVICE_FAMILY = 1`). Sem slot obrigatório de iPad |
| Exportação | `Analise/tool/export_options_app_store.plist` |
| Método | `app-store-connect` |
| `manageAppVersionAndBuildNumber` | `false` (não deixar o Xcode trocar o build na exportação) |
| `testFlightInternalTestingOnly` | `false` (o IPA pode ir à revisão da loja, não só ao TestFlight interno) |
| Criptografia | `ITSAppUsesNonExemptEncryption = false`. Na pergunta de export compliance, responder que o app **não** usa criptografia isenta de declaração extra |
| Localização | Só com o app em uso (`NSLocationWhenInUseUsageDescription`) |
| Fotos | Galeria só quando o usuário escolhe imagem (`NSPhotoLibraryUsageDescription`) |
| Mock | IPA de loja sai com `--dart-define=ANALISE_MOCK_MODE=false` |
| Licença PDF | `SYNCFUSION_LICENSE_KEY` no ambiente. Não commitar |

Copy, classificação 4+, App Privacy e notas para o revisor ficam no pack:
`Analise/docs/release/app_store_connect_pack.md`.

## Estado real no App Store Connect

Leitura das telas de **Versão e compilação** e **TestFlight → Versão 1.0.1** em **2026-12-05**.

O maior build processado é **193**. Status de processamento: **Concluído**.
Status no TestFlight: **Pronta para envio**. Isso não é “na loja” e não é “em revisão”.
O binário já pode ser escolhido numa versão 1.0.1 e enviado à Apple, enquanto não expirar.

| Build | Processamento | TestFlight | Criado | Expira (leitura de 05/12) | Grupo | Convites | Instalações | Sessões |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 193 | Concluído | Pronta para envio | 4 out 2026, 21:03 | 29 dias | GE | 1 | 2 | 34 |
| 192 | Concluído | Pronta para envio | 29 set 2026, 21:05 | 24 dias | GE | 1 | 2 | 43 |
| 191 | Concluído | Pronta para envio | 12 set 2026, 18:42 | 7 dias | GE | 1 | 2 | 25 |
| 190 | Concluído | Pronta para envio | 12 set 2026, 17:30 | 7 dias | GE | 1 | 1 | 10 |
| 189 | Concluído | Pronta para envio | 12 set 2026, 14:11 | 6 dias | GE | 1 | 1 | 29 |
| 188 | — | Pronta para envio | — | 6 dias | GE | 1 | 2 | 17 |
| 187 | — | Pronta para envio | — | 6 dias | GE | 1 | 2 | 17 |

`pubspec.yaml` local está em `1.0.1+201` (IPA **201** gerada nesta máquina em 2026-12-07; candidata ao Transporter).
O último build **processado** no Connect, na leitura de 2026-12-05, segue sendo **193** — reler o Connect antes do upload.
A janela de 90 dias do TestFlight da 193, contada de 4 out 2026, fecha no começo de janeiro de 2027.
Antes de submeter, reler “Expira em …” na linha ativa. Build expirado não entra na revisão.

Não recompilar **193**. Builds **194–198** não constam no histórico local desta máquina; a **201** substitui a **200** como binário mais recente nesta máquina.
Após o processamento da **201** no ASC, a próxima IPA local deve ser **202** ou maior que o último build processado no Connect.

## Publicar a 193 (sem IPA nova)

Use este caminho quando o código da 193 ainda for o que deve ir à loja.

1. Abrir o app no App Store Connect → **TestFlight** e confirmar que a **193** continua **Pronta para envio** e não expirou.
2. Abrir **App Store** (distribuição), versão **1.0.1**. Criar a versão se ela ainda não existir.
3. Em **Compilação**, selecionar o build **193**. Não selecionar 192 ou anterior.
4. Preencher a ficha com o pack: nome, subtítulo, categoria Productivity / Reference, copyright 2026, descrição, keywords, What’s New, URLs de privacidade e suporte.
5. App Privacy sem rastreamento. Classificação **4+**, fora da categoria Infantil.
6. Informações de revisão: contato Afonso Raudinei, e-mail `suporte.cadernodesolo@gmail.com`, telefone real, login obrigatório e conta demo do arquivo local. Notas de revisão: o bloco “Notes for Review” do pack.
7. Cinco capturas reais de iPhone **6.9"** (1320 × 2868), nesta ordem: Login, Clientes, Análise, Mapa/GPS, Recomendação. Os PNG `icon*` do repositório não servem.
8. Export compliance: **não** usa criptografia não isenta. A chave já está no `Info.plist`.
9. Liberação: na primeira ida à loja, escolher **liberação manual** depois da aprovação, para conferir a ficha antes de ficar visível.
10. Enviar para revisão só com a ficha completa. Registrar aqui a data, o build anexado e o novo status (Aguardando revisão, Em revisão, Aprovada ou Rejeitada).

Validação já observada na 193: grupo interno **GE**, 2 instalações e 34 sessões. Isso não substitui o roteiro da revisão (login, clientes, PDF, GPS com o app aberto, recomendação e exclusão de conta).

## Quando a próxima IPA é 194

Gerar build novo somente se a 193 expirar, a Apple rejeitar o binário, ou o código que deve ir à loja for posterior à 193.

```bash
cd Analise
export SYNCFUSION_LICENSE_KEY='…'   # não commitar
./build_ios.sh 194
```

Subir `Analise/build/ios/ipa/Caderno de Solo.ipa` pelo Transporter ou pelo Organizer.
Esperar o processamento ficar **Concluído**, instalar no grupo **GE**, repetir o roteiro físico e só então trocar a compilação da versão 1.0.1 de 193 para 194.

Não usar `./build_ios.sh` sem argumento enquanto o `pubspec` estiver em `+193`: o script incrementa sozinho e pode furar a conferência com o Connect.

## Bloqueios antes do botão Enviar

- [ ] Política, termos, suporte e exclusão de conta abrem no celular, nas URLs de `app_config.dart`.
- [ ] Conta demo entra no app, tem cliente e análise fictícios, e a senha está só no arquivo local.
- [ ] Telefone do contato de revisão preenchido no Connect.
- [ ] Cinco capturas 1320×2868 reais, sem ícone nem splash. Procedimento: `Analise/docs/release/screenshots/README.md`.
- [ ] Build escolhido é a 193, ainda dentro da validade.
- [ ] App Privacy e idade 4+ salvos.

Índice das fichas: `Analise/docs/release/FASE5_FICHAS_LOJAS.md`.
Gate local, se houver IPA nova: `Analise/docs/release/FASE6_ENVIO_OPERACAO.md`.

## Regras

- Nunca reduza o número de IPA em relação ao último build processado no App Store Connect.
- Nunca gere IPA com número igual ao último build processado. Hoje esse número é **193**.
- Sempre reler o Connect antes de executar `build_ios.sh`. O histórico local não substitui essa leitura.
- A 193 já processada não se recompila. Publicação dela é seleção de build na versão 1.0.1.
- Próxima IPA permitida: **194** ou maior.
- Antes de gerar IPA, o `release_gate` / `product_modules_guard` deve confirmar que o módulo
  **Clientes** (e demais features core) ainda existe no working tree.
- Use sempre `tool/export_options_app_store.plist` com `manageAppVersionAndBuildNumber=false`
  para não saltar o build number na exportação.
- Depois de cada IPA concluída, atualizar o histórico com data, build, caminho e validação.
- Depois de cada mudança no Connect, atualizar **Estado real** com status, expiração e se a versão foi enviada à revisão.
- Manter segredo e credencial fora do repositório.
- Não embutir chaves de banco de dados, tokens, senhas ou credenciais em arquivos versionados.
- Usar variáveis de ambiente, Keychain, Firebase/serviços gerenciados ou outro cofre aprovado pelo projeto para segredos.
- Se houver conflito entre este agente e `AGENTS.md`, vale a regra mais restritiva de segurança e arquitetura.

## Procedimento mínimo

1. Reler TestFlight e a versão 1.0.1 no App Store Connect.
2. Se a 193 seguir **Pronta para envio** e o código não mudou, seguir **Publicar a 193**. Não compilar.
3. Se precisar de binário novo, confirmar que o próximo número é maior que o último processado.
4. Ler `Analise/pubspec.yaml`.
5. Executar `./tool/product_modules_guard.sh` e a validação relevante do app.
6. Gerar a IPA via `./build_ios.sh <N>` com `SYNCFUSION_LICENSE_KEY` no ambiente.
7. Registrar o resultado neste arquivo e, após o processamento, o status do Connect.
8. Conferir o `.app` de simulador gerado junto da IPA (ver **Build de simulador**).

## Build de simulador

A IPA é build de aparelho e **não roda no simulador**. Por isso `./build_ios.sh` também chama
`./tool/build_simulator.sh <N>` ao fim, com o mesmo número de build da IPA.

- Saída: `Analise/build/ios/simulator/Caderno de Solo.app` (arm64, debug).
- Instalar: `xcrun simctl install booted "build/ios/simulator/Caderno de Solo.app"` e `xcrun simctl launch booted com.soloforte.soloforte`.
- Trabalha numa cópia temporária sem `google_mlkit_text_recognition` (não tem slice arm64 de simulador) e com o OCR stubado. O código do repositório não é alterado.
- Limitação: OCR de PDF escaneado não funciona no simulador; PDF com texto nativo funciona. Build debug mostra faixas de overflow que não existem na IPA.
- Falha do simulador não invalida a IPA. Para pular: `SKIP_SIMULATOR_BUILD=true ./build_ios.sh <N>`.
- Isolado: `./tool/build_simulator.sh [N]` (usa o build do `pubspec` se omitido).

## Histórico de IPA

- 2026-07-14: IPA 164 concluída com sucesso.
  - Build: `1.0.1+164`
  - IPA: `Analise/build/ios/ipa/*.ipa`
  - Observação: build gerado via `./build_ios.sh 164`

- 2026-07-14: IPA 165 concluída com sucesso.
  - Build: `1.0.1+165`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa`
  - Observação: build gerado via `./build_ios.sh 165` com `release_gate` aprovado

- 2026-07-14: IPA 166 concluída com sucesso.
  - Build: `1.0.1+166`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa`
  - Observação: build gerado via `./build_ios.sh 166`; `release_gate` reportou violações de import cruzado em `lib/features/laboratorio/presentation/recomendacao/recomendacao_screen.dart` e `lib/features/clientes/presentation/talhao_form_screen.dart`, mas a exportação da IPA concluiu com sucesso

- 2026-07-15: IPA 167 concluída com sucesso.
  - Build: `1.0.1+167`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa`
  - Observação: build gerado via `./build_ios.sh 167`; `release_gate` voltou a reportar violações de import cruzado em `lib/features/laboratorio/presentation/recomendacao/recomendacao_screen.dart` e `lib/features/clientes/presentation/talhao_form_screen.dart`, mas a IPA foi concluída com sucesso

- 2026-07-15: IPA 168 concluída com sucesso.
  - Build: `1.0.1+168`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa`
  - Observação: build gerado via `./build_ios.sh 168`; `release_gate` voltou a reportar violações de import cruzado em `lib/features/laboratorio/presentation/recomendacao/recomendacao_screen.dart` e `lib/features/clientes/presentation/talhao_form_screen.dart`, mas a IPA foi concluída com sucesso

- 2026-07-20: IPA 169 concluída com sucesso.
  - Build: `1.0.1+169`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa`
  - Observação: build gerado via `./build_ios.sh 169`; `release_gate` voltou a reportar violações de import cruzado em `lib/features/laboratorio/presentation/recomendacao/recomendacao_screen.dart` e `lib/features/clientes/presentation/talhao_form_screen.dart`, mas a IPA foi concluída com sucesso

- 2026-07-21: IPA 170 concluída com sucesso.
  - Build: `1.0.1+170`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa`
  - Observação: build gerado via `./build_ios.sh 170`; upload de PDFs validado para Exata Brasil, IBRA, Sellar, Solum e MB em testes direcionados; `release_gate` voltou a reportar violações de import cruzado em `lib/features/laboratorio/presentation/recomendacao/recomendacao_screen.dart` e `lib/features/clientes/presentation/talhao_form_screen.dart`, mas a IPA foi concluída com sucesso

- 2026-07-21: IPA 171 concluída com sucesso.
  - Build: `1.0.1+171`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa`
  - Observação: build gerado via `./build_ios.sh 171`; correção defensiva de sessão/permissão em Clientes validada com analyzer e testes direcionados; `release_gate` voltou a reportar violações de import cruzado em `lib/features/laboratorio/presentation/recomendacao/recomendacao_screen.dart` e `lib/features/clientes/presentation/talhao_form_screen.dart`, mas a IPA foi concluída com sucesso

- 2026-07-23: IPA 172 concluída com sucesso.
  - Build: `1.0.1+172`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa`
  - Observação: build gerado via `./build_ios.sh 172`; edição de nutrientes direto na tela de detalhe validada com teste direcionado e analyzer da feature; `Info.plist` embutido confirmou `CFBundleVersion=172`, `CFBundleShortVersionString=1.0.1` e bundle `com.soloforte.soloforte`; `release_gate` voltou a reportar violações de import cruzado em `lib/features/laboratorio/presentation/recomendacao/recomendacao_screen.dart` e `lib/features/clientes/presentation/talhao_form_screen.dart`, mas a IPA foi concluída com sucesso

- 2026-07-24: IPA 173 concluída com sucesso.
  - Build: `1.0.1+173`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa`
  - Observação: build gerado via `./build_ios.sh 173`; hardening do upload de laboratórios validado com regressões direcionadas para Exata Brasil, IBRA, Sellar, MB, Solum e fixtures estáveis do texto nativo; `Info.plist` embutido confirmou `CFBundleVersion=173`, `CFBundleShortVersionString=1.0.1` e bundle `com.soloforte.soloforte`; `release_gate` reportou a violação arquitetural pré-existente em `lib/features/laboratorio/domain/services/absorcao_nutrientes_resolver.dart`, mas a exportação da IPA concluiu com sucesso

- 2026-07-24: IPA 174 concluída com sucesso.
  - Build: `1.0.1+174`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa`
  - Observação: build gerado via `./build_ios.sh 174`; telemetria remota passou a exigir autorização explícita de build (`ALLOW_REMOTE_ANALISE_TELEMETRY`) e ficou coberta por regressões de configuração/provider; `Info.plist` embutido confirmou `CFBundleVersion=174`, `CFBundleShortVersionString=1.0.1` e bundle `com.soloforte.soloforte`; `release_gate` reportou a violação arquitetural pré-existente em `lib/features/laboratorio/domain/services/absorcao_nutrientes_resolver.dart`, mas a exportação da IPA concluiu com sucesso

- 2026-07-24: IPA 175 concluída com sucesso.
  - Build: `1.0.1+175`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa`
  - Observação: build gerado via `./build_ios.sh 175`; correção do salvamento de cliente/produtor (token sem query global incompatível com rules, telefone/e-mail opcionais, UX de erro sem pop em falha) validada com analyzer e testes direcionados do módulo Clientes; `Info.plist` embutido confirmou `CFBundleVersion=175`, `CFBundleShortVersionString=1.0.1` e bundle `com.soloforte.soloforte`; `release_gate` reportou a violação arquitetural pré-existente em `lib/features/laboratorio/domain/services/absorcao_nutrientes_resolver.dart`, mas a exportação da IPA concluiu com sucesso

- 2026-08-06: IPA 176 concluída com sucesso.
  - Build: `1.0.1+176`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa`
  - Observação: build gerado via `./build_ios.sh 176`; correção mínima em `AbsorcaoNutrientesCores` restaurou os helpers visuais esperados pela tela de referências e o analyzer direcionado de `lib/features/laboratorio/presentation/referencias` ficou limpo; o fluxo de exportação iOS passou a usar `tool/export_options_app_store.plist` com `manageAppVersionAndBuildNumber=false` para impedir salto automático do IPA para `177`; `Info.plist` embutido confirmou `CFBundleVersion=176`, `CFBundleShortVersionString=1.0.1`, bundle `com.soloforte.soloforte` e nome `Caderno de Solo`; `release_gate` ainda reporta a violação arquitetural pré-existente em `lib/features/laboratorio/presentation/recomendacao/recomendacao_screen.dart`

- 2026-08-06: IPA 177 concluída com sucesso.
  - Build: `1.0.1+177`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa`
  - Observação: build gerado via `./build_ios.sh 177`; `Info.plist` embutido confirmou `CFBundleVersion=177`, `CFBundleShortVersionString=1.0.1`, bundle `com.soloforte.soloforte` e nome `Caderno de Solo`; o fluxo de exportação continua usando `tool/export_options_app_store.plist` com `manageAppVersionAndBuildNumber=false` para impedir incremento automático durante a exportação; `release_gate` ainda reporta a violação arquitetural pré-existente em `lib/features/laboratorio/presentation/recomendacao/recomendacao_screen.dart`

- 2026-08-06: IPA 178 concluída com sucesso.
  - Build: `1.0.1+178`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa`
  - Observação: build gerado via `./build_ios.sh 178`; inclui commits `feat(fosforo)` (motor P₂O₅ + módulo Cálculos base) e `feat(potassio)` (motor K₂O completo com calibração); Etapas 2–4 (AppIconBadge, migração palette, rota Cálculos, E2E calibração→recomendação); regressão obrigatória K: `130,2 × 15% = 149,73 kg K₂O/ha`; `Info.plist` embutido confirmou `CFBundleVersion=178`, `CFBundleShortVersionString=1.0.1`, bundle `com.soloforte.soloforte` e nome `Caderno de Solo`; exportação via `tool/export_options_app_store.plist` com `manageAppVersionAndBuildNumber=false`; `release_gate` ainda reporta a violação arquitetural pré-existente em `lib/features/laboratorio/presentation/recomendacao/recomendacao_screen.dart`

- 2026-08-06: IPA 179 concluída com sucesso.
  - Build: `1.0.1+179`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa`
  - Observação: build gerado via `./build_ios.sh 179` na branch `cursor/unificar-clientes-analises-9607` (restauração do módulo Clientes + hierarquia Cliente→Fazenda→Talhão); `build_ios.sh` passou a usar `tool/export_options_app_store.plist` com `manageAppVersionAndBuildNumber=false`; `Info.plist` embutido confirmou `CFBundleVersion=179`, `CFBundleShortVersionString=1.0.1`, bundle `com.soloforte.soloforte` e nome `Caderno de Solo`; `release_gate` passou completo nesta branch

- 2026-08-06: IPA 180 concluída com sucesso.
  - Build: `1.0.1+180`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa` (73,9 MB)
  - Observação: build gerado via `./build_ios.sh 180` na branch `cursor/unificar-clientes-analises-9607` (commit `e05eaf1` — motor auditável de K₂O, card de calibração de potássio e refactor de micronutrientes); `product_modules_guard` aprovado; `release_gate` reportou violação pré-existente de import cruzado em `lib/features/laboratorio/presentation/recomendacao/recomendacao_screen.dart`, mas a exportação concluiu; `Info.plist` embutido confirmou `CFBundleVersion=180`, `CFBundleShortVersionString=1.0.1`, bundle `com.soloforte.soloforte` e nome `Caderno de Solo`; exportação via `tool/export_options_app_store.plist` com `manageAppVersionAndBuildNumber=false`

- 2026-08-06: IPA 181 concluída com sucesso.
  - Build: `1.0.1+181`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa` (73,9 MB)
  - Observação: build gerado via `./build_ios.sh 181` na branch `cursor/unificar-clientes-analises-9607` (restauração do wiring Recomendação→Cálculos, `calcular_potassio_calculos_usecase` e seção de potássio no módulo Cálculos); `product_modules_guard` aprovado; `release_gate` reportou violação pré-existente de import cruzado em `lib/features/laboratorio/presentation/recomendacao/recomendacao_screen.dart` (`config_controller.dart`), mas a exportação concluiu; validação Flutter confirmou `Build Number: 181`, `Version Number: 1.0.1`, bundle `com.soloforte.soloforte` e nome `Caderno de Solo`; exportação via `tool/export_options_app_store.plist` com `manageAppVersionAndBuildNumber=false`

- 2026-08-06: IPA 182 concluída com sucesso.
  - Build: `1.0.1+182`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa` (73,9 MB)
  - Observação: build gerado via `./build_ios.sh 182` na branch `cursor/unificar-clientes-analises-9607` (commit `747e8b6` — fusão nav 4 abas Clientes+Análise e seleção de análises na Recomendação por cliente com profundidade livre e chips inline); `product_modules_guard` aprovado; `Info.plist` embutido confirmou `CFBundleVersion=182`, `CFBundleShortVersionString=1.0.1`, bundle `com.soloforte.soloforte` e nome `Caderno de Solo`; exportação via `tool/export_options_app_store.plist` com `manageAppVersionAndBuildNumber=false`

- 2026-08-08: IPA 184 concluída com sucesso.
  - Build: `1.0.1+184`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa` (71,2 MB)
  - Observação: build gerado via `./build_ios.sh 184` na branch `cursor/fix-analise-blackmode-colors-a4f6` (contrato Black + Azul Samsung e correções de cores hardcoded); pulou o 183 a pedido; `product_modules_guard` aprovado; Flutter validou `Build Number: 184`, `Version Number: 1.0.1`, bundle `com.soloforte.soloforte` e nome `Caderno de Solo`; `release_gate` reportou violação pré-existente de import cruzado em `lib/features/laboratorio/presentation/recomendacao/recomendacao_screen.dart` (`config_controller.dart`), mas a exportação concluiu; exportação via `tool/export_options_app_store.plist` com `manageAppVersionAndBuildNumber=false`

- 2026-08-08: IPA 185 concluída com sucesso.
  - Build: `1.0.1+185`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa` (68 MB / 71,2 MB reportado pelo Flutter)
  - Observação: build gerado via `./build_ios.sh 185` na branch `cursor/fix-cliente-save-error-race-adad` (fix de race no erro de save do cliente + validação de nome + rules Firestore `cliente_tokens` já deployadas em `soloforte-106c8`); revisão pré-IPA: Aprovado com ressalvas; `product_modules_guard` aprovado; testes direcionados de clientes verdes; `Info.plist` embutido confirmou `CFBundleVersion=185`, `CFBundleShortVersionString=1.0.1`, bundle `com.soloforte.soloforte` e nome `Caderno de Solo`; `release_gate` reportou violação pré-existente de import cruzado em `lib/features/laboratorio/presentation/recomendacao/recomendacao_screen.dart` (`config_controller.dart`), mas a exportação concluiu; exportação via `tool/export_options_app_store.plist` com `manageAppVersionAndBuildNumber=false`

- 2026-09-11: IPA 186 concluída com sucesso.
  - Build: `1.0.1+186`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa` (68 MB / 71,2 MB reportado pelo Flutter)
  - Observação: build gerado via `./build_ios.sh 186` na branch `cursor/fix-cliente-save-error-race-adad`, sobre os commits `465fe02` (catálogo de métodos de calagem + oculta tipos não usados no seletor), `1bc3e40` (método ⑧ CA+CD: NC = Y·Al³⁺ + (X − (Ca+Mg))) e `00df4eb` (limpeza de import + docs de auditoria), já enviados ao `origin`; revisão pré-commit Blocos A–F concluída e aprovada por Raudinei; `product_modules_guard` aprovado (clientes=24 dart files); `flutter analyze lib/` sem erros; `flutter test test/presentation/calibracao/` 95 verdes e `flutter test test/domain/` 275 verdes; `Info.plist` embutido confirmou `CFBundleVersion=186`, `CFBundleShortVersionString=1.0.1`, bundle `com.soloforte.soloforte` e nome `Caderno de Solo`; `release_gate` reportou a violação pré-existente de import cruzado em `lib/features/laboratorio/presentation/recomendacao/recomendacao_screen.dart` (`config_controller.dart`), mas a exportação concluiu; exportação via `tool/export_options_app_store.plist` com `manageAppVersionAndBuildNumber=false`

- 2026-09-11: IPA 187 concluída com sucesso.
  - Build: `1.0.1+187`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa` (68 MB / 71,2 MB reportado pelo Flutter)
  - Observação: build gerado via `./build_ios.sh 187` na branch `cursor/fix-cliente-save-error-race-adad`, a pedido explícito de Raudinei (IPA correta = 187); mesmo conteúdo funcional do CA+CD já enviado (`465fe02`, `1bc3e40`, `00df4eb`) mais o registro da 186 (`4edf54f`); `product_modules_guard` aprovado (clientes=24 dart files); `Info.plist` embutido confirmou `CFBundleVersion=187`, `CFBundleShortVersionString=1.0.1`, bundle `com.soloforte.soloforte` e nome `Caderno de Solo`; `release_gate` reportou a violação pré-existente de import cruzado em `lib/features/laboratorio/presentation/recomendacao/recomendacao_screen.dart` (`config_controller.dart`), mas a exportação concluiu; exportação via `tool/export_options_app_store.plist` com `manageAppVersionAndBuildNumber=false`

- 2026-09-12: IPA 188 concluída com sucesso.
  - Build: `1.0.1+188`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa` (68 MB / 71,2 MB reportado pelo Flutter)
  - Observação: build gerado via `./build_ios.sh 188`; inclui swipe na lista de Clientes (`flutter_slidable` + `AppDestructiveConfirmDialog`), correção de dessincronia TabBar/TabBarView no detalhe do cliente (deep links legados redirecionados para `?tab=…`) e canonicalização de rotas por aba; `product_modules_guard` aprovado (clientes=27 dart files); `Info.plist` embutido confirmou `CFBundleVersion=188`, `CFBundleShortVersionString=1.0.1`, bundle `com.soloforte.soloforte` e nome `Caderno de Solo`; `release_gate` reportou a violação pré-existente de import cruzado em `lib/features/laboratorio/presentation/recomendacao/recomendacao_screen.dart` (`config_controller.dart`), mas a exportação concluiu; exportação via `tool/export_options_app_store.plist` com `manageAppVersionAndBuildNumber=false`

- 2026-09-12: IPA 189 concluída com sucesso.
  - Build: `1.0.1+189`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa` (71,3 MB)
  - Observação: build gerado via `./build_ios.sh 189`; inclui action sheet na aba Análises do Cliente (Importar PDF + Inserção Manual modal), `clienteIdFixo` no fluxo manual com hierarquia travada, labs alinhados (Sellar/Exata/IBRA/Solum/MB), persistência de derivados (`ctc`, `sb`, `vPercent`, `mPercent`, `ctcEfetiva`) no save manual e testes de widget; `product_modules_guard` aprovado (clientes=28 dart files); `Info.plist` embutido confirmou `CFBundleVersion=189`, `CFBundleShortVersionString=1.0.1`, bundle `com.soloforte.soloforte` e nome `Caderno de Solo`; `release_gate` reportou violações de import cruzado pré-existentes em `recomendacao_screen.dart` e novas em `cliente_analise_entrada_sheet.dart` (flows de análise), mas a exportação concluiu; exportação via `tool/export_options_app_store.plist` com `manageAppVersionAndBuildNumber=false`

- 2026-09-12: IPA 190 concluída com sucesso.
  - Build: `1.0.1+190`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa` (69 MB / 72,1 MB reportado pelo Flutter)
  - Observação: build gerado via `./build_ios.sh 190`; corrige SB = Ca + Mg + K (Na fora da soma) em `CalcularDerivadosAnalise`, `RecommendationInputNormalizer` e `CalculosNormalizador`; CTC/V%/CTCe e a tabela Lab > Cálculos passam a usar a SB corrigida; regressão do laudo Exata 20573.2024 (Eduardo Bruxel) verde; `product_modules_guard` aprovado (clientes=28 dart files); `Info.plist` embutido confirmou `CFBundleVersion=190`, `CFBundleShortVersionString=1.0.1`, bundle `com.soloforte.soloforte` e nome `Caderno de Solo`; `release_gate` reportou violações de import cruzado pré-existentes em `recomendacao_screen.dart` e `cliente_analise_entrada_sheet.dart`, mas a exportação concluiu; exportação via `tool/export_options_app_store.plist` com `manageAppVersionAndBuildNumber=false`

- 2026-09-12: IPA 191 concluída com sucesso.
  - Build: `1.0.1+191`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa` (69 MB / 72,1 MB reportado pelo Flutter)
  - Observação: build gerado via `./build_ios.sh 191`; inserção manual redesenhada em lista vertical (uma amostra), alinhada visualmente à tela de detalhe (card de cabeçalho, seções com título bold, linhas label/valor, profundidade em Composição Física, mapa “Selecionar ponto”, bottom sheet na edição); grid multi-coluna removido; `product_modules_guard` aprovado (clientes=28 dart files); `Info.plist` embutido confirmou `CFBundleVersion=191`, `CFBundleShortVersionString=1.0.1`, bundle `com.soloforte.soloforte` e nome `Caderno de Solo`; `release_gate` reportou violações de import cruzado pré-existentes em `recomendacao_screen.dart` e `cliente_analise_entrada_sheet.dart`, mas a exportação concluiu; exportação via `tool/export_options_app_store.plist` com `manageAppVersionAndBuildNumber=false`

- 2026-09-29: IPA 192 concluída com sucesso.
  - Build: `1.0.1+192`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa` (69 MB / 72,1 MB reportado pelo Flutter)
  - Observação: build gerado via `./build_ios.sh 192` na branch `cursor/fix-cliente-save-error-race-adad` (commits `db6d65c` + `fix(calibracao)`); Calibração Corretivos — ⑥ Albrecht + Y alinhado ao ⑤, Grade única com discos 22"–42", margem do header; inserção manual/detalhe com `AnaliseManualFormWidget`, mapa com preview de ponto; SB = Ca + Mg + K em derivados/normalizador/Cálculos; `product_modules_guard` aprovado (clientes=28 dart files); `Info.plist` embutido confirmou `CFBundleVersion=192`, `CFBundleShortVersionString=1.0.1`, bundle `com.soloforte.soloforte` e nome `Caderno de Solo`; `release_gate` reportou violações de import cruzado pré-existentes em `recomendacao_screen.dart` e `cliente_analise_entrada_sheet.dart`, mas a exportação concluiu; exportação via `tool/export_options_app_store.plist` com `manageAppVersionAndBuildNumber=false`

- 2026-10-04: IPA 193 concluída com sucesso.
  - Build: `1.0.1+193`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa` (72,1 MB reportado pelo Flutter)
  - App Store Connect: processamento **Concluído** em 4 out 2026, 21:03. Em 2026-12-05 o TestFlight marca **Pronta para envio**, grupo GE, 2 instalações, 34 sessões, expiração em 29 dias. Ainda não enviada à revisão da loja. Não recompilar; a próxima IPA é 194.
  - Observação: build gerado via `./build_ios.sh 193` na branch `cursor/fix-cliente-save-error-race-adad`; inclui correção Exata (Mehlich + DTPA em `AnaliseSolo`, tabela Cálculos com extratores), regressão PDF Eduardo Bruxel 20573, auditoria de micros Sellar/IBRA/Solum/MB em `testes - cópia`; `product_modules_guard` aprovado (clientes=28 dart files); validação Flutter confirmou `Build Number: 193`, `Version Number: 1.0.1`, bundle `com.soloforte.soloforte` e nome `Caderno de Solo`; `release_gate` reportou violações de import cruzado pré-existentes em `recomendacao_screen.dart` e `cliente_analise_entrada_sheet.dart`, mas a exportação concluiu; exportação via `tool/export_options_app_store.plist` com `manageAppVersionAndBuildNumber=false`

- 2026-12-05: IPA 194 concluída com sucesso.
  - Build: `1.0.1+194`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa` (71,2 MB reportado pelo Flutter)
  - Observação: build gerado via `REQUIRE_SYNCFUSION_LICENSE=false ./build_ios.sh 194` na branch `cursor/fix-cliente-save-error-race-adad` (recomendação: card **Qualidade do Solo** só com gráfico `NutrientPhBarChart`; removidos Argila, MO e enxofre da seção); `product_modules_guard` aprovado (clientes=28 dart files); PDF lab smoke verde; validação Flutter confirmou `Build Number: 194`, `Version Number: 1.0.1`, bundle `com.soloforte.soloforte` e nome `Caderno de Solo`; `release_gate` reportou violações de import cruzado pré-existentes em `recomendacao_screen.dart` e `cliente_analise_entrada_sheet.dart`, mas a exportação concluiu; exportação via `tool/export_options_app_store.plist` com `manageAppVersionAndBuildNumber=false`; **pendente** upload ao ASC e confirmação de processamento — preferir rebuild com `export SYNCFUSION_LICENSE_KEY=…` se exigir compliance explícito no `dart-define`

- 2026-12-06: IPA 199 concluída com sucesso.
  - Build: `1.0.1+199`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa` (68 MB no disco / 71,2 MB reportado pelo Flutter)
  - Observação: build gerado via `./build_ios.sh 199` na branch `cursor/padrao-design-emocional-eb7c` (padrão emocional `docs/DESIGN_EMOCIONAL.md`, plano `docs/PLANO_MELHORIA_APP.md`, quality-gate verde no GitHub, remoção do `_toLaudo` morto em `recomendacao_screen.dart`); `product_modules_guard` e `release_gate` completos (quality + observability + cobertura); `Info.plist` embutido confirmou `CFBundleVersion=199`, `CFBundleShortVersionString=1.0.1`, bundle `com.soloforte.soloforte` e nome `Caderno de Solo`; exportação via `tool/export_options_app_store.plist` com `manageAppVersionAndBuildNumber=false`; `SYNCFUSION_LICENSE_KEY` não estava no ambiente — mesmo critério da IPA 194; **pendente** upload pelo Transporter e processamento no ASC

- 2026-12-06: IPA 200 concluída com sucesso.
  - Build: `1.0.1+200`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa` (68 MB no disco / 71,2 MB reportado pelo Flutter)
  - Simulador: `Analise/build/ios/simulator/Caderno de Solo.app` (`1.0.1+200`, arm64)
  - Observação: build gerado via `./build_ios.sh 200` na branch `cursor/padrao-design-emocional-eb7c` (commit `fbb75b3` — Qualidade do Solo com radar alinhado ao `RECOMENDACAO.html`, remoção de `NutrientPhBarChart` e teste `qualidade_solo_section_test.dart`); `product_modules_guard` aprovado (clientes=28 dart files); `release_gate` **PASSED** (quality + ground truth + observability); `Info.plist` embutido confirmou `CFBundleVersion=200`, `CFBundleShortVersionString=1.0.1`, bundle `com.soloforte.soloforte` e nome `Caderno de Solo`; exportação via `tool/export_options_app_store.plist` com `manageAppVersionAndBuildNumber=false`; `SYNCFUSION_LICENSE_KEY` não estava no ambiente — mesmo critério das IPAs 194 e 199; **pendente** upload pelo Transporter e processamento no ASC

- 2026-12-07: IPA 201 concluída com sucesso.
  - Build: `1.0.1+201`
  - IPA: `Analise/build/ios/ipa/Caderno de Solo.ipa` (68 MB no disco / 71,2 MB reportado pelo Flutter)
  - Simulador: `Analise/build/ios/simulator/Caderno de Solo.app` (`1.0.1+201`, arm64)
  - Observação: build gerado via `./build_ios.sh 201` na branch `cursor/ipa-201-melhorias-7216`, já enviada ao `main`. Inclui o que entrou em 07/12 e ainda não estava no `main`: Lab redesenhado e seleção múltipla de amostras (`df263a3`), relações pela razão das médias (`8854f3f`), recomendação repetindo calagem/gesso/fósforo da tela Cálculos, radar com pH em água (CaCl2 + 0,6 quando não há água) e micros sem teor no solo sem dose de correção. `product_modules_guard` aprovado (clientes=28 dart files); `release_gate` **PASSED** (quality + ground truth + observability); `Info.plist` embutido confirmou `CFBundleVersion=201`, `CFBundleShortVersionString=1.0.1`, bundle `com.soloforte.soloforte`, nome `Caderno de Solo` e `ITSAppUsesNonExemptEncryption=false`; exportação via `tool/export_options_app_store.plist` com `manageAppVersionAndBuildNumber=false`; `SYNCFUSION_LICENSE_KEY` não estava no ambiente — mesmo critério das IPAs 194, 199 e 200; **pendente** upload pelo Transporter e processamento no ASC
