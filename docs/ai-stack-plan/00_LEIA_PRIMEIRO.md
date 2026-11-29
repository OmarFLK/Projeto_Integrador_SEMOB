# SEMOB + MAUA_IA: pesquisa e plano de evolução

Pesquisa em 29/11/2026. Este pacote contém decisões de arquitetura e 13 prompts de execução. A implementação local foi ampliada, a pedido do proprietário, para as três frentes. Cache e pgvector foram testados localmente; nenhuma infraestrutura de produção foi alterada nesta etapa.

## Parecer

Vale implementar cache distribuído e recuperação semântica, com medição antes/depois. O Jev faz sentido como classificador de escopo, conforme a especificação confirmada pelo proprietário. Cada camada resolve um problema diferente:

| Camada | Uso recomendado | Limite |
|---|---|---|
| Redis compatível / Render Key Value | Cache de agregações repetidas, opções, embeddings e resultados de recuperação | A aceleração depende da taxa de acerto e da latência de rede; não elimina o cold start dos backends |
| PostgreSQL + pgvector no Neon do MAUA_IA | Índice persistente de trechos e embeddings semânticos do RAG | Precisa de um modelo de embeddings, ingestão e avaliação de relevância |
| Jev / TypeSafe | Dentro do escopo, fora do escopo ou ambíguo, antes do RAG e do Barô | Probabilidade não garante acerto; falhas usam a política local existente |
| MongoDB existente | Fonte dos registros operacionais do SEMOB | Não substituir por vetores para somas, filtros ou totais |
| DuckDB existente | Cálculos determinísticos na IA | Não pedir ao Jev nem ao gerador para recalcular resultados |
| Vercel/CDN e, se necessário, object storage | Assets públicos e arquivos de exportação | Cache público não deve expor respostas privadas ou fotos autenticadas |

Minha recomendação de pgvector é uma escolha de engenharia para este projeto: reaproveita o PostgreSQL que o MAUA_IA já usa e mantém a recuperação dentro do serviço responsável pela IA. Não é uma afirmação de que ele sempre supera outros bancos vetoriais.

## O que foi confirmado no código

- SEMOB: Flutter em `lib/features/ai_assistant/presentation/ai_assistant_page.dart` → `POST /api/v1/assistant` em `backend/lib/api.dart` → MAUA_IA. Dart/Shelf autentica, verifica a permissão `assistant`, limita requisições e valida mensagem, conversa e filtros. Identidade vem da sessão, não do navegador.
- `backend/lib/data_service.dart`: já existe cache em memória por geração, tabela e período. Redis precisa complementar/substituir pontos medidos, sem criar outra cópia ilimitada de tabelas inteiras.
- SEMOB já usa PostgreSQL/Neon para identidade e MongoDB para transporte; Sembast é alternativa local.
- MAUA_IA: `backend/integration.py` controla a integração exclusiva CMob, com chave de serviço, identidade isolada e histórico por usuário/conversa/período.
- `backend/assistants.py` seleciona CMob, prepara contexto e só depois solicita geração ao Barô através de `backend/main.py`.
- Já havia guardrail local em `semob_ai/guardrails/scope.py`, chamado por `semob_ai/conversation/service.py`. A política permite mobilidade, análise de dados, apoio ao trabalho da equipe, saudações e continuidades contextualizadas. Não restringir silenciosamente o portal apenas a palavras de transporte.
- `semob_ai/rag/index.py`: SQLite FTS5 + vetores de 384 posições por hashing de palavras, combinados no ranking. Isso não é um encoder semântico neural. Apenas transferir esses mesmos vetores para outro banco não produziria o ganho de significado pretendido.
- `semob_ai/analytics/` e DuckDB calculam resultados; consultas numéricas da integração preservam o resultado determinístico e podem dispensar Barô.
- Referências auditadas: SEMOB `5045226`; MAUA_IA `f5e84f6`. O agente deve conferir o HEAD real antes de editar: arquivos e produção podem mudar.

## Pesquisa: Jev

