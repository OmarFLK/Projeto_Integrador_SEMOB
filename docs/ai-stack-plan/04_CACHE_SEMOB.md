# Prompt 04 — cache Redis compatível no Dart/Shelf

Leia o plano e o baseline. Implemente cache de leituras repetidas no backend SEMOB, nos pontos de maior custo medido de `DataService` e dos endpoints agregados. Preserve o cache em memória útil ou substitua-o com limites explícitos; não mantenha duas cópias ilimitadas de tabelas.

Use um cliente Dart mantido, cuja compatibilidade com Redis/Valkey, TLS, autenticação, reconexão e versões do SDK tenha sido verificada nas fontes oficiais. Conexões são limitadas e reutilizadas; nunca abrir um cliente a cada linha. Crie abstração testável e timeouts curtos configuráveis. Falha no cache retorna à fonte e gera métrica, sem expor detalhes de conexão ao usuário.

Autentique, autorize e valide filtros antes de ler o cache. Construa chave com versão do formato, ambiente, serviço, geração do dataset, recurso, escopo de autorização e parâmetros canônicos. Ordene mapas e normalize filtros sem alterar a semântica de datas. Não usar apenas URL ou pergunta como chave.

Comece por opções e resultados agregados pequenos. Defina TTL por recurso, jitter, limite de bytes e limite de cardinalidade. Para misses concorrentes, use single-flight local ou lock de preenchimento com lease, token e liberação atômica; expiração do lock não pode autorizar escrita de versão velha como atual. Não usar KEYS/FLUSHALL para invalidar. Publicação de importação só muda geração quando os dados estiverem prontos; chaves de gerações antigas expiram.

Não cachear autenticação, autorização, fotos privadas, erros de infraestrutura ou respostas finais de conversa nesta etapa. Não servir números antigos durante atualização sem política explícita de frescor visível.

Teste hit/miss, todos os filtros relevantes, separação de permissões, nova geração, concorrência, Redis indisponível, valor inválido e payload excessivo. Meça p95 e consultas poupadas frente ao Prompt 02. Aceite: respostas equivalentes à origem, invalidacão comprovada e aplicação operacional sem Redis. Documente quais endpoints realmente ganharam com o cache.
