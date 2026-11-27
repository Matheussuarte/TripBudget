# Contrato da API — TripBudget

Versão 1.0 — consolidado para implementação do MVP. Adaptação do servidor de carteira digital do professor; os recursos de viagem e despesa são específicos do TripBudget.

## 1. Transporte e sessão

Base `http://localhost:8080`; Android emulador `http://10.0.2.2:8080`. Configuração centralizada no cliente. JSON UTF-8, Content-Type application/json para corpos JSON. Authorization: Bearer <token> nas rotas protegidas. Health e login públicos. OPTIONS 204 para CORS de desenvolvimento.

Login cria token opaco aleatório e cópia independente do seed do usuário. Alterações CRUD afetam a sessão, nunca o seed. Logout invalida token e descarta dados; novo login restaura seed. Reiniciar servidor perde sessões. Sem autenticação de produção. Usar dois usuários fictícios no seed, por exemplo ana@tripbudget.dev e bruno@tripbudget.dev, senha 123456 (somente desenvolvimento). Documentar no README. Não retornar senha.

## 2. Modelos e formatos

Classes Dart em inglês, JSON camelCase, IDs String opacos gerados no servidor (prefixos user_, trip_, exp_). IDs únicos por recurso dentro da sessão, sem reutilização após exclusão. Datas civis `YYYY-MM-DD` (ISO 8601), sem horário/fuso; Dart DateTime representando ano/mês/dia, sem conversão UTC que altere o dia. Status usa data civil de Palmas (UTC-03:00), relógio injetável em testes. Valores monetários JSON numéricos positivos com até duas casas; converter para centavos inteiros para somar e comparar; rejeitar valores não finitos, zero, negativos ou mais de duas casas. Campos opcionais ausentes ou vazios normalizados a null. Strings obrigatórias não vazias após trim.

| Modelo | Campos |
|---|---|
| User | id: String, name: String, email: String |
| Trip | id: String, name: String, destination: String, startDate: DateTime, endDate: DateTime, budget: double, category: String, description: String? |
| Expense | id: String, tripId: String, description: String, amount: double, category: String, date: DateTime, notes: String? |
| AuthSession | token: String, user: User |
| FinancialSummary | totalBudget: double, totalSpent: double, available: double, usedPercentage: double, tripCount: int, expenseCount: int |

Trip na resposta também contém status, totalSpent, available, usedPercentage (somente leitura). Expense na resposta também contém tripName (somente leitura, derivado do vínculo). User é implícito na sessão, sem userId enviado pelo cliente. Modelos usam factory fromJson; payloads de escrita não incluem campos derivados ou id.

Categorias de viagem (códigos/labels adotados para MVP): leisure/Lazer, business/Negócios, family/Família, other/Outros. Categorias de despesa: accommodation/Hospedagem, food/Alimentação, transport/Transporte, activities/Passeios, other/Outros. Códigos estáveis; conferir labels e opções com Figma antes de implementar UI; se divergirem, reportar e alinhar contrato e seed conjuntamente, sem alteração silenciosa. Chips Todas não são categoria de registro.

## 3. Regras de negócio

- RN01: autenticação nas rotas protegidas.
- RN02–03: orçamento e valor de despesa positivos, conforme precisão monetária acima.
- RN04: datas válidas; endDate >= startDate.
- RN05: tripId deve identificar viagem da mesma sessão.
- RN06: permitir despesas acima do orçamento; saldo negativo permitido.
- RN07: totalSpent = soma dos valores das despesas vinculadas.
- RN08: available = budget - totalSpent; usedPercentage = 100 * totalSpent / budget, arredondado a duas casas na resposta; se resumo sem viagens, percentual 0. Resumo global soma orçamentos e despesas, não média de percentuais.
- RN09–10: isolamento por token e descarte no logout.
- RN11: DELETE viagem remove viagem e despesas vinculadas em uma operação; UI exige confirmação antes de enviar. Não excluir parcialmente.
- RN12: despesa pode ocorrer antes, durante ou após a viagem (reservas e acertos); exigir apenas data civil válida.
- RN13: upcoming se hoje < startDate; completed se hoje > endDate; inProgress caso contrário (limites inclusivos). Não persistir status.
- RN14: categorias predefinidas; rejeitar códigos desconhecidos.
- RN15: validação de apresentação no ViewModel e validação autoritativa no servidor; retornar erros por campo.
- RN16: servidor gera IDs; PUT preserva ID; PUT despesa pode alterar tripId se válido.
- RN17: alerta normal <80%, warning >=80% e <100%, error >=100%; comparar valores em centavos sem arredondar percentual para decidir estado; barra limitada visualmente a 100%, texto pode ultrapassar. Sem viagens: normal e 0%.
- RN18: campos derivados calculados no servidor a cada leitura e mutação; nunca aceitos como entrada. Atualizar listas, detalhes e resumo após mutação.

## 4. Endpoints

| Método | Rota | Auth | Sucesso | Resposta |
|---|---|---|---|---|
| GET | /health | Não | 200 | status, version |
| POST | /auth/login | Não | 200 | AuthSession |
| POST | /auth/logout | Sim | 204 | sem corpo |
| GET | /me | Sim | 200 | User |
| GET | /viagens | Sim | 200 | array Trip |
| GET | /viagens/:id | Sim | 200 | Trip |
| POST | /viagens | Sim | 201 | Trip criado |
| PUT | /viagens/:id | Sim | 200 | Trip atualizado |
| DELETE | /viagens/:id | Sim | 204 | sem corpo |
| GET | /despesas | Sim | 200 | array Expense |
| GET | /despesas/:id | Sim | 200 | Expense |
| POST | /despesas | Sim | 201 | Expense criada |
| PUT | /despesas/:id | Sim | 200 | Expense atualizada |
| DELETE | /despesas/:id | Sim | 204 | sem corpo |
| GET | /summary | Sim | 200 | FinancialSummary |

