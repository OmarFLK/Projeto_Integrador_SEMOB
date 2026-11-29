# Cache de transporte e guardrail do assistente

## Fluxo

`AiAssistantPage._ask` → `POST /api/v1/assistant` → autenticação/permissão/validação em `backend/lib/api.dart` → API CMob do MAUA_IA. O MAUA_IA aplica o guardrail antes de executar análise, recuperar trechos e chamar o Barô. A chave Jev pertence exclusivamente ao MAUA_IA; nunca ao Flutter nem ao Dart.

O Dart envia somente período/filtros mínimos ao provedor. Após uma resposta permitida, pode montar os agregados de contexto para a resposta local. `out_of_scope` e `clarification` retornam antes de `assistantContext`, com fontes vazias e o JSON que o Flutter já aceita. Metadados do período e preferências autenticadas continuam sendo lidos antes da chamada.

## Redis compatível

`CachedDocumentStore` envolve apenas o banco de transporte. Usuários, fotos e sessões não entram nesse cache. A geração corrente vem sempre da origem; leituras de tabelas usam geração, tabela e período na chave. Mudança de importação publica outra geração e não reutiliza entradas antigas. O cache tem TTL de aproximadamente cinco minutos com jitter, limite de 512 KiB por entrada e single-flight local limitado.

Ativação no backend SEMOB:

```dotenv
CACHE_ENABLED=true
REDIS_URL=redis://CONEXAO_INTERNA_AUTORIZADA
CACHE_PREFIX=semob:production
CACHE_TIMEOUT_MS=250
```

Use prefixo diferente para MAUA_IA, staging e desenvolvimento. `rediss://` usa TLS com validação padrão; credenciais percent-encoded e seleção de database são suportadas. Falhas são misses e aplicam breve backoff: o banco continua sendo a origem. Não compartilhar esse cache descartável com filas ou registros duráveis. Cache não garante ganho em toda consulta: medir taxa de acerto, RTT e carga na origem.

Local com Docker já configurado:

```text
docker compose -f compose.yaml -f compose.cache.yaml up --build
```

O override cria Valkey para desenvolvimento. Em produção, Render Key Value usa protocolo compatível; não exige Redis Search. A conta e a conexão precisam estar autorizadas. Não adicionar URLs com senha ao Git.

## MAUA_IA

O backend MAUA_IA adiciona o Jev, o cache de embeddings/recuperação e pgvector. Consulte `docs/AI_DATA_STACK.md` no checkout da IA. A fonte operacional MongoDB e os cálculos DuckDB continuam existentes; banco vetorial não recalcula indicadores.

## Verificação

```text
cd backend
dart analyze
dart test
```

Para os testes que usam serviços reais, configure `SEMOB_TEST_DATABASE_URL` com PostgreSQL descartável e `SEMOB_TEST_REDIS_URL` com Redis/Valkey de teste. Os testes de Mongo, fonte privada e integração HTTP completa só executam com suas configurações próprias; skips não são comprovação de produção.

Rollback: `CACHE_ENABLED=false` restaura o caminho direto. O guardrail remoto é desligado no MAUA_IA por `JEV_SCOPE_ENABLED=false`, preservando a política local.
