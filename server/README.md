# TripBudget — MockServer

API REST simulada do TripBudget para desenvolvimento e testes do aplicativo.
Dados em memória por sessão, autenticação Bearer e seed fictício em `seed.json`.
Contrato completo em `../docs/api-contract.md`.

> Sem banco persistente, cadastro, recuperação de senha ou refresh token.
> Reiniciar o servidor descarta todas as sessões.

## Requisitos

- Dart SDK `^3.13.0`

## Executar

```bash
cd server
dart pub get
dart run bin/server.dart
```

Endereços:

- Local: `http://localhost:8080`
- Emulador Android: `http://10.0.2.2:8080`

Variáveis de ambiente (opcionais):

| Variável | Padrão | Uso |
|---|---|---|
| `PORT` | `8080` | Porta HTTP |
| `SEED_FILE` | `seed.json` | Caminho do seed (relativo à pasta de execução) |
| `LATENCY_MIN_MS` | `300` | Latência mínima simulada |
| `LATENCY_MAX_MS` | `800` | Latência máxima simulada |

## Credenciais fictícias de desenvolvimento

Somente para desenvolvimento local; não são credenciais reais.

| E-mail | Senha | Observação |
|---|---|---|
| `ana@tripbudget.dev` | `123456` | 4 viagens e 8 despesas |
| `bruno@tripbudget.dev` | `123456` | Sem viagens (estados vazios) |

## Testes

```bash
cd server
dart format --set-exit-if-changed .
dart analyze
dart test
```

Os testes chamam o handler diretamente, sem abrir porta, com relógio fixo em
30/11/2026 (12:00 em Palmas) e latência zero.

## Simulação de falhas e latência

Cabeçalhos aceitos em todas as rotas, exceto `/health`:

| Cabeçalho | Efeito |
|---|---|
| `X-Fail: 500` | Responde `500 internal` |
| `X-Fail: expired` | Responde `401 token_expired` |
| `X-Fail: timeout` | Aguarda 60 s e responde `504` em texto puro |
| `X-Delay-Ms: <n>` | Atrasa a resposta por `n` milissegundos |

## Rotas

| Método | Rota | Auth | Sucesso |
|---|---|---|---|
| GET | `/health` | Não | 200 |
| POST | `/auth/login` | Não | 200 |
| POST | `/auth/logout` | Sim | 204 |
| GET | `/me` | Sim | 200 |
| GET | `/viagens` | Sim | 200 |
| GET | `/viagens/:id` | Sim | 200 |
| POST | `/viagens` | Sim | 201 |
| PUT | `/viagens/:id` | Sim | 200 |
| DELETE | `/viagens/:id` | Sim | 204 |
| GET | `/despesas` | Sim | 200 |
| GET | `/despesas/:id` | Sim | 200 |
| POST | `/despesas` | Sim | 201 |
| PUT | `/despesas/:id` | Sim | 200 |
| DELETE | `/despesas/:id` | Sim | 204 |
| GET | `/summary` | Sim | 200 |

Erros seguem o envelope `{"error":{"code":"...","message":"...","fields":{...}}}`.
`fields` aparece apenas em erros de validação (422).

## Estrutura

```
bin/server.dart          inicialização e configuração
lib/tripbudget_server.dart   exportações públicas
lib/src/handler.dart     composição de routers e middlewares
lib/src/routes/          rotas por recurso
lib/src/middleware/      cors, erros, falhas, latência e autenticação
lib/src/store.dart       sessões, IDs e operações sobre dados da sessão
lib/src/models.dart      entidades imutáveis com fromJson e toJson
lib/src/validation.dart  validação de payloads e filtros
seed.json                dados iniciais fictícios
test/                    testes de rotas, regras, seed e falhas
```
