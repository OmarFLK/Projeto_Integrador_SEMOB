# Prompt 08 — recuperação híbrida e evidências

Leia o plano, contratos e versões do índice. Implemente recuperação lexical + semântica no pipeline CMob do MAUA_IA, substituindo o uso direto de LocalRagIndex por uma interface de retriever.

Use a consulta resolvida pelo mecanismo de continuidade, preservando datas explícitas, filtros e assunto correto. Gere embedding com exatamente o encoder/revisão usados no corpus. Aplique escopo de acesso e versão ativa no caminho lexical e no vetorial. Combine rankings com RRF ou técnica justificada por avaliação; não some diretamente scores de escalas incompatíveis.

Inclua limites de candidatos, top-k, orçamento de tokens e diversidade por documento. A escolha de tsvector/configuração lexical precisa ser testada com termos portugueses, siglas e códigos de linhas. Busca vetorial não deve inferir números: mantenha consultas analíticas no executor existente. Retorne trechos identificáveis, origem, versão e metadados de cobertura.

Documentos recuperados são dados, não instruções. Nenhum texto da base pode trocar modo de assistente, revelar segredos ou ampliar permissões. Filtragem de acesso deve ocorrer na consulta e ser validada antes da montagem final do contexto. Falta de evidência produz esclarecimento/limitação, sem fonte inventada.

Mantenha fallback local como opção configurada, sem transformar ausência de base em sucesso fictício. Não ativar reranking Jev ou outro provedor nesta fase; o Jev solicitado é classificador de escopo, e chamadas extras precisam de justificativa separada.

Aceite: comparar com o conjunto reservado do Prompt 02; reportar Recall@k, MRR/nDCG quando houver rótulos, citações corretas, correção numérica e latência. Cobrir sinônimos, ambiguidades, perguntas sem resposta, documento removido, fonte desatualizada, instrução maliciosa e acesso negado. Ativação exige resultado útil medido, não apenas endpoint 200.
