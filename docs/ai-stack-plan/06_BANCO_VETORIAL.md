# Prompt 06 — schema PostgreSQL/pgvector do MAUA_IA

Leia o plano. Implemente armazenamento vetorial persistente no PostgreSQL do MAUA_IA, em schema dedicado e com migrations versionadas, preferindo a infraestrutura Neon existente. As bases de identidade dos dois projetos continuam separadas. Não criar Qdrant, outro MongoDB nem Redis Search sem benchmark que justifique uma mudança de arquitetura aprovada.

Modele documentos, versões de corpus, trechos e índice de embeddings. Inclua origem autorizada, content hash, posição estável do trecho, texto, metadados de domínio/período, escopo de acesso, status e identificação do pipeline. Registre modelo, revisão, dimensão e normalização por versão de índice. Uma mudança de modelo, mesmo mantendo a dimensão, exige nova versão; não comparar embeddings de espaços diferentes.

Habilite pgvector por migration com privilégios apropriados. A role de consulta não deve ter privilégios administrativos ou de ingestão. Faça todas as consultas parametrizadas e o controle de escopo no banco/consulta, complementado por testes de isolamento; não presumir que adicionar uma coluna tenant_id resolve acesso. Se usar RLS, configure role, contexto transacional e casos de connection pooling para evitar herança de identidade.

Escolha busca exata no corpus pequeno como baseline. Introduza HNSW quando volume e benchmark justificarem; confira suporte, versão, dimensão e tipo na instalação real. Avalie recall com filtros porque ANN pode reduzir o conjunto retornado. Não criar índices grandes no caminho de uma requisição do usuário.

Use publication pointer para uma versão validada do corpus. Índice em construção não deve ser consultado como ativo. Migrations devem ser expansivas e rollback de ativação deve poder selecionar a versão anterior sem apagar a nova. Documente custos de armazenamento e indexação.

Aceite: testes de migration em PostgreSQL real com extensão, inserção/busca com filtro, isolamento, versão incompatível, exclusão lógica e física conforme retenção, promoção atômica e troca para a versão anterior. Nenhum usuário, sessão ou histórico existente pode ser perdido.
