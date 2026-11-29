# Prompt 11 — regressão, falhas e métricas

Leia o plano e os contratos finais. Execute validação dos dois serviços juntos com PostgreSQL, MongoDB, Redis compatível e pgvector reais no ambiente de teste. Use Jev/Barô simulados nos testes comuns e testes reais opcionais com credenciais exclusivas e orçamento autorizado.

Cubra o ponto de entrada Dart/Shelf e a integração MAUA_IA por HTTP, não apenas métodos isolados. Verifique autenticação, permissões, limites, tamanho da mensagem, três decisões de escopo, continuidade por dono/conversa/período, datas explícitas, fontes e cobertura. Spies devem mostrar que recusas não consultam RAG, agregados nem Barô. Verifique também a interface Flutter consumindo os formatos existentes.

Teste cache vazio, hit, eviction, timeout, indisponibilidade, payload inválido, explosão de chaves, atualização concorrente, mudança de geração e remoção de dados. Teste embeddings incompatíveis, corpus incompleto, índice vazio, filtros seletivos e documentos excluídos/restritos. Confirme que falha de banco principal não aparece como resposta inventada do cache ou da IA.

Adicione métricas por etapa: tempo, cache hit/miss/erro, consultas poupadas, tamanho de entradas, ingestões, erros de embedding, versão ativa, decisões de escopo/fallback, chamadas e tokens de provedores. Logs estruturados usam request-id opaco; não registrar pergunta/histórico/chaves por padrão nem colocar usuário ou pergunta como label de métricas.

Compare com baseline usando a mesma amostra e condições. Reporte qualidade do RAG, falsos bloqueios e liberações do Jev, p50/p95/p99 e memória/custo. Não definir meta impossível de latência universal; fixe orçamento a partir da medição e registre regressões. Testes ignorados precisam de justificativa e não contam como passados.

Aceite: pipeline CI reproduzível e verde, testes de contrato e isolamento, relatório de benchmark e manual de diagnóstico. Verifique que dados privados, dumps, fotos e credenciais não entraram no índice Git antes de qualquer publicação.
