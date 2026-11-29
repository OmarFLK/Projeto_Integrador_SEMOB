# Prompt 05 — cache no MAUA_IA

Leia o plano e os contratos implementados. Crie cache assíncrono Redis compatível no MAUA_IA com namespace separado do SEMOB, clientes/pools limitados e comportamento no-op quando desabilitado. Reutilize o serviço gerenciado apenas se isolamento, região e capacidade forem adequados; credenciais e ambiente não devem ser compartilhados inadvertidamente.

Cacheie inicialmente embeddings de consultas e candidatos de recuperação semântico/lexical. Considere resultados analíticos pequenos apenas quando a chave incluir a versão exata do DuckDB, plano normalizado, filtros, período e escopo autorizado. Autorização vem antes do cache e é novamente verificada para qualquer material derivado.

Embeddings exigem modelo, revisão, dimensões, normalização e prefixo de entrada na chave. Recuperação exige versão do corpus/índice, consulta resolvida, filtros, top-k e escopo de acesso. Para follow-ups, resolva a intenção com o contexto autorizado antes de calcular a chave. Hashes de pergunta em chave não substituem isolamento de usuários.

Não compartilhar respostas finais completas entre conversas, nem introduzir semantic cache de respostas prontas nesta entrega. Não usar Redis como banco de histórico: manter a retenção de até 14 dias e a fonte persistente existente. Remoção de conta, conversa ou documento não pode ser revertida por cache antigo. Se uma entrada depender de dados privados, documente sua retenção e a invalidação correspondente.

Implemente TTL, jitter, limites de bytes, cancelamento, coalescimento de misses, métricas de hit/miss/erro e fallback à origem. Um cache preenchido deve carregar as versões usadas no cálculo; mudança de versão durante processamento não pode publicar o resultado sob chave nova.

Aceite: testes de dois usuários, duas conversas, datas explícitas versus período do dashboard, edição/remoção do corpus e Redis fora do ar. Benchmark deve distinguir tempo de embedding, recuperação, cálculo e Barô; cache não pode ser creditado por uma etapa que não acelerou. Não alterar a política de escopo do Jev como parte desta tarefa.
