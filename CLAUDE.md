# TripBudget

Projeto acadêmico mobile de planejamento financeiro de viagens: cadastrar viagens, definir orçamento, registrar despesas e acompanhar gastos e saldo. MVP com operações reais sobre dados simulados em memória.

## Requisitos consolidados
- Flutter e Dart com null safety; MVVM e Factory conforme padrões do professor. Usar factory fromJson nos modelos e factory fromPalette no tema; construtores nomeados e enums para variantes. Não confundir construtores nomeados com Factory Method GoF.
- View: widgets e interações; ViewModel: estado, comandos e validação de apresentação; Model/camada de dados: entidades, regras de domínio, repositories e services. Não realizar HTTP nas Views.
- Provider + ChangeNotifier; notifyListeners para alterações; setState apenas para estado visual local. Injeção via construtores e Provider, sem service locator. Pacote http, cliente centralizado e injetável.
- MockServer Dart independente em server/, Shelf + Shelf Router, seed.json, armazenamento em memória por sessão, autenticação Bearer, login/logout e validação no servidor. Sem banco persistente, cadastro, recuperação de senha ou refresh token.
- Figma é a referência visual: Foundations, Components e Screens. Não alterar identidade visual sem aprovação.

## Escopo
Sete telas concluídas no Figma: Login, Home, Trips, Create Trip, Trip Details, Create Expense e Expenses. Navegação principal: Início, Viagens, Despesas. Login precede áreas protegidas; logout por ação acessível na interface. Reutilizar formulários para edição e modal para confirmação de exclusão, sem criar novas telas. Interface pt-BR, BRL, datas localizadas; código e atributos em inglês.

## Fontes de instruções
- Aplicar `.claude/skills/design-system/SKILL.md` para UI, tokens, tema e criação de componentes.
- Aplicar `.claude/skills/mock-server/SKILL.md` para backend, sessões, rotas e testes.
- `docs/api-contract.md` é o contrato consolidado de modelos, regras e HTTP; seguir antes de implementar ambos os lados. Não alterar unilateralmente.
- Referências do professor: padrões técnicos, não identidade visual nem domínio do TripBudget.

## Execução
Apresentar plano breve; implementar backend e testes, tokens/tema/componentes, camada de dados e MVVM, telas e integração. Tratar loading, erro, vazio, validação e perda de sessão; atualizar consultas e resumo após mutações. Não substituir HTTP por dados fixos nas Views. Não ampliar escopo sem autorização. Se MCP/Figma indisponível, solicitar referência visual; não inventar tokens. Reportar testes efetivamente executados e limitações.
