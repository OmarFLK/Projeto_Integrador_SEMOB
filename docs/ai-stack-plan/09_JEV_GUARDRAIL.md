# Prompt 09 — integrar e validar o guardrail Jev existente

Leia o plano e inspecione o código local já preparado: `review-maua-ia/backend/scope_guardrail.py`, `backend/assistants.py`, `backend/config.py`, `.env.example` e os testes em `backend/test_main.py`. Inspecione também a alteração Dart em `integration-semob/backend/lib/api.dart`. Reaproveite essa implementação; não criar um classificador redundante no Flutter.

Rastreie o fluxo real e confirme o guardrail local de `semob_ai/guardrails/scope.py` e sua chamada em `ConversationEngine.handle`. Preserve a política atual de mobilidade, dados e apoio ao trabalho da equipe. Classifique depois de autenticação/validação e antes de consulta analítica, RAG e Barô. Leitura mínima de estado autorizado da conversa pode preceder a classificação para resolver referências.

Consulte novamente a documentação oficial TypeSafe: endpoint, Bearer, modelo e formato Choice. Mantenha três resultados: dentro do escopo continua, fora responde com foco do portal, ambíguo pede esclarecimento. Envie apenas mensagem e contexto mínimo necessário; não enviar documentos, resultados completos, IDs, chaves, cookies ou histórico integral. Continuidade sem contexto não pode herdar assunto de outra conta.

Configure `JEV_SCOPE_ENABLED`, `JEV_API_KEY`, `JEV_MODEL`, `JEV_TIMEOUT_SECONDS` e `JEV_SCOPE_MIN_PROBABILITY` somente no backend MAUA_IA. Valide resposta, probabilidades, timeout e erros de autenticação/saldo. Falha usa a política local existente. Sem política local efetiva, retorne indisponibilidade; não deixar uma exceção liberar acesso. Uma recusa local explícita não pode ser anulada pelo remoto. Limiar 0,8 é inicial e deve ser calibrado.

No Dart, envie datas/filtros mínimos ao provedor; só recupere agregados após resposta permitida. Preserve JSON/NDJSON, fontes e erros que o Flutter já consome. Não transformar classificador de escopo em autorizador de dados ou roteador autônomo de ferramentas.

Aceite: testes pelo endpoint real com provider simulado para válido, fora, ambíguo, continuidade, timeout, resposta inválida e chamada sem autenticação. Spies devem provar que bloqueios não buscam contexto nem chamam Barô. Rode regressão completa e um smoke autenticado real com chave autorizada antes de ativar. Não sobrescrever o redesign local ao integrar o checkout testado.
