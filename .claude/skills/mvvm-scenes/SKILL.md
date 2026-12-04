---
name: mvvm-scenes
description: Implementa e revisa Scenes Flutter do TripBudget com MVVM, Simple Factory, injeção de dependências, Provider, navegação e integração HTTP com o MockServer.
---
# Scenes e integração TripBudget

## Referência e decisões
A Scene Login do professor possui login_view.dart, login_view_model.dart, login_result.dart, server_login.dart, login_coordinator.dart e login_factory.dart. LoginFactory.make() cria DefaultServerLogin e DefaultLoginCoordinator, injeta no LoginViewModel e retorna LoginView. A referência usa ChangeNotifier e ListenableBuilder; ServerLogin é interface com implementação local e HTTP; a Factory seleciona a local. Coordinator está vazio e token não é armazenado pelo ViewModel. Não copiar essas limitações. TripBudget usa Provider + ChangeNotifier conforme decisão anterior, HTTP real contra MockServer e sessão compartilhada em memória. Não é necessário copiar seis arquivos em todas as Scenes. Factory estática de composição não é Factory Method GoF.

## Estrutura proposta
`app/lib/scenes/{login,home,trips,create_trip,trip_details,expenses,create_expense}/` com `<feature>_view.dart`, `<feature>_view_model.dart`, `<feature>_factory.dart` e coordinator quando necessário. `app/lib/core/` para cliente HTTP, sessão e navegação compartilhada; `app/lib/data/` para modelos, contratos e serviços/repositories compartilhados. Ajustar nomes ao código existente sem duplicar responsabilidades.
- View: compõe widgets do Design System, observa estado com Provider (watch/select), encaminha ações; controllers e foco locais com dispose; sem HTTP ou regra de negócio.
- ViewModel: ChangeNotifier, estado privado e getters, comandos async, validação de apresentação, loading/error/empty/success, bloqueio de envio duplicado; injeta abstrações pelo construtor. Não usar BuildContext nem chamar Navigator diretamente. Tratar descarte durante operações assíncronas e respostas obsoletas.
- Model/dados: entidades imutáveis, factory fromJson, payloads de escrita, resultados tipados (sealed success/failure quando útil), serviços/repositories e regras de domínio. Não duplicar cálculos financeiros autoritativos do servidor.
- Factory: método estático make monta dependências e retorna a View envolvida em ChangeNotifierProvider(create: ...), garantindo descarte do ViewModel. Recebe dependências compartilhadas já compostas na raiz; não criar sessão ou cliente novo por Scene. Não usar Provider.value para objetos recém-criados.
- Coordinator: contrato de navegação injetável quando necessário; implementar destinos e retorno após sucesso, sem colocar HTTP nele. Não criar arquivos vazios apenas para cumprir estrutura.

## Comunicação
Consultar docs/api-contract.md antes de implementar. Cliente http.Client centralizado, injetável e fechado pelo proprietário; base URL configurável (Android emulador 10.0.2.2:8080, demais localhost:8080); timeout 15s; JSON UTF-8, Bearer nas rotas protegidas. Tratar 200/201, 204 sem decodificar corpo, 400/401/404/422/500, timeout, falha de rede e JSON inesperado. Mapear erros para mensagens pt-BR e campos. Login inválido não é expiração de sessão; 401 em rota protegida invalida sessão e redireciona uma vez ao login. Nunca registrar senha/token. Implementações simuladas locais apenas para testes, nunca como padrão do app final.

| Scene | Operações |
|---|---|
| Login | POST /auth/login; guardar AuthSession e navegar para Home |
| Home | GET /summary, GET /viagens; logout POST /auth/logout |
| Trips | GET /viagens com q/status/category; navegar para detalhe/criação |
| Create Trip | POST /viagens; PUT /viagens/:id na edição |
| Trip Details | GET /viagens/:id, GET /despesas?tripId=...; DELETE viagem com confirmação; editar via formulário |
| Expenses | GET /despesas com filtros e GET /summary; excluir despesa com confirmação e editar via formulário |
| Create Expense | GET /viagens para seleção; POST /despesas ou PUT /despesas/:id na edição; GET /despesas/:id quando necessário |

GET /me disponível para dados da sessão quando necessário. Após mutações, recarregar listas, detalhe e resumo afetados. Logout descarta sessão local; tratar falha de rede sem prometer invalidação remota. Não adicionar endpoints.

## Implementação incremental
1. Inspecionar pacote Design System e Sample; obter screenshot da Scene antes de implementar sua View. Usar tema e componentes existentes, sem copiar widgets. Documentar campos, ações, estados e navegação por Scene.
2. Após backend validado, montar app, modelos, cliente, sessão e navegação; implementar Login como primeira fatia vertical e testar com servidor.
3. Implementar Home, Trips, Create Trip, Trip Details, Create Expense e Expenses, respeitando dependências e contrato. Reutilizar formulários na edição; confirmação em modal; sem novas telas fora do escopo.
4. Testar ViewModels com serviços falsos, parsing, cliente HTTP com MockClient, widgets e integração com MockServer. Cobrir sucesso, falhas, validação, sessão expirada, filtros, CRUD e atualização de totais. Executar dart format, flutter analyze, flutter test e teste manual em emulador; informar resultados reais e bloqueios.
