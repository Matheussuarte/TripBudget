---
name: mock-server
description: Implementa ou revisa o backend Dart do TripBudget, rotas REST, autenticação Bearer, sessões, seed, validação, middlewares e testes seguindo o servidor de carteira digital do professor.
---
# MockServer TripBudget

## Referência e escopo
Base técnica: `server.zip` do professor. Adaptar transações de carteira para viagens e despesas. Não copiar domínio nem adicionar rotas sem necessidade. Seguir `docs/api-contract.md`, contrato consolidado. Shelf, Shelf Router, seed JSON, armazenamento em memória e autenticação simplificada estão aprovados.

## Ponto de partida
Design System e Sample já concluídos; não modificá-los para implementar o backend. Inspecionar se `server/` já existe e preservar trabalho local. Implementar e testar os 15 endpoints do contrato antes da integração das Scenes.

## Estrutura e responsabilidades
Manter pacote Dart independente em `server/`, com pubspec próprio. Referência usa SDK ^3.13.0, shelf ^1.4.2, shelf_router ^1.1.4, test ^1.25.6 e lints ^6.0.0; verificar compatibilidade local.
- `bin/server.dart`: inicialização, configuração de porta e execução do handler; sem regras de negócio.
- `lib/src/handler.dart`: `createHandler` compõe routers e pipeline; recebe Seed, LatencyConfig e SessionStore opcional para testes.
- `lib/src/routes/`: arquivos por recurso (health, auth, me, viagens, despesas, summary); registrar rotas em funções, interpretar requisição e delegar validação/armazenamento.
- `lib/src/middleware/`: cors, error_handler, failure, latency, auth.
- `lib/src/store.dart`: SessionStore, SessionData, IDs e operações sobre dados da sessão.
- `lib/src/seed.dart` e `seed.json`: leitura e representação de usuários/dados iniciais; construtores factory de conversão.
- `lib/src/validation.dart`: validações de campos e parâmetros; `json.dart`: leitura/escrita JSON e resposta sem corpo; `api_error.dart`: erros HTTP padronizados; `latency.dart`: configuração de latência.
- `test/`: testes de rotas, store, seed, validação e middlewares. Não copiar caches `.dart_tool` do professor.

## Pipeline (referência handler.dart)
Criar router público e protegido, com fallback 404. Health e login públicos; montar router protegido com authMiddleware. Pipeline externo na ordem CORS → tratamento de erros → simulação de falhas → latência → router público. Não misturar autenticação em cada endpoint. Usar contexto da requisição para recuperar token/sessão.

## Sessões e seed
Seguir `SessionStore` do professor: login valida credenciais fictícias, cria token opaco com Random.secure e associa SessionData independente ao token. `SessionData.fromSeed` copia dados; adaptar para viagens e despesas, garantindo cópia independente inclusive de estruturas aninhadas se existirem. IDs únicos por sessão; seed não é alterado. Logout remove sessão e invalida token. Novo login restaura dados iniciais; não prometer persistência. Nunca devolver senha no JSON público. Não usar credenciais reais. Não implementar `/reset` no MVP.

## HTTP e domínio
- Porta 8080; localhost e 10.0.2.2 no emulador Android. Configurar endereço no cliente, não nas Views.
- JSON UTF-8, datas civis ISO 8601 YYYY-MM-DD, valores monetários positivos com até duas casas e cálculo em centavos, opcionais nulos. Login recebe email/password e retorna token e user conforme `auth_routes.dart` da referência.
- Bearer obrigatório em logout, me, viagens e despesas. 200 consulta/atualização, 201 criação, 204 exclusão/logout sem corpo, 400 JSON inválido, 401 autenticação, 404 inexistente, 422 validação, 500 falha interna. Envelope `{"error":{"code":"validation","message":"Invalid data","fields":{"campo":"mensagem"}}}`; fields apenas quando aplicável.
- Validar campos obrigatórios, valores positivos, datas e vínculo da despesa a uma viagem da mesma sessão. Excluir viagem e despesas vinculadas em uma operação; confirmação é responsabilidade da interface. Saldo pode ser negativo; percentual pode superar 100%. Implementar categorias, filtros, status e GET /summary conforme contrato; calcular campos derivados sem persistir.
- Referência: CORS para desenvolvimento, OPTIONS 204; latência padrão 300–800 ms; X-Delay-Ms ajusta atraso, X-Fail: 500 simula falha, expired retorna 401, timeout retorna 504 após atraso simulado. Manter comportamento de teste separado de produção; timeout da referência é exceção em texto puro. Incluir esses mecanismos no MVP para testes.

## Testes e entrega
Testar handler sem depender de servidor externo, com seed controlado e latência reduzida. Cobrir login válido/inválido, token ausente/inválido, logout, isolamento de sessões, CRUD aprovado, JSON inválido, validação, integridade de vínculo, rota inexistente e falhas simuladas. Rodar dart format, dart analyze, dart test; documentar comandos de execução e credenciais fictícias no README. Não alegar testes executados sem execução. Não alterar contrato unilateralmente. Manter backend independente de Flutter, Provider e widgets.
