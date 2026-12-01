# TripBudget

Projeto acadêmico mobile de planejamento financeiro de viagens: cadastrar viagens, definir orçamento, registrar despesas e acompanhar gastos e saldo. MVP com operações reais sobre dados simulados em memória.

## Estado atual (30/11/2026)
- Concluído: Foundations, Components e sete Screens no Figma; contrato da API; pacote Flutter independente `design_system/`; aplicativo `design_system_sample/` com catálogo de 23 componentes e seis categorias; MockServer `server/` com 15 endpoints, seed fictício e 92 testes passando (`dart analyze` sem issues; rotas conferidas com curl).
- O usuário confirmou execução bem-sucedida do Sample e testes passando. Não recriar esses projetos. Inspecionar o estado real do Git e arquivos locais; não presumir que o último commit foi realizado.
- Concluído: infraestrutura do `app/` (configuração de API, cliente HTTP centralizado, erros pt-BR, sessão compartilhada, modelos com fromJson, repositório de autenticação e troca de área por sessão); 37 testes passando, `flutter analyze` sem issues, APK debug gerado.
- Concluído: Scenes Login, Home, Trips, Trip Details, Trip Form (criar/editar viagem), Expenses e Expense Form (criar/editar/excluir despesa), com navegação por coordinator e shell de abas; 103 testes passando e `flutter analyze` sem issues; fluxo CRUD validado contra o MockServer real.
- Pendentes: conferência visual no emulador contra as referências (cabeçalho com foto da Login ainda sem asset), decisão sobre alinhar o seed aos valores das telas, e integração final. Não há MCP Figma configurado; usar screenshots exportados pelo usuário e pedir referências ausentes.
- Próxima ação: inspecionar repositório e apresentar plano; iniciar MockServer conforme contrato após autorização. Em paralelo lógico, consolidar referências visuais antes de implementar cada View.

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