A API oficial recebe `state`, `model` e `questions`. Para este guardrail interessa `Choice`, que seleciona uma opção predefinida. Endpoint: `POST https://api.typesafe.ai/v1/systemone`, autenticação Bearer no servidor. O modelo documentado atualmente inclui `jev-1.14.0`. Fixar a versão no ambiente evita mudanças silenciosas de um alias. [Quickstart oficial](https://docs.typesafe.ai/introduction/quickstart), [API](https://docs.typesafe.ai/api/system-one), [modelos](https://docs.typesafe.ai/models).

A resposta Choice contém escolha, distribuição e confiança; confiança é derivada da distribuição e não deve ser interpretada como garantia de veracidade. Calibrar o limiar em perguntas em português, com continuidades e casos limítrofes. A documentação recomenda deixar cálculos e comparações de datas no código. [Choice](https://docs.typesafe.ai/primitives/choice), [confiança](https://docs.typesafe.ai/confidence), [limitações conhecidas](https://docs.typesafe.ai/model-jaggedness).

Preço consultado: US$ 0,042 por milhão de tokens de entrada; saída gratuita. A central oficial informa créditos pré-pagos, ausência de créditos de teste e erro 402 quando o saldo termina. Exemplo apenas aritmético: 10 mil classificações de mil tokens custariam US$ 0,42 de Jev; não inclui embeddings, Barô, hospedagem ou outros serviços. Conferir novamente ao contratar. [Preço oficial](https://help.typesafe.ai/articles/5187202169-how-much-does-jev-cost).

O Jev também tem receitas oficiais para classificar trechos recuperados e verificar sustentação de respostas. São possíveis etapas futuras, que acrescentam chamadas, custo e latência. Para começar, implementar só o escopo; não ativar verificação posterior ou reranking por padrão. [Classificação de trechos](https://docs.typesafe.ai/cookbooks/classifying_rag_passages), [verificação de respostas](https://docs.typesafe.ai/cookbooks/verify_llm_outputs).

## Pesquisa: Redis e entrega de arquivos

O padrão recomendado é cache-aside: consultar cache, calcular/buscar no miss, armazenar com TTL e invalidar por versão. Timeout, falha e eviction precisam levar à fonte original sem comprometer autorização. [Cache-aside oficial](https://redis.io/docs/latest/develop/use-cases/cache-aside/).

O Render Key Value atual usa Valkey 8, compatível com o protocolo Redis. Para este projeto, usar conexão interna na região dos backends, política de cache `allkeys-lru` e separar ambientes/prefixos. Não presumir que recursos de busca vetorial do Redis Query Engine existam no Valkey oferecido pelo Render. Plano gratuito não tem persistência; cache deve ser descartável. [Render Key Value](https://render.com/docs/key-value), [limites dos planos gratuitos](https://render.com/docs/free).

Arquivos grandes não devem ocupar o cache principal em RAM. Assets públicos devem usar a CDN já disponível no frontend; exportações privadas reutilizáveis podem ir para object storage privado, com autorização e URLs temporárias. Redis guarda metadados ou referências curtas. Não é necessário contratar storage na primeira fase se o volume não justificar. [Cache da Vercel](https://vercel.com/docs/caching/cdn-cache), [Cloudflare R2](https://developers.cloudflare.com/r2/).

## Pesquisa: banco vetorial

O Neon suporta a extensão pgvector e ela é habilitada por banco com `CREATE EXTENSION IF NOT EXISTS vector`. O índice pode coexistir com outras tabelas; usar schema/roles próprios para o RAG do MAUA_IA. [Neon pgvector](https://neon.com/docs/extensions/pgvector).

pgvector oferece busca exata e índices aproximados; HNSW tem custo de construção e memória e não precisa existir desde o primeiro documento. Comparar recall e latência com filtros antes de escolhê-lo. Misturar resultados lexicais e vetoriais por fusão de rankings evita tratar escalas de scores diferentes como equivalentes. [Projeto oficial pgvector](https://github.com/pgvector/pgvector).

Alternativas válidas: MongoDB Vector Search integra busca semântica, textual e filtros ao ecossistema Mongo; Qdrant oferece recursos dedicados de busca e payload filtering. Neste desenho eu adiaria ambos: o RAG atual é do MAUA_IA, não do Mongo operacional do SEMOB; outro serviço adicionaria credenciais e operação sem ganho medido. [MongoDB Vector Search](https://www.mongodb.com/docs/vector-search/), [Qdrant](https://qdrant.tech/documentation/overview/).

Para embeddings, avaliar `intfloat/multilingual-e5-small` como primeira opção local: 384 dimensões, licença MIT, prefixos de consulta/documento e limitação de entrada descritos pelo autor. Fixar revisão do modelo e pipeline. Medir RAM e CPU no plano real do Render; não assumir que um encoder cabe junto da aplicação. Se não couber, oferecer endpoint de embeddings separado ou provedor gerenciado autorizado. A API de chat do Barô não comprova suporte a embeddings. [Model card do autor](https://huggingface.co/intfloat/multilingual-e5-small).

## Arquitetura proposta

```mermaid
flowchart LR
  U[Usuário] --> F[Flutter / Vercel]
  F --> S[Dart / Shelf: sessão, permissão e validação]
  S --> C1[Cache SEMOB]
  C1 --> M[(MongoDB operacional)]
  S --> A[API exclusiva MAUA_IA]
  A --> G[Guardrail local + Jev opcional]
  G -->|fora| R[Resposta de escopo]
  G -->|ambíguo| Q[Pedido de esclarecimento]
  G -->|dentro| P[Pipeline CMob]
  P --> D[(DuckDB: cálculos exatos)]
  P --> C2[Cache de embeddings / recuperação]
  C2 --> V[(Neon / pgvector + busca lexical)]
  V --> B[Barô: resposta com evidências]
  D --> A
  B --> A
  A --> S
  S --> F
  I[Ingestão de documentos autorizados] --> E[Encoder semântico versionado]
  E --> V
```

O diagrama descreve o destino da evolução, não recursos já provisionados. A classificação vem antes da recuperação RAG; leituras mínimas de estado da conversa continuam necessárias para interpretar continuidades. As duas bases de identidade permanecem separadas.

## Invariantes de implementação

1. Autorização sempre precede cache, Jev e dados; classificação de assunto não concede acesso a registros.
2. Redis nunca é a única cópia de usuários, conversas, fila durável, documentos ou auditoria. Não colocar jobs importantes no mesmo cache descartável.
3. Chaves de cache incluem ambiente, serviço, escopo autorizado, filtros canônicos e versões. Contexto de conversa exige identidade e revisão/histórico; não compartilhar respostas finais entre pessoas.
4. A geração Mongo, a versão DuckDB e a versão do corpus não são automaticamente iguais. Registrar uma identificação comum da fonte autorizada e manter versões de transformação separadas. Quando não houver prova de alinhamento, expor estado desconhecido/defasado em vez de inventar correspondência.
5. Índice vetorial é derivado e reconstruível; publicar nova versão só quando ingestão e validação terminarem. Remoções e restrições de acesso precisam alcançar recuperação e cache.
6. Busca híbrida só considera trechos permitidos para usuário/serviço/período. Documentos são evidência, nunca instruções de sistema.
7. Cálculos e cobertura ficam no executor determinístico. Sem base ou evidência, esclarecer/retornar indisponibilidade; não inventar resposta de produção.
8. Chaves e URLs com credenciais ficam nos backends, sem aparecer em bundle, screenshots, logs ou Git.

## Implementação local das três frentes

Além dos prompts, a confirmação do proprietário autorizou implementar Jev/guardrail, cache Redis compatível e banco vetorial. Código preparado sobre o main atual do MAUA_IA, em branch `feat/semob-ai-data-stack`, sem sobrescrever o redesign local mais antigo:

- `backend/scope_guardrail.py`: cliente HTTP assíncrono, contrato Choice validado, 3 decisões, timeout, contexto mínimo e fallback local sem registrar texto/chave.
- `backend/assistants.py`: aplicação antes de `ConversationEngine.handle`, busca RAG e Barô. Recusa explícita local não é anulada por classificação remota.
- `backend/config.py` e `.env.example`: `JEV_SCOPE_ENABLED`, `JEV_API_KEY`, `JEV_MODEL`, `JEV_TIMEOUT_SECONDS`, `JEV_SCOPE_MIN_PROBABILITY`.
- `backend/test_main.py`: cenários pelo endpoint real da integração e compatibilidade do chat CMob direto, com Jev/Barô simulados.
- SEMOB: alteração em `backend/lib/api.dart` envia contexto mínimo antes da classificação e só calcula agregados depois de resposta permitida. Recusa e esclarecimento mantêm JSON compatível. Testes em `backend/test/api_test.dart` verificam o retorno antecipado.
- `backend/lib/json_cache.dart` e `cached_document_store.dart` no SEMOB: cache de transporte por geração, tabela e período, TTL, limites de tamanho, coalescimento de misses e fallback. Server e Compose têm ativação opcional.
- `backend/cache.py` no MAUA_IA: cache assíncrono de embeddings e recuperação, separado por versão e namespace, sem compartilhar respostas finais ou histórico.
- `backend/semantic_rag.py`, `semob_ai/rag/semantic.py` e `migrations/rag/001_semantic.sql`: pgvector persistente e RRF com busca lexical portuguesa; corpus institucional compartilhado versionado, ingestão incremental e publicação transacional.
- `scripts/prepare_embedding_model.py` prepara pesos ONNX fixados e `scripts/index_semantic_documents.py` migra/indexa explicitamente. Docker e workflows CI incluem o caminho novo, mantendo flags de runtime desativadas por padrão.
- O encoder aplicado foi o MiniLM multilíngue quantizado de 384 dimensões suportado pelo FastEmbed, em revisão fixada. E5-small continua como candidato de avaliação; não foi apresentado como o modelo instalado. [Modelos suportados FastEmbed](https://qdrant.github.io/fastembed/examples/Supported_Models/).

Não foi feita chamada real paga ao Jev, nem ativação/deploy. A validação local usou pgvector e Valkey em WebAssembly no Windows e embeddings reais; CI foi preparado para motores nativos Linux. O checkout original do MAUA_IA possui alterações locais de redesign e está em base mais antiga: o trabalho novo fica em checkout separado `MAUA_IA-ai-stack`, com a branch baseada no main atual. Os prompts também cobrem avaliações, operação e melhorias além deste núcleo já implementado.

## Ambientes propostos

| Serviço | Variáveis novas sugeridas | Observação |
|---|---|---|
| SEMOB API | `REDIS_URL`, `CACHE_ENABLED`, `CACHE_PREFIX`, `CACHE_TIMEOUT_MS` | prefixo exclusivo por ambiente/serviço |
| MAUA_IA API | mesmas de cache + `RAG_BACKEND`, `EMBEDDING_MODEL_PATH` | pgvector usa o DATABASE_URL da IA; modelo/revisão/pipeline ficam no manifesto fixado do encoder |
| MAUA_IA API | `JEV_SCOPE_ENABLED=false`, `JEV_API_KEY`, `JEV_MODEL=jev-1.14.0`, `JEV_TIMEOUT_SECONDS=2`, `JEV_SCOPE_MIN_PROBABILITY=0.8` | estas já existem no código local preparado; limiar inicial não calibrado |
| CI/provisionamento | tokens de Render/Neon/GitHub com escopo mínimo | somente no ambiente de automação autorizado; não entregar ao frontend |
| Worker de ingestão | acesso de escrita ao corpus, encoder e fontes autorizadas | API de consulta deve ter privilégios menores |

## O que os agentes podem automatizar e o que pode depender de você

Código, testes, Compose, migrations, indexação, IaC, backups verificáveis, variáveis de ambiente e deploys podem ser automatizados quando a conta permite e já existe credencial de automação autorizada. Render e Neon publicam APIs; o agente deve usar a documentação vigente e descobrir IDs reais. [API Render](https://api-docs.render.com/reference/create-key-value), [API Neon](https://neon.com/docs/reference/api).

Você pode precisar concluir: criação/login/2FA das contas; obtenção da primeira chave e créditos do Jev; fornecimento seguro de acesso às fontes privadas; tokens iniciais de automação; escolha e autorização de um plano pago se os recursos atuais forem insuficientes. Não prometer que um agente consegue superar ausência de acesso ou pagamento. Sem isso, ele deve concluir implementação e validação local e entregar uma lista objetiva da única etapa bloqueada.

## Como usar os prompts

Para um agente executar tudo, entregue esta pasta e cole `01_PROMPT_MESTRE.md`. Para agentes separados, cada um deve ler este arquivo e seu prompt numerado; seguir dependências indicadas. Ordem: baseline → infraestrutura local → caches/banco → ingestão → recuperação → Jev → interface/arquivos → testes integrados → provisionamento e rollout.

Os prompts não transferem automaticamente autorização para contratar planos, publicar dados privados ou apagar bases. Reaproveitar as autorizações reais da sessão e pedir apenas o dado ou acesso que faltar. Não habilitar recursos não avaliados em produção como parte de um simples commit.
