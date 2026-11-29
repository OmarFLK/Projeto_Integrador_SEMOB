# Prompt 01 — execução completa coordenada

Você vai evoluir dois sistemas já em produção: `OmarFLK/Projeto_Integrador_SEMOB` (Flutter e Dart/Shelf) e `OmarFLK/MAUA_IA` (React e FastAPI/Python). O objetivo é cache distribuído, recuperação semântica persistente e Jev como classificador de escopo antes do RAG/Barô, preservando resultados e contratos existentes.

Leia `00_LEIA_PRIMEIRO.md` e todos os prompts 02 a 13 desta pasta. Confirme a arquitetura no código atual; o documento é evidência datada, não substitui o HEAD real. Localize os repositórios, leia AGENTS.md aplicáveis e preserve alterações locais. Os checkouts originais podem conter redesign ainda não publicado. Trabalhe em branches/worktrees baseados no main remoto atual, sem resetar o trabalho do proprietário.

Execute as etapas e seus critérios de aceite. Não entregue apenas scaffolds, TODOs, mocks em produção ou uma lista de sugestões. Mocks são apropriados em testes; recursos externos reais só podem ser apresentados como funcionando depois de verificação autenticada. Mantenha `STATUS_IMPLEMENTACAO.md` com commits, testes, recursos provisionados, pendências reais e rollback. Atualize o estado no fim de cada etapa para permitir retomada por outro agente.

Pode delegar tarefas de arquivos disjuntos se a ferramenta disponível permitir. Cada tarefa deve ter dono e contrato; migrations, schema, integração e rollout têm um responsável único e sequência controlada. Não criar duas implementações incompatíveis de cache, índice ou guardrail.

Não reescreva Dart/Python em Rust nesta evolução. Não troque a IA institucional nem compartilhe bases de usuários. Jev classifica escopo; o executor existente calcula números; o Barô gera texto com evidências. Um erro no Jev usa a política local atual, e uma falha no cache usa a fonte original. Um problema no banco principal não pode ser escondido por resposta fabricada.

Implemente tudo localmente e em ambiente de teste primeiro. Gere planos de infraestrutura e custo antes de provisionar recursos adicionais. Use credenciais existentes apenas dentro do escopo autorizado. Se faltar uma chave, conta, saldo ou aprovação de gasto, termine o trabalho independente, produza o comando/plano exato e solicite somente o item bloqueador. Nunca invente credenciais ou habilite cobrança automática.

Faça commits pequenos e revisáveis sem segredos. Publicação e ativação devem respeitar a autorização atual da sessão; se autorizadas, execute os deploys e verifique os dois lados, em vez de deixar instruções vagas. Termine com evidências de desempenho/relevância, smoke tests, custos observados e procedimento de reversão.
