# Prompt 12 — provisionar Render/Neon e configurar ambientes

Leia o plano e obtenha IDs reais por conectores/APIs autorizados. Prepare um plano declarativo ou script idempotente para cache Render Key Value compatível com Redis e schema pgvector no Neon do MAUA_IA. Não provisionar outro banco vetorial por padrão, nem reutilizar o banco de identidade SEMOB para o RAG da IA.

Consulte documentação vigente e confirme plano/região dos dois backends. Cache deve usar mesma região e conexão interna quando disponíveis, prefixos de ambiente/serviço, limites e política adequada a cache descartável. Não presumir módulos Redis Search no Valkey do Render. Se existem filas ou locks críticos em outro serviço, não mudar a política deles para eviction.

Inspecione as variáveis existentes sem imprimir valores secretos. Gere um plano de mudanças que preserve chaves Barô, integração SEMOB, JWTs e URLs atuais. Configure somente as variáveis novas e faça leitura de confirmação sem revelar seus valores. Tokens de plataforma pertencem à automação, não ao runtime da aplicação. Guarde segredos no secret store/ambiente autorizado, nunca nos arquivos versionados.

No Neon, crie roles e migrations com privilégios mínimos; configure conexão de leitura/ingestão e pool apropriado. Faça staging e verifique restauração/rollback antes de apontar produção para o novo índice. A ingestão precisa receber as fontes privadas por canal autorizado, sem subir dados no Git.

Automatize o máximo possível. Criação inicial de conta, login/2FA, obtenção da primeira chave Jev, créditos e contratação de plano podem depender do proprietário. Sem credencial ou orçamento autorizado, produza o plano exato, conclua o local e solicite somente o bloqueador. Não assumir aprovação de gasto, cartão ou renovação automática.

Aceite: execução idempotente, recurso identificado por projeto/ambiente, relatório de custo previsto e mudanças de env auditáveis. Uma segunda execução não duplica serviços. Registre o que foi realmente criado/configurado e o que ainda aguarda acesso. Ativação funcional acontece no Prompt 13, depois dos testes.
