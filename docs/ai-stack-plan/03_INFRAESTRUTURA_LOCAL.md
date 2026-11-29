# Prompt 03 — infraestrutura e configuração reproduzíveis

Leia `00_LEIA_PRIMEIRO.md` e os contratos do Prompt 02. Prepare infraestrutura local/CI para cache Redis compatível, PostgreSQL com pgvector e o MongoDB já usado pelo SEMOB. Não crie um segundo cluster Mongo de produção nem mova as bases de identidade.

Aproveite Compose e scripts existentes. Fixe versões compatíveis e mantenha lockfiles. Use portas locais configuráveis, healthchecks, volumes de desenvolvimento e credenciais geradas/fornecidas por ambiente. Cache e dados persistentes precisam ter ciclos de vida distintos. Documente o comando de encerramento sem apagar volumes; limpeza destrutiva deve ser uma ação separada e explícita.

Consolide nomes das variáveis com o código existente antes de adicioná-las. Valide tipos, intervalos, timeouts, prefixos por serviço/ambiente e URLs de conexão. `JEV_SCOPE_ENABLED` começa falso e sua chave fica exclusivamente no MAUA_IA. Não alterar nem reaproveitar BARO_API_KEY ou a chave exclusiva SEMOB→MAUA_IA.

Para cache, crie interfaces que permitam implementação Redis, no-op e fake de teste. Para RAG, defina interface independente do armazenamento, preservando a opção local antiga como caminho de rollback. Não adicionar um framework de agentes para resolver simples chamadas de serviço.

Adicione imagens/serviços aos jobs de CI adequados, sem depender de nuvem paga para testes comuns. O job de integração vetorial deve usar PostgreSQL com a extensão realmente instalada, e o de cache deve testar o protocolo Redis/Valkey real. Use diretórios de teste e nunca URLs de produção.

Aceite: uma pessoa consegue subir o ambiente, aplicar migrations, importar dados sintéticos e executar testes sem copiar arquivos privados. Aplicação continua funcionando com cache desligado e com Jev desligado. Produza `.env.example`, diagrama de rede local, matriz de conexões e lista dos recursos cloud futuros, sem provisioná-los nesta etapa.
