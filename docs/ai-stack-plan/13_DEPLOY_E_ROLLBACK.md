# Prompt 13 — publicação progressiva e comprovação final

Leia o plano, relatórios de testes e permissões atuais do proprietário. Publique apenas quando autorizado; não interpretar um pedido de pesquisa como autorização de cobrança ou alteração de bancos de produção.

Antes da publicação, verifique estado Git dos dois repositórios, preserve edições alheias, faça commits revisáveis e valide ausência de segredos/dados. Use o main remoto atual como base. Não sobrescrever a branch do redesign local do MAUA_IA para incluir o guardrail preparado em outro checkout.

Ordem: migrations expansivas e recursos → backends com flags desativadas → ingestão validada → cache → RAG novo → Jev. Faça smoke de cada etapa antes da próxima. A habilitação do Jev exige chave, saldo e avaliação de escopo em português; sem isso, deixe desabilitado e reporte claramente. Cache não substitui disponibilidade dos bancos e índice vetorial não dispensa modelo de embeddings carregado.

Use canário/staging quando disponíveis. Verifique sessão e permissões reais, pergunta numérica com fonte e cobertura, pergunta conceitual com trecho, continuidade, fora de escopo, ambiguidade e comportamento com Redis/Jev indisponíveis. Nunca usar a produção para testes destrutivos ou carga não combinada. Identifique precisamente a versão de dados usada em cada resposta.

Rollback deve ter comandos/configurações por recurso: desabilitar cache, voltar retriever antigo/versão anterior do corpus e desligar Jev mantendo política local. Não remover tabelas ou dados novos durante o rollback imediato; migrations destrutivas exigem um plano separado. Preserve identidade, histórico e retenção. Verifique que frontend continua compatível com backend anterior e novo durante o rollout.

Aceite: link para commits e deploys, evidência de CI, smoke autenticado dos dois serviços, comparação com baseline e custo observado/estimado identificado. Entregue `.env.example`, runbook, arquitetura final e lista curta do que depende do proprietário. Diferencie implementado localmente, provisionado, publicado e habilitado; não chamar código com mocks de integração de produção funcionando.
