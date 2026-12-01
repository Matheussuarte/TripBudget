# TripBudget

Projeto acadêmico mobile de planejamento financeiro de viagens: cadastrar viagens, definir orçamento, registrar despesas e acompanhar gastos e saldo. MVP com operações reais sobre dados simulados em memória.

## Estado atual (30/11/2026)
- Concluído: Foundations, Components e sete Screens no Figma; contrato da API; pacote Flutter independente `design_system/`; aplicativo `design_system_sample/` com catálogo de 23 componentes e seis categorias; MockServer `server/` com 15 endpoints, seed fictício e 92 testes passando (`dart analyze` sem issues; rotas conferidas com curl).
- O usuário confirmou execução bem-sucedida do Sample e testes passando. Não recriar esses projetos. Inspecionar o estado real do Git e arquivos locais; não presumir que o último commit foi realizado.
- Concluído: infraestrutura do `app/` (configuração de API, cliente HTTP centralizado, erros pt-BR, sessão compartilhada, modelos com fromJson, repositório de autenticação e troca de área por sessão); 37 testes passando, `flutter analyze` sem issues, APK debug gerado.
- Concluído: Scenes Login, Home, Trips, Trip Details, Trip Form (criar/editar viagem), Expenses e Expense Form (criar/editar/excluir despesa), com navegação por coordinator e shell de abas; 103 testes passando e `flutter analyze` sem issues; fluxo CRUD validado contra o MockServer real.
- Concluído: auditoria de integração (30/11/2026). O MockServer está sem resíduos da Carteira (pacote `tripbudget_server`, sem `/transactions`); os 15 endpoints do contrato batem com o servidor. Correções aplicadas: corpo vazio em POST vira 422 com `fields` (400 só para JSON malformado ou não-objeto); esquema Bearer aceito em qualquer caixa; valores monetários não finitos (`NaN`, `Infinity`) rejeitados na apresentação; timeout de 15 s único (cobre envio e leitura); erro de exclusão em Trip Details exibido; edição a partir do detalhe não repropaga mais `dataVersion` ao fechar; Home ignora respostas obsoletas. Rodada 2: `_saving` e `_deleting` restaurados em `try/finally`; Trips, Expenses e Home recarregam pelo `dataVersion` sem recriar a aba, preservando busca e filtros; tom de orçamento pela RN17 em centavos (`budgetToneFor`), com `tone` opcional nos componentes do Design System.
- Validação da auditoria: MockServer `dart analyze` sem issues e `dart test` com 94 testes passando; app `flutter analyze` sem issues e `flutter test` com 117 testes passando; endpoints validados com HTTP real (login/logout, 401, 422, CRUD de viagens e despesas, isolamento entre sessões, `X-Fail: expired`).
- Pendências conhecidas: Design System (`app_radio_button.dart`) com 2 infos de depreciação do `groupValue`/`onChanged` (migrar para `RadioGroup` altera a API do componente; não alterado sem aprovação); `AppDependencies.dispose()` documentado mas não chamado (a raiz vive com o processo); cores e tamanhos literais em algumas Views e `_TotalCard` artesanal em Expenses (substituir por tokens só sem alterar o Figma); `LoginViewModel` usa `_disposed` em vez de `SafeNotifier`; `HomeViewModel` ainda carrega sumário e viagens em série; conferência visual no emulador não executada.
- Pendentes gerais: conferência visual no emulador contra as referências (cabeçalho com foto da Login ainda sem asset), alinhamento do seed aos valores das telas (decisão adiada pelo usuário), e integração final. Não há MCP Figma configurado; usar screenshots exportados pelo usuário e pedir referências ausentes.
- Próxima ação: decidir sobre as pendências acima e sobre o alinhamento do seed; a conferência visual depende de um emulador disponível.

## Requisitos consolidados
- Flutter e Dart com null safety; MVVM e Factory conforme padrões do professor. Usar factory fromJson nos modelos e factory fromPalette no tema; construtores nomeados e enums para variantes. Não confundir construtores nomeados com Factory Method GoF.
- View: widgets e interações; ViewModel: estado, comandos e validação de apresentação; Model/camada de dados: entidades, regras de domínio, repositories e services. Não realizar HTTP nas Views.
- Provider + ChangeNotifier; notifyListeners para alterações; setState apenas para estado visual local. Injeção via construtores e Provider, sem service locator. Pacote http, cliente centralizado e injetável.
- MockServer Dart independente em server/, Shelf + Shelf Router, seed.json, armazenamento em memória por sessão, autenticação Bearer, login/logout e validação no servidor. Sem banco persistente, cadastro, recuperação de senha ou refresh token.
- Figma é a referência visual: Foundations, Components e Screens. Não alterar identidade visual sem aprovação.

## Escopo
Sete telas concluídas no Figma: Login, Home, Trips, Create Trip, Trip Details, Create Expense e Expenses. Navegação principal: Início, Viagens, Despesas. Login precede áreas protegidas; logout por ação acessível na interface. Reutilizar formulários para edição e modal para confirmação de exclusão, sem criar novas telas. Interface pt-BR, BRL, datas localizadas; código e atributos em inglês.

## Estrutura e composição
Manter `design_system/`, `design_system_sample/`, `server/` e `app/` como projetos irmãos, cada qual com pubspec próprio. App e Sample dependem de `tripbudget_design_system` via `path: ../design_system`. Sample permanece independente de backend e MVVM.
Organizar app por feature em `lib/scenes/<feature>/` com View, ViewModel, Factory e Coordinator quando houver navegação. Modelos, resultados genéricos, sessão e cliente HTTP compartilhados ficam em `lib/core/` ou `lib/data/`. A Factory estática monta dependências e retorna a View; seguir a referência LoginFactory do professor. Manter Provider + ChangeNotifier já aprovado, embora a referência use ListenableBuilder. Não duplicar mecanismos de estado. Ver skill mvvm-scenes.

## Fontes de instruções
- Aplicar `.claude/skills/design-system/SKILL.md` para UI, tokens, tema e criação de componentes.
- Aplicar `.claude/skills/mock-server/SKILL.md` para backend, sessões, rotas e testes.
- Aplicar `.claude/skills/mvvm-scenes/SKILL.md` para Scenes, composição, estado, navegação e integração HTTP.
- `docs/api-contract.md` é o contrato consolidado de modelos, regras e HTTP; seguir antes de implementar ambos os lados. Não alterar unilateralmente.
- Referências do professor: padrões técnicos, não identidade visual nem domínio do TripBudget.

## Execução
Apresentar plano breve e executar por etapas autorizadas: backend e testes; infraestrutura do app; Login integrada; demais Scenes; integração e validação final. Reutilizar tokens/tema/componentes existentes. Atualizar este registro de progresso após cada entrega validada. Não fazer commit ou push sem autorização. Tratar loading, erro, vazio, validação e perda de sessão; atualizar consultas e resumo após mutações. Não substituir HTTP por dados fixos nas Views. Não ampliar escopo sem autorização. Se MCP/Figma indisponível, solicitar referência visual; não inventar tokens. Reportar testes efetivamente executados e limitações.
