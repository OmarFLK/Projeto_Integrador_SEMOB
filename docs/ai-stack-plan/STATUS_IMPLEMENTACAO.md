# Estado da implementação — 29/11/2026

## Implementado

- Jev como guardrail CMob de três decisões, após autenticação/validação, antes de análise/RAG/Barô. Política local reaproveitada, contexto mínimo de continuidade e fallback em falha do provedor.
- Dart/Shelf envia período/filtros mínimos ao provedor e não carrega agregados em recusas/esclarecimentos.
- Cache Redis/Valkey de transporte no SEMOB: geração/tabela/período, TTL, limite de bytes, single-flight e retorno à origem.
- Cache assíncrono de embeddings e recuperação no MAUA_IA, sem cache de respostas finais ou histórico.
- Schema pgvector, recuperação lexical portuguesa + semântica por RRF, encoder ONNX multilíngue real de 384 dimensões, revisão fixa e verificação de integridade.
- Ingestão incremental, reaproveitamento de embeddings, publicação transacional com controle de concorrência e versões para rollback.
- Docker/Compose, configuração por ambiente, CI com serviços nativos Linux, documentação e 13 prompts de evolução/provisionamento.

## Validação local concluída

- MAUA_IA: **148 testes passaram**, incluindo Jev/Barô simulados no ponto de entrada real e ingestão/consulta pgvector com embeddings reais.
- SEMOB backend: **34 testes passaram**; três opcionais ignorados por falta de Mongo local, arquivo privado e configuração do teste HTTP completo entre servidores. Esses skips não contam como validação de produção.
- Dart analyze sem problemas e `dart build cli` produziu executável nativo do backend.
- Cache foi verificado contra motor Valkey/WASM; pgvector foi verificado em PostgreSQL/PGlite/WASM no Windows. O CI adicionado usa PostgreSQL/pgvector e Valkey nativos. Não extrapolar números de desempenho WASM para produção.
- YAML de Compose, workflows e Blueprints verificado sintaticamente. Docker completo e CI remoto ainda dependem da execução nas plataformas correspondentes.

O backend SEMOB e o checkout isolado `MAUA_IA-ai-stack` usam a branch `feat/semob-ai-data-stack`. O diretório original do redesign MAUA_IA foi preservado. A pesquisa e os prompts estão também em `Projeto_Integrador_SEMOB/docs/ai-stack-plan`.

## Ainda não ativado em produção

As flags permanecem `CACHE_ENABLED=false`, `JEV_SCOPE_ENABLED=false` e `RAG_BACKEND=local`. Nenhuma migration foi aplicada ao Neon de produção, nenhum cache cloud foi criado e nenhuma chamada paga ao Jev foi realizada nesta etapa. A aplicação atual continua com os bancos e a IA existentes.

Para ativar: acesso de automação autenticado ao Render/Neon; recurso Key Value na região dos backends; migration e ingestão autorizadas no Neon da IA; chave/saldo TypeSafe no servidor; medição de memória/latência e ensaio de escopo em português. O encoder tem cerca de 235 MB de pesos e usa memória adicional durante inferência. Não foi aprovado gasto ou upgrade de plano.

Foram encontradas integrações Neon e Render, mas a última verificação não confirmou conexão nesta sessão. Os agentes podem cuidar do provisionamento e das envs após o acesso estar disponível. A primeira autenticação, chave/saldo ou autorização de plano pode exigir o proprietário. Nunca enviar segredos pelo chat ou incluí-los nos prompts.

## Retomada por outro agente

Leia `01_PROMPT_MESTRE.md` e os guias `docs/AI_DATA_STACK.md` dos dois repositórios. Confira os commits e o estado real das flags antes de agir. Reaproveite o núcleo já implementado; os prompts também cobrem avaliação, monitoramento e melhorias que ainda precisam de execução. Habilite as camadas progressivamente e use os comandos de rollback documentados se necessário.