GET /health: `{ "status": "ok", "version": "1.0.0" }`.
POST /auth/login recebe `{ "email": "ana@tripbudget.dev", "password": "123456" }`; retorna `{ "token": "tok_exemplo", "user": { "id": "user_0001", "name": "Ana", "email": "ana@tripbudget.dev" } }`. GET /me retorna diretamente o objeto user. Logout sem corpo de entrada ou saída.

### Viagens — POST e PUT
PUT substitui todos os campos editáveis; obrigatórios devem estar presentes; opcionais omitidos viram null. POST usa o mesmo payload. Exemplo:
```json
{"name":"Férias do Rio","destination":"Rio de Janeiro, RJ","startDate":"2026-12-10","endDate":"2026-12-20","budget":5000,"category":"leisure","description":null}
```
Resposta de criação (201):
```json
{"id":"trip_0001","name":"Férias do Rio","destination":"Rio de Janeiro, RJ","startDate":"2026-12-10","endDate":"2026-12-20","budget":5000,"category":"leisure","description":null,"status":"upcoming","totalSpent":0,"available":5000,"usedPercentage":0}
```
Status do exemplo pressupõe data atual anterior a 10/12/2026. GET detalhe e PUT usam a mesma estrutura de resposta.

GET /viagens aceita filtros opcionais `status=upcoming|inProgress|completed`, `category=<codigo>`, `q=<texto>` (nome ou destino, substring sem distinção de caixa). Combinar filtros com AND. Ordenar por startDate crescente e id como desempate. Sem resultados: [].

### Despesas — POST e PUT
```json
{"tripId":"trip_0001","description":"Hospedagem","amount":1200,"category":"accommodation","date":"2026-12-10","notes":null}
```
Resposta 201:
```json
{"id":"exp_0001","tripId":"trip_0001","tripName":"Férias do Rio","description":"Hospedagem","amount":1200,"category":"accommodation","date":"2026-12-10","notes":null}
```
GET detalhe e PUT usam a mesma estrutura; PUT substitui campos editáveis. GET /despesas aceita `tripId`, `category`, `q` (description ou tripName, substring sem distinção de caixa), combinados com AND. Ordenar date decrescente e id crescente no desempate. tripId inexistente no filtro retorna []; no payload de escrita retorna 422. Sem paginação no MVP. Filtros desconhecidos ou valores inválidos retornam 422; q vazio equivale a ausência. IDs de recursos inexistentes retornam 404. DELETE sem corpo de entrada ou saída.

### Resumo financeiro
GET /summary retorna os totais de toda a sessão, sem filtros. Exemplo com uma viagem e uma despesa dos exemplos acima:
```json
{"totalBudget":5000,"totalSpent":1200,"available":3800,"usedPercentage":24,"tripCount":1,"expenseCount":1}
```
Sem registros, todos os valores são zero. Home usa resumo global e lista de viagens; Trips usa lista de viagens; Trip Details usa detalhe e despesas filtradas por tripId; Expenses usa lista e resumo global (total geral, não filtrado). Após mutações, recarregar dados afetados. Sem /reset ou outros endpoints extras.

## 5. Erros e simulação

| HTTP | code | Condição |
|---|---|---|
| 400 | bad_request | JSON malformado ou corpo não objeto |
| 401 | invalid_credentials | Credenciais incorretas |
| 401 | unauthorized | Token ausente/inválido |
| 401 | token_expired | Expiração simulada |
| 404 | not_found | Recurso ou rota inexistente (com autenticação quando necessária) |
| 422 | validation | Campos ou filtros inválidos |
| 500 | internal | Erro interno ou simulado |
| 504 | — | Timeout simulado, texto puro |

Exemplo: `{"error":{"code":"validation","message":"Invalid trip","fields":{"budget":"must be greater than zero"}}}`. fields apenas quando aplicável. Campos desconhecidos ou somente leitura no payload retornam 422. Login com campos ausentes/vazios retorna 422. Cliente traduz mensagens para pt-BR, trata erros de rede e timeout sem depender de JSON em todas as respostas; 401 em rota protegida limpa sessão e retorna ao Login; 401 no login mostra erro de credenciais. Não repetir automaticamente POST após timeout.

Latência padrão 300–800 ms; X-Delay-Ms ajusta atraso; X-Fail: 500, expired, timeout reproduzem a referência (timeout 60s e 504 texto puro). Cliente usa timeout de 15s. Mecanismos apenas para desenvolvimento/teste. CORS antes dos demais middlewares.

## 6. Critérios de aceite

Testar login válido/inválido, token ausente, isolamento inclusive dois logins do mesmo usuário, logout e restauração seed, CRUD completo, campos obrigatórios, valores monetários, datas e categorias, filtros combinados, exclusão em cascata, vínculos inválidos, status nas datas limite, resumo sem dados e após CRUD, orçamento excedido, falhas simuladas. Seed deve conter dados coerentes com as telas e pelo menos um usuário sem viagens para testar estados vazios. Testes com relógio e latência controlados. Não confundir documentação com implementação ou testes executados.
