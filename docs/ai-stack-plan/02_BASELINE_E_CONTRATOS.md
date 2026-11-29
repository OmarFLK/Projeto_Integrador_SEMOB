# Prompt 02 — baseline, contratos e desempenho

Leia `00_LEIA_PRIMEIRO.md`. Trabalhe nos dois repositórios sem alterar produção. Antes de criar serviços novos, rastreie a requisição real: Flutter → Dart/Shelf → endpoint exclusivo MAUA_IA → pipeline CMob → RAG/DuckDB/Barô → resposta.

Registre arquivos, funções, rotas, formato JSON/NDJSON, autenticação e verificações de permissão. Localize o guardrail local e o novo guardrail Jev preparado nesta pasta de trabalho; confirme em qual revisão cada um existe. Inspecione o uso real de MongoDB, PostgreSQL, SQLite e DuckDB e o cache por geração em `DataService`. Não assumir que dados enviados no contexto Dart já são evidência usada pela IA.

Crie um conjunto de avaliação com pelo menos 80 casos sintéticos ou autorizados em português: escopo válido, fora de escopo, ambiguidade, saudações, ajuda, escrita para a equipe, perguntas numéricas, conceitos, termos com sinônimos, datas, filtros e continuidades. Separe desenvolvimento e avaliação final; não ajustar limiares usando o mesmo conjunto final. Rótulos precisam de justificativa verificável; divergências de assunto devem seguir a política vigente e ser apresentadas ao proprietário.

Meça baseline com caches frios e quentes, concorrência pequena e moderada e latência p50/p95/p99 por etapa. Meça quantidade e duração de consultas, memória, tamanho dos retornos, número de chamadas ao Barô, cobertura e correção numérica. Separe inicialização/cold start do tempo normal de processamento. Use dados de teste, sem bombardear produção.

Entregue `docs/architecture/current-flow.md`, contratos de integração com exemplos sem credenciais, corpus de avaliação versionado e script de benchmark reproduzível. Registre versões de código, amostra, máquina/plano e limites da medição. Não escrever números de ganho antes de medir.

Aceite: testes de contrato existentes passam; medição pode ser repetida com uma instrução; cada gargalo proposto tem evidência ou está explicitamente marcado como hipótese. Esta etapa fornece os critérios para os prompts seguintes.
